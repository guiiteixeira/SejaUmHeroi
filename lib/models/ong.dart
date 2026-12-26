/// An ONG (non-governmental organization) that published a case.
///
/// Field names mirror the Firestore `ongs` collection exactly.
class Ong {
  const Ong({
    required this.id,
    required this.city,
    required this.email,
    required this.name,
    required this.state,
    required this.whatsapp,
  });

  final String id;
  final String city;
  final String email;
  final String name;
  final String state;
  final String whatsapp;

  /// Builds an [Ong] from a Firestore document body.
  ///
  /// Missing or non-string fields fall back to empty strings so a malformed
  /// document degrades gracefully instead of crashing the case list.
  factory Ong.fromMap(String id, Map<String, dynamic>? data) {
    String field(String key) {
      final value = data?[key];
      return value is String ? value : '';
    }

    return Ong(
      id: id,
      city: field('city'),
      email: field('email'),
      name: field('name'),
      state: field('state'),
      whatsapp: field('whatsapp'),
    );
  }

  Map<String, dynamic> toMap() => <String, dynamic>{
    'city': city,
    'email': email,
    'name': name,
    'state': state,
    'whatsapp': whatsapp,
  };
}
