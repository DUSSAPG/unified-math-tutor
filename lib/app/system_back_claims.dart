import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Keeps Android delivering system Back to Flutter while a screen has
/// claimed it (F-18-1).
///
/// On Android with predictive back (the default for apps targeting API 36),
/// Back only reaches Flutter while the framework has told the engine it
/// handles Back via [SystemNavigator.setFrameworkHandlesBack]. By default
/// [WidgetsApp] reports the latest [NavigationNotification], i.e. whether the
/// Navigator that last changed can pop. Practice lives on a shell-branch root
/// page, so after any root-Navigator change (for example its own Exit
/// Session dialog closing) the root reports "cannot pop" and Android then
/// finishes the Activity on the next Back without asking Flutter.
///
/// Installed as `MaterialApp.router(onNavigationNotification: ...)`, this
/// reports `canHandlePop || any claim is active`, with the same lifecycle
/// guard as the framework default. A claim never changes what Flutter does
/// with a Back it receives; it only ensures the Back is received.
abstract final class SystemBackClaims {
  static final Set<Object> _owners = <Object>{};
  static bool _navigatorCanHandlePop = false;

  /// Whether any owner currently claims system Back.
  static bool get isClaimed => _owners.isNotEmpty;

  /// The value last sent to the engine, or null if none was sent.
  @visibleForTesting
  static bool? lastReported;

  /// For `MaterialApp.router(onNavigationNotification: ...)`.
  static bool onNavigationNotification(NavigationNotification notification) {
    _navigatorCanHandlePop = notification.canHandlePop;
    _report();
    return true;
  }

  /// Registers or releases [owner]'s claim.
  static void setClaim(Object owner, bool claimed) {
    final changed = claimed ? _owners.add(owner) : _owners.remove(owner);
    if (changed) _report();
  }

  static void _report() {
    switch (WidgetsBinding.instance.lifecycleState) {
      case null:
      case AppLifecycleState.detached:
        // Same as the framework default: the engine is not ready.
        return;
      case AppLifecycleState.inactive:
      case AppLifecycleState.resumed:
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
        final value = _navigatorCanHandlePop || _owners.isNotEmpty;
        lastReported = value;
        SystemNavigator.setFrameworkHandlesBack(value);
    }
  }

  @visibleForTesting
  static void resetForTests() {
    _owners.clear();
    _navigatorCanHandlePop = false;
    lastReported = null;
  }
}
