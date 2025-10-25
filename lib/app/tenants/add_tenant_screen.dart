import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:fluttertelegram/app/services/tenant_service.dart';
import 'package:fluttertelegram/app/models/property.dart';
import 'package:fluttertelegram/app/services/property_service.dart';

class AddTenantScreen extends StatefulWidget {
  final String? propertyId; // ID de la propriété si ajout depuis une propriété spécifique

  const AddTenantScreen({super.key, this.propertyId});

  @override
  State<AddTenantScreen> createState() => _AddTenantScreenState();
}

class _AddTenantScreenState extends State<AddTenantScreen> {
  final TenantService _tenantService = TenantService();
  final PropertyService _propertyService = PropertyService();
  final SupabaseClient _supabase = Supabase.instance.client;
  
  final _formKey = GlobalKey<FormState>();
  
  // Controllers
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _monthlyRentController = TextEditingController();
  final TextEditingController _leaseStartDateController = TextEditingController();
  final TextEditingController _leaseEndDateController = TextEditingController();
  
  // Variables
  List<Property> _properties = [];
  String? _selectedPropertyId;
  DateTime? _leaseStartDate;
  DateTime? _leaseEndDate;
  bool _isLoading = false;
  bool _isPropertiesLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProperties();
    _selectedPropertyId = widget.propertyId;
    
    // Définir des dates par défaut
    _leaseStartDate = DateTime.now();
    _leaseEndDate = DateTime.now().add(const Duration(days: 365)); // 1 an par défaut
    
    // Mettre à jour les contrôleurs de texte
    _leaseStartDateController.text = _formatDate(_leaseStartDate!);
    _leaseEndDateController.text = _formatDate(_leaseEndDate!);
  }

  Future<void> _loadProperties() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return;

      final properties = await _propertyService.getPropertiesByOwner(user.id);
      
      setState(() {
        _properties = properties;
        _isPropertiesLoading = false;
        
        // Si une propriété spécifique est donnée et existe dans la liste
        if (widget.propertyId != null) {
          final propertyExists = properties.any((p) => p.id == widget.propertyId);
          if (propertyExists) {
            _selectedPropertyId = widget.propertyId;
          }
        }
        
        // Si aucune propriété n'est sélectionnée et qu'il y a des propriétés disponibles
        if (_selectedPropertyId == null && properties.isNotEmpty) {
          _selectedPropertyId = properties.first.id;
        }
      });
    } catch (e) {
      setState(() {
        _isPropertiesLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur lors du chargement des propriétés: $e')),
        );
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _monthlyRentController.dispose();
    _leaseStartDateController.dispose();
    _leaseEndDateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ajouter un locataire'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildNameField(),
              const SizedBox(height: 16),
              _buildEmailField(),
              const SizedBox(height: 16),
              _buildPhoneField(),
              const SizedBox(height: 16),
              _buildPropertySelector(),
              const SizedBox(height: 16),
              _buildMonthlyRentField(),
              const SizedBox(height: 16),
              _buildLeaseDateFields(),
              const SizedBox(height: 24),
              _buildSubmitButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNameField() {
    return TextFormField(
      controller: _nameController,
      decoration: const InputDecoration(
        labelText: 'Nom complet',
        border: OutlineInputBorder(),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Veuillez entrer le nom du locataire';
        }
        return null;
      },
    );
  }

  Widget _buildEmailField() {
    return TextFormField(
      controller: _emailController,
      decoration: const InputDecoration(
        labelText: 'Email',
        border: OutlineInputBorder(),
      ),
      keyboardType: TextInputType.emailAddress,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Veuillez entrer l\'email du locataire';
        }
        // Vérification basique de l'email
        if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
          return 'Veuillez entrer un email valide';
        }
        return null;
      },
    );
  }

  Widget _buildPhoneField() {
    return TextFormField(
      controller: _phoneController,
      decoration: const InputDecoration(
        labelText: 'Téléphone',
        border: OutlineInputBorder(),
      ),
      keyboardType: TextInputType.phone,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Veuillez entrer le numéro de téléphone';
        }
        return null;
      },
    );
  }

  Widget _buildPropertySelector() {
    if (_isPropertiesLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_properties.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Propriété',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  const Text('Aucune propriété disponible'),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: () {
                      // TODO: Naviguer vers l'écran d'ajout de propriété
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Fonctionnalité à implémenter')),
                      );
                    },
                    child: const Text('Ajouter une propriété'),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Propriété',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          initialValue: _selectedPropertyId,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
          ),
          items: _properties.map((property) {
            return DropdownMenuItem(
              value: property.id,
              child: Text(property.name),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              _selectedPropertyId = value;
            });
          },
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Veuillez sélectionner une propriété';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildMonthlyRentField() {
    return TextFormField(
      controller: _monthlyRentController,
      keyboardType: TextInputType.number,
      decoration: const InputDecoration(
        labelText: 'Loyer mensuel (FCFA)',
        border: OutlineInputBorder(),
        prefixText: 'FCFA ',
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Veuillez entrer le loyer mensuel';
        }
        if (double.tryParse(value) == null) {
          return 'Veuillez entrer un montant valide';
        }
        return null;
      },
    );
  }

  Widget _buildLeaseDateFields() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Durée du bail',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _leaseStartDateController,
                decoration: const InputDecoration(
                  labelText: 'Date de début',
                  border: OutlineInputBorder(),
                  suffixIcon: Icon(Icons.calendar_today),
                ),
                readOnly: true,
                onTap: _selectStartDate,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Veuillez sélectionner la date de début';
                  }
                  return null;
                },
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: TextFormField(
                controller: _leaseEndDateController,
                decoration: const InputDecoration(
                  labelText: 'Date de fin',
                  border: OutlineInputBorder(),
                  suffixIcon: Icon(Icons.calendar_today),
                ),
                readOnly: true,
                onTap: _selectEndDate,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Veuillez sélectionner la date de fin';
                  }
                  return null;
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _submitForm,
        child: _isLoading
            ? const CircularProgressIndicator()
            : const Text('Ajouter le locataire'),
      ),
    );
  }

  Future<void> _selectStartDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _leaseStartDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    
    if (picked != null && mounted) {
      setState(() {
        _leaseStartDate = picked;
        _leaseStartDateController.text = _formatDate(picked);
      });
    }
  }

  Future<void> _selectEndDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _leaseEndDate ?? DateTime.now().add(const Duration(days: 365)),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    
    if (picked != null && mounted) {
      setState(() {
        _leaseEndDate = picked;
        _leaseEndDateController.text = _formatDate(picked);
      });
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedPropertyId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez sélectionner une propriété')),
      );
      return;
    }

    if (_leaseStartDate == null || _leaseEndDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez sélectionner les dates de bail')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final user = _supabase.auth.currentUser;
      if (user == null) {
        throw Exception('Utilisateur non connecté');
      }

      final tenant = await _tenantService.createTenant(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        propertyId: _selectedPropertyId!,
        ownerId: user.id,
        leaseStartDate: _leaseStartDate!,
        leaseEndDate: _leaseEndDate!,
        monthlyRent: double.parse(_monthlyRentController.text),
      );

      if (!mounted) return;
      
      // Retourner à l'écran précédent avec un message de succès
      Navigator.pop(context, tenant);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Locataire ajouté avec succès')),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e')),
        );
      }
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }
}