import 'package:flutter/material.dart';

import '../../core/settings/app_prefs.dart';
import '../../data/models/math_group.dart';
import '../../data/repositories/group_repository.dart';
import '../groups/group_form_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late Future<List<MathGroup>> _groups = repository.all();

  Future<void> _change(AppPrefs prefs) async {
    appPrefs.value = prefs;
    try {
      await repository.savePrefs(prefs);
    } catch (e) {
      debugPrint('Could not save preferences: $e');
    }
  }

  Future<void> _edit(MathGroup group) async {
    await Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) =>
          GroupFormScreen(repository: repository, group: group),
    ));
    if (mounted) {
      setState(() {
        _groups = repository.all();
      });
    }
  }

  Future<void> _clearHistory() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tr('Tirtir taariikhda oo dhan?', 'Clear all history?')),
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
    await repository.clearHistory();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(tr('Waa la tirtiray', 'History cleared'))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final prefs = appPrefs.value;
    return Scaffold(
      appBar: AppBar(title: Text(tr('Habaynta', 'Settings'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(tr('Luuqadda', 'Language')),
          const SizedBox(height: 8),
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: true, label: Text('Soomaali')),
              ButtonSegment(value: false, label: Text('English')),
            ],
            selected: {prefs.somali},
            onSelectionChanged: (s) => _change(prefs.copyWith(somali: s.first)),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(tr('Muuqaal madow', 'Dark mode')),
            value: prefs.dark,
            onChanged: (v) => _change(prefs.copyWith(dark: v)),
          ),
          const Divider(),
          Text(tr('Beddel xisaabta cusub ee ardayda',
              'Change new exercises for students')),
          FutureBuilder<List<MathGroup>>(
            future: _groups,
            builder: (context, snapshot) => Column(children: [
              for (final group in snapshot.data ?? const <MathGroup>[])
                Card(
                  child: ListTile(
                    title: Text(group.name),
                    subtitle: Text(group.className),
                    trailing: const Icon(Icons.tune),
                    onTap: () => _edit(group),
                  ),
                ),
            ]),
          ),
          const Divider(),
          TextButton.icon(
            onPressed: _clearHistory,
            icon: const Icon(Icons.delete_outline),
            label: Text(tr('Tirtir taariikhda', 'Clear history')),
          ),
        ],
      ),
    );
  }
}
