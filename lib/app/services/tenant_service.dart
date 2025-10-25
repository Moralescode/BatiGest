import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:fluttertelegram/app/models/tenant.dart';

class TenantService {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Crée un nouveau locataire
  Future<Tenant> createTenant({
    required String name,
    required String email,
    required String phone,
    required String propertyId,
    required String ownerId,
    required DateTime leaseStartDate,
    required DateTime leaseEndDate,
    required double monthlyRent,
  }) async {
    try {
      final response = await _supabase.from('tenants').insert({
        'name': name,
        'email': email,
        'phone': phone,
        'property_id': propertyId,
        'owner_id': ownerId,
        'lease_start_date': leaseStartDate.toIso8601String(),
        'lease_end_date': leaseEndDate.toIso8601String(),
        'monthly_rent': monthlyRent,
      }).select();

      return Tenant.fromJson(response.first);
    } catch (e) {
      throw Exception('Erreur lors de la création du locataire: $e');
    }
  }

  /// Met à jour un locataire existant
  Future<Tenant> updateTenant({
    required String tenantId,
    required String name,
    required String email,
    required String phone,
    required String propertyId,
    required String ownerId,
    required DateTime leaseStartDate,
    required DateTime leaseEndDate,
    required double monthlyRent,
  }) async {
    try {
      final response = await _supabase.from('tenants').update({
        'name': name,
        'email': email,
        'phone': phone,
        'property_id': propertyId,
        'owner_id': ownerId,
        'lease_start_date': leaseStartDate.toIso8601String(),
        'lease_end_date': leaseEndDate.toIso8601String(),
        'monthly_rent': monthlyRent,
      }).eq('id', tenantId).select();

      return Tenant.fromJson(response.first);
    } catch (e) {
      throw Exception('Erreur lors de la mise à jour du locataire: $e');
    }
  }

  /// Récupère tous les locataires
  Future<List<Tenant>> getAllTenants() async {
    try {
      final response = await _supabase.from('tenants').select();
      return response.map((data) => Tenant.fromJson(data)).toList();
    } catch (e) {
      throw Exception('Erreur lors de la récupération des locataires: $e');
    }
  }

  /// Récupère les locataires d'un propriétaire spécifique
  Future<List<Tenant>> getTenantsByOwner(String ownerId) async {
    try {
      final response = await _supabase
          .from('tenants')
          .select()
          .eq('owner_id', ownerId);
      return response.map((data) => Tenant.fromJson(data)).toList();
    } catch (e) {
      throw Exception('Erreur lors de la récupération des locataires: $e');
    }
  }

  /// Récupère un locataire par son ID
  Future<Tenant> getTenantById(String tenantId) async {
    try {
      final response = await _supabase
          .from('tenants')
          .select()
          .eq('id', tenantId)
          .single();

      return Tenant.fromJson(response);
    } catch (e) {
      throw Exception('Erreur lors de la récupération du locataire: $e');
    }
  }

  /// Récupère les locataires d'une propriété spécifique
  Future<List<Tenant>> getTenantsByProperty(String propertyId) async {
    try {
      final response = await _supabase
          .from('tenants')
          .select()
          .eq('property_id', propertyId);
      return response.map((data) => Tenant.fromJson(data)).toList();
    } catch (e) {
      throw Exception('Erreur lors de la récupération des locataires: $e');
    }
  }

  /// Supprime un locataire
  Future<void> deleteTenant(String tenantId) async {
    try {
      await _supabase.from('tenants').delete().eq('id', tenantId);
    } catch (e) {
      throw Exception('Erreur lors de la suppression du locataire: $e');
    }
  }

  /// Récupère les contrats expirant bientôt (dans les 30 jours)
  Future<List<Tenant>> getExpiringContracts(String ownerId) async {
    try {
      final now = DateTime.now();
      final thirtyDaysFromNow = now.add(const Duration(days: 30));
      
      final response = await _supabase
          .from('tenants')
          .select()
          .eq('owner_id', ownerId)
          .gte('lease_end_date', now.toIso8601String())
          .lte('lease_end_date', thirtyDaysFromNow.toIso8601String())
          .order('lease_end_date');
          
      return response.map((data) => Tenant.fromJson(data)).toList();
    } catch (e) {
      throw Exception('Erreur lors de la récupération des contrats expirant bientôt: $e');
    }
  }

  /// Récupère les contrats actifs
  Future<List<Tenant>> getActiveContracts(String ownerId) async {
    try {
      final now = DateTime.now();
      
      final response = await _supabase
          .from('tenants')
          .select()
          .eq('owner_id', ownerId)
          .lte('lease_start_date', now.toIso8601String())
          .gte('lease_end_date', now.toIso8601String())
          .order('lease_end_date');
          
      return response.map((data) => Tenant.fromJson(data)).toList();
    } catch (e) {
      throw Exception('Erreur lors de la récupération des contrats actifs: $e');
    }
  }
}