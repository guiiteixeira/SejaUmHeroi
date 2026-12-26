import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import 'pages/splash.dart';
import 'resources/colors.dart';
import 'services/app_services.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  AppServices services;
  try {
    await Firebase.initializeApp();
    services = AppServices.firebaseAvailable();
  } catch (error) {
    // Missing/invalid Firebase config (e.g. no GoogleService-Info.plist on
    // iOS yet) must not crash to a blank screen: the login screen shows a
    // clear message and demo mode stays available.
    services = AppServices.firebaseUnavailable(error);
  }

  runApp(MyApp(services: services));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, required this.services});

  final AppServices services;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Seja Um Herói',
      theme: ThemeData(
        primarySwatch: primary,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: Splash(services: services),
    );
  }
}
