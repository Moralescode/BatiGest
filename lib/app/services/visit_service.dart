import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:fluttertelegram/app/models/visit.dart';
import 'dart:core';

class VisitService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Create a new visit
  Future<Visit> createVisit(Visit visit) async {
    final response = await _supabase
        .from('visits')
        .insert(visit.toJson())
        .select()
        .single();

    return Visit.fromJson(response);
  }

  // Get all visits
  Future<List<Visit>> getAllVisits() async {
    final response = await _supabase
        .from('visits')
        .select('*')
        .order('visit_date', ascending: true);

    final List<Map<String, dynamic>> visitsData = response;
    return visitsData.map((data) => Visit.fromJson(data)).toList();
  }

  // Get visits by property
  Future<List<Visit>> getVisitsByProperty(String propertyId) async {
    final response = await _supabase
        .from('visits')
        .select('*')
        .eq('property_id', propertyId)
        .order('visit_date', ascending: true);

    final List<Map<String, dynamic>> visitsData = response;
    return visitsData.map((data) => Visit.fromJson(data)).toList();
  }

  // Get visits by tenant
  Future<List<Visit>> getVisitsByTenant(String tenantId) async {
    final response = await _supabase
        .from('visits')
        .select('*')
        .eq('tenant_id', tenantId)
        .order('visit_date', ascending: true);

    final List<Map<String, dynamic>> visitsData = response;
    return visitsData.map((data) => Visit.fromJson(data)).toList();
  }

  // Get visits by date range
  Future<List<Visit>> getVisitsByDateRange(DateTime startDate, DateTime endDate) async {
    final response = await _supabase
        .from('visits')
        .select('*')
        .gte('visit_date', startDate.toIso8601String())
        .lte('visit_date', endDate.toIso8601String())
        .order('visit_date', ascending: true);

    final List<Map<String, dynamic>> visitsData = response;
    return visitsData.map((data) => Visit.fromJson(data)).toList();
  }

  // Update visit status
  Future<Visit> updateVisitStatus(String visitId, String status) async {
    final response = await _supabase
        .from('visits')
        .update({
          'status': status,
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', visitId)
        .select()
        .single();

    return Visit.fromJson(response);
  }

  // Update visit
  Future<Visit> updateVisit(Visit visit) async {
    final response = await _supabase
        .from('visits')
        .update({
          ...visit.toJson(),
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', visit.id!) // Assuming id is not null when updating
        .select()
        .single();

    return Visit.fromJson(response);
  }

  // Delete visit
  Future<void> deleteVisit(String visitId) async {
    await _supabase
        .from('visits')
        .delete()
        .eq('id', visitId);
  }

  // Get upcoming visits stream
  Stream<List<Visit>> getUpcomingVisitsStream() {
    return _supabase
        .from('visits')
        .stream(primaryKey: ['id'])
        .gte('visit_date', DateTime.now().toIso8601String())
        .order('visit_date', ascending: true)
        .map((list) => list.map((data) => Visit.fromJson(data)).toList());
  }
}