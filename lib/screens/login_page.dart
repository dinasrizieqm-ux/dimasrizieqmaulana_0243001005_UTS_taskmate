import 'package:flutter/material.dart';

import '../theme.dart';
import '../widgets/taskmate_widgets.dart';
import '../services/google_auth_service.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({
    super.key,
    required this.onLogin,
    required this.onMessage,
    this.sessionMessage,
    this.onRetrySession,
  });

  final VoidCallback onLogin;
  final ValueChanged<String> onMessage;
  final String? sessionMessage;
  final VoidCallback? onRetrySession;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isGoogleLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Column(
        children: [
          const TaskmateStatusBar(),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 26),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 460),
                      child: Column(
                        children: [
                          if (widget.sessionMessage != null) ...[
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF7E8),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: const Color(0xFFF2DFC0),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    widget.sessionMessage!,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF6D5A3A),
                                    ),
                                  ),
                                  if (widget.onRetrySession != null) ...[
                                    const SizedBox(height: 6),
                                    TextButton(
                                      onPressed: widget.onRetrySession,
                                      style: TextButton.styleFrom(
                                        foregroundColor: TaskmateTheme.tealDark,
                                        padding: EdgeInsets.zero,
                                        minimumSize: Size.zero,
                                        tapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                      ),
                                      child: const Text('Coba pulihkan sesi'),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            SizedBox(height: constraints.maxHeight * .025),
                          ],
                          SizedBox(height: constraints.maxHeight * .075),
                          const Icon(
                            Icons.school_rounded,
                            size: 78,
                            color: TaskmateTheme.teal,
                          ),
                          const SizedBox(height: 7),
                          const Text(
                            'Taskmate',
                            style: TextStyle(
                              fontSize: 32,
                              letterSpacing: -1.2,
                              fontWeight: FontWeight.w800,
                              color: TaskmateTheme.ink,
                            ),
                          ),
                          const SizedBox(height: 3),
                          const Text(
                            'Manajemen Tugas Anda',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: TaskmateTheme.teal,
                            ),
                          ),
                          SizedBox(height: constraints.maxHeight * .085),
                          Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _fieldLabel('Email'),
                                const SizedBox(height: 8),
                                TextFormField(
                                  controller: _emailController,
                                  keyboardType: TextInputType.emailAddress,
                                  textInputAction: TextInputAction.next,
                                  decoration: const InputDecoration(
                                    hintText: 'Masukkan email Anda',
                                  ),
                                  validator: (value) {
                                    final email = value?.trim() ?? '';
                                    if (email.isEmpty || !email.contains('@')) {
                                      return 'Masukkan email yang valid';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 16),
                                _fieldLabel('Password'),
                                const SizedBox(height: 8),
                                TextFormField(
                                  controller: _passwordController,
                                  obscureText: true,
                                  textInputAction: TextInputAction.done,
                                  decoration: const InputDecoration(
                                    hintText: 'Masukkan password',
                                  ),
                                  validator: (value) => (value?.isEmpty ?? true)
                                      ? 'Masukkan password'
                                      : null,
                                  onFieldSubmitted: (_) => _submit(),
                                ),
                                const SizedBox(height: 20),
                                TaskmatePrimaryButton(
                                  label: 'LOGIN',
                                  onPressed: _submit,
                                ),
                                const SizedBox(height: 12),
                                SizedBox(
                                  height: 48,
                                  child: OutlinedButton.icon(
                                    onPressed: _isGoogleLoading
                                        ? null
                                        : _loginWithGoogle,
                                    icon: _isGoogleLoading
                                        ? const SizedBox(
                                            width: 18,
                                            height: 18,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                            ),
                                          )
                                        : const Text(
                                            'G',
                                            style: TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.w800,
                                              color: Color(0xFF4285F4),
                                            ),
                                          ),
                                    label: Text(
                                      _isGoogleLoading
                                          ? 'Menghubungkan...'
                                          : 'Login dengan Google',
                                    ),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: const Color(0xFF38434D),
                                      side: const BorderSide(
                                        color: Color(0xFFE1E6E8),
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      textStyle: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 19),
                          Wrap(
                            alignment: WrapAlignment.center,
                            children: [
                              const Text(
                                'Belum punya akun? ',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF8A9299),
                                ),
                              ),
                              GestureDetector(
                                onTap: () => widget.onMessage(
                                  'Pendaftaran akun siap dihubungkan',
                                ),
                                child: const Text(
                                  'Daftar Akun',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: TaskmateTheme.tealDark,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 28),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _fieldLabel(String label) => Text(
    label,
    style: const TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w600,
      color: Color(0xFF48535E),
    ),
  );

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      widget.onLogin();
    }
  }

  Future<void> _loginWithGoogle() async {
    setState(() {
      _isGoogleLoading = true;
    });

    try {
      final user = await GoogleAuthService.instance.loginWithGoogle();

      if (!mounted) return;
      if (user == null) return;

      widget.onMessage('Login Google berhasil!');
      widget.onLogin();
    } on AuthServiceException catch (error) {
      if (!mounted) return;
      widget.onMessage(error.toString());
    } catch (e) {
      if (!mounted) return;

      widget.onMessage('Login Google gagal. Silakan coba lagi.');
    } finally {
      if (mounted) {
        setState(() {
          _isGoogleLoading = false;
        });
      }
    }
  }
}
