import 'package:flutter/material.dart';
import 'package:fluttertelegram/app/models/payment.dart';
import 'package:fluttertelegram/app/models/tenant.dart';
import 'package:fluttertelegram/app/models/property.dart';
import 'package:intl/intl.dart';

class PaymentReceipt extends StatelessWidget {
  final Payment payment;
  final Tenant tenant;
  final Property property;

  const PaymentReceipt({
    super.key,
    required this.payment,
    required this.tenant,
    required this.property,
  });

  @override
  Widget build(BuildContext context) {
    final formatCurrency = NumberFormat('#,##0.00', 'fr_FR');
    final formatDate = DateFormat('dd/MM/yyyy', 'fr_FR');

    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // En-tête du reçu
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'REÇU DE PAIEMENT',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '#${payment.id.substring(0, 8)}',
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: const BoxDecoration(
                    color: Colors.blue,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.receipt,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            
            // Informations sur le paiement
            _buildSectionTitle('DÉTAILS DU PAIEMENT'),
            const SizedBox(height: 12),
            _buildInfoRow('Date', formatDate.format(payment.paymentDate)),
            _buildInfoRow('Montant', '${formatCurrency.format(payment.amount)} FCFA'),
            _buildInfoRow('Mode de paiement', payment.paymentMethod),
            if (payment.transactionId != null)
              _buildInfoRow('ID Transaction', payment.transactionId!),
            if (payment.mobileOperator != null)
              _buildInfoRow('Opérateur', payment.mobileOperator!),
            const SizedBox(height: 16),
            
            // Informations sur le locataire
            _buildSectionTitle('LOCATAIRE'),
            const SizedBox(height: 12),
            _buildInfoRow('Nom', tenant.name),
            _buildInfoRow('Email', tenant.email),
            _buildInfoRow('Téléphone', tenant.phone),
            const SizedBox(height: 16),
            
            // Informations sur la propriété
            _buildSectionTitle('PROPRIÉTÉ'),
            const SizedBox(height: 12),
            _buildInfoRow('Nom', property.name),
            _buildInfoRow('Localisation', property.location),
            const SizedBox(height: 24),
            
            // Statut du paiement
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: payment.status == 'paid' 
                    ? Colors.green.withValues(alpha: 0.1) 
                    : payment.status == 'pending' 
                        ? Colors.orange.withValues(alpha: 0.1) 
                        : Colors.red.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    payment.status == 'paid' 
                        ? Icons.check_circle 
                        : payment.status == 'pending' 
                            ? Icons.access_time 
                            : Icons.error,
                    color: payment.status == 'paid' 
                        ? Colors.green 
                        : payment.status == 'pending' 
                            ? Colors.orange 
                            : Colors.red,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    payment.status == 'paid' 
                        ? 'PAYÉ' 
                        : payment.status == 'pending' 
                            ? 'EN ATTENTE' 
                            : 'EN RETARD',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: payment.status == 'paid' 
                          ? Colors.green 
                          : payment.status == 'pending' 
                              ? Colors.orange 
                              : Colors.red,
                    ),
                  ),
                ],
              ),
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
        fontSize: 16,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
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
}