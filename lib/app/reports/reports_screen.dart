import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:fluttertelegram/app/services/stats_service.dart';
import 'package:fluttertelegram/app/services/property_service.dart';
import 'package:fluttertelegram/app/dashboard/payment_chart.dart';
import 'package:fluttertelegram/app/dashboard/property_status_chart.dart';
import 'package:fluttertelegram/app/reports/reports_detail_screen.dart';
import 'package:fluttertelegram/app/models/property.dart';
import 'package:fluttertelegram/app/widgets/stats_card.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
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
        title: const Text('Rapports'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadDashboardData,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  const SizedBox(height: 20),
                  _buildSummaryStats(),
                  const SizedBox(height: 20),
                  _buildChartsSection(),
                  const SizedBox(height: 20),
                  _buildQuickActions(),
                ],
              ),
            ),
    );
  }

  Widget _buildHeader() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Rapports et analyses',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Suivez vos performances immobilières',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryStats() {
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
          PaymentChart(paymentData: chartData),
        const SizedBox(height: 20),
        if (_propertyStatusStats != null)
          PropertyStatusChart(
            availableCount: _propertyStatusStats!.available,
            occupiedCount: _propertyStatusStats!.occupied,
          ),
      ],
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
        Row(
          children: [
            Expanded(
              child: Card(
                child: InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ReportsDetailScreen(),
                      ),
                    );
                  },
                  child: const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        Icon(Icons.analytics, size: 30, color: Colors.blue),
                        SizedBox(height: 8),
                        Text('Détails des rapports'),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Card(
                child: InkWell(
                  onTap: () {
                    // À implémenter
                  },
                  child: const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        Icon(Icons.download, size: 30, color: Colors.green),
                        SizedBox(height: 8),
                        Text('Exporter'),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: Card(
                child: InkWell(
                  onTap: () {
                    // À implémenter
                  },
                  child: const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        Icon(Icons.print, size: 30, color: Colors.orange),
                        SizedBox(height: 8),
                        Text('Imprimer'),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Card(
                child: InkWell(
                  onTap: () {
                    // À implémenter
                  },
                  child: const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        Icon(Icons.share, size: 30, color: Colors.purple),
                        SizedBox(height: 8),
                        Text('Partager'),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}