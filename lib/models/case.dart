import 'package:intl/intl.dart';

import 'ong.dart';

/// A fundraising case published by an [Ong].
///
/// Field names mirror the Firestore `cases` collection exactly — note the
/// amount is stored under the Portuguese key `valor`, as in the 2020 data.
class Case {
  Case({
    required this.id,
    required this.description,
    required this.ong,
    required this.title,
    required this.value,
    this.liked = false,
    this.lastAccessed,
  });

  final String id;
  final String description;
  final Ong ong;
  final String title;
  final double value;
  bool liked;
  DateTime? lastAccessed;

  bool isLiked() => liked;

  void setLiked(bool liked) {
    this.liked = liked;
  }

  DateTime? getLastAccessed() => lastAccessed;

  void setLastAccessed(DateTime? lastAccessed) {
    this.lastAccessed = lastAccessed;
  }

  String getLastAccessedString() {
    final accessed = lastAccessed;
    if (accessed == null) return '';
    return DateFormat("dd/MM/yyyy 'às' HH:mm").format(accessed);
  }

  /// Builds a [Case] from a Firestore document body plus its resolved [Ong].
  ///
  /// `valor` may be stored as an int, a double, or a numeric string in the
  /// legacy data; all three are accepted.
  factory Case.fromMap(String id, Map<String, dynamic>? data, Ong ong) {
    String field(String key) {
      final value = data?[key];
      return value is String ? value : '';
    }

    return Case(
      id: id,
      description: field('description'),
      ong: ong,
      title: field('title'),
      value: parseValue(data?['valor']),
    );
  }

  static double parseValue(Object? raw) {
    if (raw is num) return raw.toDouble();
    if (raw is String) return double.tryParse(raw.replaceAll(',', '.')) ?? 0;
    return 0;
  }
}
