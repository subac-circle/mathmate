import 'package:flutter/material.dart';

import '../../core/settings/app_prefs.dart';
import '../../data/models/saved_set.dart';
import '../../data/repositories/group_repository.dart';
import '../exercises/worksheet.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  late final Future<List<SavedSet>> _history = repository.history();

  /// Selected group, or null for all groups.
  int? _group;

  void _open(SavedSet set) =>
      Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          appBar: AppBar(
            title: Column(children: [
              Text(set.groupName),
              Text(set.stamp,
                  style:
                      const TextStyle(fontSize: 13, color: Colors.white70)),
            ]),
          ),
          body: Worksheet(questions: set.questions),
        ),
      ));

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(tr('Taariikhda', 'History'))),
        body: FutureBuilder<List<SavedSet>>(
          future: _history,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(child: Text('${snapshot.error}'));
            }
            final all = snapshot.data;
            if (all == null) {
              return const Center(child: CircularProgressIndicator());
            }
            if (all.isEmpty) {
              return Center(
                  child: Text(tr('Weli xisaab lama kaydin',
                      'No saved exercises yet')));
            }
            final names = {for (final s in all) s.groupId: s.groupName};
            final shown = [
              for (final s in all)
                if (_group == null || s.groupId == _group) s,
            ];
            return ListView(
              padding: const EdgeInsets.all(12),
              children: [
                Wrap(spacing: 8, children: [
                  ChoiceChip(
                    label: Text(tr('Dhammaan', 'All')),
                    selected: _group == null,
                    onSelected: (_) => setState(() => _group = null),
                  ),
                  for (final g in names.entries)
                    ChoiceChip(
                      label: Text(g.value),
                      selected: _group == g.key,
                      onSelected: (_) => setState(() => _group = g.key),
                    ),
                ]),
                for (final set in shown)
                  Card(
                    child: ListTile(
                      title: Text(set.groupName,
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text('${set.stamp}\n'
                          '${{for (final q in set.questions) q.operation.symbol}.join(', ')}'
                          ' • ${set.questions.length} '
                          '${tr('su’aalood', 'questions')}'),
                      isThreeLine: true,
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _open(set),
                    ),
                  ),
              ],
            );
          },
        ),
      );
}
