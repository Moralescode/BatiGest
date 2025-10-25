import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:fluttertelegram/app/models/payment.dart';

class PaymentService {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Récupère tous les paiements
  Future<List<Payment>> getAllPayments() async {
    try {
      final response = await _supabase
          .from('payments')
          .select()
          .order('payment_date', ascending: false);

      return response.map((data) => Payment.fromJson(data)).toList();
    } catch (e) {
      throw Exception('Erreur lors de la récupération des paiements: $e');
    }
  }

  /// Récupère les paiements d'un locataire
  Future<List<Payment>> getPaymentsByTenant(String tenantId) async {
    try {
      final response = await _supabase
          .from('payments')
          .select()
          .eq('tenant_id', tenantId)
          .order('payment_date', ascending: false);

      return response.map((data) => Payment.fromJson(data)).toList();
    } catch (e) {
      throw Exception('Erreur lors de la récupération des paiements du locataire: $e');
    }
  }

  /// Récupère un paiement par son ID
  Future<Payment> getPaymentById(String paymentId) async {
    try {
      final response = await _supabase
          .from('payments')
          .select()
          .eq('id', paymentId)
          .single();

      return Payment.fromJson(response);
    } catch (e) {
      throw Exception('Erreur lors de la récupération du paiement: $e');
    }
  }

  /// Crée un nouveau paiement
  Future<Payment> createPayment({
    required String tenantId,
    required String propertyId,
    required double amount,
    required DateTime paymentDate,
    required String paymentMethod,
    required String status,
    String? transactionId,
    String? mobileOperator,
    String? receiptUrl,
  }) async {
    try {
      final response = await _supabase.from('payments').insert({
        'tenant_id': tenantId,
        'property_id': propertyId,
        'amount': amount,
        'payment_date': paymentDate.toIso8601String(),
        'payment_method': paymentMethod,
        'status': status,
        'transaction_id': transactionId,
        'mobile_operator': mobileOperator,
        'receipt_url': receiptUrl,
      }).select();

      return Payment.fromJson(response.first);
    } catch (e) {
      throw Exception('Erreur lors de la création du paiement: $e');
    }
  }

  /// Met à jour un paiement existant
  Future<Payment> updatePayment({
    required String paymentId,
    required double amount,
    required DateTime paymentDate,
    required String paymentMethod,
    required String status,
    String? transactionId,
    String? mobileOperator,
  }) async {
    try {
      final response = await _supabase
          .from('payments')
          .update({
            'amount': amount,
            'payment_date': paymentDate.toIso8601String(),
            'payment_method': paymentMethod,
            'status': status,
            'transaction_id': transactionId,
            'mobile_operator': mobileOperator,
          })
          .eq('id', paymentId)
          .select();

      return Payment.fromJson(response.first);
    } catch (e) {
      throw Exception('Erreur lors de la mise à jour du paiement: $e');
    }
  }

  /// Met à jour le statut d'un paiement
  Future<void> updatePaymentStatus(String paymentId, String status) async {
    try {
      await _supabase
          .from('payments')
          .update({'status': status})
          .eq('id', paymentId);
    } catch (e) {
      throw Exception('Erreur lors de la mise à jour du statut du paiement: $e');
    }
  }

  /// Supprime un paiement
  Future<void> deletePayment(String paymentId) async {
    try {
      await _supabase.from('payments').delete().eq('id', paymentId);
    } catch (e) {
      throw Exception('Erreur lors de la suppression du paiement: $e');
    }
  }

  /// Vérifie si les moyens de paiement fonctionnent correctement
  Future<bool> validatePaymentMethod(String paymentMethod) async {
    // Liste des méthodes de paiement supportées
    final supportedMethods = [
      'Espèces',
      'Virement bancaire',
      'Chèque',
      'Mobile Money',
      'Carte bancaire',
    ];
    
    return supportedMethods.contains(paymentMethod);
  }

  /// Vérifie si l'opérateur mobile est valide
  Future<bool> validateMobileOperator(String? operatorId) async {
    if (operatorId == null) return true; // Pas d'opérateur requis pour les autres méthodes
    
    // Liste des opérateurs mobiles supportés au Côte d'Ivoire
    final supportedOperators = [
      'orange_money',
      'mtn_money',
      'wave',
      'moov_money',
    ];
    
    return supportedOperators.contains(operatorId);
  }
}