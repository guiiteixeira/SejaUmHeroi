import 'package:material_ui/material_ui.dart';

import 'colors.dart';
import 'config.dart';

/// Snapshot of the font/theme preferences a screen renders with.
class Preferences {
  const Preferences({
    required this.primaryColor,
    required this.secondaryColor,
    required this.fontP,
    required this.fontT,
    required this.fontST,
  });

  final Color primaryColor;
  final Color secondaryColor;
  final double fontP;
  final double fontT;
  final double fontST;

  static const Preferences defaults = Preferences(
    primaryColor: primary,
    secondaryColor: secondary,
    fontP: 14,
    fontT: 16,
    fontST: 22,
  );

  static Future<Preferences> load() async {
    final config = Config.instance();
    return Preferences(
      primaryColor: await config.getPrimary(),
      secondaryColor: await config.getSecondary(),
      fontP: await config.getPFont(),
      fontT: await config.getTFont(),
      fontST: await config.getSTFont(),
    );
  }
}
