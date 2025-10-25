import 'package:flutter/material.dart';
import 'package:fluttertelegram/app/models/payment.dart';
import 'package:fluttertelegram/app/models/tenant.dart';
import 'package:fluttertelegram/app/models/property.dart';
import 'package:fluttertelegram/app/services/tenant_service.dart';
import 'package:fluttertelegram/app/services/property_service.dart';
import 'package:fluttertelegram/app/widgets/payment_receipt.dart';
import 'package:fluttertelegram/app/payments/edit_payment_screen.dart';

class PaymentDetailScreen extends StatefulWidget {
  final Payment payment;

  const PaymentDetailScreen({super.key, required this.payment});

  @override
  State<PaymentDetailScreen> createState() => _PaymentDetailScreenState();
}

class _PaymentDetailScreenState extends State<PaymentDetailScreen> {
  final TenantService _tenantService = TenantService();
  final PropertyService _propertyService = PropertyService();
  
  Tenant? _tenant;
  Property? _property;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPaymentDetails();
  }

  Future<void> _loadPaymentDetails() async {
    try {
      // Charger les détails du locataire
      final tenant = await _tenantService.getTenantById(widget.payment.tenantId);
      
      // Charger les détails de la propriété
      final property = await _propertyService.getPropertyById(widget.payment.propertyId);
      
      setState(() {
        _tenant = tenant;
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
        title: const Text('Détails du paiement'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: _editPayment,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Column(
                children: [
                  if (_tenant != null && _property != null)
                    PaymentReceipt(
                      payment: widget.payment,
                      tenant: _tenant!,
                      property: _property!,
                    ),
                  const SizedBox(height: 16),
                  _buildActionButtons(),
                ],
              ),
            ),
    );
  }

  Widget _buildActionButtons() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        children: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _downloadReceipt,
              icon: const Icon(Icons.download),
              label: const Text('Télécharger le reçu'),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _shareReceipt,
              icon: const Icon(Icons.share),
              label: const Text('Partager le reçu'),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _editPayment() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditPaymentScreen(payment: widget.payment),
      ),
    );
    
    if (result != null) {
      // Rafraîchir les données du paiement
      setState(() {
        _isLoading = true;
      });
      _loadPaymentDetails();
    }
  }

  Future<void> _downloadReceipt() async {
    // Dans une vraie application, cela téléchargerait le reçu PDF
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Fonction de téléchargement à implémenter')),
      );
    }
  }

  Future<void> _shareReceipt() async {
    // Dans une vraie application, cela permettrait de partager le reçu
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Fonction de partage à implémenter')),
      );
    }
  }
}