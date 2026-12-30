import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../data/models/exercise_set.dart';
import '../../data/models/math_group.dart';
import '../../data/repositories/exercise_repository.dart';
import '../../data/repositories/group_repository.dart';
import '../../services/math_engine/math_engine.dart';
import '../exercises/exercise_screen.dart';
import 'settings_editor.dart';

class GenerateScreen extends StatefulWidget {
  const GenerateScreen(
      {super.key, required this.repository, required this.group});

  final GroupRepository repository;
  final MathGroup group;

  @override
  State<GenerateScreen> createState() => _GenerateScreenState();
}

class _GenerateScreenState extends State<GenerateScreen> {
  late final _exercises = ExerciseRepository(widget.repository);
  late MathGroup _group = widget.group;
  late Operation _operation = _group.operations.first;
  bool _busy = false;

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Something went wrong: $e')));
      }
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _open(ExerciseSet set) {
    final group = _group;
    final op = _operation;
    return Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => ExerciseScreen(
        set: set,
        onNewSet: () => _exercises.create(group, op),
      ),
    ));
  }

  Future<void> _generate() => _run(() async {
        await widget.repository.save(_group);
        final set = await _exercises.create(_group, _operation);
        if (mounted) await _open(set);
      });

  Future<void> _openLast() => _run(() async {
        final set = await _exercises.latest(_group.id!, _operation);
        if (!mounted) return;
        if (set == null) {
          ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('No saved set yet')));
        } else {
          await _open(set);
        }
      });

  Future<void> _customCount() async {
    var text = '';
    final value = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Number of questions (1-200)'),
        content: TextField(
          autofocus: true,
          keyboardType: TextInputType.number,
          onChanged: (v) => text = v,
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(context, int.tryParse(text)),
              child: const Text('OK')),
        ],
      ),
    );
    if (value != null && value >= 1 && value <= 200 && mounted) {
      setState(() => _group = _group.copyWith(questionCount: value));
    }
  }

  @override
  Widget build(BuildContext context) {
    const presets = [5, 10, 15, 20, 25, 30];
    final count = _group.questionCount;
    return Scaffold(
      appBar: AppBar(title: const Text('Generate Exercises')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('${_group.name} • ${_group.className}',
              style:
                  const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              for (final op in _group.operations)
                ChoiceChip(
                  label: Text(op.label),
                  selected: op == _operation,
                  onSelected: (_) => setState(() => _operation = op),
                ),
            ],
          ),
          const Divider(),
          SettingsEditor(
            operation: _operation,
            settings: _group.settingsFor(_operation),
            onChanged: (s) => setState(() => _group = _group.copyWith(
                settings: {..._group.settings, _operation: s})),
          ),
          const Divider(),
          const Text('Number of Questions'),
          Wrap(
            spacing: 8,
            children: [
              for (final n in presets)
                ChoiceChip(
                  label: Text('$n'),
                  selected: n == count,
                  onSelected: (_) => setState(
                      () => _group = _group.copyWith(questionCount: n)),
                ),
              ChoiceChip(
                label: Text(
                    presets.contains(count) ? 'Custom' : 'Custom: $count'),
                selected: !presets.contains(count),
                onSelected: (_) => _customCount(),
              ),
            ],
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: AppColors.coral),
            onPressed: _busy ? null : _generate,
            icon: const Icon(Icons.auto_fix_high),
            label: const Text('Generate Exercises'),
          ),
          TextButton.icon(
            onPressed: _busy ? null : _openLast,
            icon: const Icon(Icons.history),
            label: const Text('Open last set'),
          ),
        ],
      ),
    );
  }
}
