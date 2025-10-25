import 'package:fluttertelegram/app/models/user_role.dart';

class AppUser {
  final String uid;
  final String email;
  final String displayName;
  final String? avatarUrl;
  final bool isOnline;
  final DateTime lastSeen;
  final String? fcmToken;
  final UserRoleType? role; // Ajout du rôle

  AppUser({
    required this.uid,
    required this.email,
    required this.displayName,
    this.avatarUrl,
    this.isOnline = false,
    required this.lastSeen,
    this.fcmToken,
    this.role,
  });

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      uid: json['id'],
      email: json['email'],
      displayName: json['display_name'],
      avatarUrl: json['avatar_url'],
      isOnline: json['is_online'] ?? false,
      lastSeen: DateTime.parse(json['last_seen']),
      fcmToken: json['fcm_token'],
      role: json['role'] != null ? UserRoleType.values.firstWhere((e) => e.toString() == 'UserRoleType.${json['role']}') : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': uid,
      'email': email,
      'display_name': displayName,
      'avatar_url': avatarUrl,
      'is_online': isOnline,
      'last_seen': lastSeen.toIso8601String(),
      'fcm_token': fcmToken,
      'role': role?.toString().split('.').last,
    };
  }
}