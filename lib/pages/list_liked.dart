import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../models/case.dart';
import '../resources/preferences.dart';
import '../services/app_mode.dart';
import '../services/app_services.dart';
import '../widgets/app_alert.dart';
import '../widgets/case_card.dart';
import 'details.dart';
import 'home.dart';

class ListLiked extends StatefulWidget {
  const ListLiked({
    super.key,
    required this.title,
    required this.services,
    required this.user,
  });

  final String title;
  final AppServices services;
  final AppUser user;

  @override
  State<ListLiked> createState() => _ListLikedState();
}

class _ListLikedState extends State<ListLiked> {
  List<Case> cases = <Case>[];
  Preferences prefs = Preferences.defaults;

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.manual,
      overlays: SystemUiOverlay.values,
    );
    _load();
    Preferences.load().then((loaded) {
      if (!mounted) return;
      setState(() => prefs = loaded);
    });
  }

  Future<void> _load() async {
    try {
      final loaded = await widget.services
          .casesFor(widget.user)
          .getLikedCases(widget.user.id);
      if (!mounted) return;
      setState(() => cases = loaded);
    } catch (_) {
      if (!mounted) return;
      setState(() => cases = <Case>[]);
    }
  }

  Future<void> _likeAction(Case casee) async {
    final newLiked = await widget.services
        .casesFor(widget.user)
        .toggleLike(widget.user.id, casee);
    if (!mounted) return;
    setState(() => casee.setLiked(newLiked));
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

  @override
  Widget build(BuildContext context) {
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
            leading: IconButton(
              icon: const FaIcon(FontAwesomeIcons.arrowLeft),
              onPressed: _backHome,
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
                        'Casos favoritos',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: prefs.fontST,
                          color: prefs.secondaryColor,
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
          ],
        ),
      ),
    );
  }
}
