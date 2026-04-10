/// A user record stored locally in SQLite.
///
/// All fields except [id] are required at creation time.
/// The [image] field holds a Base64-encoded string representation.
class User {
  final int? id;
  final String name;
  final String title;
  final String dob;
  final String email;
  final String phone;
  final String image;

  const User({
    this.id,
    required this.name,
    required this.title,
    required this.dob,
    required this.email,
    required this.phone,
    required this.image,
  });

  /// Deserialize from a SQLite row map.
  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'] as int?,
      name: map['name'] as String,
      title: map['title'] as String,
      dob: map['dob'] as String,
      email: map['email'] as String,
      phone: map['phone'] as String,
      image: map['image'] as String,
    );
  }

  /// Serialize to a SQLite row map.
  /// Excludes [id] if null (for auto-increment on insert).
  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'name': name,
      'title': title,
      'dob': dob,
      'email': email,
      'phone': phone,
      'image': image,
    };
    if (id != null) {
      map['id'] = id;
    }
    return map;
  }

  User copyWith({
    int? id,
    String? name,
    String? title,
    String? dob,
    String? email,
    String? phone,
    String? image,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      title: title ?? this.title,
      dob: dob ?? this.dob,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      image: image ?? this.image,
    );
  }

  @override
  String toString() => 'User(id: $id, name: $name, title: $title)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is User && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
