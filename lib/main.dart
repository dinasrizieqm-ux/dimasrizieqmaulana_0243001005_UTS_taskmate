import 'package:flutter/material.dart';

import 'models/auth_user.dart';
import 'models/task_item.dart';
import 'screens/add_task_page.dart';
import 'screens/dashboard_page.dart';
import 'screens/login_page.dart';
import 'screens/task_list_page.dart';
import 'services/google_auth_service.dart';
import 'theme.dart';
import 'widgets/taskmate_widgets.dart';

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
  bool _checkingSession = true;
  bool _canRetrySession = false;
  String? _sessionMessage;
  AuthUser? _signedInUser;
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

  @override
  void initState() {
    super.initState();
    _restoreSession();
  }

  Future<void> _restoreSession() async {
    if (mounted) setState(() => _checkingSession = true);
    try {
      final user = await GoogleAuthService.instance.restoreSession();
      if (!mounted) return;
      setState(() {
        _signedInUser = user;
        _page = user == null ? -1 : 0;
        _sessionMessage = null;
        _canRetrySession = false;
        _checkingSession = false;
      });
    } on AuthServiceException catch (error) {
      if (!mounted) return;
      setState(() {
        _signedInUser = null;
        _page = -1;
        _sessionMessage =
            error.code == 'REFRESH_TOKEN_INVALID' ||
                error.code == 'UNAUTHENTICATED'
            ? 'Sesi berakhir. Silakan login kembali.'
            : error.message;
        _canRetrySession = error.code != 'REFRESH_OUTCOME_UNKNOWN';
        _checkingSession = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _signedInUser = null;
        _page = -1;
        _sessionMessage = 'Sesi belum dapat dipulihkan. Periksa koneksi lalu coba lagi; token tersimpan tetap dipertahankan.';
        _canRetrySession = false;
        _checkingSession = false;
      });
    }
  }

  void _completeLogin() {
    setState(() {
      _signedInUser = GoogleAuthService.instance.currentUser;
      _sessionMessage = null;
      _page = 0;
    });
  }

  Future<void> _logout() async {
    final serverSessionRevoked = await GoogleAuthService.instance.logout();
    if (!mounted) return;
    setState(() {
      _signedInUser = null;
      _sessionMessage = null;
      _page = -1;
    });
    _showMessage(
      serverSessionRevoked ? 'Anda berhasil keluar.' : 'Anda keluar dari aplikasi. Sesi server belum terkonfirmasi dicabut.',
    );
  }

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
    if (_checkingSession) return const _SessionLoadingPage();

    if (_page == -1) {
      return LoginPage(
        onLogin: _completeLogin,
        onMessage: _showMessage,
        sessionMessage: _sessionMessage,
        onRetrySession: _canRetrySession ? _restoreSession : null,
      );
    }

    switch (_page) {
      case 0:
        return DashboardPage(
          tasks: _tasks,
          userName: _signedInUser?.displayName ?? 'Dimas',
          userEmail: _signedInUser?.email,
          userPictureUrl: _signedInUser?.pictureUrl,
          onNavigate: (page) => setState(() => _page = page),
          onToggleTask: _toggleTask,
          onLogout: _logout,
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

class _SessionLoadingPage extends StatelessWidget {
  const _SessionLoadingPage();

  @override
  Widget build(BuildContext context) => const Scaffold(
    body: SafeArea(
      child: Column(
        children: [
          TaskmateStatusBar(),
          Expanded(
            child: Center(
              child: CircularProgressIndicator(color: TaskmateTheme.teal),
            ),
          ),
        ],
      ),
    ),
  );
}
