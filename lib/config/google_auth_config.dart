class GoogleAuthConfig {
  static const String webClientId = String.fromEnvironment(
    'GOOGLE_WEB_CLIENT_ID',
    defaultValue: '719232078562-i0boknpj6iqfnni8q2e9gsum4cfc2t0b.apps.googleusercontent.com',
  );

  static const String baseUrl = 'https://taskmate.nxt.my.id/api/v1';
}
