import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/task_provider.dart';
import '../../models/task_model.dart';
import '../../utils/constants.dart';

class TaskScreen extends StatefulWidget {
  const TaskScreen({super.key});

  @override
  State<TaskScreen> createState() => _TaskScreenState();
}

class _TaskScreenState extends State<TaskScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _selectedFilter = 'All';

  static const Color _primary = Color(0xFF5B6EF5);
  static const Color _bg      = Color(0xFF0B0C14);
  static const Color _card    = Color(0xFF161720);
  static const Color _border  = Color(0xFF1E2030);
  static const Color _textPrimary   = Color(0xFFEEEFF5);
  static const Color _textSecondary = Color(0xFF7C7F96);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      floatingActionButton: _buildFAB(context),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildHeader(),
            _buildTabBar(),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildTaskList(TaskFilter.all),
                  _buildTaskList(TaskFilter.pending),
                  _buildTaskList(TaskFilter.completed),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Tasks',
                style: TextStyle(
                  color: _textPrimary,
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.5,
                ),
              ),
              Consumer<TaskProvider>(
                builder: (_, tp, __) => Text(
                  '${tp.pendingTasks.length} pending · ${tp.completedTasks.length} done',
                  style: const TextStyle(color: _textSecondary, fontSize: 12),
                ),
              ),
            ],
          ),
          const Spacer(),
          _FilterButton(
            selected: _selectedFilter,
            onSelected: (v) => setState(() => _selectedFilter = v),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 4, 20, 12),
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _border),
      ),
      child: TabBar(
        controller: _tabController,
        indicator: BoxDecoration(
          borderRadius: BorderRadius.circular(9),
          color: _primary,
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
        labelColor: Colors.white,
        unselectedLabelColor: _textSecondary,
        labelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
        unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w400, fontSize: 13),
        tabs: const [
          Tab(text: 'All'),
          Tab(text: 'Pending'),
          Tab(text: 'Done'),
        ],
      ),
    );
  }

  Widget _buildTaskList(TaskFilter filter) {
    return Consumer<TaskProvider>(
      builder: (context, taskProvider, _) {
        List<TaskModel> tasks;
        switch (filter) {
          case TaskFilter.pending:
            tasks = taskProvider.pendingTasks;
            break;
          case TaskFilter.completed:
            tasks = taskProvider.completedTasks;
            break;
          case TaskFilter.all:
            tasks = taskProvider.tasks;
        }

        if (_selectedFilter != 'All') {
          tasks = tasks.where((t) => t.category == _selectedFilter).toList();
        }

        if (tasks.isEmpty) return _buildEmptyState(filter);

        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 120),
          itemCount: tasks.length,
          itemBuilder: (context, index) {
            final task = tasks[index];
            return _TaskCard(
              key: ValueKey(task.id),
              task: task,
              onToggle: () => taskProvider.toggleTaskCompletion(task.id),
              onOptions: () => _showTaskOptions(context, task, taskProvider),
            );
          },
        );
      },
    );
  }

  Widget _buildEmptyState(TaskFilter filter) {
    final data = {
      TaskFilter.all:       {'icon': Icons.inbox_outlined,         'title': 'No tasks yet',        'sub': 'Tap + to create your first task'},
      TaskFilter.pending:   {'icon': Icons.check_circle_outline,   'title': 'All caught up!',      'sub': 'No pending tasks right now'},
      TaskFilter.completed: {'icon': Icons.task_alt_outlined,      'title': 'Nothing done yet',    'sub': 'Complete tasks to see them here'},
    }[filter]!;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: _card,
              border: Border.all(color: _border),
            ),
            child: Icon(data['icon'] as IconData, size: 32, color: _textSecondary),
          ),
          const SizedBox(height: 16),
          Text(data['title'] as String,
              style: const TextStyle(color: _textPrimary, fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Text(data['sub'] as String,
              style: const TextStyle(color: _textSecondary, fontSize: 13)),
        ],
      ),
    );
  }

  Widget _buildFAB(BuildContext context) {
    return GestureDetector(
      onTap: () => _showAddTaskSheet(context),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          color: _primary,
          boxShadow: [
            BoxShadow(color: _primary.withOpacity(0.4), blurRadius: 16, offset: const Offset(0, 6)),
          ],
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.add_rounded, color: Colors.white, size: 20),
            SizedBox(width: 7),
            Text('New Task',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 14)),
          ],
        ),
      ),
    );
  }

  void _showAddTaskSheet(BuildContext context, {TaskModel? editing}) {
    final taskProvider = Provider.of<TaskProvider>(context, listen: false);
    final titleCtrl = TextEditingController(text: editing?.title ?? '');
    final descCtrl  = TextEditingController(text: editing?.description ?? '');
    String selectedCategory = editing?.category ?? AppConstants.taskCategories[0];
    int    selectedPriority = editing?.priority  ?? 2;
    DateTime? selectedDate   = editing?.dueDate;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => AnimatedPadding(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: Container(
            decoration: const BoxDecoration(
              color: Color(0xFF12122A),
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Handle
                Center(
                  child: Container(
                    width: 36, height: 4,
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  editing == null ? 'New Task' : 'Edit Task',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 16),

                // Title
                _SheetField(controller: titleCtrl, hint: 'Task title', icon: Icons.title_rounded, autofocus: editing == null),
                const SizedBox(height: 10),

                // Description
                _SheetField(controller: descCtrl, hint: 'Description (optional)', icon: Icons.notes_rounded, maxLines: 2),
                const SizedBox(height: 10),

                // Category + Priority row
                Row(
                  children: [
                    Expanded(
                      child: _SheetDropdown<String>(
                        value: selectedCategory,
                        items: AppConstants.taskCategories,
                        label: (v) => v,
                        icon: Icons.label_outline_rounded,
                        hint: 'Category',
                        onChanged: (v) => setSheet(() => selectedCategory = v!),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _SheetDropdown<int>(
                        value: selectedPriority,
                        items: const [1, 2, 3],
                        label: (v) => v == 1 ? 'Low' : v == 2 ? 'Medium' : 'High',
                        icon: Icons.flag_outlined,
                        hint: 'Priority',
                        onChanged: (v) => setSheet(() => selectedPriority = v!),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Due date picker
                GestureDetector(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: ctx,
                      initialDate: selectedDate ?? DateTime.now(),
                      firstDate: DateTime.now().subtract(const Duration(days: 1)),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                      builder: (context, child) => Theme(
                        data: ThemeData.dark().copyWith(
                          colorScheme: const ColorScheme.dark(primary: Color(0xFF5B6EF5)),
                        ),
                        child: child!,
                      ),
                    );
                    if (picked != null) setSheet(() => selectedDate = picked);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white.withOpacity(0.1)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_today_rounded, color: Color(0xFF5B6EF5), size: 16),
                        const SizedBox(width: 10),
                        Text(
                          selectedDate == null
                              ? 'Set due date (optional)'
                              : 'Due: ${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}',
                          style: TextStyle(
                            color: selectedDate == null ? Colors.white38 : Colors.white70,
                            fontSize: 13,
                          ),
                        ),
                        const Spacer(),
                        if (selectedDate != null)
                          GestureDetector(
                            onTap: () => setSheet(() => selectedDate = null),
                            child: const Icon(Icons.close_rounded, color: Colors.white30, size: 16),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Save button
                SizedBox(
                  width: double.infinity,
                  child: GestureDetector(
                    onTap: () {
                      final title = titleCtrl.text.trim();
                      if (title.isEmpty) return;
                      final desc = descCtrl.text.trim();
                      if (editing == null) {
                        taskProvider.addTask(TaskModel(
                          title: title,
                          description: desc.isEmpty ? null : desc,
                          category: selectedCategory,
                          priority: selectedPriority,
                          dueDate: selectedDate,
                        ));
                      } else {
                        taskProvider.updateTask(editing.copyWith(
                          title: title,
                          description: desc.isEmpty ? null : desc,
                          category: selectedCategory,
                          priority: selectedPriority,
                          dueDate: selectedDate,
                        ));
                      }
                      Navigator.pop(ctx);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        color: _primary,
                        boxShadow: [
                          BoxShadow(color: _primary.withOpacity(0.35), blurRadius: 14, offset: const Offset(0, 5)),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          editing == null ? 'Create Task' : 'Save Changes',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showTaskOptions(BuildContext context, TaskModel task, TaskProvider taskProvider) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: Color(0xFF12122A),
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                width: 36, height: 4,
                decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 16),
            // Task title preview
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Text(
                task.title,
                style: const TextStyle(color: Colors.white70, fontSize: 13),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            _OptionTile(
              icon: task.isCompleted ? Icons.replay_rounded : Icons.check_circle_outline_rounded,
              label: task.isCompleted ? 'Mark as Pending' : 'Mark as Completed',
              color: const Color(0xFF14B8A6),
              onTap: () {
                taskProvider.toggleTaskCompletion(task.id);
                Navigator.pop(ctx);
              },
            ),
            const SizedBox(height: 8),
            _OptionTile(
              icon: Icons.edit_outlined,
              label: 'Edit Task',
              color: const Color(0xFF5B6EF5),
              onTap: () {
                Navigator.pop(ctx);
                _showAddTaskSheet(context, editing: task);
              },
            ),
            const SizedBox(height: 8),
            _OptionTile(
              icon: Icons.delete_outline_rounded,
              label: 'Delete Task',
              color: const Color(0xFFF43F5E),
              onTap: () {
                taskProvider.deleteTask(task.id);
                Navigator.pop(ctx);
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ── Task Card ─────────────────────────────────────────────────────────────────
class _TaskCard extends StatelessWidget {
  final TaskModel task;
  final VoidCallback onToggle;
  final VoidCallback onOptions;

  static const Color _primary = Color(0xFF5B6EF5);

  const _TaskCard({super.key, required this.task, required this.onToggle, required this.onOptions});

  Color get _priorityColor {
    switch (task.priority) {
      case 1: return const Color(0xFF14B8A6);
      case 2: return const Color(0xFFF59E0B);
      case 3: return const Color(0xFFF43F5E);
      default: return Colors.grey;
    }
  }

  String get _priorityLabel {
    switch (task.priority) {
      case 1: return 'Low';
      case 2: return 'Med';
      case 3: return 'High';
      default: return '';
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final d = DateTime(date.year, date.month, date.day);
    if (d == today) return 'Today';
    if (d == today.add(const Duration(days: 1))) return 'Tomorrow';
    if (d.isBefore(today)) return 'Overdue';
    return '${date.day}/${date.month}';
  }

  bool get _isOverdue {
    if (task.dueDate == null || task.isCompleted) return false;
    return task.dueDate!.isBefore(DateTime.now());
  }

  @override
  Widget build(BuildContext context) {
    final pc = _priorityColor;
    final overdue = _isOverdue;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF161720),
        borderRadius: BorderRadius.circular(14),
        border: Border(
          left: BorderSide(
            color: task.isCompleted ? const Color(0xFF1E2030) : pc,
            width: 3,
          ),
          top: BorderSide(color: const Color(0xFF1E2030)),
          right: BorderSide(color: const Color(0xFF1E2030)),
          bottom: BorderSide(color: const Color(0xFF1E2030)),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Checkbox
            GestureDetector(
              onTap: onToggle,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 22,
                height: 22,
                margin: const EdgeInsets.only(top: 1),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6),
                  color: task.isCompleted ? _primary : Colors.transparent,
                  border: Border.all(
                    color: task.isCompleted ? _primary : const Color(0xFF3E4155),
                    width: 1.5,
                  ),
                ),
                child: task.isCompleted
                    ? const Icon(Icons.check_rounded, color: Colors.white, size: 13)
                    : null,
              ),
            ),
            const SizedBox(width: 12),

            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.title,
                    style: TextStyle(
                      color: task.isCompleted
                          ? const Color(0xFF3E4155)
                          : const Color(0xFFEEEFF5),
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      decoration: task.isCompleted ? TextDecoration.lineThrough : null,
                      decorationColor: const Color(0xFF3E4155),
                    ),
                  ),
                  if (task.description != null && task.description!.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      task.description!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Color(0xFF7C7F96), fontSize: 12),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      // Category chip
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(5),
                          color: const Color(0xFF1E2030),
                        ),
                        child: Text(
                          task.category,
                          style: const TextStyle(color: Color(0xFF7C7F96), fontSize: 10, fontWeight: FontWeight.w500),
                        ),
                      ),
                      // Due date
                      if (task.dueDate != null) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(5),
                            color: overdue
                                ? const Color(0xFFF43F5E).withOpacity(0.12)
                                : const Color(0xFF1E2030),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.schedule_rounded,
                                size: 10,
                                color: overdue ? const Color(0xFFF43F5E) : const Color(0xFF7C7F96),
                              ),
                              const SizedBox(width: 3),
                              Text(
                                _formatDate(task.dueDate!),
                                style: TextStyle(
                                  color: overdue ? const Color(0xFFF43F5E) : const Color(0xFF7C7F96),
                                  fontSize: 10,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),

            // Right side: priority + options
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(5),
                    color: pc.withOpacity(0.12),
                  ),
                  child: Text(
                    _priorityLabel,
                    style: TextStyle(color: pc, fontSize: 10, fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(height: 10),
                GestureDetector(
                  onTap: onOptions,
                  child: const Padding(
                    padding: EdgeInsets.all(2),
                    child: Icon(Icons.more_horiz_rounded, color: Color(0xFF3E4155), size: 18),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ── Filter button ──────────────────────────────────────────────────────────────
class _FilterButton extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onSelected;
  const _FilterButton({required this.selected, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      color: const Color(0xFF161720),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFF1E2030)),
      ),
      onSelected: onSelected,
      itemBuilder: (ctx) => [
        const PopupMenuItem(
          value: 'All',
          child: Text('All Categories', style: TextStyle(color: Color(0xFFEEEFF5), fontSize: 13)),
        ),
        ...AppConstants.taskCategories.map((c) => PopupMenuItem(
              value: c,
              child: Text(c, style: const TextStyle(color: Color(0xFF7C7F96), fontSize: 13)),
            )),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: const Color(0xFF161720),
          border: Border.all(color: const Color(0xFF1E2030)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.tune_rounded, color: Color(0xFF7C7F96), size: 15),
            const SizedBox(width: 6),
            Text(
              selected,
              style: const TextStyle(color: Color(0xFF7C7F96), fontSize: 12, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Sheet input field ─────────────────────────────────────────────────────────
class _SheetField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final int maxLines;
  final bool autofocus;

  const _SheetField({
    required this.controller,
    required this.hint,
    required this.icon,
    this.maxLines = 1,
    this.autofocus = false,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      autofocus: autofocus,
      style: const TextStyle(color: Colors.white, fontSize: 14),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Color(0xFF3E4155), fontSize: 14),
        prefixIcon: Icon(icon, color: const Color(0xFF5B6EF5), size: 18),
        filled: true,
        fillColor: Colors.white.withOpacity(0.04),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF1E2030)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF5B6EF5), width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
    );
  }
}

// ── Sheet dropdown ────────────────────────────────────────────────────────────
class _SheetDropdown<T> extends StatelessWidget {
  final T value;
  final List<T> items;
  final String Function(T) label;
  final IconData icon;
  final String hint;
  final ValueChanged<T?> onChanged;

  const _SheetDropdown({
    required this.value,
    required this.items,
    required this.label,
    required this.icon,
    required this.hint,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<T>(
      value: value,
      dropdownColor: const Color(0xFF161720),
      style: const TextStyle(color: Colors.white, fontSize: 13),
      icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFF3E4155), size: 18),
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: const Color(0xFF5B6EF5), size: 16),
        filled: true,
        fillColor: Colors.white.withOpacity(0.04),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF1E2030)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF5B6EF5)),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      ),
      items: items.map((v) => DropdownMenuItem<T>(
            value: v,
            child: Text(label(v), style: const TextStyle(color: Color(0xFFEEEFF5), fontSize: 13)),
          )).toList(),
      onChanged: onChanged,
    );
  }
}

// ── Option tile ───────────────────────────────────────────────────────────────
class _OptionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _OptionTile({
    required this.icon, required this.label,
    required this.color, required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: color.withOpacity(0.07),
          border: Border.all(color: color.withOpacity(0.15)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(width: 14),
            Text(label,
                style: TextStyle(color: color, fontSize: 14, fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }
}

enum TaskFilter { all, pending, completed }
