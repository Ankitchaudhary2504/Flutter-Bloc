import 'package:equatable/equatable.dart';

/// Generic authenticated-user model, populated from the login response and
/// persisted in [UserSessionService].
///
/// TODO: replace/extend the fields below with whatever your API actually
/// returns (this is intentionally minimal — id/name/email/phone/avatar).
///
/// Extends [Equatable] because it is carried inside [AuthState] — without
/// value equality the bloc would re-emit identical states.
class UserModel extends Equatable {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String profilePicturePath;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.profilePicturePath,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id:                 json['id']                  as String? ?? '',
      name:               json['name']                as String? ?? '',
      email:              json['email']               as String? ?? '',
      phone:              json['phone']                as String? ?? '',
      profilePicturePath: json['profile_picture_path'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id':                     id,
        'name':                   name,
        'email':                  email,
        'phone':                  phone,
        'profile_picture_path':   profilePicturePath,
      };

  /// Two-letter initials derived from [name], e.g. "Ankit Sharma" → "AS".
  String get initials {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'U';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  @override
  List<Object?> get props =>
      [id, name, email, phone, profilePicturePath];
}
