import 'package:flutter/material.dart';

import '../models/task_item.dart';
import '../theme.dart';
import '../widgets/taskmate_widgets.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({
    super.key,
    required this.tasks,
    required this.userName,
    required this.userEmail,
    required this.userPictureUrl,
    required this.onNavigate,
    required this.onToggleTask,
    required this.onLogout,
  });

  final List<TaskItem> tasks;
  final String userName;
  final String? userEmail;
  final String? userPictureUrl;
  final ValueChanged<int> onNavigate;
  final ValueChanged<int> onToggleTask;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final pending = tasks.where((task) => !task.isDone).length;
    final done = tasks.length - pending;
    return TaskmateScaffold(
      selectedPage: 0,
      onNavigate: onNavigate,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(25, 11, 25, 22),
        children: [
          TaskmatePageTitle(
            'Taskmate',
            trailing: PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'logout') onLogout();
              },
              itemBuilder: (context) => [
                PopupMenuItem<String>(
                  enabled: false,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        userName,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      if (userEmail?.isNotEmpty == true)
                        Text(
                          userEmail!,
                          style: const TextStyle(fontSize: 12),
                        ),
                    ],
                  ),
                ),
                const PopupMenuDivider(),
                const PopupMenuItem(value: 'logout', child: Text('Keluar')),
              ],
              tooltip: 'Profil $userName',
              child: Container(
                width: 39,
                height: 39,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFDDD5),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0xFFF4D0CA),
                      blurRadius: 0,
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: userPictureUrl?.isNotEmpty == true
                    ? ClipOval(
                        child: Image.network(
                          userPictureUrl!,
                          width: 39,
                          height: 39,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              _avatarFallback(),
                        ),
                      )
                    : _avatarFallback(),
              ),
            ),
          ),
          const SizedBox(height: 27),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 18),
            decoration: BoxDecoration(
              color: TaskmateTheme.pink,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Halo ${userName.split(' ').first}!',
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w700,
                    color: TaskmateTheme.ink,
                  ),
                ),
                const SizedBox(height: 7),
                const Text(
                  'Yuk, selesaikan tugasmu hari ini.',
                  style: TextStyle(fontSize: 12, color: Color(0xFF8D7777)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 21),
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  value: '${tasks.length}',
                  label: 'Total Tugas',
                  color: TaskmateTheme.tealDark,
                ),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: _StatCard(
                  value: '$pending',
                  label: 'Belum Selesai',
                  color: const Color(0xFFE49A59),
                ),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: _StatCard(
                  value: '$done',
                  label: 'Selesai!',
                  color: TaskmateTheme.green,
                ),
              ),
            ],
          ),
          const SizedBox(height: 25),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Daftar Tugas',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: TaskmateTheme.ink,
                  ),
                ),
              ),
              TextButton(
                onPressed: () => onNavigate(1),
                style: TextButton.styleFrom(
                  foregroundColor: TaskmateTheme.tealDark,
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text(
                  'Lihat semua',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          if (tasks.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text(
                  'Belum ada tugas.',
                  style: TextStyle(color: TaskmateTheme.muted, fontSize: 12),
                ),
              ),
            )
          else
            ...tasks
                .take(2)
                .map(
                  (task) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: TaskmateTaskCard(
                      task: task,
                      onToggle: () => onToggleTask(task.id),
                      compact: true,
                    ),
                  ),
                ),
        ],
      ),
    );
  }

  Widget _avatarFallback() => Center(
    child: Text(
      userName.isEmpty ? 'D' : userName.characters.first.toUpperCase(),
      style: const TextStyle(
        color: Color(0xFF915C55),
        fontSize: 13,
        fontWeight: FontWeight.w800,
      ),
    ),
  );
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.value,
    required this.label,
    required this.color,
  });

  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: 76),
    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
    decoration: BoxDecoration(
      border: Border.all(color: TaskmateTheme.line),
      borderRadius: BorderRadius.circular(11),
    ),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 10, color: Color(0xFF7D8790)),
        ),
      ],
    ),
  );
}
