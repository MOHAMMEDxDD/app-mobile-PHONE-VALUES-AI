import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/config/app_config.dart';
import '../core/i18n/strings.dart';
import '../services/api_service.dart';

class SettingsProvider extends ChangeNotifier {
  String lang = 'fr';
  ThemeMode themeMode = ThemeMode.system;
  String baseUrl = AppConfig.defaultBaseUrl;
  bool onboardingDone = false;
  SharedPreferences? _p;

  ApiService get api => ApiService(baseUrl);
  bool get isRtl => lang == 'ar';

  Future<void> load() async {
    _p = await SharedPreferences.getInstance();
    lang = _p!.getString('lang') ?? 'fr';
    baseUrl = _p!.getString('baseUrl') ?? AppConfig.defaultBaseUrl;
    onboardingDone = _p!.getBool('onboardingDone') ?? false;
    themeMode = ThemeMode.values[_p!.getInt('theme') ?? 0];
  }

  String t(String key, [Map<String, String> args = const {}]) {
    var s = kStrings[lang]?[key] ?? kStrings['en']?[key] ?? key;
    args.forEach((k, v) => s = s.replaceAll('{$k}', v));
    return s;
  }

  Future<void> setLang(String v) async { lang = v; await _p?.setString('lang', v); notifyListeners(); }
  Future<void> setTheme(ThemeMode m) async { themeMode = m; await _p?.setInt('theme', m.index); notifyListeners(); }
  Future<void> setBaseUrl(String v) async { baseUrl = v.trim(); await _p?.setString('baseUrl', baseUrl); notifyListeners(); }
  Future<void> finishOnboarding() async { onboardingDone = true; await _p?.setBool('onboardingDone', true); notifyListeners(); }
}
