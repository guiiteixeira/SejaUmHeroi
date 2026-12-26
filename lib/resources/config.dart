import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'colors.dart';

/// Font-size and theme preferences, persisted in shared_preferences under
/// the original 2020 keys (`font`, `theme`).
class Config {
  Config._();

  static final Config _instance = Config._();

  static Config instance() => _instance;

  final double normalPFont = 14;
  final double normalTFontAumentadaPFont = 16;
  final double normalSTFont = 22;
  final double aumentadaTFont = 18;
  final double aumentadaSTFont = 24;

  Future<double> getPFont() async {
    if ((await getFontPreference()) == 'Normal') {
      return normalPFont;
    }
    return normalTFontAumentadaPFont;
  }

  Future<double> getTFont() async {
    if ((await getFontPreference()) == 'Normal') {
      return normalTFontAumentadaPFont;
    }
    return aumentadaTFont;
  }

  Future<double> getSTFont() async {
    if ((await getFontPreference()) == 'Normal') {
      return normalSTFont;
    }
    return aumentadaSTFont;
  }

  Future<Color> getSecondary() async {
    if ((await getTheme()) == 'Dark') {
      return Colors.black;
    }
    return secondary;
  }

  Future<Color> getPrimary() async {
    if ((await getTheme()) == 'Dark') {
      return Colors.black;
    }
    return primary.shade900;
  }

  Future<String> getFontPreference() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('font') ?? 'Normal';
  }

  Future<String> getTheme() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('theme') ?? 'Colorido';
  }
}
