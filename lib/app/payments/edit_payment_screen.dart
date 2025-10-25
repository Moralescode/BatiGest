import 'package:flutter/material.dart';
import 'package:fluttertelegram/app/models/payment.dart';
import 'package:fluttertelegram/app/services/payment_service.dart';
import 'package:fluttertelegram/app/widgets/mobile_operator_logo.dart';
import 'package:fluttertelegram/app/utils/app_utils.dart';
import 'package:intl/intl.dart';

class EditPaymentScreen extends StatefulWidget {
  final Payment payment;

  const EditPaymentScreen({super.key, required this.payment});

  @override
  State<EditPaymentScreen> createState() => _EditPaymentScreenState();
}

class _EditPaymentScreenState extends State<EditPaymentScreen> {
  final PaymentService _paymentService = PaymentService();
  final _formKey = GlobalKey<FormState>();
  
  // Controllers
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _transactionIdController = TextEditingController();
  final TextEditingController _mobileNumberController = TextEditingController();
  
  // Variables
  late String _selectedPaymentMethod;
  String? _selectedMobileOperator;
  late String _selectedStatus;
  late DateTime _paymentDate;
  bool _isLoading = false;
  
  // Listes des options
  final List<Map<String, String>> _paymentMethods = [
    {'value': 'cash', 'label': 'Espèces'},
    {'value': 'bank_transfer', 'label': 'Virement bancaire'},
    {'value': 'check', 'label': 'Chèque'},
    {'value': 'mobile_money', 'label': 'Mobile Money'},
  ];
  
  final List<Map<String, String>> _mobileOperators = [
    {'value': 'orange_money', 'label': 'Orange Money', 'prefix': '+225'},
    {'value': 'mtn_money', 'label': 'MTN Money', 'prefix': '+225'},
    {'value': 'wave', 'label': 'Wave', 'prefix': '+225'},
    {'value': 'moov_money', 'label': 'Moov Money', 'prefix': '+225'},
  ];

  @override
  void initState() {
    super.initState();
    _initializeFields();
  }

  void _initializeFields() {
    _amountController.text = widget.payment.amount.toString();
    _transactionIdController.text = widget.payment.transactionId ?? '';
    _mobileNumberController.text = widget.payment.mobileNumber ?? '';
    _selectedPaymentMethod = widget.payment.paymentMethod;
    _selectedMobileOperator = widget.payment.mobileOperator;
    _selectedStatus = widget.payment.status;
    _paymentDate = widget.payment.paymentDate;
  }

