import 'package:flutter/material.dart';
import 'dashboard/dashboard_screen.dart';
import 'tasks/task_screen.dart';
import 'chat/chat_screen.dart';
import 'settings/settings_screen.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation>
    with TickerProviderStateMixin {
  int _currentIndex = 0;

  static const Color _accent = Color(0xFF00D9FF);
  static const Color _primary = Color(0xFF6C63FF);
  static const Color _bg = Color(0xFF0A0A1A);

  static const _navItems = [
    _NavItem(Icons.dashboard_outlined, Icons.dashboard_rounded, 'Dashboard'),
    _NavItem(Icons.checklist_outlined, Icons.checklist_rounded, 'Tasks'),
    _NavItem(Icons.smart_toy_outlined, Icons.smart_toy_rounded, 'Chat'),
    _NavItem(Icons.settings_outlined, Icons.settings_rounded, 'Settings'),
  ];

  void _switchTab(int index) {
    if (index == _currentIndex) return;
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardScreen(onNavigate: _switchTab),
      const TaskScreen(),
      const ChatScreen(),
      const SettingsScreen(),
    ];

    return Scaffold(
      backgroundColor: _bg,
      body: IndexedStack(index: _currentIndex, children: pages),
      bottomNavigationBar: _buildFloatingNav(),
    );
  }

  Widget _buildFloatingNav() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF0D0D20),
        border: Border(
          top: BorderSide(color: _primary.withOpacity(0.15), width: 1),
        ),
        boxShadow: [
          BoxShadow(
            color: _primary.withOpacity(0.2),
            blurRadius: 30,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(
              _navItems.length,
              (i) => _NavPill(
                item: _navItems[i],
                isSelected: _currentIndex == i,
                accent: _accent,
                primary: _primary,
                onTap: () => _switchTab(i),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavPill extends StatefulWidget {
  final _NavItem item;
  final bool isSelected;
  final Color accent;
  final Color primary;
  final VoidCallback onTap;

  const _NavPill({
    required this.item,
    required this.isSelected,
    required this.accent,
    required this.primary,
    required this.onTap,
  });

  @override
  State<_NavPill> createState() => _NavPillState();
}

class _NavPillState extends State<_NavPill>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 200));
    _scaleAnim =
        Tween<double>(begin: 1.0, end: 0.92).animate(
            CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _ctrl.forward(),
      onTapUp: (_) {
        _ctrl.reverse();
        widget.onTap();
      },
      onTapCancel: () => _ctrl.reverse(),
      child: ScaleTransition(
        scale: _scaleAnim,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          padding: EdgeInsets.symmetric(
            horizontal: widget.isSelected ? 18 : 12,
            vertical: 10,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: widget.isSelected
                ? LinearGradient(
                    colors: [
                      widget.primary.withOpacity(0.3),
                      widget.accent.withOpacity(0.15),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : null,
            border: widget.isSelected
                ? Border.all(color: widget.accent.withOpacity(0.4), width: 1)
                : null,
            boxShadow: widget.isSelected
                ? [
                    BoxShadow(
                      color: widget.primary.withOpacity(0.35),
                      blurRadius: 16,
                      spreadRadius: 0,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                transitionBuilder: (child, anim) =>
                    ScaleTransition(scale: anim, child: child),
                child: Icon(
                  widget.isSelected
                      ? widget.item.activeIcon
                      : widget.item.icon,
                  key: ValueKey(widget.isSelected),
                  color: widget.isSelected ? widget.accent : Colors.white30,
                  size: 22,
                ),
              ),
              AnimatedSize(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                child: widget.isSelected
                    ? Row(
                        children: [
                          const SizedBox(width: 7),
                          Text(
                            widget.item.label,
                            style: TextStyle(
                              color: widget.accent,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.4,
                            ),
                          ),
                        ],
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  const _NavItem(this.icon, this.activeIcon, this.label);
}
