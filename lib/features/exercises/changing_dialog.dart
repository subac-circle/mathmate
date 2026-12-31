import 'package:flutter/material.dart';

import '../../core/settings/app_prefs.dart';

/// Counts down for three seconds. Pops true when done, false on Cancel.
class ChangingDialog extends StatefulWidget {
  const ChangingDialog({super.key});

  @override
  State<ChangingDialog> createState() => _ChangingDialogState();
}

class _ChangingDialogState extends State<ChangingDialog>
    with SingleTickerProviderStateMixin {
  late final _controller =
      AnimationController(vsync: this, duration: const Duration(seconds: 3));

  @override
  void initState() {
    super.initState();
    _controller.forward().whenComplete(() {
      if (mounted) _close(true);
    });
  }

  // Never pop twice: the dialog may already be closing.
  void _close(bool result) {
    if (ModalRoute.of(context)?.isCurrent ?? false) {
      Navigator.pop(context, result);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(tr('Waa la beddelayaa...', 'Changing...')),
        content: AnimatedBuilder(
          animation: _controller,
          builder: (_, __) =>
              LinearProgressIndicator(value: _controller.value),
        ),
        actions: [
          TextButton(
            onPressed: () => _close(false),
            child: Text(tr('Ka noqo', 'Cancel')),
          ),
        ],
      );
}
