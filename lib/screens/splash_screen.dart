import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../utils/constants.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  static const Color _primary = Color(0xFF6C63FF);
  static const Color _accent = Color(0xFF00D9FF);
  static const Color _bg = Color(0xFF0A0A1A);

  late AnimationController _logoCtrl;
  late AnimationController _pulseCtrl;
  late AnimationController _orb1Ctrl;
  late AnimationController _orb2Ctrl;
  late AnimationController _textCtrl;
  late AnimationController _particleCtrl;

  late Animation<double> _logoScale;
  late Animation<double> _logoOpacity;
  late Animation<double> _textOpacity;
  late Animation<double> _textSlide;
  late Animation<double> _taglineOpacity;
  late Animation<double> _loaderOpacity;

  @override
  void initState() {
    super.initState();

    _logoCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1000));
    _pulseCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1600))
      ..repeat(reverse: true);
    _orb1Ctrl = AnimationController(
        vsync: this, duration: const Duration(seconds: 6))
      ..repeat(reverse: true);
    _orb2Ctrl = AnimationController(
        vsync: this, duration: const Duration(seconds: 8))
      ..repeat(reverse: true);
    _textCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1200));
    _particleCtrl = AnimationController(
        vsync: this, duration: const Duration(seconds: 3))
      ..repeat();

    _logoScale = Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: _logoCtrl, curve: Curves.elasticOut));
    _logoOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(
            parent: _logoCtrl,
            curve: const Interval(0.0, 0.5, curve: Curves.easeIn)));

    _textOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(
            parent: _textCtrl,
            curve: const Interval(0.0, 0.6, curve: Curves.easeIn)));
    _textSlide = Tween<double>(begin: 30.0, end: 0.0).animate(
        CurvedAnimation(parent: _textCtrl, curve: Curves.easeOutCubic));
    _taglineOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(
            parent: _textCtrl,
            curve: const Interval(0.4, 1.0, curve: Curves.easeIn)));
    _loaderOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(
            parent: _textCtrl,
            curve: const Interval(0.7, 1.0, curve: Curves.easeIn)));

    // Sequence: logo at 0ms, text at 600ms
    _logoCtrl.forward();
    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) _textCtrl.forward();
    });

    _checkAuthAndNavigate();
  }

  @override
  void dispose() {
    _logoCtrl.dispose();
    _pulseCtrl.dispose();
    _orb1Ctrl.dispose();
    _orb2Ctrl.dispose();
    _textCtrl.dispose();
    _particleCtrl.dispose();
    super.dispose();
  }

  Future<void> _checkAuthAndNavigate() async {
    await Future.delayed(const Duration(milliseconds: 3200));
    if (!mounted) return;

    final fragment = Uri.base.fragment;
    if (fragment.startsWith('/reset-password')) {
      Navigator.pushReplacementNamed(context, '/reset-password');
      return;
    }
    if (fragment.startsWith('/verify-email')) {
      Navigator.pushReplacementNamed(context, '/verify-email');
      return;
    }

    final auth = Provider.of<AuthProvider>(context, listen: false);
    final isLoggedIn = await auth.checkAuthStatus();
    if (!mounted) return;

    Navigator.pushReplacementNamed(
      context,
      isLoggedIn ? '/dashboard' : '/auth',
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: _bg,
      body: Stack(
        children: [
          // Grid background
          Positioned.fill(
            child: CustomPaint(painter: _SplashGridPainter(_accent)),
          ),

          // Orb 1 — top left
          AnimatedBuilder(
            animation: _orb1Ctrl,
            builder: (context, _) {
              final t = CurvedAnimation(parent: _orb1Ctrl, curve: Curves.easeInOut).value;
              return Positioned(
                left: (-0.1 + 0.15 * t) * size.width,
                top: (-0.05 + 0.12 * t) * size.height,
                child: Container(
                  width: 320,
                  height: 320,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(colors: [
                      _primary.withOpacity(0.18),
                      _primary.withOpacity(0),
                    ]),
                  ),
                ),
              );
            },
          ),

          // Orb 2 — bottom right
          AnimatedBuilder(
            animation: _orb2Ctrl,
            builder: (context, _) {
              final t = CurvedAnimation(parent: _orb2Ctrl, curve: Curves.easeInOut).value;
              return Positioned(
                right: (-0.05 + 0.1 * t) * size.width,
                bottom: (0.05 + 0.1 * t) * size.height,
                child: Container(
                  width: 260,
                  height: 260,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(colors: [
                      _accent.withOpacity(0.14),
                      _accent.withOpacity(0),
                    ]),
                  ),
                ),
              );
            },
          ),

          // Floating particles
          AnimatedBuilder(
            animation: _particleCtrl,
            builder: (context, _) => CustomPaint(
              painter: _ParticlePainter(_particleCtrl.value, _accent, _primary),
              size: size,
            ),
          ),

          // Center content
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo orb with pulse glow
                AnimatedBuilder(
                  animation: Listenable.merge([_logoCtrl, _pulseCtrl]),
                  builder: (context, _) {
                    final pulse = Tween<double>(begin: 0.5, end: 1.0)
                        .evaluate(CurvedAnimation(
                            parent: _pulseCtrl, curve: Curves.easeInOut));
                    return Opacity(
                      opacity: _logoOpacity.value.clamp(0.0, 1.0),
                      child: Transform.scale(
                        scale: _logoScale.value,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            // Outer glow ring
                            Container(
                              width: 140 + 20 * pulse,
                              height: 140 + 20 * pulse,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: RadialGradient(colors: [
                                  _primary.withOpacity(0.2 * pulse),
                                  Colors.transparent,
                                ]),
                              ),
                            ),
                            // Inner ring
                            Container(
                              width: 115,
                              height: 115,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: _accent.withOpacity(0.3 * pulse),
                                  width: 1.5,
                                ),
                              ),
                            ),
                            // Main orb
                            Container(
                              width: 96,
                              height: 96,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: const LinearGradient(
                                  colors: [_accent, _primary],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: _primary.withOpacity(0.5 * pulse),
                                    blurRadius: 32,
                                    spreadRadius: 4,
                                  ),
                                  BoxShadow(
                                    color: _accent.withOpacity(0.3 * pulse),
                                    blurRadius: 60,
                                    spreadRadius: -4,
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.smart_toy_rounded,
                                color: Colors.white,
                                size: 48,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 36),

                // App name
                AnimatedBuilder(
                  animation: _textCtrl,
                  builder: (context, _) => Opacity(
                    opacity: _textOpacity.value.clamp(0.0, 1.0),
                    child: Transform.translate(
                      offset: Offset(0, _textSlide.value),
                      child: ShaderMask(
                        shaderCallback: (bounds) => const LinearGradient(
                          colors: [Colors.white, Color(0xFFE0D7FF)],
                        ).createShader(bounds),
                        child: const Text(
                          AppConstants.appName,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 52,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 4,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                // Tagline
                AnimatedBuilder(
                  animation: _textCtrl,
                  builder: (context, _) => Opacity(
                    opacity: _taglineOpacity.value.clamp(0.0, 1.0),
                    child: ShaderMask(
                      shaderCallback: (bounds) => LinearGradient(
                        colors: [_accent, _primary],
                      ).createShader(bounds),
                      child: Text(
                        AppConstants.appTagline,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 56),

                // Animated loader dots
                AnimatedBuilder(
                  animation: _textCtrl,
                  builder: (context, _) => Opacity(
                    opacity: _loaderOpacity.value.clamp(0.0, 1.0),
                    child: _PulsingDots(
                      color: _accent,
                      pulseCtrl: _pulseCtrl,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Version tag bottom center
          Positioned(
            bottom: 28,
            left: 0,
            right: 0,
            child: AnimatedBuilder(
              animation: _textCtrl,
              builder: (context, _) => Opacity(
                opacity: _loaderOpacity.value.clamp(0.0, 1.0),
                child: Text(
                  'Powered by AI',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.22),
                    fontSize: 12,
                    letterSpacing: 1.5,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Three pulsing dots loader
class _PulsingDots extends StatelessWidget {
  final Color color;
  final AnimationController pulseCtrl;
  const _PulsingDots({required this.color, required this.pulseCtrl});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: pulseCtrl,
      builder: (context, _) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (i) {
            final phase = (pulseCtrl.value - i * 0.25).clamp(0.0, 1.0);
            final scale = 0.6 + 0.4 * math.sin(phase * math.pi);
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5),
              child: Transform.scale(
                scale: scale,
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: color.withOpacity(0.5 + 0.5 * scale),
                    boxShadow: [
                      BoxShadow(
                        color: color.withOpacity(0.4 * scale),
                        blurRadius: 8,
                      )
                    ],
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}

// Floating particles
class _ParticlePainter extends CustomPainter {
  final double progress;
  final Color colorA;
  final Color colorB;
  _ParticlePainter(this.progress, this.colorA, this.colorB);

  static final _rng = math.Random(42);
  static final _particles = List.generate(18, (i) => [
        _rng.nextDouble(), // x
        _rng.nextDouble(), // y
        _rng.nextDouble() * 0.6 + 0.2, // speed
        _rng.nextDouble(), // phase
        _rng.nextDouble() * 3 + 2, // size
      ]);

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in _particles) {
      final x = p[0] * size.width;
      final rawY = p[1] - progress * p[2];
      final y = ((rawY % 1.0) + 1.0) % 1.0 * size.height;
      final opacity = (0.08 + 0.12 * math.sin((progress + p[3]) * math.pi * 2)).clamp(0.0, 1.0);
      final color = p[3] > 0.5 ? colorA : colorB;

      canvas.drawCircle(
        Offset(x, y),
        p[4],
        Paint()..color = color.withOpacity(opacity),
      );
    }
  }

  @override
  bool shouldRepaint(_ParticlePainter old) => old.progress != progress;
}

// Grid background
class _SplashGridPainter extends CustomPainter {
  final Color color;
  _SplashGridPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withOpacity(0.035)
      ..strokeWidth = 1;
    const step = 60.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
    final dotPaint = Paint()..color = color.withOpacity(0.06);
    for (double x = 0; x < size.width; x += step) {
      for (double y = 0; y < size.height; y += step) {
        canvas.drawCircle(Offset(x, y), 1.8, dotPaint);
      }
    }
  }

  @override
  bool shouldRepaint(_SplashGridPainter old) => false;
}
