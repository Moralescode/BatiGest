import 'package:flutter/material.dart';
import 'package:fluttertelegram/app/models/property.dart';
import 'package:fluttertelegram/app/models/tenant.dart';
import 'package:fluttertelegram/app/services/property_service.dart';
import 'package:fluttertelegram/app/services/tenant_service.dart';
import 'package:fluttertelegram/app/properties/edit_property_screen.dart';
import 'package:fluttertelegram/app/properties/property_tenants_screen.dart';
import 'package:fluttertelegram/app/properties/property_payments_screen.dart';
import 'package:fluttertelegram/app/documents/documents_screen.dart';
import 'package:fluttertelegram/app/tenants/tenant_detail_screen.dart';

class PropertyDetailScreen extends StatefulWidget {
  final Property property;

  const PropertyDetailScreen({super.key, required this.property});

  @override
  State<PropertyDetailScreen> createState() => _PropertyDetailScreenState();
}

class _PropertyDetailScreenState extends State<PropertyDetailScreen> {
  // final PropertyService _propertyService = PropertyService();
  final TenantService _tenantService = TenantService();
  
  Tenant? _tenant;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPropertyDetails();
  }

  Future<void> _loadPropertyDetails() async {
    try {
      // Charger les détails du locataire si la propriété est occupée
      if (!widget.property.isAvailable) {
        final tenants = await _tenantService.getTenantsByProperty(widget.property.id);
        if (tenants.isNotEmpty) {
          setState(() {
            _tenant = tenants.first;
          });
        }
      }
      
      setState(() {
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
    final propertyService = PropertyService();
    final imageUrl = widget.property.imageUrl.isNotEmpty 
        ? widget.property.imageUrl 
        : propertyService.getPropertyImageUrl(widget.property.name);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.property.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: _editProperty,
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
                  _buildPropertyImage(imageUrl),
                  const SizedBox(height: 20),
                  _buildPropertyInfo(),
                  const SizedBox(height: 20),
                  _buildTenantInfo(),
                  const SizedBox(height: 20),
                  _buildDocumentSection(),
                  const SizedBox(height: 20),
                  _buildActionButtons(),
                ],
              ),
            ),
    );
  }

  Widget _buildPropertyImage(String imageUrl) {
    return Container(
      height: 250,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        image: DecorationImage(
          image: NetworkImage(imageUrl),
          fit: BoxFit.cover,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.5),
            spreadRadius: 2,
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
    );
  }

  Widget _buildPropertyInfo() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Informations sur la propriété',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildInfoRow('Nom', widget.property.name),
            const SizedBox(height: 8),
            _buildInfoRow('Description', widget.property.description),
            const SizedBox(height: 8),
            _buildInfoRow('Localisation', widget.property.location),
            const SizedBox(height: 8),
            _buildInfoRow(
              'Prix', 
              '${widget.property.price.toStringAsFixed(0)} FCFA'
            ),
            const SizedBox(height: 8),
            _buildInfoRow(
              'Surface', 
              '${widget.property.surfaceArea.toStringAsFixed(0)} m²'
            ),
            const SizedBox(height: 8),
            _buildInfoRow(
              'Nombre de pièces', 
              widget.property.numberOfRooms.toString()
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
                    color: widget.property.isAvailable
                        ? Colors.green.withValues(alpha: 0.2)
                        : Colors.red.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    widget.property.isAvailable ? 'Disponible' : 'Occupée',
                    style: TextStyle(
                      color: widget.property.isAvailable ? Colors.green : Colors.red,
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

  Widget _buildTenantInfo() {
    if (widget.property.isAvailable || _tenant == null) {
      return const SizedBox.shrink();
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Locataire',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildInfoRow('Nom', _tenant!.name),
            const SizedBox(height: 8),
            _buildInfoRow('Email', _tenant!.email),
            const SizedBox(height: 8),
            _buildInfoRow('Téléphone', _tenant!.phone),
            const SizedBox(height: 8),
            _buildInfoRow(
              'Loyer mensuel', 
              '${_tenant!.monthlyRent.toStringAsFixed(0)} FCFA'
            ),
            const SizedBox(height: 8),
            _buildInfoRow(
              'Début du bail', 
              '${_tenant!.leaseStartDate.day}/${_tenant!.leaseStartDate.month}/${_tenant!.leaseStartDate.year}'
            ),
            const SizedBox(height: 8),
            _buildInfoRow(
              'Fin du bail', 
              '${_tenant!.leaseEndDate.day}/${_tenant!.leaseEndDate.month}/${_tenant!.leaseEndDate.year}'
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDocumentSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Documents',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Gérez les documents associés à cette propriété',
              style: TextStyle(
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _viewDocuments,
                icon: const Icon(Icons.description),
                label: const Text('Voir les documents'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        if (widget.property.isAvailable)
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _assignTenant,
              child: const Text('Attribuer à un locataire'),
            ),
          ),
        if (!widget.property.isAvailable && _tenant != null)
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _viewTenantDetails,
              child: const Text('Voir les détails du locataire'),
            ),
          ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: _viewPayments,
            child: const Text('Voir les paiements'),
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: _viewPropertyTenants,
            child: const Text('Voir les locataires'),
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

  Future<void> _editProperty() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditPropertyScreen(property: widget.property),
      ),
    );
    
    if (result != null) {
      // Rafraîchir les données de la propriété
      setState(() {
        _isLoading = true;
      });
      _loadPropertyDetails();
    }
  }

  void _assignTenant() {
    // Implémenter l'attribution à un locataire
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Fonctionnalité d\'attribution à implémenter')),
    );
  }

  void _viewTenantDetails() {
    // Implémenter l'affichage des détails du locataire
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TenantDetailScreen(tenant: _tenant!),
      ),
    );
  }

  void _viewPayments() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PropertyPaymentsScreen(property: widget.property),
      ),
    );
  }

  void _viewPropertyTenants() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PropertyTenantsScreen(property: widget.property),
      ),
    );
  }

  void _viewDocuments() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DocumentsScreen(property: widget.property),
      ),
    );
  }
}