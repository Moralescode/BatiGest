import 'package:flutter/material.dart';
import 'package:fluttertelegram/app/models/tenant.dart';
import 'package:fluttertelegram/app/models/property.dart';
import 'package:fluttertelegram/app/services/property_service.dart';
import 'package:intl/intl.dart';

class ContractDetailScreen extends StatefulWidget {
  final Tenant tenant;

  const ContractDetailScreen({super.key, required this.tenant});

  @override
  State<ContractDetailScreen> createState() => _ContractDetailScreenState();
}

class _ContractDetailScreenState extends State<ContractDetailScreen> {
  final PropertyService _propertyService = PropertyService();
  
  Property? _property;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPropertyDetails();
  }

  Future<void> _loadPropertyDetails() async {
    try {
      final property = await _propertyService.getPropertyById(widget.tenant.propertyId);
      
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
    final formatCurrency = NumberFormat('#,##0', 'fr_FR');
    final formatDate = DateFormat('dd/MM/yyyy', 'fr_FR');
    
    // Déterminer le statut du contrat
    final now = DateTime.now();
    final isActive = widget.tenant.leaseStartDate.isBefore(now) && widget.tenant.leaseEndDate.isAfter(now);
    final isExpired = widget.tenant.leaseEndDate.isBefore(now);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Détails du contrat'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: _editContract,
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
                  // En-tête du contrat
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Contrat de location',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: isActive 
                                      ? Colors.green.withValues(alpha: 0.2) 
                                      : isExpired 
                                          ? Colors.red.withValues(alpha: 0.2) 
                                          : Colors.orange.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(20),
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
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 30,
                                backgroundColor: Colors.blue[100],
                                child: Text(
                                  widget.tenant.name.substring(0, 1).toUpperCase(),
                                  style: const TextStyle(
                                    color: Colors.blue,
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      widget.tenant.name,
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      _property?.name ?? 'Propriété inconnue',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  
                  // Informations du locataire
                  _buildSectionTitle('Informations du locataire'),
                  const SizedBox(height: 12),
                  _buildInfoCard([
                    _buildInfoRow('Nom', widget.tenant.name),
                    _buildInfoRow('Email', widget.tenant.email),
                    _buildInfoRow('Téléphone', widget.tenant.phone),
                  ]),
                  const SizedBox(height: 20),
                  
                  // Détails du contrat
                  _buildSectionTitle('Détails du contrat'),
                  const SizedBox(height: 12),
                  _buildInfoCard([
                    _buildInfoRow('Loyer mensuel', '${formatCurrency.format(widget.tenant.monthlyRent)} FCFA'),
                    _buildInfoRow('Date de début', formatDate.format(widget.tenant.leaseStartDate)),
                    _buildInfoRow('Date de fin', formatDate.format(widget.tenant.leaseEndDate)),
                    _buildInfoRow('Durée', _calculateDuration(widget.tenant.leaseStartDate, widget.tenant.leaseEndDate)),
                  ]),
                  const SizedBox(height: 20),
                  
                  // Propriété
                  _buildSectionTitle('Propriété'),
                  const SizedBox(height: 12),
                  if (_property != null)
                    _buildPropertyCard(_property!, formatCurrency)
                  else
                    const Card(
                      child: Padding(
                        padding: EdgeInsets.all(16.0),
                        child: Text(
                          'Propriété non trouvée',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ),
                    ),
                  const SizedBox(height: 32),
                  
                  // Actions
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _generateContractDocument,
                          icon: const Icon(Icons.picture_as_pdf),
                          label: const Text('Générer PDF'),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _sendContract,
                          icon: const Icon(Icons.send),
                          label: const Text('Envoyer'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildInfoCard(List<Widget> children) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: children,
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPropertyCard(Property property, NumberFormat formatCurrency) {
    final imageUrl = property.imageUrl.isNotEmpty 
        ? property.imageUrl 
        : _propertyService.getPropertyImageUrl(property.name);
        
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (imageUrl.isNotEmpty)
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
              child: Image.network(
                imageUrl,
                height: 150,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  property.name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  property.description,
                  style: const TextStyle(
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  property.location,
                  style: const TextStyle(
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${formatCurrency.format(property.price)} FCFA',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: property.isAvailable 
                            ? Colors.green.withValues(alpha: 0.2) 
                            : Colors.red.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        property.isAvailable ? 'Disponible' : 'Occupée',
                        style: TextStyle(
                          color: property.isAvailable ? Colors.green : Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _calculateDuration(DateTime start, DateTime end) {
    final difference = end.difference(start);
    final days = difference.inDays;
    final years = (days / 365).floor();
    final remainingDays = days % 365;
    final months = (remainingDays / 30).floor();
    
    String result = '';
    if (years > 0) {
      result += '$years an${years > 1 ? 's' : ''} ';
    }
    if (months > 0) {
      result += '$months mois';
    }
    
    return result.trim().isEmpty ? '0 mois' : result;
  }

  void _editContract() {
    // À implémenter - édition de contrat
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Fonction d\'édition à implémenter')),
    );
  }

  void _generateContractDocument() {
    // À implémenter - génération de document PDF
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Génération du contrat PDF à implémenter')),
    );
  }

  void _sendContract() {
    // À implémenter - envoi du contrat
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Envoi du contrat à implémenter')),
    );
  }
}