import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/case.dart';
import '../resources/preferences.dart';
import '../services/app_mode.dart';
import '../widgets/app_alert.dart';

class Details extends StatefulWidget {
  const Details({
    super.key,
    required this.title,
    required this.user,
    required this.casee,
  });

  final String title;
  final AppUser user;
  final Case casee;

  @override
  State<Details> createState() => _DetailsState();
}

class _DetailsState extends State<Details> {
  Preferences prefs = Preferences.defaults;

  @override
  void initState() {
    super.initState();
    Preferences.load().then((loaded) {
      if (!mounted) return;
      setState(() => prefs = loaded);
    });
  }

  Future<void> _alertError(String error) {
    return showAppAlert(
      context,
      title: 'Erro ao entrar em contato',
      description: error,
    );
  }

  Widget _sectionTitle(double screenWidth, String text) {
    return Container(
      width: screenWidth * 0.9,
      margin: const EdgeInsets.only(top: 24, bottom: 8),
      child: Text(
        text,
        style: TextStyle(
          color: prefs.secondaryColor,
          fontSize: prefs.fontST,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _label(double width, String text) {
    return Container(
      width: width,
      margin: const EdgeInsets.only(top: 16),
      child: Text(
        text,
        style: TextStyle(
          color: prefs.secondaryColor,
          fontSize: prefs.fontT,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final casee = widget.casee;

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(50),
        child: AppBar(
          title: Center(
            child: Text(
              widget.title,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ),
      body: Column(
        children: <Widget>[
          if (widget.user.isDemo) const DemoBanner(),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: <Widget>[
                  _sectionTitle(screenWidth, casee.title),
                  Card(
                    child: Column(
                      children: <Widget>[
                        _label(screenWidth * 0.9, 'ONG:'),
                        Container(
                          width: screenWidth * 0.9,
                          margin: const EdgeInsets.only(top: 8),
                          child: Text(
                            casee.ong.name,
                            style: TextStyle(fontSize: prefs.fontP),
                          ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            _label(screenWidth * 0.45, 'Local:'),
                            _label(screenWidth * 0.45, 'Valor:'),
                          ],
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            Container(
                              width: screenWidth * 0.45,
                              margin: const EdgeInsets.only(top: 8, bottom: 24),
                              child: Text(
                                '${casee.ong.city} - ${casee.ong.state}',
                                style: TextStyle(fontSize: prefs.fontP),
                              ),
                            ),
                            Container(
                              width: screenWidth * 0.45,
                              margin: const EdgeInsets.only(top: 8, bottom: 24),
                              child: Text(
                                '${casee.value}',
                                style: TextStyle(fontSize: prefs.fontP),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  _sectionTitle(screenWidth, 'Descrição'),
                  Card(
                    child: Container(
                      width: screenWidth * 0.9,
                      margin: const EdgeInsets.all(16),
                      child: Text(
                        casee.description,
                        style: TextStyle(fontSize: prefs.fontP),
                      ),
                    ),
                  ),
                  _sectionTitle(screenWidth, 'Salve o dia!'),
                  Card(
                    child: Column(
                      children: <Widget>[
                        Container(
                          width: screenWidth * 0.9,
                          margin: const EdgeInsets.only(top: 16),
                          child: Text(
                            'Entre em contato:',
                            style: TextStyle(fontSize: prefs.fontP),
                          ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            Container(
                              margin: const EdgeInsets.only(
                                top: 8,
                                bottom: 16,
                                right: 8,
                              ),
                              width: screenWidth * 0.4,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: prefs.primaryColor,
                                ),
                                onPressed: () async {
                                  final emailUri = Uri(
                                    scheme: 'mailto',
                                    path: casee.ong.email,
                                    queryParameters: <String, String>{
                                      'subject': casee.title,
                                    },
                                  );
                                  final launched = await launchUrl(emailUri);
                                  if (!launched && mounted) {
                                    await _alertError(
                                      'Não foi possível abrir o email',
                                    );
                                  }
                                },
                                child: Text(
                                  'Email',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: prefs.fontP,
                                  ),
                                ),
                              ),
                            ),
                            Container(
                              width: screenWidth * 0.4,
                              margin: const EdgeInsets.only(
                                top: 8,
                                bottom: 16,
                                left: 8,
                              ),
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: prefs.primaryColor,
                                ),
                                onPressed: () async {
                                  final whatsappUri = Uri.parse(
                                    'whatsapp://send?phone='
                                    '${casee.ong.whatsapp}',
                                  );
                                  final launched =
                                      await canLaunchUrl(whatsappUri) &&
                                      await launchUrl(whatsappUri);
                                  if (!launched && mounted) {
                                    await _alertError(
                                      'Whatsapp não instalado!',
                                    );
                                  }
                                },
                                child: Text(
                                  'WhatsApp',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: prefs.fontP,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
