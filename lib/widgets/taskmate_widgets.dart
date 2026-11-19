import 'package:flutter/material.dart';

import '../models/task_item.dart';
import '../theme.dart';

class TaskmateStatusBar extends StatelessWidget {
  const TaskmateStatusBar({super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(27, 6, 27, 0),
        child: SizedBox(
          height: 22,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('9:41', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF27313A))),
              Row(children: const [
                Icon(Icons.signal_cellular_alt, size: 15, color: Color(0xFF27313A)),
                SizedBox(width: 5),
                Icon(Icons.wifi, size: 14, color: Color(0xFF27313A)),
                SizedBox(width: 5),
                Icon(Icons.battery_full, size: 18, color: Color(0xFF27313A)),
              ]),
            ],
          ),
        ),
      );
}

class TaskmateScaffold extends StatelessWidget {
  const TaskmateScaffold({
    super.key,
    required this.selectedPage,
    required this.onNavigate,
    required this.child,
  });

  final int selectedPage;
  final ValueChanged<int> onNavigate;
  final Widget child;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              const TaskmateStatusBar(),
              Expanded(child: child),
              TaskmateBottomNav(selectedPage: selectedPage, onNavigate: onNavigate),
            ],
          ),
        ),
      );
}

class TaskmateBottomNav extends StatelessWidget {
  const TaskmateBottomNav({super.key, required this.selectedPage, required this.onNavigate});

  final int selectedPage;
  final ValueChanged<int> onNavigate;

  @override
  Widget build(BuildContext context) {
    const items = [
      (Icons.home_outlined, 'Beranda'),
      (Icons.format_list_bulleted, 'Tugas'),
      (Icons.add, 'Tambah'),
    ];
    return Container(
      decoration: const BoxDecoration(border: Border(top: BorderSide(color: Color(0xFFEDF0F1)))),
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 7),
      child: Row(
        children: [
          for (var index = 0; index < items.length; index++)
            Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () => onNavigate(index),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(items[index].$1, size: 21, color: selectedPage == index ? TaskmateTheme.teal : const Color(0xFFA1A8AE)),
                      const SizedBox(height: 3),
                      Text(items[index].$2, style: TextStyle(fontSize: 11, fontWeight: selectedPage == index ? FontWeight.w700 : FontWeight.w500, color: selectedPage == index ? TaskmateTheme.teal : const Color(0xFFA1A8AE))),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class TaskmateTaskCard extends StatelessWidget {
  const TaskmateTaskCard({super.key, required this.task, required this.onToggle, this.compact = false});

  final TaskItem task;
  final VoidCallback onToggle;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final tagColor = task.isDone
        ? TaskmateTheme.green
        : task.priority == TaskPriority.low
            ? const Color(0xFF39966B)
            : const Color(0xFFD47B61);
    final tagBackground = task.isDone
        ? const Color(0xFFEAF7F0)
        : task.priority == TaskPriority.low
            ? const Color(0xFFEEF8F2)
            : const Color(0xFFFFF1ED);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 11, vertical: compact ? 12 : 13),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE8ECEE)),
        borderRadius: BorderRadius.circular(11),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: onToggle,
            customBorder: const CircleBorder(),
            child: Container(
              width: 20,
              height: 20,
              margin: const EdgeInsets.only(top: 1),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: task.isDone ? TaskmateTheme.green : Colors.white,
                border: Border.all(color: task.isDone ? TaskmateTheme.green : const Color(0xFFE3A0A0), width: 1.5),
              ),
              child: task.isDone ? const Icon(Icons.check, size: 14, color: Colors.white) : null,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(task.title, style: TextStyle(fontSize: 13, height: 1.35, fontWeight: FontWeight.w700, color: task.isDone ? const Color(0xFF9CA4AA) : TaskmateTheme.ink, decoration: task.isDone ? TextDecoration.lineThrough : null)),
                const SizedBox(height: 4),
                Text(task.supportingText, style: const TextStyle(fontSize: 10, color: Color(0xFF8B949C))),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
            decoration: BoxDecoration(color: tagBackground, borderRadius: BorderRadius.circular(99)),
            child: Text(task.isDone ? 'Selesai' : task.priority.label, style: TextStyle(fontSize: 9, color: tagColor)),
          ),
        ],
      ),
    );
  }
}

class TaskmatePageTitle extends StatelessWidget {
  const TaskmatePageTitle(this.title, {super.key, this.subtitle, this.trailing});

  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w800, letterSpacing: -0.7, color: TaskmateTheme.ink)),
                if (subtitle != null) ...[
                  const SizedBox(height: 5),
                  Text(subtitle!, style: const TextStyle(fontSize: 12, color: TaskmateTheme.muted)),
                ],
              ],
            ),
          ),
          ?trailing,
        ],
      );
}

class TaskmatePrimaryButton extends StatelessWidget {
  const TaskmatePrimaryButton({super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        height: 48,
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: TaskmateTheme.teal,
            foregroundColor: Colors.white,
            elevation: 3,
            shadowColor: TaskmateTheme.teal.withValues(alpha: .18),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
          ),
          child: Text(label),
        ),
      );
}
