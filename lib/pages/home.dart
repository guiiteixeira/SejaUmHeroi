import 'dart:async';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../models/case.dart';
import '../resources/colors.dart';
import '../resources/preferences.dart';
import '../services/app_mode.dart';
import '../services/app_services.dart';
import '../widgets/app_alert.dart';
import '../widgets/case_card.dart';
import 'details.dart';
import 'list_liked.dart';
import 'login.dart';
import 'settings.dart';

class MyHomePage extends StatefulWidget {
  const MyHomePage({
    super.key,
    required this.title,
    required this.services,
    required this.user,
  });

  final String title;
  final AppServices services;
  final AppUser user;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  List<Case> cases = <Case>[];
  Preferences prefs = Preferences.defaults;
  StreamSubscription<List<Case>>? _subscription;
  bool _loadFailed = false;

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.manual,
      overlays: SystemUiOverlay.values,
    );
    _subscription = widget.services
        .casesFor(widget.user)
        .watchCases(widget.user.id)
        .listen(
          (loaded) {
            if (!mounted) return;
            setState(() {
              cases = loaded;
              _loadFailed = false;
            });
          },
          onError: (Object _) {
            if (!mounted) return;
            setState(() => _loadFailed = true);
          },
        );
    Preferences.load().then((loaded) {
      if (!mounted) return;
      setState(() => prefs = loaded);
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  Future<void> _likeAction(Case casee) async {
    final newLiked = await widget.services
        .casesFor(widget.user)
        .toggleLike(widget.user.id, casee);
    if (!mounted) return;
    setState(() => casee.setLiked(newLiked));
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
    final buttonWidth = MediaQuery.of(context).size.width / 4;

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
                  Container(
                    margin: const EdgeInsets.only(
                      left: 16,
                      right: 16,
                      top: 40,
                      bottom: 20,
                    ),
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Bem Vindo!',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: prefs.fontST,
                        color: prefs.secondaryColor,
                      ),
                    ),
                  ),
                  Container(
                    margin: const EdgeInsets.only(
                      left: 16,
                      right: 16,
                      bottom: 30,
                    ),
                    alignment: Alignment.centerLeft,
                    child: Text(
                      _loadFailed
                          ? 'Não foi possível carregar os casos. '
                                'Verifique sua conexão e tente novamente.'
                          : 'Explore os casos abaixo e salve o dia. '
                                'Total de ${cases.length} casos.',
                      style: TextStyle(
                        color: Colors.grey.shade700,
                        fontSize: prefs.fontP,
                      ),
                    ),
                  ),
                  ...cases.map(
                    (casee) => CaseCard(
                      casee: casee,
                      primaryColor: prefs.primaryColor,
                      secondaryColor: prefs.secondaryColor,
                      fontP: prefs.fontP,
                      fontT: prefs.fontT,
                      onLike: () => _likeAction(casee),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                            builder: (context) => Details(
                              title: widget.title,
                              user: widget.user,
                              casee: casee,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          Container(
            height: 50,
            color: primary,
            child: Row(
              children: <Widget>[
                SizedBox(
                  width: buttonWidth,
                  child: IconButton(
                    color: Colors.white,
                    icon: const FaIcon(
                      FontAwesomeIcons.powerOff,
                      color: Colors.white,
                    ),
                    onPressed: () => exit(0),
                  ),
                ),
                SizedBox(
                  width: buttonWidth,
                  child: IconButton(
                    color: Colors.white,
                    icon: const FaIcon(
                      FontAwesomeIcons.rightFromBracket,
                      color: Colors.white,
                    ),
                    onPressed: _signOut,
                  ),
                ),
                SizedBox(
                  width: buttonWidth,
                  child: IconButton(
                    icon: const FaIcon(
                      FontAwesomeIcons.solidHeart,
                      color: Colors.white,
                    ),
                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute<void>(
                          builder: (context) => ListLiked(
                            title: widget.title,
                            services: widget.services,
                            user: widget.user,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                SizedBox(
                  width: buttonWidth,
                  child: IconButton(
                    color: Colors.white,
                    icon: const FaIcon(
                      FontAwesomeIcons.wrench,
                      color: Colors.white,
                    ),
                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute<void>(
                          builder: (context) => Settings(
                            title: widget.title,
                            services: widget.services,
                            user: widget.user,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
