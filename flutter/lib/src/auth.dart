import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'house_motion.dart';
import 'tokens.g.dart';

/// Shows the appropriate app-provided page for the current sign-in state.
/// Sign-in, account storage and service errors stay with the app.
class HouseAuthGate extends StatelessWidget {
  const HouseAuthGate({
    super.key,
    required ValueListenable<bool> signedIn,
    required this.signedInBuilder,
    required this.signedOutBuilder,
  }) : _signedIn = signedIn,
       _stream = null,
       _initiallySignedIn = false;

  const HouseAuthGate.stream({
    super.key,
    required Stream<bool> signedIn,
    required this.signedInBuilder,
    required this.signedOutBuilder,
    bool initiallySignedIn = false,
  }) : _stream = signedIn,
       _initiallySignedIn = initiallySignedIn,
       _signedIn = null;

  final ValueListenable<bool>? _signedIn;
  final Stream<bool>? _stream;
  final bool _initiallySignedIn;
  final WidgetBuilder signedInBuilder;
  final WidgetBuilder signedOutBuilder;

  @override
  Widget build(BuildContext context) {
    if (_signedIn case final source?) {
      return ValueListenableBuilder(
        valueListenable: source,
        builder: (context, signedIn, _) => _page(context, signedIn),
      );
    }
    return StreamBuilder<bool>(
      stream: _stream,
      initialData: _initiallySignedIn,
      builder: (context, snapshot) =>
          _page(context, !snapshot.hasError && snapshot.data == true),
    );
  }

  Widget _page(BuildContext context, bool signedIn) => KeyedSubtree(
    key: ValueKey(signedIn),
    child: (signedIn ? signedInBuilder : signedOutBuilder)(context),
  );
}

class HouseSignOutButton extends StatefulWidget {
  const HouseSignOutButton({
    super.key,
    required this.onSignOut,
    this.confirm = true,
  });

  final Future<void> Function() onSignOut;
  final bool confirm;

  @override
  State<HouseSignOutButton> createState() => _HouseSignOutButtonState();
}

class _HouseSignOutButtonState extends State<HouseSignOutButton> {
  bool _busy = false;

  Future<void> _signOut() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final confirmed =
          !widget.confirm ||
          await showDialog<bool>(
                context: context,
                animationStyle: AnimationStyle(
                  duration: HouseMotion.duration(context, HouseMotion.base),
                  reverseDuration: HouseMotion.duration(
                    context,
                    HouseMotion.fast,
                  ),
                ),
                builder: (context) => AlertDialog(
                  title: const Text('Sign out?'),
                  content: const Text('You can sign back in any time.'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('Cancel'),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text('Sign out'),
                    ),
                  ],
                ),
              ) ==
              true;
      if (confirmed && mounted) await widget.onSignOut();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    onPressed: _busy ? null : _signOut,
    style: OutlinedButton.styleFrom(foregroundColor: HsStatus.danger),
    icon: const Icon(Icons.logout),
    label: const Text('Sign out'),
  );
}
