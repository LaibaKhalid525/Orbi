import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/colors.dart';
import '../../utils/validators.dart';
import '../../utils/avatar_options.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  late AnimationController _bgController;
  late AnimationController _logoController;
  late Animation<double> _logoScale;
  late Animation<double> _logoGlow;

  final _loginFormKey  = GlobalKey<FormState>();
  final _signupFormKey = GlobalKey<FormState>();

  final _loginEmail       = TextEditingController();
  final _loginPassword    = TextEditingController();
  final _name             = TextEditingController();
  final _email            = TextEditingController();
  final _password         = TextEditingController();
  final _confirmPassword  = TextEditingController();

  bool _loginPassVisible  = false;
  bool _signPassVisible   = false;
  bool _signConfVisible   = false;
  bool _emailSent         = false;
  bool _pickingAvatar     = false;
  String? _selectedAvatarId;
  String _sentToEmail     = '';

  // selected tab: 0=login, 1=signup
  int _selectedTab = 0;

  static const _primary   = Color(0xFF7C6FE8);
  static const _accent    = Color(0xFF00D9FF);
  static const _bg        = Color(0xFF0A0A1A);
  static const _surface   = Color(0xFF12122A);
  static const _card      = Color(0xFF1A1A35);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this)
      ..addListener(() {
        if (!_tabController.indexIsChanging) {
          setState(() => _selectedTab = _tabController.index);
        }
      });

    _bgController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat(reverse: true);

    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _logoScale = Tween<double>(begin: 1.0, end: 1.06).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.easeInOut),
    );
    _logoGlow = Tween<double>(begin: 20, end: 40).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    _bgController.dispose();
    _logoController.dispose();
    _loginEmail.dispose();
    _loginPassword.dispose();
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirmPassword.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_loginFormKey.currentState!.validate()) return;
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final ok = await auth.login(
      email: _loginEmail.text.trim(),
      password: _loginPassword.text,
      rememberMe: true,
    );
    if (!mounted) return;
    if (ok) {
      Navigator.pushReplacementNamed(context, '/dashboard');
    } else {
      _showError(auth.errorMessage ?? 'Login failed');
    }
  }

  Future<void> _handleSignup() async {
    if (!_signupFormKey.currentState!.validate()) return;
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final ok = await auth.signUp(
      name: _name.text.trim(),
      email: _email.text.trim(),
      password: _password.text,
    );
    if (!mounted) return;
    if (ok) {
      Navigator.pushReplacementNamed(context, '/dashboard');
    } else {
      _showError(auth.errorMessage ?? 'Sign up failed');
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white, size: 18),
            const SizedBox(width: 10),
            Expanded(child: Text(msg)),
          ],
        ),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: Stack(
        children: [
          // ── Animated background orbs ──────────────────────────────────────
          _AnimatedOrbs(controller: _bgController),

          // ── Main content ──────────────────────────────────────────────────
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                  child: Column(
                    children: [
                      const SizedBox(height: 20),

                      // ── Logo ─────────────────────────────────────────────
                      AnimatedBuilder(
                        animation: _logoController,
                        builder: (_, __) => Transform.scale(
                          scale: _logoScale.value,
                          child: Container(
                            width: 90,
                            height: 90,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const LinearGradient(
                                colors: [_primary, _accent],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: _primary.withOpacity(0.5),
                                  blurRadius: _logoGlow.value,
                                  spreadRadius: 4,
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.hub_rounded,
                              color: Colors.white,
                              size: 44,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 18),

                      // ── Brand name ────────────────────────────────────────
                      ShaderMask(
                        shaderCallback: (b) => const LinearGradient(
                          colors: [_primary, _accent],
                        ).createShader(b),
                        child: const Text(
                          'ORBI',
                          style: TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 8,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Orbiting Your Life',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.white38,
                          letterSpacing: 2,
                        ),
                      ),

                      const SizedBox(height: 36),

                      // ── Glass card ────────────────────────────────────────
                      Container(
                        decoration: BoxDecoration(
                          color: _card.withOpacity(0.85),
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(
                            color: _primary.withOpacity(0.18),
                            width: 1.2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: _primary.withOpacity(0.08),
                              blurRadius: 40,
                              spreadRadius: 2,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.all(28),
                        child: Column(
                          children: [
                            // ── Pill tab bar ──────────────────────────────
                            _buildPillTabs(),

                            const SizedBox(height: 28),

                            // ── Tab content ───────────────────────────────
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 300),
                              transitionBuilder: (child, anim) =>
                                  FadeTransition(opacity: anim, child: child),
                              child: _selectedTab == 0
                                  ? _buildLoginForm()
                                  : (_pickingAvatar
                                      ? _buildAvatarPickerStep()
                                      : (_emailSent
                                          ? _buildEmailSentPanel()
                                          : _buildSignupForm())),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      // ── Switch tab hint ───────────────────────────────────
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _selectedTab == 0
                                ? "Don't have an account? "
                                : 'Already have an account? ',
                            style: const TextStyle(
                                color: Colors.white38, fontSize: 13),
                          ),
                          GestureDetector(
                            onTap: () {
                              final next = _selectedTab == 0 ? 1 : 0;
                              _tabController.animateTo(next);
                              setState(() => _selectedTab = next);
                            },
                            child: ShaderMask(
                              shaderCallback: (b) => const LinearGradient(
                                colors: [_primary, _accent],
                              ).createShader(b),
                              child: Text(
                                _selectedTab == 0 ? 'Sign Up' : 'Log In',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Pill-style tab bar ─────────────────────────────────────────────────────
  Widget _buildPillTabs() {
    return Container(
      height: 46,
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(50),
      ),
      child: Row(
        children: [
          _pillTab('Login', 0),
          _pillTab('Sign Up', 1),
        ],
      ),
    );
  }

  Widget _pillTab(String label, int index) {
    final selected = _selectedTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          _tabController.animateTo(index);
          setState(() => _selectedTab = index);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
          margin: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            gradient: selected
                ? const LinearGradient(colors: [_primary, Color(0xFF5A4FD4)])
                : null,
            borderRadius: BorderRadius.circular(50),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: _primary.withOpacity(0.4),
                      blurRadius: 12,
                      spreadRadius: 1,
                    )
                  ]
                : null,
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: selected ? Colors.white : Colors.white38,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                fontSize: 14,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── Login form ─────────────────────────────────────────────────────────────
  Widget _buildLoginForm() {
    return Form(
      key: _loginFormKey,
      child: Column(
        key: const ValueKey('login'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _label('Email Address'),
          const SizedBox(height: 8),
          _glassField(
            controller: _loginEmail,
            hint: 'you@example.com',
            icon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
            validator: Validators.validateEmail,
          ),
          const SizedBox(height: 18),
          _label('Password'),
          const SizedBox(height: 8),
          _glassField(
            controller: _loginPassword,
            hint: '••••••••',
            icon: Icons.lock_outline_rounded,
            obscure: !_loginPassVisible,
            validator: Validators.validatePassword,
            suffix: IconButton(
              icon: Icon(
                _loginPassVisible ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                color: Colors.white38,
                size: 20,
              ),
              onPressed: () => setState(() => _loginPassVisible = !_loginPassVisible),
            ),
          ),
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => Navigator.pushNamed(context, '/forgot-password'),
              style: TextButton.styleFrom(padding: EdgeInsets.zero),
              child: const Text(
                'Forgot Password?',
                style: TextStyle(color: _accent, fontSize: 13, fontWeight: FontWeight.w600),
              ),
            ),
          ),
          const SizedBox(height: 22),
          Consumer<AuthProvider>(
            builder: (_, auth, __) => _gradientButton(
              label: 'Login',
              icon: Icons.login_rounded,
              isLoading: auth.isLoading,
              onTap: _handleLogin,
            ),
          ),
        ],
      ),
    );
  }

  // ── Sign-up form ───────────────────────────────────────────────────────────
  Widget _buildSignupForm() {
    return Form(
      key: _signupFormKey,
      child: Column(
        key: const ValueKey('signup'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _label('Full Name'),
          const SizedBox(height: 8),
          _glassField(
            controller: _name,
            hint: 'John Doe',
            icon: Icons.person_outline_rounded,
            validator: (v) => Validators.validateRequired(v, 'Full Name'),
          ),
          const SizedBox(height: 18),
          _label('Email Address'),
          const SizedBox(height: 8),
          _glassField(
            controller: _email,
            hint: 'you@example.com',
            icon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
            validator: Validators.validateEmail,
          ),
          const SizedBox(height: 18),
          _label('Password'),
          const SizedBox(height: 8),
          _glassField(
            controller: _password,
            hint: '••••••••',
            icon: Icons.lock_outline_rounded,
            obscure: !_signPassVisible,
            validator: Validators.validatePassword,
            suffix: IconButton(
              icon: Icon(
                _signPassVisible ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                color: Colors.white38,
                size: 20,
              ),
              onPressed: () => setState(() => _signPassVisible = !_signPassVisible),
            ),
          ),
          const SizedBox(height: 10),
          // Live password strength + checklist
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: _password,
            builder: (_, val, __) => _buildPasswordStrength(val.text),
          ),
          const SizedBox(height: 14),
          _label('Confirm Password'),
          const SizedBox(height: 8),
          _glassField(
            controller: _confirmPassword,
            hint: '••••••••',
            icon: Icons.lock_outline_rounded,
            obscure: !_signConfVisible,
            validator: (v) => Validators.validateConfirmPassword(v, _password.text),
            suffix: IconButton(
              icon: Icon(
                _signConfVisible ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                color: Colors.white38,
                size: 20,
              ),
              onPressed: () => setState(() => _signConfVisible = !_signConfVisible),
            ),
          ),
          const SizedBox(height: 26),
          Consumer<AuthProvider>(
            builder: (_, auth, __) => _gradientButton(
              label: 'Create Account',
              icon: Icons.rocket_launch_rounded,
              isLoading: auth.isLoading,
              onTap: _handleSignup,
            ),
          ),
        ],
      ),
    );
  }

  // ── Password strength indicator ────────────────────────────────────────────
  Widget _buildPasswordStrength(String password) {
    if (password.isEmpty) return const SizedBox.shrink();

    final hasLength    = password.length >= 8;
    final hasUpper     = password.contains(RegExp(r'[A-Z]'));
    final hasLower     = password.contains(RegExp(r'[a-z]'));
    final hasNumber    = password.contains(RegExp(r'[0-9]'));
    final hasSpecial   = password.contains(RegExp(r'[!@#\$%^&*(),.?":{}|<>]'));
    final score = [hasLength, hasUpper, hasLower, hasNumber, hasSpecial]
        .where((b) => b)
        .length;

    final (label, barColor) = switch (score) {
      1 => ('Very Weak', const Color(0xFFFF4757)),
      2 => ('Weak',      const Color(0xFFFF6B35)),
      3 => ('Fair',      const Color(0xFFFFD32A)),
      4 => ('Strong',    const Color(0xFF7BED9F)),
      5 => ('Very Strong', const Color(0xFF2ED573)),
      _ => ('Too Short', const Color(0xFFFF4757)),
    };

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _primary.withOpacity(0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Strength bar
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: score / 5,
                    minHeight: 6,
                    backgroundColor: Colors.white12,
                    valueColor: AlwaysStoppedAnimation<Color>(barColor),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                label,
                style: TextStyle(
                  color: barColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Requirements checklist
          Wrap(
            spacing: 12,
            runSpacing: 6,
            children: [
              _reqChip('8+ chars',   hasLength),
              _reqChip('Uppercase',  hasUpper),
              _reqChip('Lowercase',  hasLower),
              _reqChip('Number',     hasNumber),
              _reqChip('Special',    hasSpecial),
            ],
          ),
        ],
      ),
    );
  }

  Widget _reqChip(String label, bool met) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          met ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
          size: 14,
          color: met ? const Color(0xFF2ED573) : Colors.white30,
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: met ? Colors.white70 : Colors.white30,
            fontWeight: met ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ],
    );
  }

  // ── Avatar picker step (after signup) ──────────────────────────────────────
  Widget _buildAvatarPickerStep() {
    return Column(
      key: const ValueKey('avatar-picker'),
      children: [
        const SizedBox(height: 4),
        ShaderMask(
          shaderCallback: (b) => const LinearGradient(
            colors: [_primary, _accent],
          ).createShader(b),
          child: const Text(
            'Choose Your Avatar',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.3,
            ),
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Pick an icon that represents you',
          style: TextStyle(color: Colors.white38, fontSize: 13),
        ),
        const SizedBox(height: 18),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            mainAxisSpacing: 14,
            crossAxisSpacing: 14,
          ),
          itemCount: kAvatarOptions.length,
          itemBuilder: (_, i) {
            final opt = kAvatarOptions[i];
            final isSel = _selectedAvatarId == opt.id;
            return GestureDetector(
              onTap: () => setState(() => _selectedAvatarId = opt.id),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: opt.colors,
                  ),
                  border: isSel ? Border.all(color: Colors.white, width: 3) : null,
                  boxShadow: isSel
                      ? [BoxShadow(color: opt.colors[0].withOpacity(0.6), blurRadius: 14, spreadRadius: 2)]
                      : null,
                ),
                child: Stack(
                  children: [
                    Center(child: Icon(opt.icon, color: Colors.white, size: 26)),
                    if (isSel)
                      Positioned(
                        right: 2,
                        bottom: 2,
                        child: Container(
                          width: 16,
                          height: 16,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                          ),
                          child: const Icon(Icons.check_rounded, color: _primary, size: 10),
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 20),
        _gradientButton(
          label: _selectedAvatarId != null ? 'Continue' : 'Skip for now',
          icon: Icons.arrow_forward_rounded,
          onTap: _handleAvatarDone,
        ),
      ],
    );
  }

  Future<void> _handleAvatarDone() async {
    if (_selectedAvatarId != null) {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      await auth.saveAvatarBeforeLogin(_selectedAvatarId!);
    }
    if (mounted) {
      setState(() {
        _pickingAvatar = false;
        _emailSent = true;
      });
    }
  }

  // ── Email sent panel ───────────────────────────────────────────────────────
  Widget _buildEmailSentPanel() {
    return Column(
      key: const ValueKey('email-sent'),
      children: [
        const SizedBox(height: 16),
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              colors: [_primary, _accent],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(color: _primary.withOpacity(0.45), blurRadius: 28, spreadRadius: 4),
            ],
          ),
          child: const Icon(Icons.mark_email_unread_rounded, color: Colors.white, size: 38),
        ),
        const SizedBox(height: 24),
        const Text(
          'Check your inbox!',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        const SizedBox(height: 12),
        Text(
          'We sent a verification link to\n$_sentToEmail',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 14, color: Colors.white60, height: 1.6),
        ),
        const SizedBox(height: 8),
        const Text(
          'Click the link to activate your account,\nthen come back and log in.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13, color: Colors.white38, height: 1.6),
        ),
        const SizedBox(height: 32),
        _gradientButton(
          label: 'Go to Login',
          icon: Icons.login_rounded,
          onTap: () {
            setState(() => _emailSent = false);
            _tabController.animateTo(0);
            setState(() => _selectedTab = 0);
          },
        ),
        const SizedBox(height: 12),
        TextButton(
          onPressed: () => setState(() => _emailSent = false),
          child: const Text('Use a different email',
              style: TextStyle(color: Colors.white38, fontSize: 13)),
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  // ── Shared widgets ─────────────────────────────────────────────────────────
  Widget _label(String text) => Text(
        text,
        style: const TextStyle(
          color: Colors.white70,
          fontSize: 13,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.3,
        ),
      );

  Widget _glassField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool obscure = false,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
    Widget? suffix,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboardType,
      validator: validator,
      style: const TextStyle(color: Colors.white, fontSize: 15),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white24, fontSize: 14),
        prefixIcon: Icon(icon, color: _primary.withOpacity(0.7), size: 20),
        suffixIcon: suffix,
        filled: true,
        fillColor: _surface,
        contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: _primary.withOpacity(0.15)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: _primary.withOpacity(0.15)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: _primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: AppColors.error.withOpacity(0.7)),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.error),
        ),
        errorStyle: const TextStyle(color: AppColors.error, fontSize: 12),
      ),
    );
  }

  Widget _gradientButton({
    required String label,
    required IconData icon,
    required VoidCallback onTap,
    bool isLoading = false,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [_primary, Color(0xFF5A4FD4)],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(50),
          boxShadow: [
            BoxShadow(
              color: _primary.withOpacity(0.45),
              blurRadius: 20,
              spreadRadius: 1,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ElevatedButton.icon(
          onPressed: isLoading ? null : onTap,
          icon: isLoading
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                      color: Colors.white, strokeWidth: 2),
                )
              : Icon(icon, size: 18),
          label: Text(
            isLoading ? 'Please wait…' : label,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(50),
            ),
          ),
        ),
      ),
    );
  }
}

