import 'package:flutter/material.dart';

import 'models/task_item.dart';
import 'screens/add_task_page.dart';
import 'screens/dashboard_page.dart';
import 'screens/login_page.dart';
import 'screens/task_list_page.dart';
import 'theme.dart';

void main() => runApp(const TaskmateApp());

class TaskmateApp extends StatelessWidget {
  const TaskmateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Taskmate — Manajemen Tugas Anda',
      debugShowCheckedModeBanner: false,
      theme: TaskmateTheme.light,
      home: const TaskmateShell(),
    );
  }
}

class TaskmateShell extends StatefulWidget {
  const TaskmateShell({super.key});

  @override
  State<TaskmateShell> createState() => _TaskmateShellState();
}

class _TaskmateShellState extends State<TaskmateShell> {
  int _page = -1;
  int _nextId = 3;
  final List<TaskItem> _tasks = [
    TaskItem(
      id: 1,
      title: 'Menyelesaikan tugas',
      description: 'Tugas kuliah hari ini',
      dateLabel: 'Hari ini',
      priority: TaskPriority.high,
    ),
    TaskItem(
      id: 2,
      title: 'Membaca materi',
      description: 'Lanjutkan materi pembelajaran',
      dateLabel: 'Kemarin',
      priority: TaskPriority.low,
      isDone: true,
    ),
  ];

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          backgroundColor: TaskmateTheme.ink,
          duration: const Duration(seconds: 2),
        ),
      );
  }

  void _toggleTask(int id) {
    setState(() {
      final index = _tasks.indexWhere((task) => task.id == id);
      if (index != -1) _tasks[index].isDone = !_tasks[index].isDone;
    });
    final task = _tasks.firstWhere((item) => item.id == id);
    _showMessage(task.isDone ? 'Tugas ditandai selesai' : 'Tugas dikembalikan');
  }

  void _addTask({
    required String title,
    required String description,
    required DateTime? date,
    required TaskPriority priority,
  }) {
    setState(() {
      _tasks.insert(
        0,
        TaskItem(
          id: _nextId++,
          title: title,
          description: description,
          dateLabel: date == null ? '' : _formatDate(date),
          priority: priority,
        ),
      );
      _page = 1;
    });
    _showMessage('Tugas berhasil disimpan');
  }

  String _formatDate(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';

  @override
  Widget build(BuildContext context) {
    if (_page == -1) {
      return LoginPage(
        onLogin: () => setState(() => _page = 0),
        onMessage: _showMessage,
      );
    }

    switch (_page) {
      case 0:
        return DashboardPage(
          tasks: _tasks,
          onNavigate: (page) => setState(() => _page = page),
          onToggleTask: _toggleTask,
        );
      case 1:
        return TaskListPage(
          tasks: _tasks,
          onNavigate: (page) => setState(() => _page = page),
          onToggleTask: _toggleTask,
        );
      default:
        return AddTaskPage(
          onNavigate: (page) => setState(() => _page = page),
          onSave: _addTask,
        );
    }
  }
}
