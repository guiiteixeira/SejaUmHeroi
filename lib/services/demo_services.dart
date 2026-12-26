import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/case.dart';
import '../models/ong.dart';
import 'app_mode.dart';
import 'auth_service.dart';
import 'cases_repository.dart';

/// Demo-mode auth: no account, no network. Entering demo mode just creates a
/// local session; signing out exits back to the login screen.
class DemoAuthService implements AuthService {
  static const String demoUserId = 'demo-user';
  static const String demoUserName = 'Visitante (demo)';

  bool _active = false;

  @override
  AppMode get mode => AppMode.demo;

  /// Starts a demo session. Called from the "Entrar em modo demo" button.
  AppUser enterDemo() {
    _active = true;
    return const AppUser(
      id: demoUserId,
      mode: AppMode.demo,
      name: demoUserName,
    );
  }

  @override
  Future<AppUser?> currentUser() async => _active ? enterDemo() : null;

  @override
  Future<AppUser> signIn(String email, String password) async => enterDemo();

  @override
  Future<AppUser> signUp(String name, String email, String password) async =>
      enterDemo();

  @override
  Future<void> signOut() async {
    _active = false;
  }
}

/// Demo-mode data: seeded fictional ONGs/cases. Likes and last-accessed
/// timestamps persist locally in shared_preferences; nothing is ever written
/// to Firestore from demo mode.
///
/// All contact data below is clearly fictional (example.org addresses and
/// 0000-0000 phone numbers) so demo contact actions never reach real people.
class DemoCasesRepository implements CasesRepository {
  DemoCasesRepository({Future<SharedPreferences> Function()? preferences})
    : _preferences = preferences ?? SharedPreferences.getInstance;

  final Future<SharedPreferences> Function() _preferences;

  static const String likedKey = 'demo_liked_case_ids';
  static const String lastAccessedKey = 'demo_last_accessed';

  static const List<Ong> seedOngs = <Ong>[
    Ong(
      id: 'demo-ong-1',
      name: 'ONG Exemplo Patinhas',
      email: 'contato@patinhas.example.org',
      whatsapp: '5500000000000',
      city: 'São Paulo',
      state: 'SP',
    ),
    Ong(
      id: 'demo-ong-2',
      name: 'Instituto Fictício Mãos Unidas',
      email: 'contato@maosunidas.example.org',
      whatsapp: '5500000000000',
      city: 'Belo Horizonte',
      state: 'MG',
    ),
    Ong(
      id: 'demo-ong-3',
      name: 'Associação Demo Rio Limpo',
      email: 'contato@riolimpo.example.org',
      whatsapp: '5500000000000',
      city: 'Curitiba',
      state: 'PR',
    ),
  ];

  /// Fresh copies of the seeded cases (callers mutate liked/lastAccessed).
  static List<Case> seedCases() => <Case>[
    Case(
      id: 'demo-case-1',
      title: 'Resgate e castração de gatos de rua',
      description:
          'Caso fictício de demonstração: ajudar no resgate, castração '
          'e adoção responsável de gatos abandonados no bairro.',
      value: 1200,
      ong: seedOngs[0],
    ),
    Case(
      id: 'demo-case-2',
      title: 'Cestas básicas para famílias do bairro',
      description:
          'Caso fictício de demonstração: montar cestas básicas '
          'mensais para famílias em situação de vulnerabilidade.',
      value: 3500,
      ong: seedOngs[1],
    ),
    Case(
      id: 'demo-case-3',
      title: 'Mutirão de limpeza das margens do rio',
      description:
          'Caso fictício de demonstração: luvas, sacos e transporte '
          'para o mutirão voluntário de limpeza das margens do rio.',
      value: 800,
      ong: seedOngs[2],
    ),
    Case(
      id: 'demo-case-4',
      title: 'Ração para o abrigo de cães',
      description:
          'Caso fictício de demonstração: ração e medicamentos para '
          'os cães resgatados que aguardam adoção no abrigo.',
      value: 2000,
      ong: seedOngs[0],
    ),
  ];

  Future<Set<String>> _likedIds(SharedPreferences prefs) async {
    return (prefs.getStringList(likedKey) ?? const <String>[]).toSet();
  }

  Map<String, DateTime> _lastAccessed(SharedPreferences prefs) {
    final raw = prefs.getString(lastAccessedKey);
    if (raw == null) return <String, DateTime>{};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return decoded.map(
        (key, value) => MapEntry(key, DateTime.parse(value as String)),
      );
    } catch (_) {
      return <String, DateTime>{};
    }
  }

  Future<List<Case>> _loadCases() async {
    final prefs = await _preferences();
    final liked = await _likedIds(prefs);
    final accessed = _lastAccessed(prefs);
    final cases = seedCases();
    for (final casee in cases) {
      casee.setLiked(liked.contains(casee.id));
      casee.setLastAccessed(accessed[casee.id]);
    }
    return cases;
  }

  @override
  Stream<List<Case>> watchCases(String userId) async* {
    yield await _loadCases();
  }

  @override
  Future<List<Case>> getLikedCases(String userId) async {
    final cases = await _loadCases();
    return cases.where((casee) => casee.isLiked()).toList();
  }

  @override
  Future<bool> toggleLike(String userId, Case casee) async {
    final prefs = await _preferences();
    final liked = await _likedIds(prefs);
    final bool newLiked;
    if (liked.contains(casee.id)) {
      liked.remove(casee.id);
      newLiked = false;
    } else {
      liked.add(casee.id);
      newLiked = true;
    }
    await prefs.setStringList(likedKey, liked.toList()..sort());
    return newLiked;
  }

  @override
  Future<String?> getUserName(String userId) async =>
      DemoAuthService.demoUserName;
}
