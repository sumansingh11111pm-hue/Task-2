import 'package:flutter/material.dart';
import '../models/task_model.dart';
import '../services/storage_service.dart';
import '../widgets/task_tile.dart';
import '../widgets/task_editor_dialog.dart';

const _primary = Color(0xFF6558F5);
const _bg = Color(0xFFF6F7FB);
const _ink = Color(0xFF20223A);
const _muted = Color(0xFF8588A3);

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final StorageService _storage = StorageService();

  List<TodoTask> _tasks = [];
  bool _isLoading = true;
  String _selectedFilter = 'All';

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  // Load saved tasks
  Future<void> _loadTasks() async {
    try {
      final loaded = await _storage.loadTasks();

      if (!mounted) return;

      setState(() {
        _tasks = loaded;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() => _isLoading = false);
      _message('Tasks load nahi ho sake.');
    }
  }

  // Save tasks to local storage
  Future<void> _saveTasks() async {
    try {
      await _storage.saveTasks(_tasks);
    } catch (_) {
      if (mounted) {
        _message('Tasks save nahi ho sake.');
      }
    }
  }

  // Show snackbar message
  void _message(String text) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(text),
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      );
  }

  // Add or edit task
  Future<void> _editTask({TodoTask? task}) async {
    final title = await showDialog<String>(
      context: context,
      builder: (_) => TaskEditorDialog(initialTitle: task?.title),
    );

    if (!mounted || title == null || title.trim().isEmpty) {
      return;
    }

    setState(() {
      if (task == null) {
        _tasks.insert(
          0,
          TodoTask(
            id: DateTime.now().microsecondsSinceEpoch.toString(),
            title: title.trim(),
          ),
        );

        _selectedFilter = 'All';
      } else {
        task.title = title.trim();
      }
    });

    await _saveTasks();

    if (mounted) {
      _message(
        task == null ? 'Task added successfully' : 'Task updated successfully',
      );
    }
  }

  // Mark task complete or pending
  Future<void> _toggle(TodoTask task, bool? value) async {
    setState(() {
      task.isCompleted = value ?? false;
    });

    await _saveTasks();
  }

  // Delete task with undo option
  Future<void> _delete(TodoTask task) async {
    final index = _tasks.indexOf(task);

    if (index < 0) return;

    setState(() {
      _tasks.remove(task);
    });

    await _saveTasks();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Task deleted'),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        action: SnackBarAction(
          label: 'UNDO',
          onPressed: () async {
            if (!mounted) return;

            setState(() {
              if (!_tasks.any((e) => e.id == task.id)) {
                final insertIndex = index.clamp(0, _tasks.length).toInt();

                _tasks.insert(insertIndex, task);
              }
            });

            await _saveTasks();
          },
        ),
      ),
    );
  }

  // Confirm before deleting
  Future<void> _confirmDelete(TodoTask task) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        icon: const Icon(
          Icons.delete_outline_rounded,
          color: Color(0xFFE34D59),
          size: 34,
        ),
        title: const Text(
          'Delete task?',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        content: Text('“${task.title}” will be removed from your list.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFE34D59),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (result == true) {
      await _delete(task);
    }
  }

  // Filter tasks
  List<TodoTask> get _filteredTasks {
    if (_selectedFilter == 'Pending') {
      return _tasks.where((t) => !t.isCompleted).toList();
    }

    if (_selectedFilter == 'Completed') {
      return _tasks.where((t) => t.isCompleted).toList();
    }

    return _tasks;
  }

  int get _done => _tasks.where((t) => t.isCompleted).length;

  int get _pending => _tasks.length - _done;

  @override
  Widget build(BuildContext context) {
    final progress = _tasks.isEmpty ? 0.0 : _done / _tasks.length;

    return Scaffold(
      backgroundColor: _bg,

      appBar: AppBar(
        backgroundColor: _bg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        titleSpacing: 20,
        title: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: _primary,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: _primary.withValues(alpha: .22),
                    blurRadius: 14,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: const Icon(
                Icons.check_rounded,
                color: Colors.white,
                size: 27,
              ),
            ),
            const SizedBox(width: 12),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'TaskFlow',
                  style: TextStyle(
                    color: _ink,
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  'Your day, organized',
                  style: TextStyle(color: _muted, fontSize: 11),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: _loadTasks,
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh_rounded, color: _ink),
          ),
          const SizedBox(width: 8),
        ],
      ),

      // Responsive scrollable body
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: _primary))
          : SafeArea(
              child: CustomScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                slivers: [
                  // Summary card
                  SliverToBoxAdapter(
                    child: Container(
                      width: double.infinity,
                      margin: const EdgeInsets.fromLTRB(16, 10, 16, 22),
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color(0xFF6D5DF6),
                            Color(0xFF8D72F8),
                            Color(0xFFB09AFB),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: [
                          BoxShadow(
                            color: _primary.withValues(alpha: .22),
                            blurRadius: 24,
                            offset: const Offset(0, 12),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Good things take focus ✨',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 19,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    SizedBox(height: 6),
                                    Text(
                                      'You’re making progress. Keep it up!',
                                      style: TextStyle(
                                        color: Colors.white70,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: .18),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: const Icon(
                                  Icons.auto_awesome_rounded,
                                  color: Colors.white,
                                  size: 25,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 22),

                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value: progress,
                              minHeight: 7,
                              backgroundColor: Colors.white.withValues(
                                alpha: .25,
                              ),
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          ),

                          const SizedBox(height: 8),

                          Text(
                            '${(progress * 100).round()}% completed',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),

                          const SizedBox(height: 20),

                          Row(
                            children: [
                              _stat(
                                'Total tasks',
                                _tasks.length,
                                Icons.list_alt_rounded,
                              ),
                              _divider(),
                              _stat(
                                'Pending',
                                _pending,
                                Icons.schedule_rounded,
                              ),
                              _divider(),
                              _stat(
                                'Done',
                                _done,
                                Icons.check_circle_outline_rounded,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Tasks heading
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(20, 0, 20, 12),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              'My tasks',
                              style: TextStyle(
                                color: _ink,
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          Icon(Icons.tune_rounded, size: 18, color: _muted),
                          SizedBox(width: 6),
                          Text(
                            'Manage',
                            style: TextStyle(
                              color: _muted,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Horizontal filter chips
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: 46,
                      child: ListView(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        scrollDirection: Axis.horizontal,
                        children: [
                          _filterChip(
                            'All',
                            _tasks.length,
                            Icons.grid_view_rounded,
                          ),
                          const SizedBox(width: 8),
                          _filterChip(
                            'Pending',
                            _pending,
                            Icons.schedule_rounded,
                          ),
                          const SizedBox(width: 8),
                          _filterChip(
                            'Completed',
                            _done,
                            Icons.check_circle_outline_rounded,
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SliverToBoxAdapter(child: SizedBox(height: 12)),

                  // Empty state or task list
                  if (_filteredTasks.isEmpty)
                    SliverToBoxAdapter(child: _emptyState())
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate((context, i) {
                          final task = _filteredTasks[i];

                          return TaskTile(
                            key: ValueKey(task.id),
                            task: task,
                            onToggle: (v) => _toggle(task, v),
                            onEdit: () => _editTask(task: task),
                            onDelete: () => _confirmDelete(task),
                          );
                        }, childCount: _filteredTasks.length),
                      ),
                    ),
                ],
              ),
            ),

      // Fixed add task button
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _editTask(),
        backgroundColor: _primary,
        foregroundColor: Colors.white,
        elevation: 5,
        icon: const Icon(Icons.add_rounded, size: 25),
        label: const Text(
          'Add task',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }

  // Summary statistics
  Widget _stat(String label, int count, IconData icon) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.white, size: 20),
          const SizedBox(height: 7),
          Text(
            '$count',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.white70, fontSize: 10),
          ),
        ],
      ),
    );
  }

  Widget _divider() {
    return Container(
      width: 1,
      height: 42,
      margin: const EdgeInsets.symmetric(horizontal: 10),
      color: Colors.white.withValues(alpha: .25),
    );
  }

  // Filter chip
  Widget _filterChip(String label, int count, IconData icon) {
    final selected = _selectedFilter == label;

    return ChoiceChip(
      selected: selected,
      showCheckmark: false,
      onSelected: (_) {
        setState(() {
          _selectedFilter = label;
        });
      },
      avatar: Icon(icon, size: 16, color: selected ? Colors.white : _muted),
      label: Text('$label  $count'),
      labelStyle: TextStyle(
        color: selected ? Colors.white : _ink,
        fontSize: 12,
        fontWeight: FontWeight.w700,
      ),
      backgroundColor: Colors.white,
      selectedColor: _primary,
      side: BorderSide(color: selected ? _primary : const Color(0xFFE9EAF2)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    );
  }

  // Responsive empty state
  Widget _emptyState() {
    final title = _selectedFilter == 'Pending'
        ? 'All caught up!'
        : _selectedFilter == 'Completed'
        ? 'Nothing completed yet'
        : 'Your task list is empty';

    final subtitle = _selectedFilter == 'Pending'
        ? 'You don’t have any pending tasks.'
        : _selectedFilter == 'Completed'
        ? 'Complete a task and it will appear here.'
        : 'Add a task and make today more productive.';

    return Padding(
      // Bottom space keeps content clear of the floating button.
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 120),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: const Color(0xFFECE9FF),
              borderRadius: BorderRadius.circular(30),
            ),
            child: const Icon(
              Icons.checklist_rounded,
              color: _primary,
              size: 52,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: _ink,
              fontSize: 19,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(color: _muted, fontSize: 13, height: 1.5),
          ),
          const SizedBox(height: 18),
          OutlinedButton.icon(
            onPressed: () => _editTask(),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Create a task'),
            style: OutlinedButton.styleFrom(
              foregroundColor: _primary,
              side: const BorderSide(color: _primary),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
