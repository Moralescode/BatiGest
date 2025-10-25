import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:fluttertelegram/app/models/tenant.dart';
import 'package:fluttertelegram/app/models/property.dart';
import 'package:fluttertelegram/app/services/tenant_service.dart';
import 'package:fluttertelegram/app/services/property_service.dart';
import 'package:fluttertelegram/app/contracts/contract_detail_screen.dart';
import 'package:fluttertelegram/app/contracts/add_contract_screen.dart';
import 'package:intl/intl.dart';

class ContractsScreen extends StatefulWidget {
  const ContractsScreen({super.key});

  @override
  State<ContractsScreen> createState() => _ContractsScreenState();
}

class _ContractsScreenState extends State<ContractsScreen> {
  final SupabaseClient _supabase = Supabase.instance.client;
  final TenantService _tenantService = TenantService();
  final PropertyService _propertyService = PropertyService();
  
  List<Tenant> _tenants = [];
  List<Property> _properties = [];
  Map<String, Property> _propertyMap = {};
  bool _isLoading = true;
  String _searchQuery = '';
  String _filterStatus = 'all'; // all, active, expired

  @override
  void initState() {
    super.initState();
    _loadContracts();
  }

  Future<void> _loadContracts() async {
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
          SnackBar(content: Text('Erreur lors du chargement des contrats: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Contrats de location'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _addContract,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadContracts,
          ),
        ],
      ),
      body: Column(
        children: [
          _buildSearchBar(),
          _buildFilterBar(),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredTenants().isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.description,
                              size: 60,
                              color: Colors.grey,
                            ),
                            SizedBox(height: 16),
                            Text(
                              'Aucun contrat',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey,
                              ),
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Appuyez sur + pour ajouter un contrat',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadContracts,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _filteredTenants().length,
                          itemBuilder: (context, index) {
                            final tenant = _filteredTenants()[index];
                            return _buildContractCard(tenant);
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: TextField(
        decoration: const InputDecoration(
          hintText: 'Rechercher un locataire...',
          prefixIcon: Icon(Icons.search),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(12)),
          ),
        ),
        onChanged: (value) {
          setState(() {
            _searchQuery = value.toLowerCase();
          });
        },
      ),
    );
  }

  Widget _buildFilterBar() {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildFilterButton('Tous', 'all'),
            _buildFilterButton('Actifs', 'active'),
            _buildFilterButton('Expirés', 'expired'),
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
    List<Tenant> filtered = _tenants;
    
    // Filtrer par recherche
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((tenant) {
        final property = _propertyMap[tenant.propertyId];
        return tenant.name.toLowerCase().contains(_searchQuery) ||
            property?.name.toLowerCase().contains(_searchQuery) == true;
      }).toList();
    }
    
    // Filtrer par statut
    if (_filterStatus != 'all') {
      final now = DateTime.now();
      filtered = filtered.where((tenant) {
        if (_filterStatus == 'active') {
          return tenant.leaseStartDate.isBefore(now) && tenant.leaseEndDate.isAfter(now);
        } else if (_filterStatus == 'expired') {
          return tenant.leaseEndDate.isBefore(now);
        }
        return true;
      }).toList();
    }
    
    return filtered;
  }

  Widget _buildContractCard(Tenant tenant) {
    final property = _propertyMap[tenant.propertyId];
    final formatCurrency = NumberFormat('#,##0', 'fr_FR');
    final formatDate = DateFormat('dd/MM/yyyy', 'fr_FR');
    
    // Déterminer le statut du contrat
    final now = DateTime.now();
    final isActive = tenant.leaseStartDate.isBefore(now) && tenant.leaseEndDate.isAfter(now);
    final isExpired = tenant.leaseEndDate.isBefore(now);
    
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
                      color: isActive 
                          ? Colors.green.withValues(alpha: 0.2) 
                          : isExpired 
                              ? Colors.red.withValues(alpha: 0.2) 
                              : Colors.orange.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      isActive 
                          ? 'Actif' 
                          : isExpired 
                              ? 'Expiré' 
                              : 'À venir',
                      style: TextStyle(
                        color: isActive 
                            ? Colors.green 
                            : isExpired 
                                ? Colors.red 
                                : Colors.orange,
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
                          'Durée',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                        ),
                        Text(
                          '${formatDate.format(tenant.leaseStartDate)} - ${formatDate.format(tenant.leaseEndDate)}',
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
                    child: OutlinedButton(
                      onPressed: () => _viewContractDetails(tenant),
                      child: const Text('Voir détails'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => _editContract(tenant),
                      child: const Text('Modifier'),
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

  void _addContract() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddContractScreen(),
      ),
    ).then((value) {
      if (value != null) {
        _loadContracts();
      }
    });
  }

  void _viewContractDetails(Tenant tenant) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ContractDetailScreen(tenant: tenant),
      ),
    );
  }

  void _editContract(Tenant tenant) {
    // À implémenter - édition de contrat
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Fonction d\'édition à implémenter')),
    );
  }
}