import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;

import '../config/google_auth_config.dart';
import '../models/auth_user.dart';

class AuthServiceException implements Exception {
  const AuthServiceException({
    required this.code,
    required this.message,
    this.statusCode,
    this.requestId,
    this.retryAfter,
  });

  final String code;
  final String message;
  final int? statusCode;
  final String? requestId;
  final String? retryAfter;

  @override
  String toString() {
    final details = <String>[];
    if (statusCode != null) details.add('HTTP $statusCode');
    details.add('Kode: $code');
    if (requestId?.isNotEmpty == true) details.add('ID: $requestId');
    return '$message (${details.join(', ')})';
  }
}

class GoogleAuthService {
  GoogleAuthService._();

  static final GoogleAuthService instance = GoogleAuthService._();

  static const _sessionStorageKey = 'taskmate.auth.session';
  static const _requestTimeout = Duration(seconds: 20);

  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  http.Client? _httpClient;

  http.Client get _http => _httpClient ??= http.Client();

  Future<void>? _initialization;
  Future<void>? _refreshing;
  String? _accessToken;
  String _tokenType = 'Bearer';
  DateTime? _accessTokenExpiresAt;
  AuthUser? currentUser;
  bool? lastLoginWasNewUser;

  Future<void> _initializeGoogleSignIn() async {
    if (_initialization != null) return _initialization!;
    final initialization = _googleSignIn.initialize(
      serverClientId: GoogleAuthConfig.webClientId,
    );
    _initialization = initialization;
    try {
      await initialization;
    } catch (_) {
      _initialization = null;
      rethrow;
    }
  }

