import 'package:flutter/material.dart';

import '../../core/settings/app_prefs.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/math_group.dart';
import '../students/members_screen.dart';
import '../../data/repositories/group_repository.dart';
import '../exercises/exercise_screen.dart';
import '../groups/group_form_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _repository = repository;
  late Future<List<MathGroup>> _groups = _repository.all();

  void _reload() => setState(() {
        _groups = _repository.all();
      });

  Future<void> _edit([MathGroup? group]) async {
    await Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) =>
          GroupFormScreen(repository: _repository, group: group),
    ));
    if (mounted) _reload();
  }

  Future<void> _delete(MathGroup group) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${tr('Tirtir', 'Delete')} ${group.name}?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(tr('Ka noqo', 'Cancel'))),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(tr('Tirtir', 'Delete'))),
        ],
      ),
    );
    if (yes != true) return;
    try {
      await _repository.delete(group.id!);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('${tr('Lama tirtiri karo', 'Could not delete')}: $e')));
    }
    if (mounted) _reload();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text.rich(
            TextSpan(text: 'Math', children: [
              TextSpan(text: 'Mate', style: TextStyle(color: AppColors.coral)),
            ]),
            style: TextStyle(fontWeight: FontWeight.w900),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Image.asset('assets/icon/logo.png', width: 36),
            ),
          ],
        ),
        body: FutureBuilder<List<MathGroup>>(
          future: _groups,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(child: Text('${tr('Khalad database', 'Database error')}: ${snapshot.error}'));
            }
            final groups = snapshot.data;
            if (groups == null) {
              return const Center(child: CircularProgressIndicator());
            }
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.groups, size: 40),
                    title: Text(tr('Wadarta Kooxaha', 'Total Groups')),
                    trailing: Text('${groups.length}',
                        style: const TextStyle(
                            fontSize: 30, fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(height: 12),
                for (var i = 0; i < groups.length; i++) _card(groups[i], i),
                const SizedBox(height: 8),
                FilledButton.icon(
                  onPressed: _edit,
                  icon: const Icon(Icons.add),
                  label: Text(tr('Ku dar Koox Cusub', 'Add New Group')),
                ),
              ],
            );
          },
        ),
      );

  Widget _card(MathGroup group, int index) {
    const colors = [AppColors.blue, AppColors.coral, AppColors.black];
    void open() => Navigator.of(context).push(MaterialPageRoute<void>(
          builder: (_) =>
              ExerciseScreen(group: group, repository: _repository),
        ));
    return Card(
      child: Column(children: [
        ListTile(
        contentPadding: const EdgeInsets.fromLTRB(12, 8, 0, 8),
        leading: CircleAvatar(
          backgroundColor: colors[index % colors.length],
          foregroundColor: Colors.white,
          child: Text(group.name.characters.first.toUpperCase()),
        ),
        title: Text(group.name,
            style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('${group.className}\n'
            '${group.operations.map((o) => '${o.symbol}: ${group.totalFor(o)}').join(', ')}'),
        onTap: open,
        trailing: PopupMenuButton<String>(
          onSelected: (v) => v == 'edit' ? _edit(group) : _delete(group),
          itemBuilder: (_) => [
            PopupMenuItem(
                value: 'edit', child: Text(tr('Wax ka beddel', 'Edit'))),
            PopupMenuItem(
                value: 'delete', child: Text(tr('Tirtir', 'Delete'))),
          ],
        ),
        ),
        OverflowBar(spacing: 12, children: [
          FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size(110, 40)),
              onPressed: open,
              child: Text(tr('Fur', 'Open'))),
          OutlinedButton.icon(
              onPressed: () => _edit(group),
              icon: const Icon(Icons.edit),
              label: Text(tr('Beddel', 'Edit'))),
          TextButton.icon(
              onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
                  builder: (_) => MembersScreen(group: group))),
              icon: const Icon(Icons.people),
              label: Text(tr('Xubnaha', 'Members'))),
        ]),
        const SizedBox(height: 8),
      ]),
    );
  }
}
