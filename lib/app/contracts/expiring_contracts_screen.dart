import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:fluttertelegram/app/models/tenant.dart';
import 'package:fluttertelegram/app/models/property.dart';
import 'package:fluttertelegram/app/services/tenant_service.dart';
import 'package:fluttertelegram/app/services/property_service.dart';
import 'package:fluttertelegram/app/contracts/contract_detail_screen.dart';
import 'package:intl/intl.dart';

class ExpiringContractsScreen extends StatefulWidget {
  const ExpiringContractsScreen({super.key});

  @override
  State<ExpiringContractsScreen> createState() => _ExpiringContractsScreenState();
}

class _ExpiringContractsScreenState extends State<ExpiringContractsScreen> {
  final SupabaseClient _supabase = Supabase.instance.client;
  final TenantService _tenantService = TenantService();
  final PropertyService _propertyService = PropertyService();
  
  List<Tenant> _expiringContracts = [];
  Map<String, Property> _propertyMap = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadExpiringContracts();
  }

  Future<void> _loadExpiringContracts() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return;

      // Charger les contrats expirant bientôt
      final expiringContracts = await _tenantService.getExpiringContracts(user.id);
      
      // Charger les propriétés associées
      final propertyIds = expiringContracts.map((tenant) => tenant.propertyId).toSet().toList();
      final properties = <Property>[];
      
      for (String propertyId in propertyIds) {
        try {
          final property = await _propertyService.getPropertyById(propertyId);
          properties.add(property);
        } catch (e) {
          // Ignorer les erreurs de chargement de propriétés
        }
      }
      
      // Créer une map pour accéder facilement aux propriétés
      final propertyMap = <String, Property>{};
      for (var property in properties) {
        propertyMap[property.id] = property;
      }

      setState(() {
        _expiringContracts = expiringContracts;
        _propertyMap = propertyMap;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur lors du chargement des contrats: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Contrats expirant bientôt'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadExpiringContracts,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _expiringContracts.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.event_available,
                        size: 60,
                        color: Colors.grey,
                      ),
                      SizedBox(height: 16),
                      Text(
                        'Aucun contrat n\'expire bientôt',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadExpiringContracts,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _expiringContracts.length,
                    itemBuilder: (context, index) {
                      final tenant = _expiringContracts[index];
                      return _buildContractCard(tenant);
                    },
                  ),
                ),
    );
  }

  Widget _buildContractCard(Tenant tenant) {
    final property = _propertyMap[tenant.propertyId];
    final formatCurrency = NumberFormat('#,##0', 'fr_FR');
    final formatDate = DateFormat('dd/MM/yyyy', 'fr_FR');
    
    // Calculer le nombre de jours restants
    final daysRemaining = tenant.leaseEndDate.difference(DateTime.now()).inDays;
    
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: () => _viewContractDetails(tenant),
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
                      color: daysRemaining <= 7 
                          ? Colors.red.withValues(alpha: 0.2) 
                          : daysRemaining <= 15 
                              ? Colors.orange.withValues(alpha: 0.2) 
                              : Colors.yellow.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '$daysRemaining jours',
                      style: TextStyle(
                        color: daysRemaining <= 7 
                            ? Colors.red 
                            : daysRemaining <= 15 
                                ? Colors.orange 
                                : Colors.yellow[800],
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
                          'Expiration',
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
              LinearProgressIndicator(
                value: 1 - (daysRemaining / 30),
                color: daysRemaining <= 7 
                    ? Colors.red 
                    : daysRemaining <= 15 
                        ? Colors.orange 
                        : Colors.yellow[800],
                backgroundColor: Colors.grey[300],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _sendMessage(tenant),
                      child: const Text('Message'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => _viewContractDetails(tenant),
                      child: const Text('Détails'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _viewContractDetails(Tenant tenant) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ContractDetailScreen(tenant: tenant),
      ),
    );
  }

  void _sendMessage(Tenant tenant) {
    // À implémenter - envoi de message au locataire
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Fonction d\'envoi de message à implémenter')),
    );
  }
}