import 'package:material_ui/material_ui.dart';

import '../resources/colors.dart';

/// Replacement for the unmaintained `rflutter_alert` dialogs used in 2020,
/// keeping the same Portuguese copy and primary-color button.
Future<void> showAppAlert(
  BuildContext context, {
  required String title,
  required String description,
  String buttonText = 'Ok',
  VoidCallback? onButtonPressed,
}) {
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(title),
      content: Text(description),
      actions: <Widget>[
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: primary),
          onPressed: () {
            Navigator.of(dialogContext).pop();
            onButtonPressed?.call();
          },
          child: Text(
            buttonText,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    ),
  );
}

/// Banner making it obvious the session is demo mode with fictional data.
class DemoBanner extends StatelessWidget {
  const DemoBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: secondary,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: const Text(
        'Modo demo — dados fictícios',
        textAlign: TextAlign.center,
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
    );
  }
}
