import 'package:flutter_test/flutter_test.dart';
import 'package:seja_um_heroi/models/case.dart';
import 'package:seja_um_heroi/models/ong.dart';

void main() {
  group('Ong.fromMap', () {
    test('parses the Firestore ongs fields', () {
      final ong = Ong.fromMap('ong-1', <String, dynamic>{
        'name': 'APAD',
        'email': 'contato@apad.example.org',
        'whatsapp': '5511999999999',
        'city': 'São Paulo',
        'state': 'SP',
      });

      expect(ong.id, 'ong-1');
      expect(ong.name, 'APAD');
      expect(ong.email, 'contato@apad.example.org');
      expect(ong.whatsapp, '5511999999999');
      expect(ong.city, 'São Paulo');
      expect(ong.state, 'SP');
    });

    test('missing or malformed fields fall back to empty strings', () {
      final ong = Ong.fromMap('ong-2', <String, dynamic>{'name': 42});
      expect(ong.name, '');
      expect(ong.email, '');

      final empty = Ong.fromMap('ong-3', null);
      expect(empty.name, '');
      expect(empty.city, '');
    });
  });

  group('Case.fromMap', () {
    const ong = Ong(
      id: 'ong-1',
      city: 'São Paulo',
      email: 'a@example.org',
      name: 'APAD',
      state: 'SP',
      whatsapp: '5511999999999',
    );

    test('parses title/description and valor as int', () {
      final casee = Case.fromMap('case-1', <String, dynamic>{
        'title': 'Cadelinha atropelada',
        'description': 'Precisa de cirurgia',
        'valor': 120,
        'ong': 'ong-1',
      }, ong);

      expect(casee.id, 'case-1');
      expect(casee.title, 'Cadelinha atropelada');
      expect(casee.description, 'Precisa de cirurgia');
      expect(casee.value, 120.0);
      expect(casee.ong, same(ong));
      expect(casee.isLiked(), isFalse);
    });

    test('parses valor as double and as numeric string', () {
      expect(Case.parseValue(99.5), 99.5);
      expect(Case.parseValue('250'), 250.0);
      expect(Case.parseValue('250,75'), 250.75);
      expect(Case.parseValue(null), 0);
      expect(Case.parseValue('abc'), 0);
    });

    test('like toggling and last accessed formatting', () {
      final casee = Case(
        id: 'case-1',
        description: 'd',
        ong: ong,
        title: 't',
        value: 10,
      );
      expect(casee.getLastAccessedString(), '');

      casee.setLiked(true);
      expect(casee.isLiked(), isTrue);

      casee.setLastAccessed(DateTime(2020, 8, 15, 12, 30));
      expect(casee.getLastAccessedString(), '15/08/2020 às 12:30');
    });
  });
}
