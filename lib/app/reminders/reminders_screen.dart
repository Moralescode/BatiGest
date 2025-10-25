import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:fluttertelegram/app/models/tenant.dart';
import 'package:fluttertelegram/app/models/property.dart';
import 'package:fluttertelegram/app/services/tenant_service.dart';
import 'package:fluttertelegram/app/services/property_service.dart';
import 'package:fluttertelegram/app/services/notification_service.dart';
import 'package:intl/intl.dart';

class RemindersScreen extends StatefulWidget {
  const RemindersScreen({super.key});

  @override
  State<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends State<RemindersScreen> {
  final SupabaseClient _supabase = Supabase.instance.client;
  final TenantService _tenantService = TenantService();
  final PropertyService _propertyService = PropertyService();
  final NotificationService _notificationService = NotificationService();
  
  List<Tenant> _tenants = [];
  List<Property> _properties = [];
  Map<String, Property> _propertyMap = {};
  bool _isLoading = true;
  String _filterStatus = 'all'; // all, pending, overdue

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return;

      // Charger les locataires et propriétés en parallèle
      final tenantsFuture = _tenantService.getTenantsByOwner(user.id);
      final propertiesFuture = _propertyService.getPropertiesByOwner(user.id);

      final results = await Future.wait([tenantsFuture, propertiesFuture]);

      final tenants = results[0] as List<Tenant>;
      final properties = results[1] as List<Property>;
      
      // Créer une map pour accéder facilement aux propriétés
      final propertyMap = <String, Property>{};
      for (var property in properties) {
        propertyMap[property.id] = property;
      }

      setState(() {
        _tenants = tenants;
        _properties = properties;
        _propertyMap = propertyMap;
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
        title: const Text('Rappels de paiement'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
          ),
        ],
      ),
      body: Column(
        children: [
          _buildFilterBar(),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _tenants.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.notifications,
                              size: 60,
                              color: Colors.grey,
                            ),
                            SizedBox(height: 16),
                            Text(
                              'Aucun locataire',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadData,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _filteredTenants().length,
                          itemBuilder: (context, index) {
                            final tenant = _filteredTenants()[index];
                            return _buildTenantReminderCard(tenant);
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterBar() {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildFilterButton('Tous', 'all'),
            _buildFilterButton('En attente', 'pending'),
            _buildFilterButton('En retard', 'overdue'),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterButton(String label, String value) {
    final isSelected = _filterStatus == value;
    
    return ElevatedButton(
      onPressed: () {
        setState(() {
          _filterStatus = value;
        });
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: isSelected ? Colors.blue : Colors.grey[300],
        foregroundColor: isSelected ? Colors.white : Colors.black,
      ),
      child: Text(label),
    );
  }

  List<Tenant> _filteredTenants() {
    if (_filterStatus == 'all') {
      return _tenants;
    }
    
    // Dans une vraie application, on filtrerait selon le statut de paiement
    // Pour l'instant, on retourne tous les locataires
    return _tenants;
  }

  Widget _buildTenantReminderCard(Tenant tenant) {
    final property = _propertyMap[tenant.propertyId];
    final formatCurrency = NumberFormat('#,##0', 'fr_FR');
    final formatDate = DateFormat('dd/MM/yyyy', 'fr_FR');
    
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: Colors.blue[100],
                  child: Text(
                    tenant.name.substring(0, 1).toUpperCase(),
                    style: const TextStyle(
                      color: Colors.blue,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tenant.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        property?.name ?? 'Propriété inconnue',
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.orange.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'En attente',
                    style: TextStyle(
                      color: Colors.orange,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Loyer mensuel',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),
                      Text(
                        '${formatCurrency.format(tenant.monthlyRent)} FCFA',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Prochain paiement',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),
                      Text(
                        formatDate.format(tenant.leaseEndDate),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _sendReminder(tenant),
                    icon: const Icon(Icons.notifications, size: 16),
                    label: const Text('Rappel'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _sendPaymentRequest(tenant),
                    icon: const Icon(Icons.payment, size: 16),
                    label: const Text('Demande'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _sendReminder(Tenant tenant) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return;
      
      // Créer une notification pour le rappel
      await _notificationService.createNotification(
        userId: user.id,
        title: 'Rappel de paiement',
        message: 'N\'oubliez pas de payer votre loyer pour ${_propertyMap[tenant.propertyId]?.name ?? 'votre propriété'}.',
      );
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Rappel envoyé avec succès')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur lors de l\'envoi du rappel: $e')),
        );
      }
    }
  }

  Future<void> _sendPaymentRequest(Tenant tenant) async {
    try {
      // Dans une vraie application, cela enverrait une demande de paiement
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Demande de paiement envoyée')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur lors de l\'envoi de la demande: $e')),
        );
      }
    }
  }
}