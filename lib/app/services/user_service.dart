import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:fluttertelegram/app/models/app_user.dart';

class UserService {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Récupère tous les utilisateurs
  Stream<List<AppUser>> getUsers() {
    return _supabase
        .from('users')
        .stream(primaryKey: ['uid'])
        .order('last_seen')
        .map((list) => list.map((data) => AppUser.fromJson(data)).toList());
  }

  /// Recherche des utilisateurs par nom ou email
  Stream<List<AppUser>> searchUsers(String query) {
    return _supabase
        .from('users')
        .stream(primaryKey: ['uid'])
        .order('last_seen')
        .map((list) {
          return list
              .where((data) =>
                  (data['display_name'] as String)
                      .toLowerCase()
                      .contains(query.toLowerCase()) ||
                  (data['email'] as String)
                      .toLowerCase()
                      .contains(query.toLowerCase()))
              .map((data) => AppUser.fromJson(data))
              .toList();
        });
  }

  /// Récupère un utilisateur par son ID
  Future<AppUser?> getUserById(String userId) async {
    try {
      final response = await _supabase
          .from('users')
          .select()
          .eq('uid', userId)
          .single();

      return AppUser.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  /// Met à jour les informations d'un utilisateur
  Future<AppUser> updateUser(String userId, Map<String, dynamic> updates) async {
    final response = await _supabase
        .from('users')
        .update(updates)
        .eq('uid', userId)
        .select();

    return AppUser.fromJson(response.first);
  }
}