import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../data/models/math_group.dart';
import '../../data/models/op_settings.dart';
import '../../data/repositories/group_repository.dart';
import '../../services/math_engine/math_engine.dart';
import '../generator/settings_editor.dart';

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
  late int _count = widget.group?.questionCount ?? 10;
  late final Map<Operation, OpSettings> _settings = {
    ...?widget.group?.settings,
  };
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _class.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate() || _operations.isEmpty) return;
    setState(() => _saving = true);
    try {
      await widget.repository.save(MathGroup(
        id: widget.group?.id,
        name: _name.text.trim(),
        className: _class.text.trim(),
        operations: Operation.values.where(_operations.contains).toList(),
        questionCount: _count,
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
          child: ListView(
            padding: const EdgeInsets.all(16),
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
              for (final op in Operation.values.where(_operations.contains))
                ExpansionTile(
                  key: ValueKey(op),
                  tilePadding: EdgeInsets.zero,
                  title: Text('${op.label} settings'),
                  subtitle: Text(
                      (_settings[op] ?? OpSettings.defaults(op)).typeLabel(op)),
                  children: [
                    SettingsEditor(
                      operation: op,
                      settings: _settings[op] ?? OpSettings.defaults(op),
                      onChanged: (s) => setState(() => _settings[op] = s),
                    ),
                  ],
                ),
              const SizedBox(height: 20),
              Text('Number of Questions: $_count'),
              Slider(
                value: _count.toDouble(),
                min: 1,
                max: 200,
                divisions: 199,
                label: '$_count',
                onChanged: (v) => setState(() => _count = v.round()),
              ),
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
      );
}
