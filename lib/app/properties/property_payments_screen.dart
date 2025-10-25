import 'package:flutter/material.dart';
import 'package:fluttertelegram/app/models/property.dart';
import 'package:fluttertelegram/app/models/payment.dart';
import 'package:fluttertelegram/app/models/tenant.dart';
import 'package:fluttertelegram/app/services/payment_service.dart';
import 'package:fluttertelegram/app/services/tenant_service.dart';
import 'package:fluttertelegram/app/payments/payment_detail_screen.dart';
import 'package:fluttertelegram/app/widgets/mobile_operator_logo.dart';

class PropertyPaymentsScreen extends StatefulWidget {
  final Property property;

  const PropertyPaymentsScreen({super.key, required this.property});

  @override
  State<PropertyPaymentsScreen> createState() => _PropertyPaymentsScreenState();
}

class _PropertyPaymentsScreenState extends State<PropertyPaymentsScreen> {
  final PaymentService _paymentService = PaymentService();
  final TenantService _tenantService = TenantService();
  
  List<Payment> _payments = [];
  List<Tenant> _tenants = [];
  Map<String, Tenant> _tenantMap = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPropertyPayments();
  }

  Future<void> _loadPropertyPayments() async {
    try {
      // Charger les paiements de la propriété
      final payments = await _paymentService.getAllPayments();
      final propertyPayments = payments.where((p) => p.propertyId == widget.property.id).toList();
      
      // Charger les locataires de la propriété
      final tenants = await _tenantService.getTenantsByProperty(widget.property.id);
      
      // Créer une map pour accéder facilement aux locataires
      final tenantMap = {for (var tenant in tenants) tenant.id: tenant};
      
      setState(() {
        _payments = propertyPayments;
        _tenants = tenants;
        _tenantMap = tenantMap;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur lors du chargement des paiements: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Paiements - ${widget.property.name}'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _payments.isEmpty
              ? const Center(
                  child: Text(
                    'Aucun paiement enregistré pour cette propriété',
                    style: TextStyle(fontSize: 16),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadPropertyPayments,
                  child: ListView.builder(
                    itemCount: _payments.length,
                    itemBuilder: (context, index) {
                      final payment = _payments[index];
                      final tenant = _tenantMap[payment.tenantId];
                      return _buildPaymentCard(payment, tenant);
                    },
                  ),
                ),
    );
  }

  Widget _buildPaymentCard(Payment payment, Tenant? tenant) {
    Color statusColor;
    IconData statusIcon;
    
    switch (payment.status) {
      case 'paid':
        statusColor = Colors.green;
        statusIcon = Icons.check_circle;
        break;
      case 'pending':
        statusColor = Colors.orange;
        statusIcon = Icons.schedule;
        break;
      case 'overdue':
        statusColor = Colors.red;
        statusIcon = Icons.error;
        break;
      default:
        statusColor = Colors.grey;
        statusIcon = Icons.help;
    }

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: InkWell(
        onTap: () => _viewPaymentDetails(payment),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${payment.amount.toStringAsFixed(0)} FCFA',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Row(
                    children: [
                      Icon(statusIcon, color: statusColor),
                      const SizedBox(width: 8),
                      Text(
                        _getStatusText(payment.status),
                        style: TextStyle(
                          color: statusColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (tenant != null)
                Row(
                  children: [
                    const Icon(Icons.person, size: 16, color: Colors.grey),
                    const SizedBox(width: 8),
                    Text(
                      tenant.name,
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
                  const Icon(Icons.calendar_today, size: 16, color: Colors.grey),
                  const SizedBox(width: 8),
                  Text(
                    '${payment.paymentDate.day}/${payment.paymentDate.month}/${payment.paymentDate.year}',
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(width: 16),
                  const Icon(Icons.payment, size: 16, color: Colors.grey),
                  const SizedBox(width: 8),
                  if (payment.paymentMethod == 'Mobile Money' && payment.mobileOperator != null)
                    Row(
                      children: [
                        MobileOperatorLogo(operatorId: payment.mobileOperator!),
                        const SizedBox(width: 4),
                        Text(
                          payment.paymentMethod,
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    )
                  else
                    Text(
                      payment.paymentMethod,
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
                    'ID:',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(payment.id),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _viewPaymentDetails(Payment payment) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PaymentDetailScreen(payment: payment),
      ),
    );
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'paid':
        return 'Payé';
      case 'pending':
        return 'En attente';
      case 'overdue':
        return 'En retard';
      default:
        return status;
    }
  }
}