  @override
  void dispose() {
    _amountController.dispose();
    _transactionIdController.dispose();
    _mobileNumberController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Modifier un paiement'),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildAmountField(),
              const SizedBox(height: 16),
              _buildPaymentMethodSelector(),
              const SizedBox(height: 16),
              if (_selectedPaymentMethod == 'mobile_money') ...[
                _buildMobileOperatorSelector(),
                const SizedBox(height: 16),
                _buildMobileNumberField(),
                const SizedBox(height: 16),
                _buildTransactionIdField(),
              ] else if (_selectedPaymentMethod != 'cash') ...[
                _buildTransactionIdField(),
                const SizedBox(height: 16),
              ],
              _buildPaymentDateSelector(),
              const SizedBox(height: 16),
              _buildStatusSelector(),
              const SizedBox(height: 32),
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
      decoration: const InputDecoration(
        labelText: 'Montant (FCFA)',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.attach_money),
      ),
      keyboardType: TextInputType.number,
      validator: AppUtils.validateAmount,
    );
  }

  Widget _buildPaymentMethodSelector() {
    return DropdownButtonFormField<String>(
      initialValue: _selectedPaymentMethod,
      decoration: const InputDecoration(
        labelText: 'Moyen de paiement',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.payment),
      ),
      items: _paymentMethods.map((method) {
        return DropdownMenuItem(
          value: method['value']!,
          child: Text(method['label']!),
        );
      }).toList(),
      onChanged: (value) {
        if (value != null) {
          setState(() {
            _selectedPaymentMethod = value;
            if (value != 'mobile_money') {
              _selectedMobileOperator = null;
            }
          });
        }
      },
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Veuillez sélectionner un moyen de paiement';
        }
        return null;
      },
    );
  }

  Widget _buildMobileOperatorSelector() {
    return DropdownButtonFormField<String>(
      initialValue: _selectedMobileOperator,
      decoration: const InputDecoration(
        labelText: 'Opérateur mobile',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.phone_android),
      ),
      items: _mobileOperators.map((operator) {
        return DropdownMenuItem(
          value: operator['value'],
          child: Row(
            children: [
              MobileOperatorLogo(operatorId: operator['value']!),
              const SizedBox(width: 12),
              Text(operator['label']!),
            ],
          ),
        );
      }).toList(),
      onChanged: (value) {
        setState(() {
          _selectedMobileOperator = value;
          
          // Mettre à jour le préfixe du numéro de téléphone
          if (value != null) {
            final operator = _mobileOperators.firstWhere((op) => op['value'] == value);
            final prefix = operator['prefix'] ?? '+225';
            if (_mobileNumberController.text.isEmpty || 
                !_mobileNumberController.text.startsWith(prefix)) {
              _mobileNumberController.text = prefix;
            }
          }
        });
      },
      validator: (value) {
        if (_selectedPaymentMethod == 'mobile_money' && (value == null || value.isEmpty)) {
          return 'Veuillez sélectionner un opérateur mobile';
        }
        return null;
      },
    );
  }

  Widget _buildMobileNumberField() {
    return TextFormField(
      controller: _mobileNumberController,
      decoration: const InputDecoration(
        labelText: 'Numéro de téléphone',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.phone),
      ),
      keyboardType: TextInputType.phone,
      validator: (value) {
        if (_selectedPaymentMethod == 'mobile_money') {
          return AppUtils.validatePhoneNumber(value);
        }
        return null;
      },
    );
  }

  Widget _buildTransactionIdField() {
    return TextFormField(
      controller: _transactionIdController,
      decoration: const InputDecoration(
        labelText: 'ID de transaction',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.confirmation_number),
      ),
    );
  }

  Widget _buildPaymentDateSelector() {
    final formatDate = DateFormat('dd/MM/yyyy', 'fr_FR');
    
    return InkWell(
      onTap: _selectPaymentDate,
      child: InputDecorator(
        decoration: const InputDecoration(
          labelText: 'Date de paiement',
          border: OutlineInputBorder(),
          prefixIcon: Icon(Icons.calendar_today),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(formatDate.format(_paymentDate)),
            const Icon(Icons.arrow_drop_down),
          ],
        ),
      ),
    );
  }

  Future<void> _selectPaymentDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _paymentDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      locale: const Locale('fr', 'FR'),
    );
    
    if (picked != null && picked != _paymentDate) {
      setState(() {
        _paymentDate = picked;
      });
    }
  }

  Widget _buildStatusSelector() {
    final List<Map<String, dynamic>> statusOptions = [
      {
        'value': 'paid',
        'label': 'Payé',
        'color': Colors.green,
      },
      {
        'value': 'pending',
        'label': 'En attente',
        'color': Colors.orange,
      },
      {
        'value': 'overdue',
        'label': 'En retard',
        'color': Colors.red,
      },
    ];
    
    return DropdownButtonFormField<String>(
      initialValue: _selectedStatus,
      decoration: const InputDecoration(
        labelText: 'Statut',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.info),
      ),
      items: statusOptions.map<DropdownMenuItem<String>>((status) {
        return DropdownMenuItem<String>(
          value: status['value'],
          child: Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: status['color'],
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(status['label']),
            ],
          ),
        );
      }).toList(),
      onChanged: (value) {
        if (value != null) {
          setState(() {
            _selectedStatus = value;
          });
        }
      },
    );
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
            : const Text('Enregistrer les modifications'),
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
      // Validation spécifique au paiement mobile
      if (_selectedPaymentMethod == 'mobile_money') {
        if (_selectedMobileOperator == null) {
          throw Exception('Veuillez sélectionner un opérateur mobile');
        }

        // Validation du numéro de téléphone
        final phoneNumberValidation = AppUtils.validatePhoneNumber(_mobileNumberController.text);
        if (phoneNumberValidation != null) {
          throw Exception('Numéro de téléphone invalide: $phoneNumberValidation');
        }
      }

      // Mise à jour du paiement
      final updatedPayment = await _paymentService.updatePayment(
        paymentId: widget.payment.id,
        amount: double.parse(_amountController.text),
        paymentDate: _paymentDate,
        paymentMethod: _selectedPaymentMethod,
        status: _selectedStatus,
        transactionId: _transactionIdController.text.isNotEmpty ? _transactionIdController.text : null,
        mobileOperator: _selectedMobileOperator,
      );

      if (!mounted) return;
      
      Navigator.pop(context, updatedPayment);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Paiement mis à jour avec succès')),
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