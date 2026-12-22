import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'settings_provider.dart';

extension Tr on BuildContext {
  /// Translate (rebuilds the widget when the language changes).
  String tr(String key, [Map<String, String> args = const {}]) => watch<SettingsProvider>().t(key, args);
}
