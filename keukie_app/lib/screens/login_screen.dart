import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'register_screen.dart';
import 'dashboard_screen.dart';
import '../services/web_auth_service.dart';
import '../services/session_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _authService = AuthService();
  bool _isLoading = false;
  String _errorMessage = '';

  final _webAuth = WebAuthService.instance;
  String _infoMessage = '';
  bool _emailBelumVerifikasi = false;
  bool _mengirimUlang = false;

  Future<void> _loginGoogle() async {
    setState(() {
      _errorMessage = '';
      _infoMessage = '';
    });

    final error = await _webAuth.startGoogle();
    if (!mounted) return;

    setState(() {
      if (error != null) {
        _errorMessage = error;
      } else {
        _infoMessage =
            'Lanjutkan login Google di browser. Aplikasi akan terbuka otomatis setelah selesai.';
      }
    });
  }

  Future<void> _login() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
      _infoMessage = '';
      _emailBelumVerifikasi = false;
    });

    try {
      final result = await _authService.login(
        _emailController.text.trim(),
        _passwordController.text,
      );

      if (result['statusCode'] == 200) {
        SessionService.instance.reset();
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const DashboardScreen()),
          );
        }
      } else {
        if (!mounted) return;
        setState(() {
          _errorMessage = result['message'] ?? 'Login gagal';
          _emailBelumVerifikasi = result['statusCode'] == 403;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Terjadi kesalahan, coba lagi';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _kirimUlangVerifikasi() async {
    setState(() {
      _mengirimUlang = true;
      _errorMessage = '';
      _infoMessage = '';
    });

    try {
      final result = await _authService.kirimUlangVerifikasi(
        _emailController.text.trim(),
      );

      if (!mounted) return;

      setState(() {
        if (result['statusCode'] == 200) {
          _infoMessage = result['message'] ??
              'Jika email terdaftar dan belum diverifikasi, link verifikasi telah dikirim.';
          _emailBelumVerifikasi = false;
        } else {
          _errorMessage = result['message'] ?? 'Gagal mengirim ulang email';
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Tidak dapat terhubung ke server';
      });
    } finally {
      if (mounted) {
        setState(() {
          _mengirimUlang = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0a0a0a),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Container(
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  color: const Color(0xFF111111),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0x6600b388)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Keukie',
                      style: TextStyle(
                        color: Color(0xFF00ffcc),
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),
                    const Text(
                      'Masuk ke akunmu',
                      style: TextStyle(color: Color(0xFFaaaaaa), fontSize: 16),
                    ),

                    const SizedBox(height: 8),
                    TextField(
                      controller: _emailController,
                      textInputAction: TextInputAction.next,
                      style: const TextStyle(color: Colors.white),
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        labelText: 'Email',
                        labelStyle: const TextStyle(color: Color(0xFFaaaaaa)),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFF00ffcc),
                          ),
                        ),

                        filled: true,
                        fillColor: const Color(0xFF1a1a1a),
                      ),
                    ),

                    const SizedBox(height: 16),
                    TextField(
                      controller: _passwordController,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) {
                        if (!_isLoading) _login();
                      },
                      style: const TextStyle(color: Colors.white),
                      obscureText: true,
                      decoration: InputDecoration(
                        labelText: 'Password',
                        labelStyle: const TextStyle(color: Color(0xFFaaaaaa)),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFF1a1a1a),
                          ),
                        ),

                        filled: true,
                        fillColor: const Color(0xFF1a1a1a),
                      ),
                    ),

                    const SizedBox(height: 12),
                    if (_errorMessage.isNotEmpty)
                      Text(
                        _errorMessage,
                        style: const TextStyle(
                          color: Colors.redAccent,
                          fontSize: 13,
                        ),
                      ),
                    if (_infoMessage.isNotEmpty)
                      Text(
                        _infoMessage,
                        style: const TextStyle(
                          color: Color(0xFF00ffcc),
                          fontSize: 13,
                        ),
                      ),
                    if (_emailBelumVerifikasi)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: TextButton(
                          onPressed: _mengirimUlang ? null : _kirimUlangVerifikasi,
                          child: _mengirimUlang
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Color(0xFF00ffcc),
                                  ),
                                )
                              : const Text(
                                  'Kirim ulang email verifikasi',
                                  style: TextStyle(color: Color(0xFF00ffcc)),
                                ),
                        ),
                      ),

                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _login,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF00ffcc),
                          foregroundColor: Colors.black,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),

                        child: _isLoading
                            ? const CircularProgressIndicator(
                                color: Colors.black,
                              )
                            : const Text(
                                'Masuk',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                      ),
                    ),

                    const SizedBox(height: 16),
                    const Row(
                      children: [
                        Expanded(child: Divider(color: Color(0xFF1a1a1a))),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            'atau',
                            style: TextStyle(color: Color(0xFFaaaaaa)),
                          ),
                        ),
                        Expanded(child: Divider(color: Color(0xFF1a1a1a))),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: OutlinedButton.icon(
                        onPressed: _isLoading ? null : _loginGoogle,
                        icon: const Icon(Icons.g_mobiledata, size: 30),
                        label: const Text('Masuk dengan Google'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Color(0xFF00b388)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'Belum punya akun?',
                          style: TextStyle(color: Color(0xFFaaaaaa)),
                        ),
                        GestureDetector(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const RegisterScreen(),
                            ),
                          ),
                          child: const Text(
                            'Daftar',
                            style: TextStyle(
                              color: Color(0xFF00ffcc),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}