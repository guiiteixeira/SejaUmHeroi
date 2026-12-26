import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../services/app_mode.dart';
import '../services/app_services.dart';
import 'home.dart';
import 'login.dart';

class Splash extends StatefulWidget {
  const Splash({super.key, required this.services});

  final AppServices services;

  @override
  State<Splash> createState() => _SplashState();
}

class _SplashState extends State<Splash> {
  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual, overlays: []);
    _route();
  }

  Future<void> _route() async {
    await Future<void>.delayed(const Duration(seconds: 4));
    if (!mounted) return;

    AppUser? firebaseUser;
    if (widget.services.firebaseAvailable && !widget.services.forceDemo) {
      try {
        firebaseUser = await widget.services.firebaseAuth!.currentUser();
      } catch (_) {
        firebaseUser = null;
      }
    }
    if (!mounted) return;

    final destination = resolveLaunch(
      forceDemo: widget.services.forceDemo,
      firebaseAvailable: widget.services.firebaseAvailable,
      hasFirebaseUser: firebaseUser != null,
    );

    final Widget next = switch (destination) {
      LaunchDestination.demoHome => MyHomePage(
        title: 'Seja um Herói',
        services: widget.services,
        user: widget.services.demoAuth.enterDemo(),
      ),
      LaunchDestination.firebaseHome => MyHomePage(
        title: 'Seja um Herói',
        services: widget.services,
        user: firebaseUser!,
      ),
      LaunchDestination.login => Login(services: widget.services),
    };

    await Navigator.pushReplacement(
      context,
      MaterialPageRoute<void>(builder: (context) => next),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: Center(
        child: SizedBox(
          width: 210,
          height: 210,
          child: Image.asset('img/logo.png'),
        ),
      ),
    );
  }
}
