import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:fluttertelegram/app/models/user_role.dart';

class UserRoleService {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Récupère le rôle d'un utilisateur
  Future<UserRole?> getUserRole(String userId) async {
    try {
      final response = await _supabase
          .from('user_roles')
          .select()
          .eq('user_id', userId)
          .single();

      return UserRole.fromJson(response);
    } catch (e) {
      // Si l'utilisateur n'a pas de rôle spécifique, retourner null
      return null;
    }
  }

  /// Récupère tous les utilisateurs avec un rôle spécifique
  Future<List<UserRole>> getUsersByRole(UserRoleType role) async {
    final response = await _supabase
        .from('user_roles')
        .select()
        .eq('role', _roleToString(role));

    return response.map((data) => UserRole.fromJson(data)).toList();
  }

  /// Récupère tous les agents assignés à une propriété
  Future<List<UserRole>> getAgentsForProperty(String propertyId) async {
    final response = await _supabase
        .from('user_roles')
        .select()
        .eq('property_id', propertyId)
        .eq('role', 'agent');

    return response.map((data) => UserRole.fromJson(data)).toList();
  }

  /// Récupère les locataires assignés à une propriété
  Future<List<UserRole>> getTenantsForProperty(String propertyId) async {
    final response = await _supabase
        .from('user_roles')
        .select()
        .eq('assigned_property_id', propertyId)
        .eq('role', 'tenant');

    return response.map((data) => UserRole.fromJson(data)).toList();
  }

  /// Assigner un rôle à un utilisateur
  Future<UserRole> assignRole({
    required String userId,
    required UserRoleType role,
    String? propertyId,
    String? assignedPropertyId,
  }) async {
    final response = await _supabase.from('user_roles').insert({
      'user_id': userId,
      'role': _roleToString(role),
      'property_id': propertyId,
      'assigned_property_id': assignedPropertyId,
    }).select();

    return UserRole.fromJson(response.first);
  }

  /// Mettre à jour le rôle d'un utilisateur
  Future<UserRole> updateRole({
    required String roleId,
    UserRoleType? role,
    String? propertyId,
    String? assignedPropertyId,
  }) async {
    final Map<String, dynamic> updates = {};
    
    if (role != null) {
      updates['role'] = _roleToString(role);
    }
    
    if (propertyId != null) {
      updates['property_id'] = propertyId;
    }
    
    if (assignedPropertyId != null) {
      updates['assigned_property_id'] = assignedPropertyId;
    }

    final response = await _supabase
        .from('user_roles')
        .update(updates)
        .eq('id', roleId)
        .select();

    return UserRole.fromJson(response.first);
  }

  static String _roleToString(UserRoleType role) {
    switch (role) {
      case UserRoleType.administrator:
        return 'administrator';
      case UserRoleType.agent:
        return 'agent';
      case UserRoleType.tenant:
        return 'tenant';
    }
  }
}