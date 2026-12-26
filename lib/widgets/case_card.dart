import 'package:material_ui/material_ui.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../models/case.dart';

/// The case card used by the home and favorites lists, preserving the
/// original 2020 layout (ONG / Caso / Valor / Ver mais detalhes).
class CaseCard extends StatelessWidget {
  const CaseCard({
    super.key,
    required this.casee,
    required this.primaryColor,
    required this.secondaryColor,
    required this.fontP,
    required this.fontT,
    required this.onLike,
    required this.onTap,
  });

  final Case casee;
  final Color primaryColor;
  final Color secondaryColor;
  final double fontP;
  final double fontT;
  final VoidCallback onLike;
  final VoidCallback onTap;

  Widget _label(String text) {
    return Container(
      margin: const EdgeInsets.only(top: 24, left: 20),
      alignment: Alignment.centerLeft,
      child: Text(
        text,
        style: TextStyle(
          color: secondaryColor,
          fontWeight: FontWeight.bold,
          fontSize: fontT,
        ),
      ),
    );
  }

  Widget _value(String text) {
    return Container(
      margin: const EdgeInsets.only(top: 8, left: 20),
      alignment: Alignment.centerLeft,
      child: Text(text, style: TextStyle(fontSize: fontP)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: screenWidth * 0.7,
                margin: const EdgeInsets.only(top: 24, left: 20),
                alignment: Alignment.centerLeft,
                child: Text(
                  'ONG:',
                  style: TextStyle(
                    color: secondaryColor,
                    fontWeight: FontWeight.bold,
                    fontSize: fontT,
                  ),
                ),
              ),
              Container(
                alignment: Alignment.centerRight,
                child: IconButton(
                  icon: FaIcon(
                    casee.isLiked()
                        ? FontAwesomeIcons.solidHeart
                        : FontAwesomeIcons.heart,
                    size: 18,
                    color: primaryColor,
                  ),
                  onPressed: onLike,
                ),
              ),
            ],
          ),
          _value(casee.ong.name),
          _label('Caso:'),
          _value(casee.title),
          _label('Valor:'),
          _value('R\$ ${casee.value}'),
          InkWell(
            onTap: onTap,
            child: Row(
              children: <Widget>[
                Container(
                  width: screenWidth * 0.66,
                  margin: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 24,
                  ),
                  child: Text(
                    'Ver mais detalhes',
                    style: TextStyle(
                      color: primaryColor,
                      fontWeight: FontWeight.bold,
                      fontSize: fontT,
                    ),
                  ),
                ),
                Container(
                  alignment: Alignment.centerRight,
                  child: IconButton(
                    icon: FaIcon(
                      FontAwesomeIcons.arrowRight,
                      size: 15,
                      color: primaryColor,
                    ),
                    onPressed: onTap,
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
