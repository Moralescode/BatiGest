import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:fluttertelegram/app/services/stats_service.dart';
import 'package:fluttertelegram/app/dashboard/payment_chart.dart';
import 'package:fluttertelegram/app/dashboard/property_status_chart.dart';
import 'package:fluttertelegram/app/widgets/stats_card.dart';
import 'package:fluttertelegram/app/widgets/visit_calendar.dart';
import 'package:fluttertelegram/app/models/property.dart';
import 'package:fluttertelegram/app/services/property_service.dart';
import 'package:fluttertelegram/app/widgets/upcoming_visits.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final SupabaseClient _supabase = Supabase.instance.client;
  final StatsService _statsService = StatsService();
  final PropertyService _propertyService = PropertyService();
  
  DashboardStats? _dashboardStats;
  List<MonthlyPaymentStats> _monthlyPayments = [];
  PropertyStatusStats? _propertyStatusStats;
  List<Property> _properties = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return;

      // Charger toutes les données en parallèle
      final statsFuture = _statsService.getDashboardStats(user.id);
      final monthlyPaymentsFuture = _statsService.getMonthlyPayments(user.id, 6);
      final propertyStatusFuture = _statsService.getPropertyStatusStats(user.id);
      final propertiesFuture = _propertyService.getPropertiesByOwner(user.id);

      final results = await Future.wait([
        statsFuture,
        monthlyPaymentsFuture,
        propertyStatusFuture,
        propertiesFuture,
      ]);

      setState(() {
        _dashboardStats = results[0] as DashboardStats;
        _monthlyPayments = results[1] as List<MonthlyPaymentStats>;
        _propertyStatusStats = results[2] as PropertyStatusStats;
        _properties = results[3] as List<Property>;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur lors du chargement des données: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tableau de bord'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadDashboardData,
          ),
        ],
      ),
      body: _buildContent(),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return RefreshIndicator(
      onRefresh: _loadDashboardData,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildStatsCards(),
          const SizedBox(height: 24),
          _buildChartsSection(),
          const SizedBox(height: 24),
          const UpcomingVisits(),
          const SizedBox(height: 24),
          _buildVisitCalendar(),
          const SizedBox(height: 24),
          _buildQuickActions(),
        ],
      ),
    );
  }

  Widget _buildStatsCards() {
    if (_dashboardStats == null) {
      return const SizedBox.shrink();
    }

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: StatsCard(
                title: 'Propriétés',
                value: _dashboardStats!.totalProperties.toString(),
                icon: Icons.home,
                color: Colors.blue,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: StatsCard(
                title: 'Locataires',
                value: _dashboardStats!.totalTenants.toString(),
                icon: Icons.people,
                color: Colors.green,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: StatsCard(
                title: 'Paiements',
                value: _dashboardStats!.totalPayments.toString(),
                icon: Icons.payment,
                color: Colors.orange,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: StatsCard(
                title: 'Revenus (FCFA)',
                value: _dashboardStats!.totalRevenue.toStringAsFixed(0),
                icon: Icons.attach_money,
                color: Colors.purple,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildChartsSection() {
    // Convertir les données pour le graphique
    final List<Map<String, dynamic>> chartData = _monthlyPayments.map((payment) {
      return {
        'month': payment.monthName,
        'amount': payment.totalAmount,
      };
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Statistiques',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        if (chartData.isNotEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Évolution des paiements',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  PaymentChart(paymentData: chartData),
                ],
              ),
            ),
          ),
        const SizedBox(height: 20),
        if (_propertyStatusStats != null)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Statut des propriétés',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  PropertyStatusChart(
                    availableCount: _propertyStatusStats!.available,
                    occupiedCount: _propertyStatusStats!.occupied,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildVisitCalendar() {
    return VisitCalendar(
      properties: _properties,
      onDaySelected: (date) {
        // Gérer la sélection d'une date
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Visites prévues le ${date.day}/${date.month}/${date.year}'),
          ),
        );
      },
    );
  }

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Actions rapides',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildActionButton(
                  icon: Icons.add_home,
                  label: 'Ajouter\nPropriété',
                  color: Colors.blue,
                  onTap: () {
                    // Navigation vers l'ajout de propriété
                  },
                ),
                _buildActionButton(
                  icon: Icons.person_add,
                  label: 'Ajouter\nLocataire',
                  color: Colors.green,
                  onTap: () {
                    // Navigation vers l'ajout de locataire
                  },
                ),
                _buildActionButton(
                  icon: Icons.payment,
                  label: 'Enregistrer\nPaiement',
                  color: Colors.orange,
                  onTap: () {
                    // Navigation vers l'enregistrement de paiement
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: Colors.white),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12),
          ),
        ],
      ),
    );
  }
}