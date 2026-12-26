import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:seja_um_heroi/pages/login.dart';
import 'package:seja_um_heroi/services/app_services.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  testWidgets('login offers demo mode and entering it shows seeded cases', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final services = AppServices.firebaseUnavailable(StateError('no config'));

    await tester.pumpWidget(MaterialApp(home: Login(services: services)));
    await tester.pump();

    // Firebase failure is surfaced, demo remains available.
    expect(find.textContaining('Firebase indisponível'), findsOneWidget);
    expect(find.text('Entrar em modo demo'), findsOneWidget);
    expect(find.text('Entrar'), findsOneWidget);
    expect(find.text('Não tenho cadastro'), findsOneWidget);

    await tester.tap(find.text('Entrar em modo demo'));
    await tester.pumpAndSettle();

    // Home in demo mode: banner, seeded fictional cases, welcome copy.
    expect(find.text('Modo demo — dados fictícios'), findsOneWidget);
    expect(find.text('Bem Vindo!'), findsOneWidget);
    expect(find.textContaining('Total de 4 casos'), findsOneWidget);
    expect(find.text('ONG Exemplo Patinhas'), findsWidgets);
  });
}
