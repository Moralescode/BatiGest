import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:fluttertelegram/app/services/stats_service.dart';
import 'package:fluttertelegram/app/dashboard/payment_chart.dart';
import 'package:fluttertelegram/app/dashboard/property_status_chart.dart';

class ReportsDetailScreen extends StatefulWidget {
  const ReportsDetailScreen({super.key});

  @override
  State<ReportsDetailScreen> createState() => _ReportsDetailScreenState();
}

class _ReportsDetailScreenState extends State<ReportsDetailScreen> {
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
      final monthlyPaymentsFuture = _statsService.getMonthlyPayments(user.id, 6);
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
      // Recharger les données avec la nouvelle plage de dates
      _loadReportData();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rapports détaillés'),
        actions: [
          IconButton(
            icon: const Icon(Icons.date_range),
            onPressed: _selectDateRange,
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
                  _buildDateRangeSelector(),
                  const SizedBox(height: 20),
                  _buildSummaryStats(),
                  const SizedBox(height: 20),
                  _buildPaymentChart(),
                  const SizedBox(height: 20),
                  _buildPropertyStatusChart(),
                  const SizedBox(height: 20),
                  _buildDetailedReports(),
                ],
              ),
            ),
    );
  }

  Widget _buildDateRangeSelector() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Plage de dates',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Du: ${_dateRange?.start.day}/${_dateRange?.start.month}/${_dateRange?.start.year}',
                  style: const TextStyle(fontSize: 16),
                ),
                Text(
                  'Au: ${_dateRange?.end.day}/${_dateRange?.end.month}/${_dateRange?.end.year}',
                  style: const TextStyle(fontSize: 16),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: _selectDateRange,
                child: const Text('Changer la période'),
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

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Résumé',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatItem(
                  'Propriétés',
                  _dashboardStats!.totalProperties.toString(),
                  Icons.home,
                ),
                _buildStatItem(
                  'Locataires',
                  _dashboardStats!.totalTenants.toString(),
                  Icons.people,
                ),
                _buildStatItem(
                  'Paiements',
                  _dashboardStats!.totalPayments.toString(),
                  Icons.payment,
                ),
                _buildStatItem(
                  'Revenus',
                  '${_dashboardStats!.totalRevenue.toStringAsFixed(0)} FCFA',
                  Icons.attach_money,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, size: 30, color: Colors.blue),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentChart() {
    // Convertir les données pour le graphique
    final List<Map<String, dynamic>> chartData = _monthlyPayments.map((payment) {
      return {
        'month': payment.monthName,
        'amount': payment.totalAmount,
      };
    }).toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Évolution des paiements',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            if (chartData.isNotEmpty)
              PaymentChart(paymentData: chartData)
            else
              const Center(
                child: Text(
                  'Aucune donnée de paiement disponible',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPropertyStatusChart() {
    if (_propertyStatusStats == null) {
      return const SizedBox.shrink();
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Statut des propriétés',
              style: TextStyle(
                fontSize: 18,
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
    );
  }

  Widget _buildDetailedReports() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Rapports détaillés',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.picture_as_pdf, color: Colors.red),
              title: const Text('Exporter en PDF'),
              subtitle: const Text('Générer un rapport PDF'),
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Fonctionnalité d\'export PDF à implémenter')),
                );
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.share, color: Colors.blue),
              title: const Text('Partager le rapport'),
              subtitle: const Text('Partager via email ou autres applications'),
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Fonctionnalité de partage à implémenter')),
                );
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.print, color: Colors.green),
              title: const Text('Imprimer le rapport'),
              subtitle: const Text('Imprimer le rapport détaillé'),
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Fonctionnalité d\'impression à implémenter')),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}