import 'package:flutter/material.dart';

import '../../core/settings/app_prefs.dart';
import '../../data/exam_store.dart';
import '../../data/models/math_group.dart';
import '../../data/repositories/group_repository.dart';
import '../../services/math_engine/math_engine.dart';

/// Step 1: choose the group that sits the exam.
class ExamScreen extends StatefulWidget {
  const ExamScreen({super.key});

  @override
  State<ExamScreen> createState() => _ExamScreenState();
}

class _ExamScreenState extends State<ExamScreen> {
  late final Future<List<MathGroup>> _groups = repository.all();

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(tr('Imtixaan', 'Exam'))),
        body: FutureBuilder<List<MathGroup>>(
          future: _groups,
          builder: (context, snapshot) => ListView(
            padding: const EdgeInsets.all(12),
            children: [
              if (snapshot.data?.isEmpty ?? false)
                Text(tr('Marka hore samee group', 'Create a group first')),
              for (final g in snapshot.data ?? <MathGroup>[])
                Card(
                  child: ListTile(
                    title: Text(g.name),
                    subtitle: Text(g.className),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                            builder: (_) => _Session(g))),
                  ),
                ),
            ],
          ),
        ),
      );
}

typedef _Result = ({int id, String name, int score, int total});

/// Step 2: call students one by one, then rank them.
class _Session extends StatefulWidget {
  const _Session(this.group);
  final MathGroup group;

  @override
  State<_Session> createState() => _SessionState();
}

class _SessionState extends State<_Session> {
  final _exam = DateTime.now().millisecondsSinceEpoch;
  final _results = <_Result>[];
  bool _finished = false;

  Future<void> _call() async {
    final members = await membersOf(widget.group.id!);
    if (!mounted) return;
    final done = {for (final r in _results) r.id};
    var typed = '';
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(tr('Yaa istaagaya?', 'Who is next?')),
        content: Column(children: [
          for (final m in members)
            if (!done.contains(m['id']))
              ListTile(
                title: Text(m['name'] as String),
                onTap: () => Navigator.pop(context, m['name'] as String),
              ),
          TextField(
            decoration: InputDecoration(
                labelText: tr('Ama qor magac', 'Or type a name')),
            onChanged: (v) => typed = v,
          ),
        ]),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, typed),
              child: Text(tr('Bilow', 'Start'))),
        ],
      ),
    );
    if (name == null || name.trim().isEmpty) return;
    final student = await addMember(widget.group.id!, name.trim());
    final id = student['id'] as int;
    if (!mounted) return;
    if (done.contains(id)) {
      _tell(tr('Ardaygan waa la imtixaamay', 'Already examined'));
      return;
    }

    final List<Question> questions;
    try {
      questions = _questions();
    } on ArgumentError catch (e) {
      _tell('${e.message}');
      return;
    }
    final score = await Navigator.of(context).push<int>(MaterialPageRoute(
        builder: (_) => _Marking(name.trim(), questions)));
    if (score == null) return;
    await (await examDb()).insert('results', {
      'group_id': widget.group.id,
      'student_id': id,
      'exam': _exam,
      'score': score,
      'total': questions.length,
    });
    if (mounted) {
      setState(() => _results.add(
          (id: id, name: name.trim(), score: score, total: questions.length)));
    }
  }

  void _tell(String text) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(text)));

  List<Question> _questions() {
    final group = widget.group, settings = widget.group.settings;
    final engine = MathEngine();
    final set = <Question>[];
    for (final op in group.operations) {
      for (var part = 1; part <= settings.parts(op); part++) {
        set.addAll(engine.generateSet(
          part == 1 ? group.countFor(op) : settings['n_${op.name}$part'],
          () => settings.generate(engine, op, part),
          previous: {for (final q in set) q.key},
        ));
      }
    }
    return set;
  }

  @override
  Widget build(BuildContext context) {
    double mark(_Result r) => r.total == 0 ? 0 : r.score / r.total;
    final list = [..._results];
    if (_finished) list.sort((a, b) => mark(b).compareTo(mark(a)));
    // Equal marks share a place.
    String place(_Result r) {
      final n = 1 + list.where((o) => mark(o) > mark(r)).length;
      return n <= 3 ? ['🥇', '🥈', '🥉'][n - 1] : '$n';
    }

    return Scaffold(
      appBar: AppBar(title: Text(widget.group.name)),
      body: ListView(padding: const EdgeInsets.all(12), children: [
        for (final r in list)
          Card(
            child: ListTile(
              leading: _finished
                  ? Text(place(r), style: const TextStyle(fontSize: 28))
                  : const Icon(Icons.check_circle),
              title: Text(r.name),
              trailing: Text('${r.score}/${r.total}',
                  style: const TextStyle(fontSize: 20)),
            ),
          ),
        const SizedBox(height: 12),
        if (!_finished) ...[
          FilledButton(
              onPressed: _call,
              child: Text(tr('Istaaji arday', 'Call a student'))),
          if (_results.isNotEmpty)
            OutlinedButton(
                onPressed: () => setState(() => _finished = true),
                child: Text(tr('Dhamaaday', 'Finish exam'))),
        ],
      ]),
    );
  }
}

/// Questions with their answers; the teacher marks each one.
class _Marking extends StatefulWidget {
  const _Marking(this.name, this.questions);
  final String name;
  final List<Question> questions;

  @override
  State<_Marking> createState() => _MarkingState();
}

class _MarkingState extends State<_Marking> {
  final _marks = <int, bool>{};

  Widget _button(int i, bool right) => ChoiceChip(
        label: Text(right
            ? tr('Wuu saxay ✓', 'Right ✓')
            : tr('Wuu khalday ✗', 'Wrong ✗')),
        selected: _marks[i] == right,
        selectedColor: right ? Colors.green : Colors.red,
        onSelected: (_) => setState(() => _marks[i] = right),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(widget.name)),
        body: ListView(padding: const EdgeInsets.all(12), children: [
          for (var i = 0; i < widget.questions.length; i++)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(children: [
                  Text('${i + 1}.  ${widget.questions[i].answerText}',
                      style: const TextStyle(fontSize: 22)),
                  const SizedBox(height: 8),
                  Wrap(
                      spacing: 12,
                      children: [_button(i, true), _button(i, false)]),
                ]),
              ),
            ),
          FilledButton(
            onPressed: _marks.length < widget.questions.length
                ? null
                : () => Navigator.pop(
                    context, _marks.values.where((v) => v).length),
            child: Text(tr('Ardaygan wuu dhammeeyay', 'Done with student')),
          ),
        ]),
      );
}
