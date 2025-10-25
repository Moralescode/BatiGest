import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:fluttertelegram/app/services/stats_service.dart';
import 'package:fluttertelegram/app/dashboard/payment_chart.dart';
import 'package:fluttertelegram/app/dashboard/property_status_chart.dart';
import 'package:fluttertelegram/app/widgets/stats_card.dart';
import 'package:intl/intl.dart';

class ReportsOverviewScreen extends StatefulWidget {
  const ReportsOverviewScreen({super.key});

  @override
  State<ReportsOverviewScreen> createState() => _ReportsOverviewScreenState();
}

class _ReportsOverviewScreenState extends State<ReportsOverviewScreen> {
  final SupabaseClient _supabase = Supabase.instance.client;
  final StatsService _statsService = StatsService();
  
  DashboardStats? _dashboardStats;
  List<MonthlyPaymentStats> _monthlyPayments = [];
  PropertyStatusStats? _propertyStatusStats;
  bool _isLoading = true;
  DateTimeRange? _dateRange;

  @override
  void initState() {
    super.initState();
    _dateRange = DateTimeRange(
      start: DateTime.now().subtract(const Duration(days: 180)),
      end: DateTime.now(),
    );
    _loadReportData();
  }

  Future<void> _loadReportData() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return;

      // Charger toutes les statistiques en parallèle
      final statsFuture = _statsService.getDashboardStats(user.id);
      final monthlyPaymentsFuture = _statsService.getMonthlyPayments(user.id, 12);
      final propertyStatusFuture = _statsService.getPropertyStatusStats(user.id);

      final results = await Future.wait([
        statsFuture,
        monthlyPaymentsFuture,
        propertyStatusFuture,
      ]);

      setState(() {
        _dashboardStats = results[0] as DashboardStats;
        _monthlyPayments = results[1] as List<MonthlyPaymentStats>;
        _propertyStatusStats = results[2] as PropertyStatusStats;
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

  Future<void> _selectDateRange() async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 30)),
      initialDateRange: _dateRange,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Colors.blue,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && picked != _dateRange) {
      setState(() {
        _dateRange = picked;
      });
      // Dans une vraie application, on rechargerait les données avec la nouvelle plage
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rapports et statistiques'),
        actions: [
          IconButton(
            icon: const Icon(Icons.date_range),
            onPressed: _selectDateRange,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadReportData,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadReportData,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildDateRangeInfo(),
                    const SizedBox(height: 20),
                    _buildStatsOverview(),
                    const SizedBox(height: 20),
                    _buildChartsSection(),
                    const SizedBox(height: 20),
                    _buildDetailedStats(),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildDateRangeInfo() {
    if (_dateRange == null) return const SizedBox.shrink();
    
    final formatDate = DateFormat('dd/MM/yyyy', 'fr_FR');
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Période sélectionnée',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${formatDate.format(_dateRange!.start)} - ${formatDate.format(_dateRange!.end)}',
              style: const TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsOverview() {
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

  Widget _buildDetailedStats() {
    final formatCurrency = NumberFormat('#,##0', 'fr_FR');
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Détails des paiements',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _monthlyPayments.length,
              itemBuilder: (context, index) {
                final payment = _monthlyPayments[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${payment.monthName} ${payment.year}',
                          style: const TextStyle(
                            fontSize: 14,
                          ),
                        ),
                      ),
                      Text(
                        '${formatCurrency.format(payment.totalAmount)} FCFA',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}