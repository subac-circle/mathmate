import 'package:flutter/material.dart';

import '../../core/settings/app_prefs.dart';
import '../../data/exam_store.dart';
import '../../data/repositories/group_repository.dart';

/// Red, yellow, black, green: weakest to best.
const _colors = [Colors.red, Color(0xFFE0A800), Colors.black, Colors.green];

List<String> _levels() => [
      tr('Liita', 'Weak'),
      tr('Dhexdhexaad', 'Fair'),
      tr('Fiican', 'Good'),
      tr('Ugu fiican', 'Best'),
    ];

class StudentsScreen extends StatefulWidget {
  const StudentsScreen({super.key});

  @override
  State<StudentsScreen> createState() => _StudentsScreenState();
}

class _StudentsScreenState extends State<StudentsScreen> {
  late Future<List<Map<String, Object?>>> _students = repository.students();

  int? _filter;

  Future<void> _details(Map<String, Object?> s) async {
    final db = await examDb();
    final rows = await db.rawQuery(
        'SELECT r.*, e.name AS exam_name FROM results r '
        'LEFT JOIN exams e ON e.id = r.exam '
        'WHERE r.student_id = ? ORDER BY r.exam DESC',
        [s['id']]);
    final groups = await repository.all();
    final mine = await db
        .query('members', where: 'student_id = ?', whereArgs: [s['id']]);
    if (!mounted) return;
    String groupName(Object? id) =>
        groups.where((g) => g.id == id).map((g) => g.name).join();
    String day(Object? ms) => DateTime.fromMillisecondsSinceEpoch(ms as int)
        .toString()
        .substring(0, 10);
    final action = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: ListView(shrinkWrap: true, children: [
          ListTile(
            leading: CircleAvatar(backgroundColor: _colors[s['level'] as int]),
            title: Text(s['name'] as String),
            subtitle: Text(_levels()[s['level'] as int]),
          ),
          ListTile(
              title: const Text('Group'),
              subtitle: Text(mine
                  .map((m) => groupName(m['group_id']))
                  .where((n) => n.isNotEmpty)
                  .join(', '))),
          for (final r in rows)
            ListTile(
              title: Text('${r['exam_name'] ?? tr('Imtixaan', 'Exam')} · '
                  '${day(r['exam'])}'),
              subtitle: Text(groupName(r['group_id'])),
              trailing: Text('${r['score']}/${r['total']}'),
            ),
          OverflowBar(alignment: MainAxisAlignment.spaceEvenly, children: [
            TextButton(
                onPressed: () => Navigator.pop(context, 'edit'),
                child: Text(tr('Beddel', 'Edit'))),
            TextButton(
                onPressed: () => Navigator.pop(context, 'delete'),
                child: Text(tr('Tirtir', 'Delete'))),
          ]),
        ]),
      ),
    );
    if (!mounted) return;
    if (action == 'edit') await _edit(s);
    if (action == 'delete') await _delete(s);
  }

  Future<void> _delete(Map<String, Object?> s) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${tr('Tirtir', 'Delete')} ${s['name']}?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(tr('Ka noqo', 'Cancel'))),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(tr('Tirtir', 'Delete'))),
        ],
      ),
    );
    if (yes != true) return;
    await _run(() async {
      final db = await examDb();
      for (final table in ['members', 'results']) {
        await db.delete(table, where: 'student_id = ?', whereArgs: [s['id']]);
      }
      await repository.deleteStudent(s['id'] as int);
    });
  }

  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('$e')));
    }
    if (mounted) {
      setState(() {
        _students = repository.students();
      });
    }
  }

  Future<void> _edit([Map<String, Object?>? student]) async {
    var name = student?['name'] as String? ?? '';
    var level = student?['level'] as int? ?? 2;
    final save = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, update) => AlertDialog(
          scrollable: true,
          title: Text(tr('Arday', 'Student')),
          content: Column(children: [
            TextFormField(
              initialValue: name,
              decoration: InputDecoration(labelText: tr('Magaca', 'Name')),
              onChanged: (v) => name = v,
            ),
            for (var i = 0; i < 4; i++)
              ListTile(
                leading: Icon(
                    level == i ? Icons.check_circle : Icons.circle,
                    color: _colors[i]),
                title: Text(_levels()[i]),
                onTap: () => update(() => level = i),
              ),
          ]),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(tr('Ka noqo', 'Cancel'))),
            TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(tr('Kaydi', 'Save'))),
          ],
        ),
      ),
    );
    if (save != true || name.trim().isEmpty) return;
    await _run(() => repository.saveStudent(
        student?['id'] as int?, name.trim(), level));
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(
          title: Text(tr('La Socodka Ardayda', 'Student Tracking'))),
      floatingActionButton: FloatingActionButton(
          onPressed: _edit, child: const Icon(Icons.person_add)),
      body: FutureBuilder<List<Map<String, Object?>>>(
        future: _students,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('${snapshot.error}'));
          }
          final all = snapshot.data;
          if (all == null) {
            return const Center(child: CircularProgressIndicator());
          }
          final list = [
            for (final s in all)
              if (_filter == null || s['level'] == _filter) s,
          ]..sort((a, b) => (a['name'] as String)
              .toLowerCase()
              .compareTo((b['name'] as String).toLowerCase()));
          return ListView(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 90),
            children: [
              Wrap(spacing: 8, children: [
                for (var i = 0; i < 4; i++)
                  FilterChip(
                    avatar: CircleAvatar(backgroundColor: _colors[i]),
                    label: Text(_levels()[i]),
                    selected: _filter == i,
                    onSelected: (on) =>
                        setState(() => _filter = on ? i : null),
                  ),
              ]),
              for (final s in list)
                Card(
                  child: ListTile(
                    leading: CircleAvatar(
                        backgroundColor: _colors[s['level'] as int]),
                    title: Text(s['name'] as String,
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: dark && s['level'] == 2
                                ? Colors.white
                                : _colors[s['level'] as int])),
                    subtitle: Text(_levels()[s['level'] as int]),
                    onTap: () => _details(s),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
