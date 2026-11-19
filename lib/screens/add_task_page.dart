import 'package:flutter/material.dart';

import '../models/task_item.dart';
import '../theme.dart';
import '../widgets/taskmate_widgets.dart';

typedef SaveTask = void Function({
  required String title,
  required String description,
  required DateTime? date,
  required TaskPriority priority,
});

class AddTaskPage extends StatefulWidget {
  const AddTaskPage({super.key, required this.onNavigate, required this.onSave});

  final ValueChanged<int> onNavigate;
  final SaveTask onSave;

  @override
  State<AddTaskPage> createState() => _AddTaskPageState();
}

class _AddTaskPageState extends State<AddTaskPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  DateTime? _date;
  TaskPriority _priority = TaskPriority.medium;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TaskmateScaffold(
        selectedPage: 2,
        onNavigate: widget.onNavigate,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(25, 11, 25, 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => widget.onNavigate(1),
                        style: IconButton.styleFrom(backgroundColor: const Color(0xFFF3F8F8), foregroundColor: TaskmateTheme.tealDark),
                        icon: const Icon(Icons.chevron_left, size: 23),
                        tooltip: 'Kembali',
                      ),
                      const SizedBox(width: 8),
                      const Text('Tambah Tugas', style: TextStyle(fontSize: 23, letterSpacing: -0.65, fontWeight: FontWeight.w700, color: TaskmateTheme.ink)),
                    ],
                  ),
                  const SizedBox(height: 28),
                  Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _label('Nama Tugas'),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _titleController,
                          maxLength: 80,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(hintText: 'Contoh: Kerjakan tugas kuliah', counterText: ''),
                          validator: (value) => (value?.trim().isEmpty ?? true) ? 'Nama tugas wajib diisi' : null,
                        ),
                        const SizedBox(height: 17),
                        _label('Deskripsi'),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _descriptionController,
                          minLines: 3,
                          maxLines: 4,
                          textInputAction: TextInputAction.newline,
                          decoration: const InputDecoration(hintText: 'Tambahkan detail tugas', contentPadding: EdgeInsets.fromLTRB(14, 13, 14, 13)),
                        ),
                        const SizedBox(height: 17),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _label('Tanggal'),
                                  const SizedBox(height: 8),
                                  SizedBox(
                                    height: 52,
                                    width: double.infinity,
                                    child: OutlinedButton.icon(
                                      onPressed: _pickDate,
                                      icon: const Icon(Icons.calendar_today_outlined, size: 17),
                                      label: Text(_date == null ? 'Pilih tanggal' : _dateLabel(_date!), overflow: TextOverflow.ellipsis),
                                      style: OutlinedButton.styleFrom(foregroundColor: TaskmateTheme.ink, side: const BorderSide(color: Color(0xFFE2E7E9)), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)), alignment: Alignment.centerLeft, textStyle: const TextStyle(fontSize: 12)),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _label('Prioritas'),
                                  const SizedBox(height: 8),
                                  DropdownButtonFormField<TaskPriority>(
                                    initialValue: _priority,
                                    decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 13)),
                                    items: TaskPriority.values.map((priority) => DropdownMenuItem(value: priority, child: Text(priority.label, style: const TextStyle(fontSize: 13)))).toList(),
                                    onChanged: (value) => setState(() => _priority = value ?? TaskPriority.medium),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 21),
                        TaskmatePrimaryButton(label: 'Simpan Tugas', onPressed: _submit),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

  Widget _label(String text) => Text(text, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF48535E)));

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 10),
      builder: (context, child) => Theme(data: Theme.of(context).copyWith(colorScheme: Theme.of(context).colorScheme.copyWith(primary: TaskmateTheme.teal)), child: child!),
    );
    if (picked != null) setState(() => _date = picked);
  }

  String _dateLabel(DateTime date) => '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    widget.onSave(
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      date: _date,
      priority: _priority,
    );
  }
}
