import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

/// Handles Android back gesture/button consistently across all screens.
///
/// - Normal mode: always navigates up the GoRouter stack; if no route is left,
///   falls back to `/dashboard` instead of closing the app.
/// - Dashboard mode (`isDashboard: true`): requires double-back within 2 s to
///   exit the app; first press shows a SnackBar hint.
class AppBackHandler extends StatefulWidget {
  final Widget child;
  final bool isDashboard;

  const AppBackHandler({
    super.key,
    required this.child,
    this.isDashboard = false,
  });

  @override
  State<AppBackHandler> createState() => _AppBackHandlerState();
}

class _AppBackHandlerState extends State<AppBackHandler> {
  DateTime? _lastBackPressTime;

  Future<bool> _onWillPop() async {
    if (widget.isDashboard) {
      final now = DateTime.now();
      final isDoublePress = _lastBackPressTime != null &&
          now.difference(_lastBackPressTime!) < const Duration(seconds: 2);

      if (isDoublePress) {
        await SystemNavigator.pop();
        return false;
      }

      _lastBackPressTime = now;
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(
              content: Text('Çıkmak için tekrar geri basın'),
              duration: Duration(seconds: 2),
              behavior: SnackBarBehavior.floating,
            ),
          );
      }
      return false;
    }

    // Normal mode: pop if possible, otherwise go to dashboard
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/dashboard');
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (!didPop) {
          await _onWillPop();
        }
      },
      child: widget.child,
    );
  }
}
