import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:fluttertelegram/app/models/property.dart';
import 'package:fluttertelegram/app/services/property_service.dart';
import 'package:fluttertelegram/app/services/tenant_service.dart';
import 'package:intl/intl.dart';

class AddContractScreen extends StatefulWidget {
  const AddContractScreen({super.key});

  @override
  State<AddContractScreen> createState() => _AddContractScreenState();
}

class _AddContractScreenState extends State<AddContractScreen> {
  final SupabaseClient _supabase = Supabase.instance.client;
  final PropertyService _propertyService = PropertyService();
  final TenantService _tenantService = TenantService();
  final _formKey = GlobalKey<FormState>();
  
  // Controllers
  final TextEditingController _tenantNameController = TextEditingController();
  final TextEditingController _tenantEmailController = TextEditingController();
  final TextEditingController _tenantPhoneController = TextEditingController();
  final TextEditingController _monthlyRentController = TextEditingController();
  
  // Variables
  List<Property> _properties = [];
  String? _selectedPropertyId;
  DateTime _leaseStartDate = DateTime.now();
  DateTime _leaseEndDate = DateTime.now().add(const Duration(days: 365));
  bool _isLoading = false;
  bool _propertiesLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProperties();
  }

  Future<void> _loadProperties() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return;

      final properties = await _propertyService.getPropertiesByOwner(user.id);
      
      setState(() {
        _properties = properties;
        _propertiesLoading = false;
      });
    } catch (e) {
      setState(() {
        _propertiesLoading = false;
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
    _tenantNameController.dispose();
    _tenantEmailController.dispose();
    _tenantPhoneController.dispose();
    _monthlyRentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nouveau contrat'),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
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
              _buildNameField(),
              const SizedBox(height: 16),
              _buildEmailField(),
              const SizedBox(height: 16),
              _buildPhoneField(),
              const SizedBox(height: 24),
              const Text(
                'Propriété',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              _buildPropertySelector(),
              const SizedBox(height: 24),
              const Text(
                'Détails du contrat',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              _buildMonthlyRentField(),
              const SizedBox(height: 16),
              _buildLeasePeriodSelector(),
              const SizedBox(height: 32),
              _buildSubmitButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNameField() {
    return TextFormField(
      controller: _tenantNameController,
      decoration: const InputDecoration(
        labelText: 'Nom du locataire',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.person),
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
      controller: _tenantEmailController,
      decoration: const InputDecoration(
        labelText: 'Email',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.email),
      ),
      keyboardType: TextInputType.emailAddress,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Veuillez entrer l\'email du locataire';
        }
        if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
          return 'Veuillez entrer un email valide';
        }
        return null;
      },
    );
  }

  Widget _buildPhoneField() {
    return TextFormField(
      controller: _tenantPhoneController,
      decoration: const InputDecoration(
        labelText: 'Téléphone',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.phone),
      ),
      keyboardType: TextInputType.phone,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Veuillez entrer le téléphone du locataire';
        }
        // Validation basique pour les numéros ivoiriens
        if (!RegExp(r'^(\+225|0)[1-9][0-9]{7}$').hasMatch(value)) {
          return 'Veuillez entrer un numéro ivoirien valide';
        }
        return null;
      },
    );
  }

  Widget _buildPropertySelector() {
    if (_propertiesLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_properties.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Text(
            'Aucune propriété disponible. Veuillez d\'abord ajouter une propriété.',
            style: TextStyle(color: Colors.grey),
          ),
        ),
      );
    }

    return DropdownButtonFormField<String>(
      initialValue: _selectedPropertyId,
      decoration: const InputDecoration(
        labelText: 'Sélectionner une propriété',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.home),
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
    );
  }

  Widget _buildMonthlyRentField() {
    return TextFormField(
      controller: _monthlyRentController,
      decoration: const InputDecoration(
        labelText: 'Loyer mensuel (FCFA)',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.attach_money),
      ),
      keyboardType: TextInputType.number,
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

  Widget _buildLeasePeriodSelector() {
    final formatDate = DateFormat('dd/MM/yyyy', 'fr_FR');
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Période de location',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: ListTile(
                title: const Text('Début'),
                subtitle: Text(formatDate.format(_leaseStartDate)),
                trailing: const Icon(Icons.calendar_today),
                onTap: () => _selectStartDate(context),
              ),
            ),
            Expanded(
              child: ListTile(
                title: const Text('Fin'),
                subtitle: Text(formatDate.format(_leaseEndDate)),
                trailing: const Icon(Icons.calendar_today),
                onTap: () => _selectEndDate(context),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _selectStartDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _leaseStartDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      locale: const Locale('fr', 'FR'),
    );
    
    if (picked != null && picked != _leaseStartDate) {
      setState(() {
        _leaseStartDate = picked;
        
        // S'assurer que la date de fin est après la date de début
        if (_leaseEndDate.isBefore(_leaseStartDate)) {
          _leaseEndDate = _leaseStartDate.add(const Duration(days: 365));
        }
      });
    }
  }

  Future<void> _selectEndDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _leaseEndDate,
      firstDate: _leaseStartDate.add(const Duration(days: 1)),
      lastDate: DateTime(2030),
      locale: const Locale('fr', 'FR'),
    );
    
    if (picked != null && picked != _leaseEndDate) {
      setState(() {
        _leaseEndDate = picked;
      });
    }
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _submitForm,
        child: _isLoading
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : const Text('Créer le contrat'),
      ),
    );
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final user = _supabase.auth.currentUser;
      if (user == null) {
        throw Exception('Utilisateur non authentifié');
      }

      // Créer le locataire avec le contrat
      final tenant = await _tenantService.createTenant(
        name: _tenantNameController.text,
        email: _tenantEmailController.text,
        phone: _tenantPhoneController.text,
        propertyId: _selectedPropertyId!,
        ownerId: user.id,
        leaseStartDate: _leaseStartDate,
        leaseEndDate: _leaseEndDate,
        monthlyRent: double.parse(_monthlyRentController.text),
      );

      if (!mounted) return;
      
      // Retourner à l'écran précédent avec le locataire créé
      Navigator.pop(context, tenant);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Contrat créé avec succès')),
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