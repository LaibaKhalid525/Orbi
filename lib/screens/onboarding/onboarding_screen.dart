// ignore: unused_import
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../utils/constants.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with TickerProviderStateMixin {

  static const Color _bg = Color(0xFF0A0A1A);
  // ignore: unused_field
  static const Color _primary = Color(0xFF6C63FF);
  static const Color _accent = Color(0xFF00D9FF);

  final PageController _pageController = PageController();
  int _currentPage = 0;

  late AnimationController _orbCtrl;
  late AnimationController _pulseCtrl;
  late AnimationController _pageAnimCtrl;

  @override
  void initState() {
    super.initState();

    _orbCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat(reverse: true);

    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _pageAnimCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..forward();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _orbCtrl.dispose();
    _pulseCtrl.dispose();
    _pageAnimCtrl.dispose();
    super.dispose();
  }

  // ✅ FIXED SAFE NAVIGATION
  Future<void> _completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.keyOnboardingComplete, true);

    if (!mounted) return;

    Navigator.pushReplacementNamed(context, '/auth');
  }

  void _goToPage(int index) {
    if (index < 0 || index >= _pages.length) return;

    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );
  }

  // ✅ MOVED OUTSIDE BUILD (OPTIMIZATION)
  final List<_OPage> _pages = const [
    _OPage(
      icon: Icons.smart_toy_rounded,
      title: 'Meet ORBI',
      description:
          'Your intelligent AI assistant with a realistic avatar.',
      colorA: Color(0xFF6C63FF),
      colorB: Color(0xFF9B8FFF),
      emoji: '🤖',
    ),
    _OPage(
      icon: Icons.chat_bubble_rounded,
      title: 'Natural Conversations',
      description:
          'Chat using voice or text with smart AI responses.',
      colorA: Color(0xFF00B894),
      colorB: Color(0xFF00D9A5),
      emoji: '💬',
    ),
    _OPage(
      icon: Icons.task_alt_rounded,
      title: 'Smart Tasks',
      description:
          'Organize tasks and stay productive.',
      colorA: Color(0xFF0984E3),
      colorB: Color(0xFF74B9FF),
      emoji: '✅',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final page = _pages[_currentPage];

    return Scaffold(
      backgroundColor: _bg,
      body: Stack(
        children: [

          /// Background Grid
          Positioned.fill(
            child: CustomPaint(
              painter: _OGridPainter(_accent),
            ),
          ),

          /// Animated Orb
          AnimatedBuilder(
            animation: _orbCtrl,
            builder: (_, __) {
              final t = CurvedAnimation(
                parent: _orbCtrl,
                curve: Curves.easeInOut,
              ).value;

              return Positioned(
                left: (-0.1 + 0.2 * t) * size.width,
                top: (-0.1 + 0.2 * t) * size.height,
                child: Container(
                  width: 300,
                  height: 300,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        page.colorA.withOpacity(0.2),
                        Colors.transparent
                      ],
                    ),
                  ),
                ),
              );
            },
          ),

          /// MAIN UI
          SafeArea(
            child: Column(
              children: [

                /// TOP BAR
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [

                      const Text(
                        "ORBI",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      if (_currentPage < _pages.length - 1)
                        TextButton(
                          onPressed: _completeOnboarding,
                          child: const Text("Skip"),
                        )
                    ],
                  ),
                ),

                /// PAGES
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    onPageChanged: (i) =>
                        setState(() => _currentPage = i),
                    itemCount: _pages.length,
                    itemBuilder: (_, index) =>
                        _buildPage(_pages[index]),
                  ),
                ),

                /// BUTTON
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: ElevatedButton(
                    onPressed: () {
                      if (_currentPage < _pages.length - 1) {
                        _goToPage(_currentPage + 1);
                      } else {
                        _completeOnboarding();
                      }
                    },
                    child: Text(
                      _currentPage < _pages.length - 1
                          ? "Next"
                          : "Start",
                    ),
                  ),
                )
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPage(_OPage page) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(page.icon, size: 80, color: page.colorA),
        const SizedBox(height: 20),
        Text(
          page.title,
          style: const TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        Text(
          page.description,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white.withOpacity(0.7),
          ),
        )
      ],
    );
  }
}

/// GRID
class _OGridPainter extends CustomPainter {
  final Color color;
  _OGridPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withOpacity(0.05)
      ..strokeWidth = 1;

    for (double x = 0; x < size.width; x += 60) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
  }

  @override
  bool shouldRepaint(_) => false;
}

/// MODEL
class _OPage {
  final IconData icon;
  final String title;
  final String description;
  final Color colorA;
  final Color colorB;
  final String emoji;

  const _OPage({
    required this.icon,
    required this.title,
    required this.description,
    required this.colorA,
    required this.colorB,
    required this.emoji,
  });
}