import 'package:flutter/material.dart';

import '../models/task.dart';

/// Form untuk membuat tugas baru. Data dikirim kembali ke HomeScreen
/// melalui Navigator.pop, sehingga daftar tetap dimiliki oleh parent.
class AddTaskScreen extends StatefulWidget {
  const AddTaskScreen({super.key});

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _detailsController = TextEditingController();
  final _categoryController = TextEditingController(text: 'Belajar');
  final _detailsFocus = FocusNode();

  Priority _priority = Priority.medium;
  DateTime? _dueDate;

  @override
  void dispose() {
    _titleController.dispose();
    _detailsController.dispose();
    _categoryController.dispose();
    _detailsFocus.dispose();
    super.dispose();
  }

  static String? _validateTitle(String? value) {
    final title = value?.trim() ?? '';
    if (title.isEmpty) return 'Judul wajib diisi.';
    if (title.length < 3) return 'Judul minimal 3 karakter.';
    return null;
  }

  Future<void> _chooseDueDate() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final selected = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? today.add(const Duration(days: 1)),
      firstDate: today,
      lastDate: today.add(const Duration(days: 365)),
      helpText: 'Pilih tenggat tugas',
    );
    if (selected != null && mounted) {
      setState(() => _dueDate = selected);
    }
  }

  void _saveTask() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    final task = Task(
      id: 'task-${DateTime.now().microsecondsSinceEpoch}',
      title: _titleController.text.trim(),
      details: _detailsController.text.trim(),
      category: _categoryController.text.trim().isEmpty
          ? 'Belajar'
          : _categoryController.text.trim(),
      priority: _priority,
      dueDate: _dueDate,
    );
    Navigator.of(context).pop(task);
  }

  String _dateLabel(DateTime date) => '${date.day}/${date.month}/${date.year}';

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Tambah Tugas')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                RichText(
                  text: TextSpan(
                    style: Theme.of(context).textTheme.headlineSmall,
                    children: [
                      const TextSpan(text: 'Rencanakan '),
                      TextSpan(
                        text: 'belajarmu',
                        style: TextStyle(
                          color: colors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Isi detail tugas di bawah. Kolom bertanda * wajib diisi.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 24),
                TextFormField(
                  controller: _titleController,
                  autofocus: true,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.next,
                  onFieldSubmitted: (_) => _detailsFocus.requestFocus(),
                  validator: _validateTitle,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  decoration: const InputDecoration(
                    labelText: 'Judul tugas *',
                    helperText: 'Minimal 3 karakter',
                    prefixIcon: Icon(Icons.title),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _detailsController,
                  focusNode: _detailsFocus,
                  maxLines: 4,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Catatan',
                    hintText: 'Tulis hal yang perlu diingat',
                    alignLabelWithHint: true,
                    prefixIcon: Icon(Icons.notes),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _categoryController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Kategori',
                    hintText: 'Contoh: Kuliah atau Praktikum',
                    prefixIcon: Icon(Icons.category_outlined),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 24),
                Text('Prioritas', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: Priority.values.map((priority) {
                    final label = switch (priority) {
                      Priority.low => 'Rendah',
                      Priority.medium => 'Sedang',
                      Priority.high => 'Tinggi',
                    };
                    return ChoiceChip(
                      label: Text(label),
                      selected: _priority == priority,
                      onSelected: (_) => setState(() => _priority = priority),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),
                InkWell(
                  onTap: _chooseDueDate,
                  borderRadius: BorderRadius.circular(8),
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Tenggat (opsional)',
                      prefixIcon: Icon(Icons.event),
                      border: OutlineInputBorder(),
                    ),
                    child: Text(_dueDate == null
                        ? 'Ketuk untuk memilih tanggal'
                        : _dateLabel(_dueDate!)),
                  ),
                ),
                const SizedBox(height: 28),
                FilledButton.icon(
                  onPressed: _saveTask,
                  icon: const Icon(Icons.save_outlined),
                  label: const Text('Simpan tugas'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
