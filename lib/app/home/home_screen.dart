import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:fluttertelegram/core/routes/app_routes.dart';
import 'package:fluttertelegram/app/services/stats_service.dart';
import 'package:fluttertelegram/app/dashboard/payment_chart.dart';
import 'package:fluttertelegram/app/dashboard/property_status_chart.dart';
import 'package:fluttertelegram/app/widgets/notification_banner.dart';
import 'package:fluttertelegram/app/widgets/stats_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final SupabaseClient _supabase = Supabase.instance.client;
  final StatsService _statsService = StatsService();
  
  DashboardStats? _dashboardStats;
  List<MonthlyPaymentStats> _monthlyPayments = [];
  PropertyStatusStats? _propertyStatusStats;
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('BatiGest'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications),
            onPressed: () {
              Navigator.pushNamed(context, AppRoutes.notifications);
            },
          ),
          IconButton(
            icon: const Icon(Icons.account_circle),
            onPressed: () {
              Navigator.pushNamed(context, AppRoutes.profile);
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadDashboardData,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const NotificationBanner(
                title: '',
                message: '',
              ),
              const SizedBox(height: 20),
              _buildWelcomeSection(),
              const SizedBox(height: 20),
              _buildStatsCards(),
              const SizedBox(height: 20),
              _buildFeaturedProperties(),
              const SizedBox(height: 20),
              _buildChartsSection(),
              const SizedBox(height: 20),
              _buildQuickActions(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeSection() {
    final user = _supabase.auth.currentUser;
    final displayName = user?.userMetadata?['display_name'] ?? 'Utilisateur';
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Bonjour, $displayName',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Bienvenue dans votre tableau de bord de gestion immobilière',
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

  Widget _buildStatsCards() {
    if (_isLoading || _dashboardStats == null) {
      return const Center(child: CircularProgressIndicator());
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
                onTap: () {
                  Navigator.pushNamed(context, AppRoutes.properties);
                },
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: StatsCard(
                title: 'Locataires',
                value: _dashboardStats!.totalTenants.toString(),
                icon: Icons.people,
                color: Colors.green,
                onTap: () {
                  Navigator.pushNamed(context, AppRoutes.tenants);
                },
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
                onTap: () {
                  Navigator.pushNamed(context, AppRoutes.payments);
                },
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

  Widget _buildFeaturedProperties() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Propriétés en vedette',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 200,
          child: PageView(
            children: [
              _buildFeaturedPropertyCard(
                'https://images.unsplash.com/photo-1560448204-e02f11c3d0e2?ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D&auto=format&fit=crop&w=800&q=80',
                'Villa Moderne',
                'Abidjan, Cocody',
                '150 000 000 FCFA',
              ),
              _buildFeaturedPropertyCard(
                'https://images.unsplash.com/photo-1545324418-cc1a3fa10c00?ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D&auto=format&fit=crop&w=800&q=80',
                'Appartement Luxueux',
                'Abidjan, Plateau',
                '80 000 000 FCFA',
              ),
              _buildFeaturedPropertyCard(
                'https://images.unsplash.com/photo-1568605114967-8130f3a36994?ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D&auto=format&fit=crop&w=800&q=80',
                'Maison Familiale',
                'Abidjan, Marcory',
                '120 000 000 FCFA',
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFeaturedPropertyCard(String imageUrl, String title, String location, String price) {
    return Card(
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(
              imageUrl,
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
            ),
          ),
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.black.withValues(alpha: 0.7),
                ],
              ),
            ),
          ),
          Positioned(
            bottom: 16,
            left: 16,
            right: 16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  location,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  price,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChartsSection() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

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
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildActionButton(
              icon: Icons.add_home,
              label: 'Ajouter\nPropriété',
              onTap: () {
                Navigator.pushNamed(context, AppRoutes.addProperty);
              },
            ),
            _buildActionButton(
              icon: Icons.person_add,
              label: 'Ajouter\nLocataire',
              onTap: () {
                Navigator.pushNamed(context, AppRoutes.addTenant);
              },
            ),
            _buildActionButton(
              icon: Icons.payment,
              label: 'Enregistrer\nPaiement',
              onTap: () {
                Navigator.pushNamed(context, AppRoutes.recordPayment);
              },
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildActionButton(
              icon: Icons.description,
              label: 'Contrats',
              onTap: () {
                Navigator.pushNamed(context, AppRoutes.contracts);
              },
            ),
            _buildActionButton(
              icon: Icons.analytics,
              label: 'Rapports',
              onTap: () {
                Navigator.pushNamed(context, AppRoutes.reports);
              },
            ),
            _buildActionButton(
              icon: Icons.notifications,
              label: 'Rappels',
              onTap: () {
                Navigator.pushNamed(context, AppRoutes.reminders);
              },
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildActionButton(
              icon: Icons.search,
              label: 'Recherche\nAvancée',
              onTap: () {
                Navigator.pushNamed(context, AppRoutes.advancedSearch);
              },
            ),
            _buildActionButton(
              icon: Icons.event,
              label: 'Échéances',
              onTap: () {
                // À implémenter - navigation vers l'écran des échéances
              },
            ),
            _buildActionButton(
              icon: Icons.event_available,
              label: 'Visites',
              onTap: () {
                Navigator.pushNamed(context, AppRoutes.visits);
              },
            ),
            _buildActionButton(
              icon: Icons.settings,
              label: 'Paramètres',
              onTap: () {
                Navigator.pushNamed(context, AppRoutes.settings);
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Colors.blue,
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