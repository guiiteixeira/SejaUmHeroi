import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../resources/colors.dart';
import '../services/app_services.dart';
import '../widgets/app_alert.dart';
import 'home.dart';
import 'register.dart';

class Login extends StatefulWidget {
  const Login({super.key, required this.services});

  final AppServices services;

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  final email = TextEditingController();
  final senha = TextEditingController();

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.manual,
      overlays: SystemUiOverlay.values,
    );
  }

  @override
  void dispose() {
    email.dispose();
    senha.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final auth = widget.services.firebaseAuth;
    if (auth == null) {
      await showAppAlert(
        context,
        title: 'Erro ao efetuar login',
        description:
            'Firebase indisponível neste dispositivo. Você ainda pode '
            'entrar em modo demo.',
      );
      return;
    }
    try {
      final user = await auth.signIn(email.text.trim(), senha.text);
      if (!mounted) return;
      await Navigator.pushReplacement(
        context,
        MaterialPageRoute<void>(
          builder: (context) => MyHomePage(
            title: 'Seja um Herói',
            services: widget.services,
            user: user,
          ),
        ),
      );
    } catch (error) {
      debugPrint('Login failed: $error');
      if (!mounted) return;
      await showAppAlert(
        context,
        title: 'Erro ao efetuar login',
        description: 'Email ou senha inválidos',
      );
    }
  }

  Future<void> _enterDemo() async {
    final user = widget.services.demoAuth.enterDemo();
    await Navigator.pushReplacement(
      context,
      MaterialPageRoute<void>(
        builder: (context) => MyHomePage(
          title: 'Seja um Herói',
          services: widget.services,
          user: user,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final maxWidth = MediaQuery.of(context).size.width * 0.8;
    final firebaseAvailable = widget.services.firebaseAvailable;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Container(
          margin: const EdgeInsets.only(top: 100),
          child: Center(
            child: Column(
              children: <Widget>[
                Image.asset('img/logo.png', height: 200, width: 200),
                if (!firebaseAvailable)
                  Container(
                    width: maxWidth,
                    margin: const EdgeInsets.only(top: 20),
                    child: const Text(
                      'Firebase indisponível neste dispositivo. '
                      'Você ainda pode entrar em modo demo.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: primary),
                    ),
                  ),
                Container(
                  width: maxWidth,
                  margin: const EdgeInsets.only(top: 20),
                  child: const Text(
                    'Email',
                    textAlign: TextAlign.left,
                    style: TextStyle(
                      color: secondary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                SizedBox(
                  width: maxWidth,
                  child: TextField(
                    controller: email,
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      hintText: 'Digite seu email',
                    ),
                  ),
                ),
                Container(
                  width: maxWidth,
                  margin: const EdgeInsets.only(top: 20),
                  child: const Text(
                    'Senha',
                    style: TextStyle(
                      color: secondary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                SizedBox(
                  width: maxWidth,
                  child: TextField(
                    obscureText: true,
                    controller: senha,
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      hintText: 'Digite sua senha',
                    ),
                  ),
                ),
                Container(
                  width: maxWidth,
                  margin: const EdgeInsets.only(top: 15),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primary.shade900,
                    ),
                    onPressed: _login,
                    child: const Text(
                      'Entrar',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                Container(
                  width: maxWidth,
                  margin: const EdgeInsets.only(top: 10),
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: primary.shade900,
                      side: BorderSide(color: primary.shade900),
                    ),
                    onPressed: _enterDemo,
                    child: const Text(
                      'Entrar em modo demo',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                Container(
                  margin: const EdgeInsets.only(top: 50, bottom: 40),
                  child: InkWell(
                    child: Text(
                      'Não tenho cadastro',
                      style: TextStyle(
                        color: primary.shade900,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (context) =>
                              Register(services: widget.services),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
