import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The two widgets, by the name the Android side knows them by.
enum HomeWidgetKind { today, nextDeadline }

/// Bridge to the Android home-screen widgets (HomeWidgets.kt). Behind an
/// interface so tests and a later iOS build can swap it.
abstract class HomeWidgets {
  /// Stores the snapshot (JSON) and redraws the widgets.
  Future<void> save(String snapshot);

  /// Asks the launcher to add a widget; it shows its own confirmation. False
  /// when the launcher cannot do that.
  Future<bool> add(HomeWidgetKind kind);

  /// Calls [onRoute] with the page of a tapped widget. A tap that started the
  /// app is delivered as well.
  Future<void> listenForTaps(void Function(String route) onRoute);
}

class ChannelHomeWidgets implements HomeWidgets {
  static const _channel = MethodChannel('com.sanjay.backbench/widgets');

  @override
  Future<void> save(String snapshot) => _channel.invokeMethod('save', snapshot);

  @override
  Future<bool> add(HomeWidgetKind kind) async =>
      await _channel.invokeMethod<bool>('add', kind.name) ?? false;

  @override
  Future<void> listenForTaps(void Function(String route) onRoute) async {
    _channel.setMethodCallHandler((call) async {
      final route = call.arguments;
      if (call.method == 'open' && route is String) onRoute(route);
    });
    final first = await _channel.invokeMethod<String>('takeRoute');
    if (first != null) onRoute(first);
  }
}

final homeWidgetsProvider = Provider<HomeWidgets>(
  (ref) => ChannelHomeWidgets(),
);

/// The pages a widget may open. Other apps can start ours with any text, so
/// everything else is ignored.
bool isWidgetRoute(String route) =>
    route == '/' ||
    route == '/deadlines' ||
    RegExp(r'^/deadline/\d{1,9}$').hasMatch(route) ||
    RegExp(r'^/subjects/[A-Za-z0-9]{1,20}$').hasMatch(route);
