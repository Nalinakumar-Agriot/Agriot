import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppExitGuard extends StatelessWidget {
  final Widget child;

  const AppExitGuard({super.key, required this.child});

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    onPopInvokedWithResult: (didPop, result) {
      if (didPop) return;
      _confirmExit(context);
    },
    child: child,
  );

  void _confirmExit(BuildContext context) {
    showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Exit app?'),
        content: const Text('Are you sure you want to exit the app?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Stay'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Exit'),
          ),
        ],
      ),
    ).then((shouldExit) {
      if (shouldExit == true) SystemNavigator.pop();
    });
  }
}
