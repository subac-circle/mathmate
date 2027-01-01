import 'package:flutter/material.dart';

import '../../core/settings/app_prefs.dart';
import '../../data/exam_store.dart';
import '../../data/models/math_group.dart';

class MembersScreen extends StatefulWidget {
  const MembersScreen({super.key, required this.group});

  final MathGroup group;

  @override
  State<MembersScreen> createState() => _MembersScreenState();
}

class _MembersScreenState extends State<MembersScreen> {
  final _name = TextEditingController();
  List<Map<String, Object?>> _members = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final list = await membersOf(widget.group.id!);
    if (mounted) setState(() => _members = list);
  }

  Future<void> _add() async {
    final name = _name.text.trim();
    if (name.isEmpty) return;
    _name.clear();
    await addMember(widget.group.id!, name);
    await _load();
  }

  Future<void> _remove(Object? id) async {
    await (await examDb()).delete('members',
        where: 'group_id = ? AND student_id = ?',
        whereArgs: [widget.group.id, id]);
    await _load();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(widget.group.name)),
        body: ListView(padding: const EdgeInsets.all(12), children: [
          TextField(
            controller: _name,
            onSubmitted: (_) => _add(),
            decoration: InputDecoration(
              labelText: tr('Magaca ardayga', 'Student name'),
              suffixIcon: IconButton(
                  onPressed: _add, icon: const Icon(Icons.person_add)),
            ),
          ),
          for (final m in _members)
            ListTile(
              title: Text(m['name'] as String),
              trailing: IconButton(
                  onPressed: () => _remove(m['id']),
                  icon: const Icon(Icons.close)),
            ),
        ]),
      );
}
