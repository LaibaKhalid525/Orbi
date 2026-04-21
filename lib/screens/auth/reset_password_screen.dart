import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_textfield.dart';
import '../../utils/constants.dart';
import '../../utils/colors.dart';
import '../../utils/validators.dart';

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _success = false;
  String? _token;

  static const _primary = Color(0xFF6C63FF);

  @override
  void initState() {
    super.initState();
    // Token is in the query string before the #: /?token=abc#/reset-password
    _token = Uri.base.queryParameters['token'];
    if (_token == null || _token!.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showError(
            'Invalid or missing reset token. Please request a new link.');
      });
    }
  }

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppColors.error),
    );
  }

  Future<void> _handleReset() async {
    if (!_formKey.currentState!.validate()) return;
    if (_token == null || _token!.isEmpty) {
      _showError('Invalid reset token. Please request a new link.');
      return;
    }

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final success = await authProvider.resetPasswordWithToken(
      _token!,
      _passwordController.text,
    );

    if (!mounted) return;

    if (success) {
      setState(() => _success = true);
    } else {
      _showError(authProvider.errorMessage ??
          'Failed to reset password. Please try again.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reset Password')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppConstants.paddingExtraLarge),
            child: _success ? _successView() : _formView(),
          ),
        ),
      ),
    );
  }

  Widget _formView() {
    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.lock_reset,
              size: 64, color: Theme.of(context).primaryColor),
          const SizedBox(height: 16),
          Text(
            'Set a new password',
            style: Theme.of(context)
                .textTheme
                .headlineSmall
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'Must be 8+ characters with uppercase, lowercase, number & special character.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 28),
          CustomTextField(
            controller: _passwordController,
            label: 'New Password',
            hint: 'Enter new password',
            prefixIcon: Icons.lock_outline,
            obscureText: _obscurePassword,
            suffixIcon:
                _obscurePassword ? Icons.visibility_off : Icons.visibility,
            onSuffixIconTap: () =>
                setState(() => _obscurePassword = !_obscurePassword),
            validator: Validators.validatePassword,
          ),
          const SizedBox(height: 10),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: _passwordController,
            builder: (_, val, __) => _buildPasswordStrength(val.text),
          ),
          const SizedBox(height: 16),
          CustomTextField(
            controller: _confirmController,
            label: 'Confirm Password',
            hint: 'Re-enter new password',
            prefixIcon: Icons.lock_outline,
            obscureText: _obscureConfirm,
            suffixIcon:
                _obscureConfirm ? Icons.visibility_off : Icons.visibility,
            onSuffixIconTap: () =>
                setState(() => _obscureConfirm = !_obscureConfirm),
            validator: (value) {
              if (value == null || value.isEmpty)
                return 'Please confirm your password';
              if (value != _passwordController.text)
                return 'Passwords do not match';
              return null;
            },
          ),
          const SizedBox(height: 24),
          Consumer<AuthProvider>(
            builder: (context, provider, child) => CustomButton(
              text: 'Reset Password',
              onPressed: _handleReset,
              isLoading: provider.isLoading,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPasswordStrength(String password) {
    if (password.isEmpty) return const SizedBox.shrink();

    final hasLength = password.length >= 8;
    final hasUpper = password.contains(RegExp(r'[A-Z]'));
    final hasLower = password.contains(RegExp(r'[a-z]'));
    final hasNumber = password.contains(RegExp(r'[0-9]'));
    final hasSpecial = password.contains(RegExp(r'[!@#\$%^&*(),.?":{}|<>]'));
    final score = [hasLength, hasUpper, hasLower, hasNumber, hasSpecial]
        .where((b) => b)
        .length;

    final (label, barColor) = switch (score) {
      1 => ('Very Weak', const Color(0xFFFF4757)),
      2 => ('Weak', const Color(0xFFFF6B35)),
      3 => ('Fair', const Color(0xFFFFD32A)),
      4 => ('Strong', const Color(0xFF7BED9F)),
      5 => ('Very Strong', const Color(0xFF2ED573)),
      _ => ('Too Short', const Color(0xFFFF4757)),
    };

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black12,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _primary.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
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
              Text(label,
                  style: TextStyle(
                      color: barColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w700)),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 12,
            runSpacing: 6,
            children: [
              _reqChip('8+ chars', hasLength),
              _reqChip('Uppercase', hasUpper),
              _reqChip('Lowercase', hasLower),
              _reqChip('Number', hasNumber),
              _reqChip('Special', hasSpecial),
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
          met
              ? Icons.check_circle_rounded
              : Icons.radio_button_unchecked_rounded,
          size: 14,
          color: met ? const Color(0xFF2ED573) : Colors.grey,
        ),
        const SizedBox(width: 4),
        Text(label,
            style: TextStyle(
                fontSize: 11,
                color: met ? Colors.black87 : Colors.grey,
                fontWeight: met ? FontWeight.w600 : FontWeight.w400)),
      ],
    );
  }

  Widget _successView() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: AppColors.success.withOpacity(0.15),
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.check_circle_outline,
              size: 48, color: AppColors.success),
        ),
        const SizedBox(height: 20),
        Text(
          'Password reset!',
          style: Theme.of(context)
              .textTheme
              .headlineSmall
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Text(
          'Your password has been updated successfully.\nYou can now log in with your new password.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 28),
        CustomButton(
          text: 'Go to Login',
          onPressed: () =>
              Navigator.pushNamedAndRemoveUntil(context, '/auth', (r) => false),
        ),
      ],
    );
  }
}
