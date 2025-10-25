import 'package:supabase_flutter/supabase_flutter.dart';

class StatsService {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Récupère les statistiques générales de l'application
  Future<DashboardStats> getDashboardStats(String ownerId) async {
    try {
      // Compter les propriétés
      final propertyCountResponse = await _supabase
          .from('properties')
          .select('count')
          .eq('owner_id', ownerId)
          .single();
      
      final propertyCount = propertyCountResponse['count'] as int? ?? 0;

      // Compter les locataires
      final tenantCountResponse = await _supabase
          .from('tenants')
          .select('count')
          .eq('owner_id', ownerId)
          .single();
      
      final tenantCount = tenantCountResponse['count'] as int? ?? 0;

      // Compter les paiements
      final paymentCountResponse = await _supabase
          .from('payments')
          .select('count')
          .eq('tenant_id', ownerId) // Pour les paiements reçus
          .single();
      
      final paymentCount = paymentCountResponse['count'] as int? ?? 0;

      // Calculer le revenu total
      final totalRevenueResponse = await _supabase
          .from('payments')
          .select('amount')
          .eq('tenant_id', ownerId)
          .eq('status', 'paid');
      
      double totalRevenue = 0;
      if (totalRevenueResponse.isNotEmpty) {
        totalRevenue = totalRevenueResponse
            .map((row) => (row['amount'] as num).toDouble())
            .reduce((a, b) => a + b);
      }

      // Compter les propriétés disponibles
      final availablePropertyCountResponse = await _supabase
          .from('properties')
          .select('count')
          .eq('owner_id', ownerId)
          .eq('is_available', true)
          .single();
      
      final availablePropertyCount = availablePropertyCountResponse['count'] as int? ?? 0;

      return DashboardStats(
        totalProperties: propertyCount,
        totalTenants: tenantCount,
        totalPayments: paymentCount,
        totalRevenue: totalRevenue,
        availableProperties: availablePropertyCount,
      );
    } catch (e) {
      throw Exception('Erreur lors de la récupération des statistiques: $e');
    }
  }

  /// Récupère les paiements par mois pour un propriétaire
  Future<List<MonthlyPaymentStats>> getMonthlyPayments(String ownerId, int months) async {
    try {
      final now = DateTime.now();
      final startDate = DateTime(now.year, now.month - months + 1, 1);
      
      final response = await _supabase
          .from('payments')
          .select('amount, payment_date')
          .eq('tenant_id', ownerId)
          .eq('status', 'paid')
          .gte('payment_date', startDate.toIso8601String())
          .order('payment_date');

      final Map<String, double> monthlyTotals = {};
      
      // Initialiser les mois
      for (int i = 0; i < months; i++) {
        final month = DateTime(startDate.year, startDate.month + i, 1);
        final monthKey = '${month.year}-${month.month.toString().padLeft(2, '0')}';
        monthlyTotals[monthKey] = 0.0;
      }

      // Calculer les totaux par mois
      for (final row in response) {
        final date = DateTime.parse(row['payment_date']);
        final monthKey = '${date.year}-${date.month.toString().padLeft(2, '0')}';
        
        if (monthlyTotals.containsKey(monthKey)) {
          monthlyTotals[monthKey] = monthlyTotals[monthKey]! + (row['amount'] as num).toDouble();
        }
      }

      // Convertir en liste
      final result = monthlyTotals.entries.map((entry) {
        final parts = entry.key.split('-');
        final year = int.parse(parts[0]);
        final month = int.parse(parts[1]);
        
        return MonthlyPaymentStats(
          year: year,
          month: month,
          totalAmount: entry.value,
        );
      }).toList();

      return result;
    } catch (e) {
      throw Exception('Erreur lors de la récupération des paiements mensuels: $e');
    }
  }

  /// Récupère les statistiques des propriétés par statut
  Future<PropertyStatusStats> getPropertyStatusStats(String ownerId) async {
    try {
      // Propriétés disponibles
      final availableResponse = await _supabase
          .from('properties')
          .select('count')
          .eq('owner_id', ownerId)
          .eq('is_available', true)
          .single();
      
      final availableCount = availableResponse['count'] as int? ?? 0;

      // Propriétés occupées
      final occupiedResponse = await _supabase
          .from('properties')
          .select('count')
          .eq('owner_id', ownerId)
          .eq('is_available', false)
          .single();
      
      final occupiedCount = occupiedResponse['count'] as int? ?? 0;

      return PropertyStatusStats(
        available: availableCount,
        occupied: occupiedCount,
      );
    } catch (e) {
      throw Exception('Erreur lors de la récupération des statistiques de propriétés: $e');
    }
  }
}

class DashboardStats {
  final int totalProperties;
  final int totalTenants;
  final int totalPayments;
  final double totalRevenue;
  final int availableProperties;

  DashboardStats({
    required this.totalProperties,
    required this.totalTenants,
    required this.totalPayments,
    required this.totalRevenue,
    required this.availableProperties,
  });
}

class MonthlyPaymentStats {
  final int year;
  final int month;
  final double totalAmount;

  MonthlyPaymentStats({
    required this.year,
    required this.month,
    required this.totalAmount,
  });

  String get monthName {
    const months = [
      'Janvier', 'Février', 'Mars', 'Avril', 'Mai', 'Juin',
      'Juillet', 'Août', 'Septembre', 'Octobre', 'Novembre', 'Décembre'
    ];
    return months[month - 1];
  }
}

class PropertyStatusStats {
  final int available;
  final int occupied;

  PropertyStatusStats({
    required this.available,
    required this.occupied,
  });
}