import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';

import '../../core/settings/app_prefs.dart';
import '../../core/theme/app_theme.dart';
import '../../data/exam_store.dart';
import '../../data/models/math_group.dart';
import '../../data/repositories/group_repository.dart';
import '../../services/math_engine/math_engine.dart';

void _open(BuildContext context, Widget page) => Navigator.of(context)
    .push(MaterialPageRoute<void>(builder: (_) => page));

class ExamScreen extends StatelessWidget {
  const ExamScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(tr('Imtixaan', 'Exam'))),
        body: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FilledButton.icon(
                style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(80)),
                onPressed: () => _open(context, const _Create()),
                icon: const Icon(Icons.add),
                label: Text(tr('Samee Imtixaan', 'Create Exam')),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(80),
                    backgroundColor: AppColors.coral),
                onPressed: () => _open(context, const _Past()),
                icon: const Icon(Icons.history),
                label: Text(tr('Imtixaanadii Hore', 'Past Exams')),
              ),
            ],
          ),
        ),
      );
}

/// Name, group, then how many questions of each operation.
class _Create extends StatefulWidget {
  const _Create();

  @override
  State<_Create> createState() => _CreateState();
}

class _CreateState extends State<_Create> {
  late final Future<List<MathGroup>> _groups = repository.all();
  var _name = '';
  MathGroup? _group;
  final _counts = <Operation, int>{};

  void _start() {
    final group = _group!;
    if (_name.trim().isEmpty ||
        _counts.values.any((n) => n < 0 || n > 100) ||
        _counts.values.every((n) => n == 0)) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(tr('Qor magac iyo tiro su’aalo (0–100)',
              'Enter a name and question counts (0–100)'))));
      return;
    }
    _open(context, _Session(group, _name.trim(), {..._counts}));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(tr('Samee Imtixaan', 'Create Exam'))),
        body: FutureBuilder<List<MathGroup>>(
          future: _groups,
          builder: (context, snapshot) => SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  decoration: InputDecoration(
                      labelText: tr('Magaca imtixaanka', 'Exam name')),
                  onChanged: (v) => _name = v,
                ),
                const SizedBox(height: 16),
                Text(snapshot.data?.isEmpty ?? false
                    ? tr('Marka hore samee group', 'Create a group first')
                    : tr('Dooro group', 'Choose a group')),
                Wrap(spacing: 8, children: [
                  for (final g in snapshot.data ?? <MathGroup>[])
                    ChoiceChip(
                      label: Text(g.name),
                      selected: _group?.id == g.id,
                      onSelected: (_) => setState(() {
                        _group = g;
                        _counts
                          ..clear()
                          ..addAll({for (final op in g.operations) op: 1});
                      }),
                    ),
                ]),
                for (final op in _counts.keys)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: TextFormField(
                      key: ValueKey('${_group!.id}-${op.name}'),
                      initialValue: '${_counts[op]}',
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                          labelText:
                              '${op.label}: ${tr('imisa su’aal', 'questions')}'),
                      onChanged: (v) => _counts[op] = int.tryParse(v) ?? -1,
                    ),
                  ),
                const SizedBox(height: 20),
                FilledButton(
                    onPressed: _group == null ? null : _start,
                    child: Text(tr('Sii wad', 'Continue'))),
              ],
            ),
          ),
        ),
      );
}

typedef _Result = ({int id, String name, int score, int total});

double _mark(_Result r) => r.total == 0 ? 0 : r.score / r.total;

/// Result rows; when [ranked], best first with medals (ties share a place).
List<Widget> _rows(List<_Result> results, bool ranked) {
  final list = [...results];
  if (ranked) list.sort((a, b) => _mark(b).compareTo(_mark(a)));
  String place(_Result r) {
    final n = 1 + list.where((o) => _mark(o) > _mark(r)).length;
    return n <= 3 ? ['🥇', '🥈', '🥉'][n - 1] : '$n';
  }

  return [
    for (final r in list)
      Card(
        child: ListTile(
          leading: ranked
              ? Text(place(r), style: const TextStyle(fontSize: 28))
              : const Icon(Icons.check_circle),
          title: Text(r.name),
          trailing: Text('${r.score}/${r.total}',
              style: const TextStyle(fontSize: 20)),
        ),
      ),
  ];
}

