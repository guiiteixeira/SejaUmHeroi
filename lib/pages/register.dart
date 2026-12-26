import 'package:email_validator/email_validator.dart';
import 'package:material_ui/material_ui.dart';

import '../resources/colors.dart';
import '../services/app_services.dart';
import '../services/auth_service.dart';
import '../widgets/app_alert.dart';
import 'home.dart';

class Register extends StatefulWidget {
  const Register({super.key, required this.services});

  final AppServices services;

  @override
  State<Register> createState() => _RegisterState();
}

class _RegisterState extends State<Register> {
  final name = TextEditingController();
  final email = TextEditingController();
  final senha = TextEditingController();
  final confirm = TextEditingController();

  @override
  void dispose() {
    name.dispose();
    email.dispose();
    senha.dispose();
    confirm.dispose();
    super.dispose();
  }

  Future<void> _alertError(String error) {
    return showAppAlert(
      context,
      title: 'Erro ao cadastrar',
      description: error,
    );
  }

  Future<void> _register() async {
    final nameStr = name.text.trim();
    final emailStr = email.text.trim();

    if (nameStr.length < 6) {
      await _alertError('Nome deve conter o mínimo 6 caracteres');
      return;
    }
    if (!EmailValidator.validate(emailStr)) {
      await _alertError('Email inválido');
      return;
    }
    if (senha.text != confirm.text) {
      await _alertError('Senhas não correspondem');
      return;
    }

    final auth = widget.services.firebaseAuth;
    if (auth == null) {
      await _alertError(
        'Firebase indisponível neste dispositivo. Volte e entre em '
        'modo demo.',
      );
      return;
    }

    try {
      final user = await auth.signUp(nameStr, emailStr, senha.text);
      if (!mounted) return;
      await showAppAlert(
        context,
        title: 'Cadastro efetuado',
        description: 'Cadastro efetuado com sucesso',
        buttonText: 'Prosseguir',
        onButtonPressed: () {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute<void>(
              builder: (context) => MyHomePage(
                title: 'Seja um Herói',
                services: widget.services,
                user: user,
              ),
            ),
          );
        },
      );
    } on EmailAlreadyRegisteredException {
      if (!mounted) return;
      await _alertError('Email já cadastrado');
    } catch (error) {
      debugPrint('Register failed: $error');
      if (!mounted) return;
      await _alertError(
        'Não foi possível efetuar o cadastro, tente novamente mais tarde',
      );
    }
  }

  Widget _label(double maxWidth, String text) {
    return Container(
      width: maxWidth,
      margin: const EdgeInsets.only(top: 20),
      child: Text(
        text,
        style: const TextStyle(color: secondary, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _field(
    double maxWidth,
    TextEditingController controller,
    String hint, {
    bool obscure = false,
  }) {
    return SizedBox(
      width: maxWidth,
      child: TextField(
        controller: controller,
        obscureText: obscure,
        decoration: InputDecoration(border: InputBorder.none, hintText: hint),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final maxWidth = MediaQuery.of(context).size.width * 0.8;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Container(
          margin: const EdgeInsets.only(top: 100),
          child: Center(
            child: Column(
              children: <Widget>[
                Container(
                  margin: const EdgeInsets.only(bottom: 30),
                  child: Text(
                    'Criar uma nova conta',
                    style: TextStyle(
                      color: primary.shade900,
                      fontWeight: FontWeight.bold,
                      fontSize: 22,
                    ),
                  ),
                ),
                _label(maxWidth, 'Nome'),
                _field(maxWidth, name, 'Digite seu nome'),
                _label(maxWidth, 'Email'),
                _field(maxWidth, email, 'Digite seu email'),
                _label(maxWidth, 'Senha'),
                _field(maxWidth, senha, 'Digite sua senha', obscure: true),
                _label(maxWidth, 'Confirmar senha'),
                _field(
                  maxWidth,
                  confirm,
                  'Digite sua senha novamente',
                  obscure: true,
                ),
                Container(
                  width: maxWidth,
                  margin: const EdgeInsets.only(top: 40, bottom: 40),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primary.shade900,
                    ),
                    onPressed: _register,
                    child: const Text(
                      'Enviar',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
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