// ── Animated background orbs ─────────────────────────────────────────────────
class _AnimatedOrbs extends StatelessWidget {
  final AnimationController controller;
  const _AnimatedOrbs({required this.controller});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return AnimatedBuilder(
      animation: controller,
      builder: (_, __) {
        final t = controller.value;
        return Stack(
          children: [
            // Top-left purple orb
            Positioned(
              left: -80 + 30 * math.sin(t * math.pi),
              top: -60 + 20 * math.cos(t * math.pi),
              child: _orb(200, const Color(0xFF7C6FE8), 0.25),
            ),
            // Bottom-right cyan orb
            Positioned(
              right: -60 + 25 * math.cos(t * math.pi),
              bottom: -40 + 30 * math.sin(t * math.pi),
              child: _orb(180, const Color(0xFF00D9FF), 0.18),
            ),
            // Centre subtle orb
            Positioned(
              left: size.width * 0.3 + 20 * math.sin(t * 2 * math.pi),
              top: size.height * 0.45 + 15 * math.cos(t * 2 * math.pi),
              child: _orb(140, const Color(0xFF5A4FD4), 0.12),
            ),
          ],
        );
      },
    );
  }

  Widget _orb(double size, Color color, double opacity) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color.withOpacity(opacity), Colors.transparent],
          ),
        ),
      );
}
