import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/task.dart';
import '../providers/task_provider.dart';

class AddTaskScreen extends StatefulWidget {
  final Task? existingTask;

  const AddTaskScreen({super.key, this.existingTask});

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descController;
  late TaskCategory _category;
  late TaskDifficulty _difficulty;
  late KanbanStatus _kanbanStatus;

  bool get _isEditing => widget.existingTask != null;

  @override
  void initState() {
    super.initState();
    final t = widget.existingTask;
    _titleController = TextEditingController(text: t?.title ?? '');
    _descController = TextEditingController(text: t?.description ?? '');
    _category = t?.category ?? TaskCategory.personal;
    _difficulty = t?.difficulty ?? TaskDifficulty.easy;
    _kanbanStatus = t?.kanbanStatus ?? KanbanStatus.todo;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final provider = context.read<TaskProvider>();

    if (_isEditing) {
      final updated = widget.existingTask!.copyWith(
        title: _titleController.text.trim(),
        description: _descController.text.trim(),
        category: _category,
        difficulty: _difficulty,
        kanbanStatus: _kanbanStatus,
      );
      await provider.updateTask(updated);
    } else {
      await provider.addTask(Task(
        title: _titleController.text.trim(),
        description: _descController.text.trim(),
        category: _category,
        difficulty: _difficulty,
        kanbanStatus: _kanbanStatus,
      ));
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        title: Text(
          _isEditing ? 'EDITAR TAREFA' : 'NOVA TAREFA',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, letterSpacing: 1.5),
        ),
        backgroundColor: cs.surface,
        foregroundColor: cs.onSurface,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, color: cs.outlineVariant),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _label(context, 'TÍTULO'),
            const SizedBox(height: 6),
            TextFormField(
              controller: _titleController,
              decoration: _inputDecoration(cs, 'Ex: Finalizar relatório'),
              textCapitalization: TextCapitalization.sentences,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Informe um título' : null,
            ),
            const SizedBox(height: 20),
            _label(context, 'DESCRIÇÃO'),
            const SizedBox(height: 6),
            TextFormField(
              controller: _descController,
              decoration: _inputDecoration(cs, 'Detalhes opcionais...'),
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
            ),
            const SizedBox(height: 20),
            _label(context, 'CATEGORIA'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: TaskCategory.values
                  .map((c) => ChoiceChip(
                        label: Text('${c.emoji} ${c.label}'),
                        selected: _category == c,
                        onSelected: (_) => setState(() => _category = c),
                        selectedColor: cs.inverseSurface,
                        labelStyle: TextStyle(
                          color: _category == c ? cs.onInverseSurface : cs.onSurface,
                          fontWeight: FontWeight.w500,
                          fontSize: 13,
                        ),
                        backgroundColor: cs.surfaceContainerHighest,
                        side: BorderSide(color: cs.outlineVariant),
                        showCheckmark: false,
                      ))
                  .toList(),
            ),
            const SizedBox(height: 20),
            _label(context, 'DIFICULDADE'),
            const SizedBox(height: 8),
            _DifficultySelector(
              selected: _difficulty,
              onChanged: (d) => setState(() => _difficulty = d),
            ),
            const SizedBox(height: 12),
            _RewardPreview(difficulty: _difficulty),
            const SizedBox(height: 20),
            _label(context, 'COLUNA KANBAN'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: KanbanStatus.values
                  .map((s) => ChoiceChip(
                        label: Text('${s.emoji} ${s.label}'),
                        selected: _kanbanStatus == s,
                        onSelected: (_) => setState(() => _kanbanStatus = s),
                        selectedColor: cs.inverseSurface,
                        labelStyle: TextStyle(
                          color: _kanbanStatus == s
                              ? cs.onInverseSurface
                              : cs.onSurface,
                          fontWeight: FontWeight.w500,
                          fontSize: 13,
                        ),
                        backgroundColor: cs.surfaceContainerHighest,
                        side: BorderSide(color: cs.outlineVariant),
                        showCheckmark: false,
                      ))
                  .toList(),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _save,
              style: ElevatedButton.styleFrom(
                backgroundColor: cs.inverseSurface,
                foregroundColor: cs.onInverseSurface,
                minimumSize: const Size.fromHeight(52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                _isEditing ? 'SALVAR ALTERAÇÕES' : 'CRIAR TAREFA',
                style: const TextStyle(fontWeight: FontWeight.w700, letterSpacing: 1),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _label(BuildContext context, String text) => Text(
        text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.2,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      );

  InputDecoration _inputDecoration(ColorScheme cs, String hint) => InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: cs.onSurfaceVariant.withValues(alpha: 0.5)),
        filled: true,
        fillColor: cs.surfaceContainerHighest,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: cs.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: cs.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: cs.onSurface, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      );
}

class _DifficultySelector extends StatelessWidget {
  final TaskDifficulty selected;
  final ValueChanged<TaskDifficulty> onChanged;

  const _DifficultySelector({required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      children: TaskDifficulty.values.map((d) {
        final isSelected = selected == d;
        final xp = Task(
          title: '',
          description: '',
          category: TaskCategory.personal,
          difficulty: d,
        ).xpValue;

        return Expanded(
          child: GestureDetector(
            onTap: () => onChanged(d),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: isSelected ? cs.inverseSurface : cs.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isSelected ? cs.inverseSurface : cs.outlineVariant,
                ),
              ),
              child: Column(
                children: [
                  Text(
                    d.label,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: isSelected ? cs.onInverseSurface : cs.onSurface,
                    ),
                  ),
                  Text(
                    '+$xp XP',
                    style: TextStyle(
                      fontSize: 11,
                      color: isSelected
                          ? cs.onInverseSurface.withValues(alpha: 0.7)
                          : cs.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _RewardPreview extends StatelessWidget {
  final TaskDifficulty difficulty;

  const _RewardPreview({required this.difficulty});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final dummy = Task(
      title: '',
      description: '',
      category: TaskCategory.personal,
      difficulty: difficulty,
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          const Text('🎁', style: TextStyle(fontSize: 16)),
          const SizedBox(width: 8),
          Text(
            'Recompensa: +${dummy.xpValue} XP  •  +${dummy.coinValue} 🪙',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: cs.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
