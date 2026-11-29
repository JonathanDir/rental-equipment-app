import 'package:flutter/material.dart';

import '../models/task.dart';
import '../widgets/task_card.dart';
import '../widgets/progress_summary.dart';
import 'add_task_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<Task> _tasks = [...mockTasks];

  Future<void> _openAddTask() async {
    final task = await Navigator.of(context).push<Task>(
      MaterialPageRoute(builder: (_) => const AddTaskScreen()),
    );
    if (task != null && mounted) {
      setState(() => _tasks.insert(0, task));
    }
  }

  void _toggle(String id, bool value) => setState(() {
        final i = _tasks.indexWhere((t) => t.id == id);
        if (i != -1) _tasks[i] = _tasks[i].copyWith(completed: value);
      });

  // Hapus dengan konfirmasi — pola dialog async lewat Future<bool>.
  Future<void> _confirmDelete(Task task) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus tugas?'),
        content: Text('"${task.title}" akan dihapus permanen.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok == true) setState(() => _tasks.removeWhere((t) => t.id == task.id));
  }

  @override
  Widget build(BuildContext context) {
    final done = _tasks.where((t) => t.completed).length;
    return Scaffold(
      appBar: AppBar(title: const Text('StudyTracker — Custom Widgets')),
      body: Column(
        children: [
          ProgressSummary(done: done, total: _tasks.length),
          Expanded(
            child: ListView.builder(
              itemCount: _tasks.length,
              itemBuilder: (context, i) {
                final task = _tasks[i];
                return Dismissible(
                  key: ValueKey(task.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    padding: const EdgeInsets.only(right: 20),
                    alignment: Alignment.centerRight,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.error,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  confirmDismiss: (_) async {
                    await _confirmDelete(task);
                    return !_tasks.any((item) => item.id == task.id);
                  },
                  child: TaskCard(
                    task: task,
                    onToggle: (v) => _toggle(task.id, v),
                    onDelete: () => _confirmDelete(task),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddTask,
        icon: const Icon(Icons.add),
        label: const Text('Tambah tugas'),
      ),
    );
  }
}
