import 'package:flutter/material.dart';

import '../models/task_item.dart';
import '../theme.dart';
import '../widgets/taskmate_widgets.dart';

enum _TaskFilter { all, pending, done }

class TaskListPage extends StatefulWidget {
  const TaskListPage({super.key, required this.tasks, required this.onNavigate, required this.onToggleTask});

  final List<TaskItem> tasks;
  final ValueChanged<int> onNavigate;
  final ValueChanged<int> onToggleTask;

  @override
  State<TaskListPage> createState() => _TaskListPageState();
}

class _TaskListPageState extends State<TaskListPage> {
  _TaskFilter _filter = _TaskFilter.all;

  @override
  Widget build(BuildContext context) {
    final filtered = widget.tasks.where((task) {
      return switch (_filter) {
        _TaskFilter.all => true,
        _TaskFilter.pending => !task.isDone,
        _TaskFilter.done => task.isDone,
      };
    }).toList();

    return TaskmateScaffold(
      selectedPage: 1,
      onNavigate: widget.onNavigate,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(25, 11, 25, 0),
            child: TaskmatePageTitle(
              'Daftar Tugas',
              subtitle: 'Atur semua tugas Anda',
              trailing: IconButton.filledTonal(
                onPressed: () => widget.onNavigate(2),
                style: IconButton.styleFrom(backgroundColor: const Color(0xFFF3F8F8), foregroundColor: TaskmateTheme.tealDark),
                icon: const Icon(Icons.add, size: 21),
                tooltip: 'Tambah tugas',
              ),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(25, 24, 25, 18),
            child: Row(
              children: [
                _FilterChip(label: 'Semua', selected: _filter == _TaskFilter.all, onTap: () => setState(() => _filter = _TaskFilter.all)),
                const SizedBox(width: 7),
                _FilterChip(label: 'Belum Selesai', selected: _filter == _TaskFilter.pending, onTap: () => setState(() => _filter = _TaskFilter.pending)),
                const SizedBox(width: 7),
                _FilterChip(label: 'Selesai', selected: _filter == _TaskFilter.done, onTap: () => setState(() => _filter = _TaskFilter.done)),
              ],
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? const Center(child: Text('Tidak ada tugas pada kategori ini.', style: TextStyle(fontSize: 12, color: TaskmateTheme.muted)))
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(25, 0, 25, 20),
                    itemCount: filtered.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 11),
                    itemBuilder: (context, index) {
                      final task = filtered[index];
                      return TaskmateTaskCard(task: task, onToggle: () => widget.onToggleTask(task.id));
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(99),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? TaskmateTheme.teal : Colors.white,
            border: Border.all(color: selected ? TaskmateTheme.teal : const Color(0xFFE4E9EB)),
            borderRadius: BorderRadius.circular(99),
          ),
          child: Text(label, style: TextStyle(fontSize: 11, color: selected ? Colors.white : const Color(0xFF7F8991))),
        ),
      );
}
