import 'package:material_ui/material_ui.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../resources/preferences.dart';
import '../services/app_mode.dart';
import '../services/app_services.dart';
import '../widgets/app_alert.dart';
import 'home.dart';
import 'login.dart';

class Settings extends StatefulWidget {
  const Settings({
    super.key,
    required this.title,
    required this.services,
    required this.user,
  });

  final String title;
  final AppServices services;
  final AppUser user;

  @override
  State<Settings> createState() => _SettingsState();
}

class _SettingsState extends State<Settings> {
  String username = '';
  String fontValue = 'Normal';
  String themeValue = 'Colorido';
  Preferences prefs = Preferences.defaults;

  Future<void> _reloadPreferences() async {
    final loaded = await Preferences.load();
    if (!mounted) return;
    setState(() => prefs = loaded);
  }

  Future<void> _showChoiceDialog({
    required String title,
    required List<String> options,
    required String current,
    required String preferenceKey,
    required ValueChanged<String> onChanged,
  }) {
    var selected = current;
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(title),
          content: StatefulBuilder(
            builder: (context, setStateAlert) {
              return SingleChildScrollView(
                child: ListBody(
                  children: <Widget>[
                    SizedBox(
                      width: 100,
                      child: DropdownButton<String>(
                        hint: const Text('Selecionar'),
                        value: selected,
                        items: options
                            .map(
                              (option) => DropdownMenuItem<String>(
                                value: option,
                                child: SizedBox(
                                  width: 200,
                                  child: Text(option),
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (newValue) async {
                          if (newValue == null) return;
                          setStateAlert(() => selected = newValue);
                          onChanged(newValue);
                          final shared = await SharedPreferences.getInstance();
                          await shared.setString(preferenceKey, newValue);
                        },
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Confirmar'),
              onPressed: () async {
                await _reloadPreferences();
                if (!dialogContext.mounted) return;
                Navigator.of(dialogContext).pop();
              },
            ),
          ],
        );
      },
    );
  }

  @override
  void initState() {
    super.initState();
    widget.services
        .casesFor(widget.user)
        .getUserName(widget.user.id)
        .then((name) {
          if (!mounted) return;
          setState(() => username = name ?? widget.user.name ?? '');
        })
        .catchError((Object _) {
          if (!mounted) return;
          setState(() => username = widget.user.name ?? '');
        });
    SharedPreferences.getInstance().then((shared) {
      if (!mounted) return;
      setState(() {
        fontValue = shared.getString('font') ?? 'Normal';
        themeValue = shared.getString('theme') ?? 'Colorido';
      });
    });
    _reloadPreferences();
  }

  void _backHome() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute<void>(
        builder: (context) => MyHomePage(
          title: widget.title,
          services: widget.services,
          user: widget.user,
        ),
      ),
    );
  }

  Future<void> _signOut() async {
    await widget.services.authFor(widget.user).signOut();
    if (!mounted) return;
    await Navigator.pushReplacement(
      context,
      MaterialPageRoute<void>(
        builder: (context) => Login(services: widget.services),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _backHome();
      },
      child: Scaffold(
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
              child: Center(
                child: Column(
                  children: <Widget>[
                    Container(
                      width: screenWidth * 0.9,
                      margin: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 24,
                      ),
                      child: Row(
                        children: <Widget>[
                          FaIcon(
                            FontAwesomeIcons.user,
                            size: screenWidth * 0.2,
                            color: prefs.secondaryColor,
                          ),
                          Container(
                            alignment: Alignment.center,
                            width: screenWidth * 0.6,
                            child: Text(
                              username,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: prefs.primaryColor,
                                fontSize: prefs.fontST,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: screenWidth * 0.9,
                      height: 30,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: Colors.grey.shade400),
                        ),
                      ),
                      child: InkWell(
                        onTap: () => _showChoiceDialog(
                          title: 'Escolher tamanho',
                          options: const <String>['Normal', 'Aumentada'],
                          current: fontValue,
                          preferenceKey: 'font',
                          onChanged: (value) =>
                              setState(() => fontValue = value),
                        ),
                        child: Text(
                          'Alterar tamanho da fonte',
                          style: TextStyle(fontSize: prefs.fontP),
                        ),
                      ),
                    ),
                    Container(
                      width: screenWidth * 0.9,
                      height: 30,
                      alignment: Alignment.center,
                      child: InkWell(
                        onTap: () => _showChoiceDialog(
                          title: 'Escolher tema',
                          options: const <String>['Colorido', 'Dark'],
                          current: themeValue,
                          preferenceKey: 'theme',
                          onChanged: (value) =>
                              setState(() => themeValue = value),
                        ),
                        child: Text(
                          'Alterar tema',
                          style: TextStyle(fontSize: prefs.fontP),
                        ),
                      ),
                    ),
                    Container(
                      width: screenWidth * 0.9,
                      height: 30,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        border: Border(
                          top: BorderSide(color: Colors.grey.shade400),
                        ),
                      ),
                      child: InkWell(
                        onTap: _signOut,
                        child: Text(
                          widget.user.isDemo ? 'Sair do modo demo' : 'Sair',
                          style: TextStyle(fontSize: prefs.fontP),
                        ),
                      ),
                    ),
                    Container(
                      width: 100,
                      height: 30,
                      margin: const EdgeInsets.only(top: 20),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        color: prefs.primaryColor,
                      ),
                      alignment: Alignment.center,
                      child: InkWell(
                        onTap: _backHome,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            const FaIcon(
                              FontAwesomeIcons.house,
                              size: 20,
                              color: Colors.white,
                            ),
                            Container(
                              margin: const EdgeInsets.only(left: 8),
                              child: Text(
                                'Voltar',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: prefs.fontP,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
