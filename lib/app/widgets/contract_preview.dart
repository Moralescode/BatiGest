import 'package:flutter/material.dart';
import 'package:fluttertelegram/app/models/tenant.dart';
import 'package:fluttertelegram/app/models/property.dart';
import 'package:intl/intl.dart';

class ContractPreview extends StatelessWidget {
  final Tenant tenant;
  final Property property;
  final VoidCallback onTap;

  const ContractPreview({
    super.key,
    required this.tenant,
    required this.property,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final formatCurrency = NumberFormat('#,##0', 'fr_FR');
    final formatDate = DateFormat('dd/MM/yyyy', 'fr_FR');
    
    // Déterminer le statut du contrat
    final now = DateTime.now();
    final isActive = tenant.leaseStartDate.isBefore(now) && tenant.leaseEndDate.isAfter(now);
    final isExpired = tenant.leaseEndDate.isBefore(now);
    
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: Colors.blue[100],
                    child: Text(
                      tenant.name.substring(0, 1).toUpperCase(),
                      style: const TextStyle(
                        color: Colors.blue,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tenant.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          property.name,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: isActive 
                          ? Colors.green.withValues(alpha: 0.2) 
                          : isExpired 
                              ? Colors.red.withValues(alpha: 0.2) 
                              : Colors.orange.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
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
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Loyer mensuel',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                        ),
                        Text(
                          '${formatCurrency.format(tenant.monthlyRent)} FCFA',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Période',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                        ),
                        Text(
                          '${formatDate.format(tenant.leaseStartDate)} - ${formatDate.format(tenant.leaseEndDate)}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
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
    );
  }
}