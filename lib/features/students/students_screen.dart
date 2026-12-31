import 'package:flutter/material.dart';

import '../../core/settings/app_prefs.dart';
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
          final list = snapshot.data;
          if (list == null) {
            return const Center(child: CircularProgressIndicator());
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 90),
            children: [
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
                    onTap: () => _edit(s),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () async {
                        final yes = await showDialog<bool>(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: Text(
                                '${tr('Tirtir', 'Delete')} ${s['name']}?'),
                            actions: [
                              TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: Text(tr('Ka noqo', 'Cancel'))),
                              TextButton(
                                  onPressed: () =>
                                      Navigator.pop(context, true),
                                  child: Text(tr('Tirtir', 'Delete'))),
                            ],
                          ),
                        );
                        if (yes == true) {
                          await _run(() =>
                              repository.deleteStudent(s['id'] as int));
                        }
                      },
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
