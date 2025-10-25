import 'package:flutter/material.dart';
import 'package:fluttertelegram/app/models/property.dart';
import 'package:fluttertelegram/app/models/tenant.dart';
import 'package:fluttertelegram/app/services/tenant_service.dart';
import 'package:fluttertelegram/app/tenants/tenant_detail_screen.dart';

class PropertyTenantsScreen extends StatefulWidget {
  final Property property;

  const PropertyTenantsScreen({super.key, required this.property});

  @override
  State<PropertyTenantsScreen> createState() => _PropertyTenantsScreenState();
}

class _PropertyTenantsScreenState extends State<PropertyTenantsScreen> {
  final TenantService _tenantService = TenantService();
  
  List<Tenant> _tenants = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPropertyTenants();
  }

  Future<void> _loadPropertyTenants() async {
    try {
      final tenants = await _tenantService.getTenantsByProperty(widget.property.id);
      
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
        title: Text('Locataires - ${widget.property.name}'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _tenants.isEmpty
              ? const Center(
                  child: Text(
                    'Aucun locataire pour cette propriété',
                    style: TextStyle(fontSize: 16),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadPropertyTenants,
                  child: ListView.builder(
                    itemCount: _tenants.length,
                    itemBuilder: (context, index) {
                      final tenant = _tenants[index];
                      return _buildTenantCard(tenant);
                    },
                  ),
                ),
    );
  }

  Widget _buildTenantCard(Tenant tenant) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: InkWell(
        onTap: () => _viewTenantDetails(tenant),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    tenant.name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.blue.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'Locataire',
                      style: TextStyle(
                        color: Colors.blue,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(Icons.email, size: 16, color: Colors.grey),
                  const SizedBox(width: 8),
                  Text(
                    tenant.email,
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.phone, size: 16, color: Colors.grey),
                  const SizedBox(width: 8),
                  Text(
                    tenant.phone,
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.attach_money, size: 16, color: Colors.grey),
                  const SizedBox(width: 8),
                  Text(
                    '${tenant.monthlyRent.toStringAsFixed(0)} FCFA/mois',
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Divider(),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Bail du:',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '${tenant.leaseStartDate.day}/${tenant.leaseStartDate.month}/${tenant.leaseStartDate.year} au ${tenant.leaseEndDate.day}/${tenant.leaseEndDate.month}/${tenant.leaseEndDate.year}',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _viewTenantDetails(Tenant tenant) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TenantDetailScreen(tenant: tenant),
      ),
    );
  }
}