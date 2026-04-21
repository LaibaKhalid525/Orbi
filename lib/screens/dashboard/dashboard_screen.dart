import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../providers/auth_provider.dart';
import '../../providers/task_provider.dart';
import '../../services/ai_service.dart';

class DashboardScreen extends StatefulWidget {
  final void Function(int)? onNavigate;
  const DashboardScreen({super.key, this.onNavigate});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with TickerProviderStateMixin {
  // ── Palette: deep navy / charcoal professional dark ──────────────────────
  static const Color _bg = Color(0xFF0B0C14);
  static const Color _surface = Color(0xFF111219);
  static const Color _card = Color(0xFF161720);
  static const Color _border = Color(0xFF1E2030);
  static const Color _indigo = Color(0xFF5B6EF5);
  static const Color _violet = Color(0xFF8B5CF6);
  static const Color _teal = Color(0xFF14B8A6);
  static const Color _amber = Color(0xFFF59E0B);
  static const Color _rose = Color(0xFFF43F5E);
  static const Color _textPrimary = Color(0xFFEEEFF5);
  static const Color _textSecondary = Color(0xFF7C7F96);
  static const Color _textMuted = Color(0xFF3E4155);

  String? _aiBriefing;
  bool _briefingLoading = false;

  late AnimationController _subtleOrb1;
  late AnimationController _subtleOrb2;

  @override
  void initState() {
    super.initState();
    _subtleOrb1 = AnimationController(
        vsync: this, duration: const Duration(seconds: 12))
      ..repeat(reverse: true);
    _subtleOrb2 = AnimationController(
        vsync: this, duration: const Duration(seconds: 16))
      ..repeat(reverse: true);
    _loadAIBriefing();
  }

  Future<void> _loadAIBriefing() async {
    setState(() => _briefingLoading = true);
    try {
      final briefing = await DashboardAIService.getDailyBriefing();
      if (mounted) setState(() => _aiBriefing = briefing);
    } catch (_) {}
    if (mounted) setState(() => _briefingLoading = false);
  }

  @override
  void dispose() {
    _subtleOrb1.dispose();
    _subtleOrb2.dispose();
    super.dispose();
  }

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 17) return 'Good afternoon';
    return 'Good evening';
  }

  Color _priorityColor(int p) {
    switch (p) {
      case 1: return _teal;
      case 2: return _amber;
      case 3: return _rose;
      default: return _textSecondary;
    }
  }

  String _priorityText(int p) {
    switch (p) {
      case 1: return 'Low';
      case 2: return 'Med';
      case 3: return 'High';
      default: return '—';
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final taskProvider = Provider.of<TaskProvider>(context);
    final user = authProvider.currentUser;
    final name = user?.name ?? 'User';
    final firstName = name.split(' ').first;
    final total = taskProvider.tasks.length;
    final done = taskProvider.completedTasks.length;
    final pending = taskProvider.pendingTasks.length;
    final progress = total == 0 ? 0.0 : done / total;

    return Scaffold(
      backgroundColor: _bg,
      drawer: _buildDrawer(context, name),
      body: Stack(
        children: [
          // Subtle ambient orbs — very muted, professional
          _buildAmbientOrb(_subtleOrb1, _indigo, 0.04, 300,
              xStart: -0.1, xEnd: 0.05, yStart: -0.1, yEnd: 0.05),
          _buildAmbientOrb(_subtleOrb2, _violet, 0.035, 250,
              xStart: 0.75, xEnd: 0.95, yStart: 0.55, yEnd: 0.75),

          SafeArea(
            bottom: false,
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                _buildAppBar(context, firstName),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 110),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      // ── Header row ───────────────────────────────────────
                      _buildHeader(firstName, progress, done, total),
                      const SizedBox(height: 24),

                      // ── Stat cards ───────────────────────────────────────
                      _buildStatsRow(total, done, pending, progress),
                      const SizedBox(height: 24),

                      // ── AI Briefing ──────────────────────────────────────
                      _buildAICard(),
                      const SizedBox(height: 24),

                      // ── Quick Actions ────────────────────────────────────
                      _buildSectionHeader('Quick Actions'),
                      const SizedBox(height: 12),
                      _buildQuickActions(),
                      const SizedBox(height: 24),

                      // ── Recent Tasks ─────────────────────────────────────
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildSectionHeader('Recent Tasks'),
                          GestureDetector(
                            onTap: () => widget.onNavigate?.call(1),
                            child: Text(
                              'View all',
                              style: TextStyle(
                                color: _indigo,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _buildRecentTasks(taskProvider),
                    ]),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAmbientOrb(AnimationController ctrl, Color color, double opacity,
      double size, {required double xStart, required double xEnd,
      required double yStart, required double yEnd}) {
    return AnimatedBuilder(
      animation: ctrl,
      builder: (context, _) {
        final sz = MediaQuery.of(context).size;
        final t = CurvedAnimation(parent: ctrl, curve: Curves.easeInOut).value;
        return Positioned(
          left: (xStart + (xEnd - xStart) * t) * sz.width - size / 2,
          top: (yStart + (yEnd - yStart) * t) * sz.height - size / 2,
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [color.withOpacity(opacity), Colors.transparent],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildAppBar(BuildContext context, String firstName) {
    return SliverAppBar(
      backgroundColor: _bg.withOpacity(0.92),
      elevation: 0,
      pinned: true,
      expandedHeight: 0,
      leading: Builder(
        builder: (ctx) => IconButton(
          icon: const Icon(Icons.menu_rounded, color: _textSecondary, size: 22),
          onPressed: () => Scaffold.of(ctx).openDrawer(),
        ),
      ),
      title: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              gradient: const LinearGradient(
                colors: [_indigo, _violet],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: const Icon(Icons.bolt_rounded, color: Colors.white, size: 16),
          ),
          const SizedBox(width: 10),
          const Text(
            'Orbi',
            style: TextStyle(
              color: _textPrimary,
              fontWeight: FontWeight.w700,
              fontSize: 18,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.notifications_outlined, color: _textSecondary, size: 20),
          onPressed: () {},
        ),
        GestureDetector(
          onTap: () => widget.onNavigate?.call(3),
          child: Container(
            margin: const EdgeInsets.only(right: 16),
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: _card,
              border: Border.all(color: _border),
            ),
            child: const Icon(Icons.person_outline_rounded, color: _textSecondary, size: 18),
          ),
        ),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(height: 1, color: _border),
      ),
    );
  }

  Widget _buildHeader(String firstName, double progress, int done, int total) {
    return Container(
      margin: const EdgeInsets.only(top: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _greeting(),
                  style: const TextStyle(
                    color: _textSecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  firstName,
                  style: const TextStyle(
                    color: _textPrimary,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 12),
                if (total > 0) ...[
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0, end: progress),
                            duration: const Duration(milliseconds: 1000),
                            curve: Curves.easeOutCubic,
                            builder: (_, v, __) => LinearProgressIndicator(
                              value: v,
                              backgroundColor: _border,
                              valueColor: const AlwaysStoppedAnimation(_indigo),
                              minHeight: 6,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        '$done/$total tasks',
                        style: const TextStyle(
                          color: _textSecondary,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ] else
                  Text(
                    'No tasks yet — create your first one',
                    style: const TextStyle(color: _textSecondary, fontSize: 12),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          // Progress ring — minimal, no cartoon
          _ProgressRing(progress: progress, color: _indigo, size: 64),
        ],
      ),
    ).animate().fadeIn(duration: 500.ms).slideY(begin: -0.05, end: 0);
  }

  Widget _buildStatsRow(int total, int done, int pending, double progress) {
    final pct = (progress * 100).toInt();
    return Row(
      children: [
        _StatCard(label: 'Total', value: '$total', icon: Icons.layers_outlined,
            accent: _indigo, delay: 0),
        const SizedBox(width: 10),
        _StatCard(label: 'Done', value: '$done', icon: Icons.check_circle_outline,
            accent: _teal, delay: 80),
        const SizedBox(width: 10),
        _StatCard(label: 'Pending', value: '$pending', icon: Icons.radio_button_unchecked,
            accent: _amber, delay: 160),
        const SizedBox(width: 10),
        _StatCard(label: 'Rate', value: '$pct%', icon: Icons.trending_up_rounded,
            accent: _violet, delay: 240),
      ],
    );
  }

  Widget _buildAICard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: _indigo.withOpacity(0.12),
                  border: Border.all(color: _indigo.withOpacity(0.2)),
                ),
                child: const Icon(Icons.auto_awesome_rounded, color: _indigo, size: 16),
              ),
              const SizedBox(width: 10),
              const Text(
                'AI Briefing',
                style: TextStyle(
                  color: _textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: _loadAIBriefing,
                child: Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6),
                    color: Colors.white.withOpacity(0.04),
                  ),
                  child: const Icon(Icons.refresh_rounded, color: _textSecondary, size: 15),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (_briefingLoading)
            const Center(
              child: SizedBox(
                width: 20, height: 20,
                child: CircularProgressIndicator(strokeWidth: 2, color: _indigo),
              ),
            )
          else
            Text(
              _aiBriefing ?? 'Tap refresh to get your daily AI briefing.',
              style: const TextStyle(
                color: _textSecondary,
                fontSize: 13,
                height: 1.65,
              ),
            ),
        ],
      ),
    ).animate().fadeIn(duration: 500.ms, delay: 150.ms);
  }

  Widget _buildSectionHeader(String label) {
    return Text(
      label,
      style: const TextStyle(
        color: _textPrimary,
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
      ),
    );
  }

  Widget _buildQuickActions() {
    final items = [
      _QAItem('New Task', Icons.add_rounded, _indigo, 1),
      _QAItem('Chat', Icons.chat_bubble_outline_rounded, _violet, 2),
      _QAItem('Tasks', Icons.checklist_rounded, _teal, 1),
      _QAItem('Settings', Icons.tune_rounded, _textSecondary, 3),
    ];

    return Row(
      children: items.asMap().entries.map((e) {
        final i = e.key;
        final item = e.value;
        return Expanded(
          child: GestureDetector(
            onTap: () {
              if (item.label == 'New Task') {
                widget.onNavigate?.call(1);
              } else {
                widget.onNavigate?.call(item.tabIndex);
              }
            },
            child: Container(
              margin: EdgeInsets.only(right: i < items.length - 1 ? 10 : 0),
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: _card,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: _border),
              ),
              child: Column(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: item.color.withOpacity(0.12),
                    ),
                    child: Icon(item.icon, color: item.color, size: 18),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    item.label,
                    style: const TextStyle(
                      color: _textSecondary,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ).animate(delay: Duration(milliseconds: i * 60))
              .fadeIn(duration: 350.ms)
              .slideY(begin: 0.1, end: 0),
        );
      }).toList(),
    );
  }

  Widget _buildRecentTasks(TaskProvider taskProvider) {
    final tasks = taskProvider.tasks.take(5).toList();

    if (tasks.isEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 36),
        decoration: BoxDecoration(
          color: _card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _border),
        ),
        child: Column(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: _border,
              ),
              child: const Icon(Icons.inbox_outlined, color: _textMuted, size: 20),
            ),
            const SizedBox(height: 12),
            const Text('No tasks yet',
                style: TextStyle(color: _textSecondary, fontSize: 14, fontWeight: FontWeight.w500)),
            const SizedBox(height: 4),
            const Text('Create a task to get started',
                style: TextStyle(color: _textMuted, fontSize: 12)),
          ],
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border),
      ),
      child: Column(
        children: tasks.asMap().entries.map((e) {
          final i = e.key;
          final task = e.value;
          final pc = _priorityColor(task.priority);
          final isLast = i == tasks.length - 1;

          return Column(
            children: [
              InkWell(
                onTap: () => taskProvider.toggleTaskCompletion(task.id),
                borderRadius: BorderRadius.circular(16),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                  child: Row(
                    children: [
                      // Checkbox
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(5),
                          color: task.isCompleted ? _indigo : Colors.transparent,
                          border: Border.all(
                            color: task.isCompleted ? _indigo : _textMuted,
                            width: 1.5,
                          ),
                        ),
                        child: task.isCompleted
                            ? const Icon(Icons.check_rounded, color: Colors.white, size: 13)
                            : null,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              task.title,
                              style: TextStyle(
                                color: task.isCompleted
                                    ? _textMuted
                                    : _textPrimary,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                decoration: task.isCompleted
                                    ? TextDecoration.lineThrough
                                    : null,
                                decorationColor: _textMuted,
                              ),
                            ),
                            if (task.description != null && task.description!.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                task.description!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(color: _textMuted, fontSize: 11),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(5),
                          color: pc.withOpacity(0.1),
                        ),
                        child: Text(
                          _priorityText(task.priority),
                          style: TextStyle(
                            color: pc,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (!isLast)
                Container(height: 1, margin: const EdgeInsets.symmetric(horizontal: 16), color: _border),
            ],
          ).animate(delay: Duration(milliseconds: 200 + i * 60))
              .fadeIn(duration: 350.ms)
              .slideX(begin: 0.04, end: 0);
        }).toList(),
      ),
    );
  }

  Widget _buildDrawer(BuildContext context, String userName) {
    return Drawer(
      backgroundColor: _surface,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 52, 20, 24),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: _border)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    gradient: const LinearGradient(
                      colors: [_indigo, _violet],
                    ),
                  ),
                  child: const Icon(Icons.bolt_rounded, color: Colors.white, size: 22),
                ),
                const SizedBox(height: 14),
                Text(
                  userName,
                  style: const TextStyle(
                    color: _textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Container(
                      width: 6, height: 6,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: _teal,
                      ),
                    ),
                    const SizedBox(width: 5),
                    const Text('Online', style: TextStyle(color: _teal, fontSize: 12)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          _drawerItem(context, Icons.dashboard_outlined, 'Dashboard', () => Navigator.pop(context)),
          _drawerItem(context, Icons.checklist_rounded, 'Tasks', () {
            Navigator.pop(context);
            widget.onNavigate?.call(1);
          }),
          _drawerItem(context, Icons.chat_bubble_outline_rounded, 'Chat with Orbi', () {
            Navigator.pop(context);
            widget.onNavigate?.call(2);
          }),
          _drawerItem(context, Icons.tune_rounded, 'Settings', () {
            Navigator.pop(context);
            widget.onNavigate?.call(3);
          }),
          const Spacer(),
          Container(height: 1, margin: const EdgeInsets.symmetric(horizontal: 16), color: _border),
          _drawerItem(
            context, Icons.logout_rounded, 'Sign out',
            () => _showLogoutDialog(context),
            color: _rose,
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _drawerItem(BuildContext context, IconData icon, String title, VoidCallback onTap,
      {Color? color}) {
    final c = color ?? _textSecondary;
    return ListTile(
      leading: Icon(icon, color: c, size: 18),
      title: Text(title,
          style: TextStyle(color: c, fontSize: 14, fontWeight: FontWeight.w500)),
      onTap: onTap,
      horizontalTitleGap: 8,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _card,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: _border)),
        title: const Text('Sign out', style: TextStyle(color: _textPrimary, fontSize: 16)),
        content: const Text('Are you sure you want to sign out?',
            style: TextStyle(color: _textSecondary, fontSize: 13)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: _textSecondary)),
          ),
          TextButton(
            onPressed: () async {
              final authProvider = Provider.of<AuthProvider>(context, listen: false);
              await authProvider.logout();
              if (context.mounted) {
                Navigator.pushNamedAndRemoveUntil(context, '/auth', (route) => false);
              }
            },
            child: const Text('Sign out', style: TextStyle(color: _rose, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}

// ── Minimal progress ring ─────────────────────────────────────────────────────
class _ProgressRing extends StatelessWidget {
  final double progress;
  final Color color;
  final double size;
  const _ProgressRing({required this.progress, required this.color, required this.size});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: progress),
      duration: const Duration(milliseconds: 1000),
      curve: Curves.easeOutCubic,
      builder: (_, v, __) => SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _RingPainter(v, color),
          child: Center(
            child: Text(
              '${(v * 100).toInt()}%',
              style: TextStyle(
                color: color,
                fontSize: size * 0.2,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.5,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  final Color color;
  _RingPainter(this.progress, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - 8) / 2;

    canvas.drawCircle(
      center, radius,
      Paint()
        ..color = const Color(0xFF1E2030)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4,
    );

    if (progress <= 0) return;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.progress != progress;
}

// ── Stat card ─────────────────────────────────────────────────────────────────
class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color accent;
  final int delay;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.accent,
    required this.delay,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 10),
        decoration: BoxDecoration(
          color: const Color(0xFF161720),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFF1E2030)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: accent, size: 16),
            const SizedBox(height: 10),
            Text(
              value,
              style: const TextStyle(
                color: Color(0xFFEEEFF5),
                fontSize: 20,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(
                color: Color(0xFF7C7F96),
                fontSize: 11,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ).animate(delay: Duration(milliseconds: delay))
          .fadeIn(duration: 400.ms)
          .slideY(begin: 0.08, end: 0),
    );
  }
}

// ── Quick action data ─────────────────────────────────────────────────────────
class _QAItem {
  final String label;
  final IconData icon;
  final Color color;
  final int tabIndex;
  const _QAItem(this.label, this.icon, this.color, this.tabIndex);
}
