import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/settings/app_prefs.dart';
import '../../core/theme/app_theme.dart';
import '../../services/sync_service.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _run(Future<String?> Function() action) async {
    setState(() => _busy = true);
    String? message;
    try {
      message = await action();
    } on AuthException catch (e) {
      message = e.message;
    } catch (e) {
      message = tr('Internet ma jiro ama khalad ayaa dhacay',
          'No internet, or something went wrong');
    }
    if (!mounted) return;
    setState(() => _busy = false);
    if (message != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Future<String?> _enter(bool signUp) async {
    final auth = Supabase.instance.client.auth;
    final email = _email.text.trim();
    if (signUp) {
      final result =
          await auth.signUp(email: email, password: _password.text);
      if (result.session == null) {
        return tr('Email-kaaga fur oo xaqiiji, kadib Login',
            'Confirm your email, then log in');
      }
    } else {
      await auth.signInWithPassword(email: email, password: _password.text);
    }
    await syncService.sync();
    return null;
  }

  InputDecoration _box(String label, IconData icon) => InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      );

  List<Widget> _signedOut() => [
        TextField(
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          decoration: _box('Email', Icons.email_outlined),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _password,
          obscureText: true,
          decoration:
              _box(tr('Furaha sirta (6+)', 'Password (6+)'), Icons.lock_outline),
        ),
        const SizedBox(height: 20),
        FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.coral),
            onPressed: _busy ? null : () => _run(() => _enter(false)),
            child: const Text('Login')),
        const SizedBox(height: 10),
        FilledButton(
            onPressed: _busy ? null : () => _run(() => _enter(true)),
            child: const Text('Sign up')),
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(tr('Ku sii wad marti ahaan', 'Continue as guest'))),
      ];

  List<Widget> _signedIn(String email, SyncState state) => [
        Text(email, textAlign: TextAlign.center),
        const SizedBox(height: 12),
        Text(
          switch (state) {
            SyncState.synced => tr('Xogta waa la keydiyey ✓', 'Synced ✓'),
            SyncState.conflict => tr('Telefoonka iyo cloud-ka way kala duwan yihiin. Midkee la hayaa?',
                'Phone and cloud differ. Which do you keep?'),
            _ => tr('Weli lama sync gareyn', 'Not synced yet'),
          },
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        if (state == SyncState.conflict) ...[
          FilledButton(
              onPressed: () => syncService.sync(keepPhone: true),
              child: Text(tr('Hay telefoonka', 'Keep phone data'))),
          const SizedBox(height: 8),
          FilledButton(
              onPressed: () => syncService.sync(keepPhone: false),
              child: Text(tr('Hay cloud-ka', 'Keep cloud data'))),
        ] else
          FilledButton(
              onPressed: () => syncService.sync(),
              child: Text(tr('Hadda sync garee', 'Sync now'))),
        TextButton(
          onPressed: _busy
              ? null
              : () => _run(() async => await syncService.signOut()
                  ? null
                  : tr('Marka hore sync garee (internet ayaa loo baahan yahay)',
                      'Sync first (internet needed)')),
          child: const Text('Sign out'),
        ),
      ];

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: Text(tr('Koontada', 'Account')),
          shape: const Border(),
        ),
        body: ValueListenableBuilder<SyncState>(
          valueListenable: syncService.state,
          builder: (context, state, _) {
            final user = syncService.signedIn
                ? Supabase.instance.client.auth.currentUser
                : null;
            return ListView(
              children: [
                Container(
                  padding: const EdgeInsets.only(bottom: 28, top: 12),
                  decoration: const BoxDecoration(
                    color: AppColors.blue,
                    borderRadius:
                        BorderRadius.vertical(bottom: Radius.circular(60)),
                  ),
                  child: Column(children: [
                    const CircleAvatar(
                      radius: 52,
                      backgroundColor: AppColors.cream,
                      backgroundImage: AssetImage('assets/icon/logo.png'),
                    ),
                    const SizedBox(height: 10),
                    const Text.rich(
                      TextSpan(text: 'Math', children: [
                        TextSpan(
                            text: 'Mate',
                            style: TextStyle(color: AppColors.coral)),
                      ]),
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 32,
                          fontWeight: FontWeight.w900),
                    ),
                    const Text('Math Teacher Assistant',
                        style: TextStyle(color: Colors.white)),
                  ]),
                ),
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: user == null
                        ? _signedOut()
                        : _signedIn(user.email ?? '', state),
                  ),
                ),
              ],
            );
          },
        ),
      );
}
