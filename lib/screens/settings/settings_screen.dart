import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/theme_provider.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/avatar_widget.dart';
import '../../utils/constants.dart';
import '../../utils/avatar_options.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // ── Palette matching dashboard ────────────────────────────────────────────
  static const Color _bg            = Color(0xFF0B0C14);
  static const Color _surface       = Color(0xFF111219);
  static const Color _card          = Color(0xFF161720);
  static const Color _border        = Color(0xFF1E2030);
  static const Color _indigo        = Color(0xFF5B6EF5);
  static const Color _teal          = Color(0xFF14B8A6);
  static const Color _amber         = Color(0xFFF59E0B);
  static const Color _rose          = Color(0xFFF43F5E);
  static const Color _textPrimary   = Color(0xFFEEEFF5);
  static const Color _textSecondary = Color(0xFF7C7F96);
  static const Color _textMuted     = Color(0xFF3E4155);

  bool _notifications = true;
  bool _reminders     = true;
  bool _sounds        = true;

  @override
  Widget build(BuildContext context) {
    final auth    = Provider.of<AuthProvider>(context);
    final theme   = Provider.of<ThemeProvider>(context);
    final user    = auth.currentUser;

    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // ── App bar ───────────────────────────────────────────────────
            SliverAppBar(
              backgroundColor: _bg,
              pinned: true,
              expandedHeight: 0,
              title: const Text(
                'Settings',
                style: TextStyle(
                  color: _textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(1),
                child: Container(height: 1, color: _border),
              ),
            ),

            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 110),
              sliver: SliverList(
                delegate: SliverChildListDelegate([

                  // ── Profile card ────────────────────────────────────────
                  _card_(
                    child: Row(
                      children: [
                        // Tappable avatar
                        GestureDetector(
                          onTap: () => _pickAvatar(context, auth),
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              AvatarWidget(size: 64, avatarId: user?.profilePicture),
                              Positioned(
                                bottom: 0, right: 0,
                                child: Container(
                                  width: 20, height: 20,
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: _indigo,
                                  ),
                                  child: const Icon(Icons.edit_rounded, color: Colors.white, size: 11),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                (user?.name != null && user!.name.isNotEmpty) ? user.name : 'User',
                                style: const TextStyle(
                                  color: _textPrimary,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                (user?.email != null && user!.email.isNotEmpty) ? user.email : 'No email',
                                style: const TextStyle(color: _textSecondary, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                        GestureDetector(
                          onTap: () => _editProfile(context, auth),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              color: _indigo.withValues(alpha: 0.12),
                              border: Border.all(color: _indigo.withValues(alpha: 0.3)),
                            ),
                            child: const Text(
                              'Edit',
                              style: TextStyle(
                                color: _indigo,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // ── Account ──────────────────────────────────────────────
                  _sectionLabel('Account'),
                  const SizedBox(height: 10),
                  _card_(
                    child: Column(
                      children: [
                        _tile(
                          icon: Icons.person_outline_rounded,
                          iconColor: _indigo,
                          title: 'Full Name',
                          subtitle: (user?.name != null && user!.name.isNotEmpty) ? user.name : 'Not set',
                          onTap: () => _editProfile(context, auth),
                        ),
                        _divider(),
                        _tile(
                          icon: Icons.email_outlined,
                          iconColor: _teal,
                          title: 'Email Address',
                          subtitle: (user?.email != null && user!.email.isNotEmpty) ? user.email : 'Not set',
                          onTap: () => _editEmail(context, auth),
                        ),
                        _divider(),
                        _tile(
                          icon: Icons.lock_outline_rounded,
                          iconColor: _amber,
                          title: 'Password',
                          subtitle: 'Change your password',
                          onTap: () => _changePassword(context, auth),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // ── Appearance ───────────────────────────────────────────
                  _sectionLabel('Appearance'),
                  const SizedBox(height: 10),
                  _card_(
                    child: _toggleTile(
                      icon: theme.isDarkMode ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                      iconColor: const Color(0xFFFFD166),
                      title: 'Dark Mode',
                      subtitle: theme.isDarkMode ? 'Currently enabled' : 'Currently disabled',
                      value: theme.isDarkMode,
                      onChanged: (_) => theme.toggleTheme(),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // ── Orbi Personality ─────────────────────────────────────
                  _sectionLabel('Orbi Personality'),
                  const SizedBox(height: 10),
                  _card_(
                    child: Consumer<SettingsProvider>(
                      builder: (context, settings, _) => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _tile(
                            icon: Icons.psychology_outlined,
                            iconColor: const Color(0xFF8B5CF6),
                            title: 'Assistant Tone',
                            subtitle: 'Active: ${settings.tone}',
                            showChevron: false,
                          ),
                          const SizedBox(height: 12),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
                            child: Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: AppConstants.personalityTones.map((tone) {
                                final selected = tone == settings.tone;
                                return GestureDetector(
                                  onTap: () async {
                                    await settings.setTone(tone);
                                    _snack('Tone set to $tone');
                                  },
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 180),
                                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                                    decoration: BoxDecoration(
                                      color: selected ? _indigo : _surface,
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: selected ? _indigo : _border,
                                      ),
                                    ),
                                    child: Text(
                                      tone,
                                      style: TextStyle(
                                        color: selected ? Colors.white : _textSecondary,
                                        fontSize: 12,
                                        fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Text(
                              'Choose how Orbi communicates with you',
                              style: const TextStyle(color: _textMuted, fontSize: 11),
                            ),
                          ),
                          const SizedBox(height: 4),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // ── Notifications ────────────────────────────────────────
                  _sectionLabel('Notifications'),
                  const SizedBox(height: 10),
                  _card_(
                    child: Column(
                      children: [
                        _toggleTile(
                          icon: Icons.notifications_outlined,
                          iconColor: const Color(0xFF06D6A0),
                          title: 'Push Notifications',
                          subtitle: 'Receive updates and reminders',
                          value: _notifications,
                          onChanged: (v) => setState(() => _notifications = v),
                        ),
                        _divider(),
                        _toggleTile(
                          icon: Icons.alarm_outlined,
                          iconColor: _amber,
                          title: 'Task Reminders',
                          subtitle: 'Alerts before deadlines',
                          value: _reminders,
                          onChanged: (v) => setState(() => _reminders = v),
                        ),
                        _divider(),
                        _toggleTile(
                          icon: Icons.volume_up_outlined,
                          iconColor: _teal,
                          title: 'Sound Effects',
                          subtitle: 'Audio feedback for actions',
                          value: _sounds,
                          onChanged: (v) => setState(() => _sounds = v),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // ── About ────────────────────────────────────────────────
                  _sectionLabel('About'),
                  const SizedBox(height: 10),
                  _card_(
                    child: Column(
                      children: [
                        _tile(
                          icon: Icons.info_outline_rounded,
                          iconColor: _indigo,
                          title: 'Version',
                          subtitle: '1.0.0 Beta · Built with Flutter',
                          showChevron: false,
                        ),
                        _divider(),
                        _tile(
                          icon: Icons.description_outlined,
                          iconColor: _textSecondary,
                          title: 'Terms of Service',
                          subtitle: 'Read our terms',
                          onTap: () => _showInfoSheet(
                            context,
                            icon: Icons.description_outlined,
                            iconColor: _textSecondary,
                            title: 'Terms of Service',
                            sections: const [
                              _Section('Acceptance of Terms', 'By using Orbi, you agree to these terms. Orbi is an AI-powered productivity assistant designed to help you manage tasks, track goals, and stay organized.'),
                              _Section('Use of the App', 'You are responsible for the content you create, including tasks and notes entered into the app. Orbi is intended for personal productivity use.'),
                              _Section('AI Features', 'Orbi uses AI to generate briefings and insights. AI outputs are for guidance only and should not be relied upon for critical decisions.'),
                              _Section('Data Storage', 'All your data is stored locally on your device. No data is sent to external servers without your consent.'),
                              _Section('Changes to Terms', 'We may update these terms as Orbi evolves. Continued use after changes constitutes acceptance of the updated terms.'),
                            ],
                          ),
                        ),
                        _divider(),
                        _tile(
                          icon: Icons.privacy_tip_outlined,
                          iconColor: const Color(0xFF06D6A0),
                          title: 'Privacy Policy',
                          subtitle: 'How we handle your data',
                          onTap: () => _showInfoSheet(
                            context,
                            icon: Icons.privacy_tip_outlined,
                            iconColor: const Color(0xFF06D6A0),
                            title: 'Privacy Policy',
                            sections: const [
                              _Section('Privacy First', 'Orbi is built with a privacy-first approach. Your productivity data is personal and stays with you.'),
                              _Section('Data We Collect', 'Orbi stores your name, email, tasks, and preferences locally on your device. We do not sell or share your personal data.'),
                              _Section('AI Briefings', 'When you request an AI briefing, task context is sent to the AI service to generate a response. No personally identifiable information is transmitted.'),
                              _Section('Local Storage', 'All credentials and tasks are saved on-device. Clearing app data will erase all stored data.'),
                              _Section('Contact', 'For privacy concerns, reach out via the Help & Support section.'),
                            ],
                          ),
                        ),
                        _divider(),
                        _tile(
                          icon: Icons.help_outline_rounded,
                          iconColor: _teal,
                          title: 'Help & Support',
                          subtitle: 'Get help with Orbi',
                          onTap: () => _showInfoSheet(
                            context,
                            icon: Icons.help_outline_rounded,
                            iconColor: _teal,
                            title: 'Help & Support',
                            sections: const [
                              _Section('Getting Started', 'Sign in to begin. Use the Tasks tab to add and manage your tasks. The Dashboard shows your productivity overview.'),
                              _Section('Managing Tasks', 'Tap + to add a task. Set priority and category. Tap a checkbox to mark it complete. Long-press or tap ··· for more options.'),
                              _Section('Editing Tasks', 'Tap ··· on any task card, then choose "Edit Task" to update the title, description, category, priority, or due date.'),
                              _Section('AI Briefing', 'The AI Briefing card on the Dashboard gives a daily summary. Tap the refresh icon to regenerate based on your current tasks.'),
                              _Section('Chat with Orbi', 'Use the Chat tab to talk to your AI assistant. Ask questions or get productivity tips.'),
                              _Section('Troubleshooting', 'If the app behaves unexpectedly, try refreshing the page. For persistent issues, clear browser local storage and sign in again.'),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),

                  // ── Sign out ─────────────────────────────────────────────
                  GestureDetector(
                    onTap: () => _confirmSignOut(context, auth),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        color: _rose.withValues(alpha: 0.08),
                        border: Border.all(color: _rose.withValues(alpha: 0.25)),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.logout_rounded, color: _rose, size: 18),
                          SizedBox(width: 8),
                          Text(
                            'Sign Out',
                            style: TextStyle(
                              color: _rose,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Helpers ─────────────────────────────────────────────────────────────────

  Widget _card_({required Widget child}) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _border),
      ),
      padding: const EdgeInsets.all(16),
      child: child,
    );
  }

  Widget _sectionLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        color: _textSecondary,
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.8,
      ),
    );
  }

  Widget _divider() => Container(
        height: 1,
        margin: const EdgeInsets.symmetric(vertical: 4),
        color: _border,
      );

  Widget _tile({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    VoidCallback? onTap,
    bool showChevron = true,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(9),
                color: iconColor.withValues(alpha: 0.12),
              ),
              child: Icon(icon, color: iconColor, size: 17),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(color: _textPrimary, fontSize: 13, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 1),
                  Text(subtitle,
                      style: const TextStyle(color: _textSecondary, fontSize: 11)),
                ],
              ),
            ),
            if (showChevron && onTap != null)
              const Icon(Icons.chevron_right_rounded, color: _textMuted, size: 18),
          ],
        ),
      ),
    );
  }

  Widget _toggleTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(9),
              color: iconColor.withValues(alpha: 0.12),
            ),
            child: Icon(icon, color: iconColor, size: 17),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(color: _textPrimary, fontSize: 13, fontWeight: FontWeight.w500)),
                Text(subtitle,
                    style: const TextStyle(color: _textSecondary, fontSize: 11)),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: Colors.white,
            activeTrackColor: _indigo,
            inactiveThumbColor: _textMuted,
            inactiveTrackColor: _border,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ],
      ),
    );
  }

  // ── Actions ──────────────────────────────────────────────────────────────────

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg, style: const TextStyle(color: Colors.white, fontSize: 13)),
      backgroundColor: _card,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: _border),
      ),
      margin: const EdgeInsets.all(16),
      duration: const Duration(seconds: 2),
    ));
  }

  void _editProfile(BuildContext context, AuthProvider auth) {
    final ctrl = TextEditingController(text: auth.currentUser?.name ?? '');
    bool saving = false;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => AnimatedPadding(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: Container(
            decoration: BoxDecoration(
              color: _card,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
              border: Border(top: BorderSide(color: _border)),
            ),
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 36, height: 4,
                    decoration: BoxDecoration(
                      color: _textMuted,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Text('Edit Profile',
                    style: TextStyle(color: _textPrimary, fontSize: 16, fontWeight: FontWeight.w700)),
                const SizedBox(height: 16),
                // Name field
                TextField(
                  controller: ctrl,
                  autofocus: true,
                  style: const TextStyle(color: _textPrimary, fontSize: 14),
                  decoration: InputDecoration(
                    labelText: 'Full Name',
                    labelStyle: const TextStyle(color: _textSecondary, fontSize: 13),
                    prefixIcon: const Icon(Icons.person_outline_rounded, color: _indigo, size: 18),
                    filled: true,
                    fillColor: _surface,
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: _border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: _indigo, width: 1.5),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => Navigator.pop(ctx),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: _border),
                          ),
                          child: const Center(
                            child: Text('Cancel',
                                style: TextStyle(color: _textSecondary, fontSize: 14)),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: GestureDetector(
                        onTap: saving ? null : () async {
                          final name = ctrl.text.trim();
                          if (name.isEmpty) {
                            _snack('Name cannot be empty');
                            return;
                          }
                          setSheet(() => saving = true);
                          final ok = await auth.updateProfile(name: name);
                          if (ctx.mounted) Navigator.pop(ctx);
                          if (mounted) setState(() {});
                          _snack(ok ? 'Profile updated!' : 'Update failed');
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            color: saving ? _indigo.withValues(alpha: 0.5) : _indigo,
                          ),
                          child: Center(
                            child: saving
                                ? const SizedBox(
                                    width: 18, height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2, color: Colors.white,
                                    ),
                                  )
                                : const Text('Save',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    )),
                          ),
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
    );
  }

  void _pickAvatar(BuildContext context, AuthProvider auth) {
    String? selected = auth.currentUser?.profilePicture;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Container(
          height: MediaQuery.of(ctx).size.height * 0.55,
          decoration: BoxDecoration(
            color: _card,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            border: Border(top: BorderSide(color: _border)),
          ),
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 36, height: 4,
                decoration: BoxDecoration(color: _textMuted, borderRadius: BorderRadius.circular(2)),
              ),
              const SizedBox(height: 16),
              const Text('Choose Avatar',
                  style: TextStyle(color: _textPrimary, fontSize: 16, fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              const Text('Tap an avatar to update your profile picture',
                  style: TextStyle(color: _textSecondary, fontSize: 12)),
              const SizedBox(height: 16),
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                  ),
                  itemCount: kAvatarOptions.length,
                  itemBuilder: (_, i) {
                    final opt = kAvatarOptions[i];
                    final isSel = selected == opt.id;
                    return GestureDetector(
                      onTap: () async {
                        setSheet(() => selected = opt.id);
                        await auth.updateProfile(profilePicture: opt.id);
                        if (ctx.mounted) Navigator.pop(ctx);
                        if (mounted) setState(() {});
                        _snack('Avatar updated!');
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: opt.colors,
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          border: isSel
                              ? Border.all(color: Colors.white, width: 3)
                              : Border.all(color: Colors.transparent, width: 3),
                        ),
                        child: Stack(
                          children: [
                            Center(child: Icon(opt.icon, color: Colors.white, size: 26)),
                            if (isSel)
                              Positioned(
                                right: 2, bottom: 2,
                                child: Container(
                                  width: 16, height: 16,
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.white,
                                  ),
                                  child: const Icon(Icons.check_rounded, color: _indigo, size: 10),
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  void _editEmail(BuildContext context, AuthProvider auth) {
    final ctrl = TextEditingController(text: auth.currentUser?.email ?? '');
    bool saving = false;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => AnimatedPadding(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: Container(
            decoration: BoxDecoration(
              color: _card,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
              border: Border(top: BorderSide(color: _border)),
            ),
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 36, height: 4,
                    decoration: BoxDecoration(color: _textMuted, borderRadius: BorderRadius.circular(2)),
                  ),
                ),
                const SizedBox(height: 20),
                const Text('Change Email',
                    style: TextStyle(color: _textPrimary, fontSize: 16, fontWeight: FontWeight.w700)),
                const SizedBox(height: 16),
                TextField(
                  controller: ctrl,
                  autofocus: true,
                  keyboardType: TextInputType.emailAddress,
                  style: const TextStyle(color: _textPrimary, fontSize: 14),
                  decoration: InputDecoration(
                    labelText: 'New Email Address',
                    labelStyle: const TextStyle(color: _textSecondary, fontSize: 13),
                    prefixIcon: const Icon(Icons.email_outlined, color: _teal, size: 18),
                    filled: true,
                    fillColor: _surface,
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: _border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: _teal, width: 1.5),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => Navigator.pop(ctx),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: _border),
                          ),
                          child: const Center(child: Text('Cancel', style: TextStyle(color: _textSecondary, fontSize: 14))),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: GestureDetector(
                        onTap: saving ? null : () async {
                          final email = ctrl.text.trim();
                          if (email.isEmpty || !email.contains('@')) {
                            if (mounted) _snack('Enter a valid email');
                            return;
                          }
                          setSheet(() => saving = true);
                          final ok = await auth.updateEmail(email);
                          if (ctx.mounted) Navigator.pop(ctx);
                          if (mounted) {
                            setState(() {});
                            _snack(ok ? 'Email updated!' : 'Email already in use');
                          }
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            color: saving ? _teal.withValues(alpha: 0.5) : _teal,
                          ),
                          child: Center(
                            child: saving
                                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                                : const Text('Save', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
                          ),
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
    );
  }

  void _changePassword(BuildContext context, AuthProvider auth) {
    final currentCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    bool saving = false;
    bool showCurrent = false;
    bool showNew = false;
    bool showConfirm = false;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => AnimatedPadding(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: Container(
            decoration: BoxDecoration(
              color: _card,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
              border: Border(top: BorderSide(color: _border)),
            ),
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 36, height: 4,
                    decoration: BoxDecoration(color: _textMuted, borderRadius: BorderRadius.circular(2)),
                  ),
                ),
                const SizedBox(height: 20),
                const Text('Change Password',
                    style: TextStyle(color: _textPrimary, fontSize: 16, fontWeight: FontWeight.w700)),
                const SizedBox(height: 16),
                _passwordField(ctx, setSheet, currentCtrl, 'Current Password', showCurrent, (v) => setSheet(() => showCurrent = v)),
                const SizedBox(height: 12),
                _passwordField(ctx, setSheet, newCtrl, 'New Password', showNew, (v) => setSheet(() => showNew = v)),
                const SizedBox(height: 12),
                _passwordField(ctx, setSheet, confirmCtrl, 'Confirm New Password', showConfirm, (v) => setSheet(() => showConfirm = v)),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => Navigator.pop(ctx),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: _border),
                          ),
                          child: const Center(child: Text('Cancel', style: TextStyle(color: _textSecondary, fontSize: 14))),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: GestureDetector(
                        onTap: saving ? null : () async {
                          if (currentCtrl.text.isEmpty || newCtrl.text.isEmpty || confirmCtrl.text.isEmpty) {
                            if (mounted) _snack('All fields are required');
                            return;
                          }
                          if (newCtrl.text != confirmCtrl.text) {
                            if (mounted) _snack('Passwords do not match');
                            return;
                          }
                          if (newCtrl.text.length < 6) {
                            if (mounted) _snack('Password must be at least 6 characters');
                            return;
                          }
                          setSheet(() => saving = true);
                          final ok = await auth.updatePassword(currentCtrl.text, newCtrl.text);
                          if (ctx.mounted) Navigator.pop(ctx);
                          if (mounted) _snack(ok ? 'Password updated!' : 'Current password is incorrect');
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            color: saving ? _amber.withValues(alpha: 0.5) : _amber,
                          ),
                          child: Center(
                            child: saving
                                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                                : const Text('Update', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
                          ),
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
    );
  }

  Widget _passwordField(BuildContext ctx, StateSetter setSheet, TextEditingController ctrl, String label, bool visible, ValueChanged<bool> onToggle) {
    return TextField(
      controller: ctrl,
      obscureText: !visible,
      style: const TextStyle(color: _textPrimary, fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: _textSecondary, fontSize: 13),
        prefixIcon: const Icon(Icons.lock_outline_rounded, color: _amber, size: 18),
        suffixIcon: IconButton(
          icon: Icon(visible ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: _textMuted, size: 18),
          onPressed: () => onToggle(!visible),
        ),
        filled: true,
        fillColor: _surface,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: _border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: _amber, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      ),
    );
  }

  void _confirmSignOut(BuildContext context, AuthProvider auth) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: _card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: _border),
        ),
        title: const Text('Sign out?',
            style: TextStyle(color: _textPrimary, fontSize: 16, fontWeight: FontWeight.w700)),
        content: const Text('You will be returned to the login screen.',
            style: TextStyle(color: _textSecondary, fontSize: 13)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: _textSecondary)),
          ),
          TextButton(
            onPressed: () async {
              await auth.logout();
              if (ctx.mounted) {
                Navigator.pushNamedAndRemoveUntil(ctx, '/auth', (_) => false);
              }
            },
            child: const Text('Sign out',
                style: TextStyle(color: _rose, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  void _showInfoSheet(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String title,
    required List<_Section> sections,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.4,
        maxChildSize: 0.92,
        expand: false,
        builder: (_, ctrl) => Container(
          decoration: BoxDecoration(
            color: _card,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            border: Border(top: BorderSide(color: _border)),
          ),
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 36, height: 4,
                decoration: BoxDecoration(color: _textMuted, borderRadius: BorderRadius.circular(2)),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Container(
                      width: 36, height: 36,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        color: iconColor.withValues(alpha: 0.12),
                      ),
                      child: Icon(icon, color: iconColor, size: 18),
                    ),
                    const SizedBox(width: 12),
                    Text(title,
                        style: const TextStyle(color: _textPrimary, fontSize: 16, fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Container(height: 1, color: _border),
              Expanded(
                child: ListView.builder(
                  controller: ctrl,
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                  itemCount: sections.length,
                  itemBuilder: (_, i) {
                    final s = sections[i];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 3, height: 14,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(2),
                                  color: _indigo,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(s.heading,
                                  style: const TextStyle(
                                    color: _textPrimary,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  )),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Padding(
                            padding: const EdgeInsets.only(left: 11),
                            child: Text(s.body,
                                style: const TextStyle(
                                  color: _textSecondary,
                                  fontSize: 12,
                                  height: 1.6,
                                )),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Section {
  final String heading;
  final String body;
  const _Section(this.heading, this.body);
}
