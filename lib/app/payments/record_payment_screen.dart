import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:fluttertelegram/app/models/tenant.dart';
import 'package:fluttertelegram/app/models/property.dart';
import 'package:fluttertelegram/app/services/payment_service.dart';
import 'package:fluttertelegram/app/services/mobile_payment_service.dart';
import 'package:fluttertelegram/app/services/tenant_service.dart';
import 'package:fluttertelegram/app/services/property_service.dart';

class RecordPaymentScreen extends StatefulWidget {
  const RecordPaymentScreen({super.key});

  @override
  State<RecordPaymentScreen> createState() => _RecordPaymentScreenState();
}

class _RecordPaymentScreenState extends State<RecordPaymentScreen> {
  final PaymentService _paymentService = PaymentService();
  final TenantService _tenantService = TenantService();
  final PropertyService _propertyService = PropertyService();
  final SupabaseClient _supabase = Supabase.instance.client;
  
  final _formKey = GlobalKey<FormState>();
  
  // Controllers
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _paymentDateController = TextEditingController();
  final TextEditingController _phoneNumberController = TextEditingController();
  
  // Variables
  DateTime? _paymentDate;
  String _paymentMethod = 'Espèces';
  String? _selectedTenantId;
  String? _selectedPropertyId;
  String? _selectedMobileOperator;
  bool _isLoading = false;
  bool _isProcessingPayment = false;

  List<Tenant> _tenants = [];
  List<Property> _properties = [];

  final List<String> _paymentMethods = [
    'Espèces',
    'Virement bancaire',
    'Chèque',
    'Mobile Money',
    'Carte bancaire',
  ];

  final List<Map<String, String>> _statuses = [
    {'value': 'paid', 'label': 'Payé'},
    {'value': 'pending', 'label': 'En attente'},
    {'value': 'overdue', 'label': 'En retard'},
  ];

  @override
  void initState() {
    super.initState();
    _loadTenantsAndProperties();
    _paymentDate = DateTime.now();
    _paymentDateController.text = _formatDate(_paymentDate!);
  }

  Future<void> _loadTenantsAndProperties() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return;

      // Charger les locataires et propriétés en parallèle
      final tenantsFuture = _tenantService.getTenantsByOwner(user.id);
      final propertiesFuture = _propertyService.getPropertiesByOwner(user.id);

      final results = await Future.wait([tenantsFuture, propertiesFuture]);