  /// Returns null only when the user dismisses the Google account chooser.
  Future<AuthUser?> loginWithGoogle() async {
    await _initializeGoogleSignIn();

    late final GoogleSignInAccount account;
    try {
      account = await _googleSignIn.authenticate();
    } on GoogleSignInException catch (error) {
      if (error.code == GoogleSignInExceptionCode.canceled) return null;
      throw AuthServiceException(
        code: 'GOOGLE_SIGN_IN_${error.code.name.toUpperCase()}',
        message:
            error.code == GoogleSignInExceptionCode.clientConfigurationError
            ? 'Konfigurasi Google Sign-In belum sesuai. Periksa OAuth Android dan Web Client ID.'
            : 'Google Sign-In gagal. Silakan coba lagi.',
      );
    }

    final idToken = account.authentication.idToken;
    if (idToken == null || idToken.isEmpty) {
      throw const AuthServiceException(
        code: 'GOOGLE_ID_TOKEN_MISSING',
        message: 'Google ID Token tidak tersedia. Periksa konfigurasi Web Client ID.',
      );
    }
    if (utf8.encode(idToken).length > 16 * 1024) {
      throw const AuthServiceException(
        code: 'GOOGLE_ID_TOKEN_TOO_LARGE',
        message: 'Google ID Token melebihi batas ukuran yang diterima server.',
      );
    }

    final response = await _send(
      () => _http
          .post(
            _endpoint('/auth/google'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'id_token': idToken,
              'device_name': 'Taskmate Flutter Android',
            }),
          )
          .timeout(_requestTimeout),
    );
    late final Map<String, dynamic> data;
    try {
      data = _readData(response);
    } on AuthServiceException catch (error) {
      _logLoginError(error, sensitiveValues: [idToken]);
      rethrow;
    }
    final tokens = _readObject(data['tokens'], 'tokens');
    final user = AuthUser.fromJson(_readObject(data['user'], 'user'));
    final isNewUser = data['is_new_user'];
    if (isNewUser is! bool) {
      throw const AuthServiceException(
        code: 'INVALID_RESPONSE',
        message:
            'Field is_new_user pada respons autentikasi tidak sesuai kontrak.',
      );
    }
    await _saveTokenPair(tokens);
    currentUser = user;
    lastLoginWasNewUser = isNewUser;
    return user;
  }

  /// At app start, the access token is intentionally absent from memory, so a
  /// saved refresh token is exchanged before loading the user from /auth/me.
  Future<AuthUser?> restoreSession() async {
    final stored = await _storage.read(key: _sessionStorageKey);
    if (stored == null) return null;

    Map<String, dynamic> session;
    try {
      session = _asObject(jsonDecode(stored), 'saved session');
    } on FormatException {
      await clearLocalSession();
      return null;
    } on AuthServiceException {
      await clearLocalSession();
      return null;
    }

    final refreshToken = session['refresh_token'];
    if (refreshToken is! String || refreshToken.isEmpty) {
      await clearLocalSession();
      return null;
    }
    if (session['refresh_outcome_unknown'] == true) {
      throw const AuthServiceException(
        code: 'REFRESH_OUTCOME_UNKNOWN',
        message: 'Hasil pembaruan sesi sebelumnya tidak diketahui. Login Google kembali untuk melanjutkan; token lama tidak akan dicoba ulang.',
      );
    }

    await _refreshOnce();
    return fetchCurrentUser();
  }

  Future<AuthUser> fetchCurrentUser() async {
    if (_accessToken == null) {
      throw const AuthServiceException(
        code: 'UNAUTHENTICATED',
        message: 'Sesi tidak tersedia. Silakan login kembali.',
        statusCode: 401,
      );
    }

    try {
      final expiresAt = _accessTokenExpiresAt;
      if (expiresAt != null && !DateTime.now().isBefore(expiresAt)) {
        await _refreshOnce();
      }
      return await _fetchCurrentUser();
    } on AuthServiceException catch (error) {
      if (error.code == 'ACCESS_TOKEN_EXPIRED') {
        await _refreshOnce();
        return _fetchCurrentUser();
      }
      if (error.code == 'UNAUTHENTICATED') await clearLocalSession();
      rethrow;
    }
  }

  Future<AuthUser> _fetchCurrentUser() async {
    final response = await _send(
      () => _http
          .get(
            _endpoint('/auth/me'),
            headers: {'Authorization': '$_tokenType $_accessToken'},
          )
          .timeout(_requestTimeout),
    );
    final data = _readData(response);
    final user = AuthUser.fromJson(_readObject(data['user'], 'user'));
    currentUser = user;
    return user;
  }

  Future<void> _refreshOnce() {
    return _refreshing ??= _performRefresh().whenComplete(() {
      _refreshing = null;
    });
  }

  Future<void> _performRefresh() async {
    final stored = await _storage.read(key: _sessionStorageKey);
    if (stored == null) {
      throw const AuthServiceException(
        code: 'REFRESH_TOKEN_INVALID',
        message: 'Sesi berakhir. Silakan login kembali.',
        statusCode: 401,
      );
    }

    final session = _asObject(jsonDecode(stored), 'saved session');
    final refreshToken = session['refresh_token'];
    if (refreshToken is! String || refreshToken.isEmpty) {
      await clearLocalSession();
      throw const AuthServiceException(
        code: 'REFRESH_TOKEN_INVALID',
        message: 'Sesi berakhir. Silakan login kembali.',
        statusCode: 401,
      );
    }

    late final http.Response response;
    try {
      response = await _send(
        () => _http
            .post(
              _endpoint('/auth/refresh'),
              headers: const {'Content-Type': 'application/json'},
              body: jsonEncode({'refresh_token': refreshToken}),
            )
            .timeout(_requestTimeout),
      );
    } on AuthServiceException catch (error) {
      if (error.code == 'NETWORK_ERROR') {
        await _markRefreshOutcomeUnknown();
        throw const AuthServiceException(
          code: 'REFRESH_OUTCOME_UNKNOWN',
          message: 'Hasil pembaruan sesi tidak diterima. Login Google kembali untuk melanjutkan; token lama tidak akan dicoba ulang.',
        );
      }
      rethrow;
    }

    late final Map<String, dynamic> data;
    try {
      data = _readData(response);
    } on AuthServiceException catch (error) {
      if (error.code == 'REFRESH_TOKEN_INVALID') await clearLocalSession();
      rethrow;
    }
    await _saveTokenPair(
      _readObject(data['tokens'], 'tokens'),
      requireAccessExpiry: false,
    );
  }

  Future<void> _markRefreshOutcomeUnknown() async {
    final stored = await _storage.read(key: _sessionStorageKey);
    if (stored == null) return;
    final session = _asObject(jsonDecode(stored), 'saved session');
    session['refresh_outcome_unknown'] = true;
    await _storage.write(key: _sessionStorageKey, value: jsonEncode(session));
  }

  Future<void> _saveTokenPair(
    Map<String, dynamic> tokens, {
    bool requireAccessExpiry = true,
  }) async {
    final tokenType = tokens['token_type'];
    final accessToken = tokens['access_token'];
    final expiresIn = tokens['expires_in'];
    final refreshToken = tokens['refresh_token'];
    final refreshExpiresAt = tokens['refresh_expires_at'];
    if ((requireAccessExpiry && (tokenType is! String || tokenType.isEmpty)) ||
        accessToken is! String ||
        accessToken.isEmpty ||
        (requireAccessExpiry && (expiresIn is! int || expiresIn <= 0)) ||
        refreshToken is! String ||
        refreshToken.isEmpty ||
        refreshExpiresAt is! String ||
        refreshExpiresAt.isEmpty) {
      throw const AuthServiceException(
        code: 'INVALID_TOKEN_RESPONSE',
        message: 'Respons token dari server tidak sesuai kontrak.',
      );
    }

    // Access tokens live only in memory. The refresh token and its session
    // expiry are committed together in one secure-storage value.
    _accessToken = accessToken;
    _tokenType = tokenType is String && tokenType.isNotEmpty
        ? tokenType
        : 'Bearer';
    _accessTokenExpiresAt = expiresIn is int && expiresIn > 0
        ? DateTime.now().add(Duration(seconds: expiresIn))
        : null;
    await _storage.write(
      key: _sessionStorageKey,
      value: jsonEncode({
        'refresh_token': refreshToken,
        'refresh_expires_at': refreshExpiresAt,
      }),
    );
  }

  Future<bool> logout() async {
    var serverSessionRevoked = false;
    try {
      final stored = await _storage.read(key: _sessionStorageKey);
      if (stored != null) {
        final session = _asObject(jsonDecode(stored), 'saved session');
        final refreshToken = session['refresh_token'];
        if (refreshToken is String && refreshToken.isNotEmpty) {
          final response = await _send(
            () => _http
                .post(
                  _endpoint('/auth/logout'),
                  headers: const {'Content-Type': 'application/json'},
                  body: jsonEncode({'refresh_token': refreshToken}),
                )
                .timeout(_requestTimeout),
          );
          serverSessionRevoked = response.statusCode == 204;
        }
      }
    } catch (_) {
      // Local logout still completes if the service is unreachable. The bool
      // return value lets the UI avoid claiming the server session was revoked.
    } finally {
      await clearLocalSession();
      try {
        await _googleSignIn.signOut();
      } on GoogleSignInException {
        // The app session has already been cleared locally.
      }
    }
    return serverSessionRevoked;
  }

  Future<void> clearLocalSession() async {
    _accessToken = null;
    _tokenType = 'Bearer';
    _accessTokenExpiresAt = null;
    currentUser = null;
    lastLoginWasNewUser = null;
    await _storage.delete(key: _sessionStorageKey);
  }

  Future<http.Response> _send(Future<http.Response> Function() request) async {
    try {
      return await request();
    } on TimeoutException {
      throw const AuthServiceException(
        code: 'NETWORK_ERROR',
        message:
            'Layanan autentikasi tidak merespons. Sesi lokal tetap tersimpan.',
      );
    } on http.ClientException {
      throw const AuthServiceException(
        code: 'NETWORK_ERROR',
        message: 'Tidak dapat terhubung ke layanan autentikasi. Periksa koneksi internet.',
      );
    }
  }

  Uri _endpoint(String path) => Uri.parse('${GoogleAuthConfig.baseUrl}$path');

  Map<String, dynamic> _readData(http.Response response) {
    late final Map<String, dynamic> decoded;
    try {
      decoded = _asObject(jsonDecode(response.body), 'response');
    } on FormatException {
      final statusCode = response.statusCode;
      throw AuthServiceException(
        code: statusCode < 200 || statusCode >= 300
            ? 'HTTP_$statusCode'
            : 'INVALID_RESPONSE',
        message: statusCode < 200 || statusCode >= 300
            ? 'Server mengembalikan respons error yang bukan JSON.'
            : 'Respons layanan autentikasi tidak sesuai kontrak.',
        statusCode: statusCode,
      );
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final error = decoded['error'] is Map
          ? _asObject(decoded['error'], 'error')
          : <String, dynamic>{};
      final code = error['code'] is String
          ? error['code'] as String
          : 'HTTP_${response.statusCode}';
      final message = error['message'] is String
          ? error['message'] as String
          : _messageFor(code);
      final requestId = decoded['request_id'] is String
          ? decoded['request_id'] as String
          : error['request_id'] is String
          ? error['request_id'] as String
          : null;
      throw AuthServiceException(
        code: code,
        message: message,
        statusCode: response.statusCode,
        requestId: requestId,
        retryAfter: response.headers['retry-after'],
      );
    }

    final data = decoded['data'];
    if (data is! Map) {
      throw const AuthServiceException(
        code: 'INVALID_RESPONSE',
        message: 'Respons layanan autentikasi tidak sesuai kontrak.',
      );
    }
    return _asObject(data, 'data');
  }

  void _logLoginError(
    AuthServiceException error, {
    required List<String> sensitiveValues,
  }) {
    String redact(String value) {
      var safeValue = value;
      for (final sensitiveValue in sensitiveValues) {
        if (sensitiveValue.isNotEmpty) {
          safeValue = safeValue.replaceAll(sensitiveValue, '[REDACTED]');
        }
      }
      return safeValue.replaceAll(
        RegExp(r'[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}'),
        '[REDACTED_JWT]',
      );
    }

    final safeMessage = redact(error.message);
    final safeCode = redact(error.code);
    final safeRequestId = error.requestId == null
        ? 'unavailable'
        : redact(error.requestId!);

    // Log only parsed diagnostic fields. Never log request/response bodies,
    // headers, ID tokens, or session tokens.
    developer.log(
      'POST /auth/google failed: '
      'HTTP status=${error.statusCode ?? 'unknown'}, '
      'error.code=$safeCode, '
      'error.message=$safeMessage, '
      'request_id=$safeRequestId',
      name: 'taskmate.google_auth',
      level: 900,
    );
  }

  String _messageFor(String code) => switch (code) {
    'GOOGLE_TOKEN_INVALID' =>
      'Login Google tidak dapat diverifikasi. Silakan login kembali.',
    'ACCESS_TOKEN_EXPIRED' => 'Sesi perlu diperbarui.',
    'UNAUTHENTICATED' ||
    'REFRESH_TOKEN_INVALID' => 'Sesi berakhir. Silakan login kembali.',
    'ACCOUNT_DISABLED' => 'Akun ini tidak dapat digunakan.',
    'RATE_LIMITED' =>
      'Terlalu banyak percobaan. Tunggu sebentar lalu coba lagi.',
    'AUTH_PROVIDER_UNAVAILABLE' || 'SERVICE_UNAVAILABLE' =>
      'Layanan autentikasi sedang mengalami gangguan. Coba lagi nanti.',
    _ => 'Permintaan autentikasi gagal. Silakan coba lagi.',
  };

  Map<String, dynamic> _readObject(Object? value, String field) {
    if (value is! Map) {
      throw AuthServiceException(
        code: 'INVALID_RESPONSE',
        message: 'Field $field pada respons autentikasi tidak sesuai kontrak.',
      );
    }
    return _asObject(value, field);
  }

  Map<String, dynamic> _asObject(Object? value, String field) {
    if (value is! Map) {
      throw FormatException('Expected JSON object for $field');
    }
    return value.map((key, value) => MapEntry(key.toString(), value));
  }
}
