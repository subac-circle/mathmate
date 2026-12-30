import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../data/models/exercise_settings.dart';
import '../../data/models/math_group.dart';
import '../../data/repositories/group_repository.dart';
import '../../services/math_engine/math_engine.dart';
import 'operation_settings.dart';

class GroupFormScreen extends StatefulWidget {
  const GroupFormScreen({super.key, required this.repository, this.group});

  final GroupRepository repository;
  final MathGroup? group;

  @override
  State<GroupFormScreen> createState() => _GroupFormScreenState();
}

class _GroupFormScreenState extends State<GroupFormScreen> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.group?.name);
  late final _class = TextEditingController(text: widget.group?.className);
  late final Set<Operation> _operations = {
    ...?widget.group?.operations,
    if (widget.group == null) Operation.addition,
  };
  bool _saving = false;
  late ExerciseSettings _settings =
      ExerciseSettings({
    ...?widget.group?.settings.values,
    if (widget.group != null)
      for (final op in Operation.values)
        'n_${op.name}': widget.group!.countFor(op),
  });

  @override
  void dispose() {
    _name.dispose();
    _class.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate() || _operations.isEmpty) return;
    for (final op in _operations) {
      final error = _settings.error(op);
      if (error != null) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('${op.label}: $error')));
        return;
      }
    }
    setState(() => _saving = true);
    try {
      await widget.repository.save(MathGroup(
        id: widget.group?.id,
        name: _name.text.trim(),
        className: _class.text.trim(),
        operations: Operation.values.where(_operations.contains).toList(),
        questionCount: widget.group?.questionCount ?? 10,
        settings: _settings,
      ));
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Could not save: $e')));
    }
  }

  String? _required(String? value) =>
      (value ?? '').trim().isEmpty ? 'Required' : null;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Group Settings')),
        body: Form(
          key: _form,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
              TextFormField(
                controller: _name,
                validator: _required,
                decoration: const InputDecoration(labelText: 'Group name'),
              ),
              TextFormField(
                controller: _class,
                validator: _required,
                decoration: const InputDecoration(labelText: 'Class name'),
              ),
              const SizedBox(height: 20),
              const Text('Select Operations'),
              Wrap(
                spacing: 8,
                children: [
                  for (final op in Operation.values)
                    FilterChip(
                      label: Text(op == Operation.lcm
                          ? op.label
                          : '${op.symbol} ${op.label}'),
                      selected: _operations.contains(op),
                      onSelected: (on) => setState(() =>
                          on ? _operations.add(op) : _operations.remove(op)),
                    ),
                ],
              ),
              if (_operations.isEmpty)
                const Text('Select at least one operation',
                    style: TextStyle(color: AppColors.coral)),
              for (final op in Operation.values)
                if (_operations.contains(op))
                  OperationSettings(
                    key: ValueKey(op),
                    operation: op,
                    settings: _settings,
                    onChanged: (k, v) =>
                        setState(() => _settings = _settings.set(k, v)),
                  ),
              const SizedBox(height: 20),
              FilledButton(
                style: FilledButton.styleFrom(
                    backgroundColor: AppColors.coral),
                onPressed: _saving ? null : _save,
                child: Text(widget.group == null ? 'Save Group' : 'Update Group'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              ],
            ),
          ),
        ),
      );
}
