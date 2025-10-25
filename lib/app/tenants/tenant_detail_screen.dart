import 'package:flutter/material.dart';
import 'package:fluttertelegram/app/models/tenant.dart';
import 'package:fluttertelegram/app/models/property.dart';
import 'package:fluttertelegram/app/services/property_service.dart';
import 'package:fluttertelegram/app/tenants/edit_tenant_screen.dart';
import 'package:fluttertelegram/app/tenants/tenant_payments_screen.dart';

class TenantDetailScreen extends StatefulWidget {
  final Tenant tenant;

  const TenantDetailScreen({super.key, required this.tenant});

  @override
  State<TenantDetailScreen> createState() => _TenantDetailScreenState();
}

class _TenantDetailScreenState extends State<TenantDetailScreen> {
  Property? _property;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTenantDetails();
  }

  Future<void> _loadTenantDetails() async {
    try {
      // Charger les détails de la propriété attribuée
      final property = await PropertyService().getPropertyById(widget.tenant.propertyId);
      
      setState(() {
        _property = property;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur lors du chargement des détails: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.tenant.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: _editTenant,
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
                  _buildTenantHeader(),
                  const SizedBox(height: 20),
                  _buildTenantInfo(),
                  const SizedBox(height: 20),
                  _buildPropertyInfo(),
                  const SizedBox(height: 20),
                  _buildActionButtons(),
                ],
              ),
            ),
    );
  }

  Widget _buildTenantHeader() {
    return Center(
      child: Column(
        children: [
          const CircleAvatar(
            radius: 50,
            child: Icon(Icons.person, size: 50),
          ),
          const SizedBox(height: 16),
          Text(
            widget.tenant.name,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTenantInfo() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Informations du locataire',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildInfoRow('Nom complet', widget.tenant.name),
            const SizedBox(height: 8),
            _buildInfoRow('Email', widget.tenant.email),
            const SizedBox(height: 8),
            _buildInfoRow('Téléphone', widget.tenant.phone),
            const SizedBox(height: 8),
            _buildInfoRow(
              'Loyer mensuel', 
              '${widget.tenant.monthlyRent.toStringAsFixed(0)} FCFA'
            ),
            const SizedBox(height: 8),
            _buildInfoRow(
              'Début du bail', 
              '${widget.tenant.leaseStartDate.day}/${widget.tenant.leaseStartDate.month}/${widget.tenant.leaseStartDate.year}'
            ),
            const SizedBox(height: 8),
            _buildInfoRow(
              'Fin du bail', 
              '${widget.tenant.leaseEndDate.day}/${widget.tenant.leaseEndDate.month}/${widget.tenant.leaseEndDate.year}'
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPropertyInfo() {
    if (_property == null) {
      return const SizedBox.shrink();
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Propriété attribuée',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildInfoRow('Nom', _property!.name),
            const SizedBox(height: 8),
            _buildInfoRow('Localisation', _property!.location),
            const SizedBox(height: 8),
            _buildInfoRow(
              'Prix', 
              '${_property!.price.toStringAsFixed(0)} FCFA'
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Text(
                  'Statut: ',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: _property!.isAvailable
                        ? Colors.green.withValues(alpha: 0.2)
                        : Colors.red.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _property!.isAvailable ? 'Disponible' : 'Occupée',
                    style: TextStyle(
                      color: _property!.isAvailable ? Colors.green : Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _viewPayments,
            child: const Text('Voir les paiements'),
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: _viewPropertyDetails,
            child: const Text('Voir la propriété'),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      children: [
        SizedBox(
          width: 120,
          child: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(color: Colors.grey),
          ),
        ),
      ],
    );
  }

  Future<void> _editTenant() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditTenantScreen(tenant: widget.tenant),
      ),
    );
    
    if (result != null) {
      // Rafraîchir les données du locataire
      setState(() {
        _isLoading = true;
      });
      _loadTenantDetails();
    }
  }

  void _viewPayments() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TenantPaymentsScreen(tenant: widget.tenant),
      ),
    );
  }

  void _viewPropertyDetails() {
    // Implémenter l'affichage des détails de la propriété
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Voir les détails de la propriété')),
    );
  }
}