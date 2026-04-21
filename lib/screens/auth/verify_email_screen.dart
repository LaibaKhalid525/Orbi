import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class VerifyEmailScreen extends StatefulWidget {
  const VerifyEmailScreen({super.key});

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  static const String _baseUrl = 'http://localhost:8001';

  bool _loading = true;
  bool _success = false;
  String _message = 'Verifying your email…';

  @override
  void initState() {
    super.initState();
    _verify();
  }

  Future<void> _verify() async {
    // Token is in the query string before the #: /?token=abc#/verify-email
    final token = Uri.base.queryParameters['token'] ?? '';

    if (token.isEmpty) {
      setState(() {
        _loading = false;
        _success = false;
        _message = 'Invalid verification link — no token found.';
      });
      return;
    }

    try {
      final response = await http
          .get(Uri.parse('$_baseUrl/auth/verify-email/$token'))
          .timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      setState(() {
        _loading = false;
        _success = response.statusCode == 200;
        _message = response.statusCode == 200
            ? 'Email verified! Your account is now active.'
            : (data['detail'] ?? 'Verification failed. The link may have expired.');
      });
    } catch (_) {
      setState(() {
        _loading = false;
        _success = false;
        _message = 'Could not connect to the server. Please try again later.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A1A),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Icon / spinner
              if (_loading)
                const SizedBox(
                  width: 80,
                  height: 80,
                  child: CircularProgressIndicator(
                    color: Color(0xFF00D9FF),
                    strokeWidth: 3,
                  ),
                )
              else
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: _success
                          ? [const Color(0xFF00D9FF), const Color(0xFF6C63FF)]
                          : [Colors.redAccent, Colors.deepOrange],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: (_success
                                ? const Color(0xFF6C63FF)
                                : Colors.redAccent)
                            .withOpacity(0.4),
                        blurRadius: 24,
                        spreadRadius: 4,
                      ),
                    ],
                  ),
                  child: Icon(
                    _success
                        ? Icons.check_circle_rounded
                        : Icons.error_rounded,
                    color: Colors.white,
                    size: 44,
                  ),
                ),

              const SizedBox(height: 28),

              // Title
              Text(
                _loading
                    ? 'Verifying…'
                    : _success
                        ? 'You\'re Verified!'
                        : 'Verification Failed',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),

              const SizedBox(height: 12),

              // Message
              Text(
                _message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white60,
                  fontSize: 15,
                  height: 1.6,
                ),
              ),

              // Go to Login button
              if (!_loading && _success) ...[
                const SizedBox(height: 36),
                SizedBox(
                  width: 240,
                  child: ElevatedButton.icon(
                    onPressed: () =>
                        Navigator.pushReplacementNamed(context, '/auth'),
                    icon: const Icon(Icons.login_rounded, color: Colors.white),
                    label: const Text(
                      'Go to Login',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w600),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6C63FF),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(50)),
                      elevation: 0,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