      setState(() {
        _tenants = results[0] as List<Tenant>;
        _properties = results[1] as List<Property>;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur lors du chargement des données: $e')),
        );
      }
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _paymentDateController.dispose();
    _phoneNumberController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Enregistrer un paiement'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildAmountField(),
              const SizedBox(height: 16),
              _buildPaymentDateField(),
              const SizedBox(height: 16),
              _buildTenantSelector(),
              const SizedBox(height: 16),
              _buildPropertySelector(),
              const SizedBox(height: 16),
              _buildPaymentMethodSelector(),
              const SizedBox(height: 16),
              if (_paymentMethod == 'Mobile Money') ...[
                _buildMobileOperatorSelector(),
                const SizedBox(height: 16),
                _buildPhoneNumberField(),
                const SizedBox(height: 16),
              ],
              _buildStatusSelector(),
              const SizedBox(height: 24),
              _buildSubmitButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAmountField() {
    return TextFormField(
      controller: _amountController,
      keyboardType: TextInputType.number,
      decoration: const InputDecoration(
        labelText: 'Montant (FCFA)',
        border: OutlineInputBorder(),
        prefixText: 'FCFA ',
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Veuillez entrer le montant';
        }
        if (double.tryParse(value) == null) {
          return 'Veuillez entrer un montant valide';
        }
        final amount = double.parse(value);
        if (amount <= 0) {
          return 'Le montant doit être supérieur à zéro';
        }
        return null;
      },
    );
  }

  Widget _buildPaymentDateField() {
    return TextFormField(
      controller: _paymentDateController,
      decoration: const InputDecoration(
        labelText: 'Date de paiement',
        border: OutlineInputBorder(),
        suffixIcon: Icon(Icons.calendar_today),
      ),
      readOnly: true,
      onTap: _selectPaymentDate,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Veuillez sélectionner la date de paiement';
        }
        return null;
      },
    );
  }

  Widget _buildTenantSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Locataire',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          initialValue: _selectedTenantId,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            hintText: 'Sélectionner un locataire',
          ),
          items: _tenants.map<DropdownMenuItem<String>>((tenant) {
            return DropdownMenuItem<String>(
              value: tenant.id,
              child: Text(tenant.name),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              _selectedTenantId = value;
              
              // Sélectionner automatiquement la propriété associée au locataire
              if (value != null) {
                final selectedTenant = _tenants.firstWhere((t) => t.id == value);
                _selectedPropertyId = selectedTenant.propertyId;
              }
            });
          },
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Veuillez sélectionner un locataire';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildPropertySelector() {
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
            hintText: 'Sélectionner une propriété',
          ),
          items: _properties.map<DropdownMenuItem<String>>((property) {
            return DropdownMenuItem<String>(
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

  Widget _buildPaymentMethodSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Mode de paiement',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          initialValue: _paymentMethod,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
          ),
          items: _paymentMethods.map((method) {
            return DropdownMenuItem(
              value: method,
              child: Text(method),
            );
          }).toList(),
          onChanged: (value) {
            if (value != null) {
              setState(() {
                _paymentMethod = value;
                if (value != 'Mobile Money') {
                  _selectedMobileOperator = null;
                  _phoneNumberController.clear();
                }
              });
            }
          },
        ),
      ],
    );
  }

  Widget _buildMobileOperatorSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Opérateur Mobile',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          initialValue: _selectedMobileOperator,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            hintText: 'Sélectionner un opérateur',
          ),
          items: MobilePaymentService.mobileOperators.map<DropdownMenuItem<String>>((operator) {
            return DropdownMenuItem<String>(
              value: operator['id']!,
              child: Row(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: Color(int.parse('0xFF${operator['color']!}')),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(operator['name']!),
                ],
              ),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              _selectedMobileOperator = value;
            });
          },
          validator: (value) {
            if (_paymentMethod == 'Mobile Money' && (value == null || value.isEmpty)) {
              return 'Veuillez sélectionner un opérateur';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildPhoneNumberField() {
    return TextFormField(
      controller: _phoneNumberController,
      keyboardType: TextInputType.phone,
      decoration: const InputDecoration(
        labelText: 'Numéro de téléphone',
        border: OutlineInputBorder(),
        hintText: 'Ex: 07 00 00 00 00',
      ),
      validator: (value) {
        if (_paymentMethod == 'Mobile Money' && (value == null || value.isEmpty)) {
          return 'Veuillez entrer le numéro de téléphone';
        }
        
        if (value != null && value.isNotEmpty) {
          if (!MobilePaymentService.isValidPhoneNumber(value)) {
            return 'Veuillez entrer un numéro de téléphone valide';
          }
        }
        
        return null;
      },
    );
  }

  Widget _buildStatusSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Statut',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          initialValue: 'paid', // Par défaut, un paiement enregistré est payé
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
          ),
          items: _statuses.map((status) {
            return DropdownMenuItem(
              value: status['value']!,
              child: Text(status['label']!),
            );
          }).toList(),
          onChanged: null, // Le statut est fixé à "payé" pour un paiement enregistré
        ),
      ],
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isLoading || _isProcessingPayment ? null : _submitForm,
        child: _isProcessingPayment
            ? const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(width: 16),
                  Text('Traitement du paiement...'),
                ],
              )
            : _isLoading
                ? const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(width: 16),
                      Text('Enregistrement...'),
                    ],
                  )
                : const Text('Enregistrer le paiement'),
      ),
    );
  }

  Future<void> _selectPaymentDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _paymentDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 30)), // Pas plus de 30 jours dans le futur
    );
    
    if (picked != null && mounted) {
      setState(() {
        _paymentDate = picked;
        _paymentDateController.text = _formatDate(picked);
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

    if (_paymentDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez sélectionner la date de paiement')),
      );
      return;
    }

    // Vérifier que le locataire et la propriété sont sélectionnés
    if (_selectedTenantId == null || _selectedPropertyId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez sélectionner un locataire et une propriété')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      String? transactionId;
      
      // Si c'est un paiement mobile, le traiter
      if (_paymentMethod == 'Mobile Money' && _selectedMobileOperator != null) {
        if (_phoneNumberController.text.isEmpty) {
          throw Exception('Veuillez entrer un numéro de téléphone pour le paiement mobile');
        }
        
        setState(() {
          _isProcessingPayment = true;
          _isLoading = false; // Désactiver le bouton d'enregistrement pendant le traitement
        });
        
        // Traiter le paiement mobile
        final result = await MobilePaymentService.processMobilePayment(
          operatorId: _selectedMobileOperator!,
          phoneNumber: _phoneNumberController.text,
          amount: double.parse(_amountController.text),
        );
        
        if (!result['success']) {
          throw Exception(result['message']);
        }
        
        transactionId = result['transactionId'];
        
        setState(() {
          _isProcessingPayment = false;
          _isLoading = true;
        });
      }

      // Créer le paiement
      final payment = await _paymentService.createPayment(
        tenantId: _selectedTenantId!,
        propertyId: _selectedPropertyId!,
        amount: double.parse(_amountController.text),
        paymentDate: _paymentDate!,
        paymentMethod: _paymentMethod,
        status: 'paid',
        transactionId: transactionId,
        mobileOperator: _selectedMobileOperator,
      );

      if (!mounted) return;
      
      // Retourner à l'écran précédent avec le paiement créé
      Navigator.pop(context, payment);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Paiement enregistré avec succès')),
      );
    } catch (e) {
      setState(() {
        _isProcessingPayment = false;
        _isLoading = false;
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e')),
        );
      }
    } finally {
      setState(() {
        _isLoading = false;
        _isProcessingPayment = false;
      });
    }
  }
}