class _Past extends StatefulWidget {
  const _Past();

  @override
  State<_Past> createState() => _PastState();
}

class _PastState extends State<_Past> {
  late final Future<(List<MathGroup>, List<Map<String, Object?>>)> _data =
      _load();

  Future<(List<MathGroup>, List<Map<String, Object?>>)> _load() async {
    final db = await examDb();
    return (
      await repository.all(),
      await db.query('exams', orderBy: 'id DESC')
    );
  }

  Future<void> _show(Map<String, Object?> exam) async {
    final rows = await (await examDb()).rawQuery(
        'SELECT r.student_id, s.name, r.score, r.total FROM results r '
        'JOIN students s ON s.id = r.student_id WHERE r.exam = ?',
        [exam['id']]);
    if (!mounted) return;
    final results = <_Result>[
      for (final r in rows)
        (
          id: r['student_id'] as int,
          name: r['name'] as String,
          score: r['score'] as int,
          total: r['total'] as int
        ),
    ];
    _open(
        context,
        Scaffold(
          appBar: AppBar(title: Text(exam['name'] as String)),
          body: ListView(
              padding: const EdgeInsets.all(12), children: _rows(results, true)),
        ));
  }

  @override
  Widget build(BuildContext context) =>
      FutureBuilder<(List<MathGroup>, List<Map<String, Object?>>)>(
        future: _data,
        builder: (context, snapshot) {
          final title = Text(tr('Imtixaanadii Hore', 'Past Exams'));
          final data = snapshot.data;
          if (data == null) {
            return Scaffold(
              appBar: AppBar(title: title),
              body: Center(child: Text('${snapshot.error ?? '…'}')),
            );
          }
          final (groups, exams) = data;
          Widget list(int? groupId) => ListView(
                padding: const EdgeInsets.all(12),
                children: [
                  for (final e in exams)
                    if (groupId == null || e['group_id'] == groupId)
                      Card(
                        child: ListTile(
                          title: Text(e['name'] as String),
                          subtitle: Text([
                            ...groups
                                .where((g) => g.id == e['group_id'])
                                .map((g) => g.name),
                            DateTime.fromMillisecondsSinceEpoch(e['id'] as int)
                                .toString()
                                .substring(0, 10),
                          ].join(' · ')),
                          onTap: () => _show(e),
                        ),
                      ),
                ],
              );
          return DefaultTabController(
            length: groups.length + 1,
            child: Scaffold(
              appBar: AppBar(
                title: title,
                bottom: TabBar(
                  isScrollable: true,
                  labelColor: Colors.white,
                  unselectedLabelColor: Colors.white70,
                  tabs: [
                    Tab(text: tr('Dhammaan', 'All')),
                    for (final g in groups) Tab(text: g.name),
                  ],
                ),
              ),
              body: TabBarView(children: [
                list(null),
                for (final g in groups) list(g.id),
              ]),
            ),
          );
        },
      );
}

/// Step 2: call students one by one, then rank them.
class _Session extends StatefulWidget {
  const _Session(this.group, this.name, this.counts);
  final MathGroup group;
  final String name;
  final Map<Operation, int> counts;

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
    final db = await examDb();
    await db.insert(
        'exams', {'id': _exam, 'name': widget.name, 'group_id': widget.group.id},
        conflictAlgorithm: ConflictAlgorithm.ignore);
    await db.insert('results', {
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
      final count = widget.counts[op] ?? 0;
      final parts = settings.parts(op);
      for (var part = 1; part <= parts; part++) {
        final n = count ~/ parts + (part <= count % parts ? 1 : 0);
        if (n == 0) continue;
        set.addAll(engine.generateSet(
          n,
          () => settings.generate(engine, op, part),
          previous: {for (final q in set) q.key},
        ));
      }
    }
    return set;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.name)),
      body: ListView(padding: const EdgeInsets.all(12), children: [
        ..._rows(_results, _finished),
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
