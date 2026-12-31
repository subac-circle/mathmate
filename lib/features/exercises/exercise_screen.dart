import 'package:flutter/material.dart';

import '../../core/settings/app_prefs.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/math_group.dart';
import '../../data/models/saved_set.dart';
import '../../data/repositories/group_repository.dart';
import '../../services/math_engine/math_engine.dart';
import 'changing_dialog.dart';
import 'worksheet.dart';

/// Offers a new set or the last saved one, then shows the worksheet.
class ExerciseScreen extends StatefulWidget {
  const ExerciseScreen(
      {super.key, required this.group, required this.repository});

  final MathGroup group;
  final GroupRepository repository;

  @override
  State<ExerciseScreen> createState() => _ExerciseScreenState();
}

class _ExerciseScreenState extends State<ExerciseScreen> {
  final _engine = MathEngine();

  /// Saved sets of this group, oldest first.
  List<List<Question>> _sets = [];

  /// Position of the set on screen, or null on the start page.
  int? _index;
  bool _loading = true;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final id = widget.group.id!;
      final history = await widget.repository.history(groupId: id);
      var sets = [for (final s in history.reversed) s.questions];
      if (sets.isEmpty) {
        // A set saved before the app kept a history.
        final last = await widget.repository.loadSet(id);
        if (last != null) sets = [last];
      }
      if (mounted) setState(() => _sets = sets);
    } catch (e) {
      _tell('${tr('Lama soo qaadi karo', 'Could not load')}: $e');
    }
    if (mounted) setState(() => _loading = false);
  }

  void _tell(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _newSet() async {
    final previous = <String>{
      if (_sets.isNotEmpty)
        for (final q in _sets[_index ?? _sets.length - 1]) q.key,
    };
    final settings = widget.group.settings;
    final set = <Question>[];
    try {
      for (final op in widget.group.operations) {
        for (var part = 1; part <= settings.parts(op); part++) {
          set.addAll(_engine.generateSet(
            part == 1
                ? widget.group.countFor(op)
                : settings['n_${op.name}$part'],
            () => settings.generate(_engine, op, part),
            previous: {...previous, for (final q in set) q.key},
          ));
        }
      }
    } on ArgumentError catch (e) {
      _tell('${e.message}');
      return;
    }
    setState(() {
      _sets = [..._sets, set];
      _index = _sets.length - 1;
    });
    try {
      await widget.repository.saveSet(widget.group, set);
    } catch (e) {
      _tell('${tr('Lama kaydin karo', 'Could not save')}: $e');
    }
  }

  Future<void> _refresh() async {
    if (_busy) return;
    _busy = true;
    final go = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const ChangingDialog(),
    );
    if (go == true && mounted) await _newSet();
    _busy = false;
  }

  void _openLast() {
    setState(() => _index = _sets.length - 1);
    final shown = {for (final q in _sets.last) q.operation};
    if (widget.group.operations.any((op) => !shown.contains(op))) {
      _tell(tr('Set-kan waa mid hore. Taabo ↻ si aad u hesho dhammaan hawlaha.',
          'This is an older set. Tap ↻ to get every operation.'));
    }
  }

  Widget _start() => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FilledButton.icon(
                style: FilledButton.styleFrom(
                    backgroundColor: AppColors.coral,
                    minimumSize: const Size.fromHeight(90)),
                onPressed: _loading ? null : _newSet,
                icon: const Icon(Icons.auto_awesome),
                label: Text(tr('Samee Xisaab', 'Generate Exercises')),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(90)),
                onPressed: _sets.isEmpty ? null : _openLast,
                icon: const Icon(Icons.history),
                label: Text(tr('Fur Tii Ugu Dambeysay', 'Open Last Set')),
              ),
            ],
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final index = _index;
    return Scaffold(
      appBar: AppBar(
        title: Text(index == null
            ? widget.group.name
            : '${widget.group.name}  ${index + 1}/${_sets.length}'),
        actions: [
          if (index != null) ...[
            IconButton(
                onPressed:
                    index > 0 ? () => setState(() => _index = index - 1) : null,
                color: Colors.white,
                disabledColor: Colors.white38,
                tooltip: tr('Tii hore', 'Previous set'),
                icon: const Icon(Icons.undo)),
            IconButton(
                onPressed: index < _sets.length - 1
                    ? () => setState(() => _index = index + 1)
                    : null,
                color: Colors.white,
                disabledColor: Colors.white38,
                tooltip: tr('Tii xigtay', 'Next set'),
                icon: const Icon(Icons.redo)),
            IconButton(
                onPressed: _refresh,
                tooltip: tr('Xisaab cusub', 'New set'),
                icon: const Icon(Icons.refresh)),
          ],
        ],
      ),
      body: index == null
          ? _start()
          : Worksheet(key: ValueKey(index), questions: _sets[index]),
    );
  }
}
