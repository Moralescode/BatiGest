import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:fluttertelegram/app/models/tenant.dart';
import 'package:fluttertelegram/app/services/tenant_service.dart';
import 'package:fluttertelegram/app/tenants/add_tenant_screen.dart';
import 'package:fluttertelegram/app/tenants/edit_tenant_screen.dart';
import 'package:fluttertelegram/app/widgets/tenant_card.dart';
import 'package:fluttertelegram/core/routes/app_routes.dart';

class TenantsScreen extends StatefulWidget {
  const TenantsScreen({super.key});

  @override
  State<TenantsScreen> createState() => _TenantsScreenState();
}

class _TenantsScreenState extends State<TenantsScreen> {
  final TenantService _tenantService = TenantService();
  final SupabaseClient _supabase = Supabase.instance.client;
  
  List<Tenant> _tenants = [];
  bool _isLoading = true;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadTenants();
  }

  Future<void> _loadTenants() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return;

      final tenants = await _tenantService.getTenantsByOwner(user.id);
      
      setState(() {
        _tenants = tenants;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur lors du chargement des locataires: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Locataires'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _addTenant,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Rechercher un locataire...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredTenants.isEmpty
                    ? const Center(
                        child: Text(
                          'Aucun locataire trouvé',
                          style: TextStyle(fontSize: 16),
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadTenants,
                        child: ListView.builder(
                          itemCount: _filteredTenants.length,
                          itemBuilder: (context, index) {
                            final tenant = _filteredTenants[index];
                            return TenantCard(
                              tenant: tenant,
                              onTap: () => _viewTenantDetails(tenant),
                              onEdit: () => _editTenant(tenant),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  List<Tenant> get _filteredTenants {
    if (_searchQuery.isEmpty) {
      return _tenants;
    } else {
      return _tenants.where((tenant) {
        final query = _searchQuery.toLowerCase();
        return tenant.name.toLowerCase().contains(query) ||
            tenant.email.toLowerCase().contains(query) ||
            tenant.phone.toLowerCase().contains(query);
      }).toList();
    }
  }

  void _addTenant() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddTenantScreen(),
      ),
    );

    if (result != null) {
      _loadTenants();
    }
  }

  void _editTenant(Tenant tenant) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditTenantScreen(tenant: tenant),
      ),
    );

    if (result != null) {
      _loadTenants();
    }
  }

  void _viewTenantDetails(Tenant tenant) {
    Navigator.pushNamed(
      context,
      AppRoutes.tenantDetail,
      arguments: {'tenant': tenant},
    );
  }
}