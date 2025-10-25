import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:fluttertelegram/app/models/payment.dart';
import 'package:fluttertelegram/app/services/payment_service.dart';
import 'package:fluttertelegram/app/payments/record_payment_screen.dart';
import 'package:fluttertelegram/app/widgets/payment_card.dart';
import 'package:fluttertelegram/core/routes/app_routes.dart';

class PaymentsScreen extends StatefulWidget {
  const PaymentsScreen({super.key});

  @override
  State<PaymentsScreen> createState() => _PaymentsScreenState();
}

class _PaymentsScreenState extends State<PaymentsScreen> {
  final PaymentService _paymentService = PaymentService();
  final SupabaseClient _supabase = Supabase.instance.client;
  
  List<Payment> _payments = [];
  bool _isLoading = true;
  String _searchQuery = '';
  String _filterStatus = 'all'; // all, paid, pending, overdue

  @override
  void initState() {
    super.initState();
    _loadPayments();
  }

  Future<void> _loadPayments() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return;

      List<Payment> payments;
      // Pour l'instant, charger tous les paiements (à adapter selon le rôle)
      payments = await _paymentService.getAllPayments();

      // Appliquer le filtre de statut
      if (_filterStatus != 'all') {
        payments = payments.where((payment) => payment.status == _filterStatus).toList();
      }

      // Appliquer la recherche
      if (_searchQuery.isNotEmpty) {
        // Implémenter la recherche
      }

      setState(() {
        _payments = payments;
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
        title: const Text('Paiements'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _recordPayment,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: const InputDecoration(
                      hintText: 'Rechercher un paiement...',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value;
                      });
                      _loadPayments();
                    },
                  ),
                ),
                const SizedBox(width: 8),
                PopupMenuButton<String>(
                  icon: const Icon(Icons.filter_list),
                  onSelected: (String result) {
                    setState(() {
                      _filterStatus = result;
                    });
                    _loadPayments();
                  },
                  itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                    const PopupMenuItem<String>(
                      value: 'all',
                      child: Text('Tous les statuts'),
                    ),
                    const PopupMenuItem<String>(
                      value: 'paid',
                      child: Text('Payé'),
                    ),
                    const PopupMenuItem<String>(
                      value: 'pending',
                      child: Text('En attente'),
                    ),
                    const PopupMenuItem<String>(
                      value: 'overdue',
                      child: Text('En retard'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredPayments.isEmpty
                    ? const Center(
                        child: Text(
                          'Aucun paiement trouvé',
                          style: TextStyle(fontSize: 16),
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadPayments,
                        child: ListView.builder(
                          itemCount: _filteredPayments.length,
                          itemBuilder: (context, index) {
                            final payment = _filteredPayments[index];
                            return PaymentCard(
                              payment: payment,
                              onTap: () => _viewPaymentDetails(payment),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }


  void _recordPayment() async {
    final Payment? result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const RecordPaymentScreen(),
      ),
    );

    if (result != null) {
      // Rafraîchir la liste des paiements
      _loadPayments();
    }
  }

  void _viewPaymentDetails(Payment payment) {
    Navigator.pushNamed(
      context,
      AppRoutes.paymentDetail,
      arguments: {'payment': payment},
    );
  }

  List<Payment> get _filteredPayments {
    List<Payment> filtered = _payments;
    
    // Appliquer le filtre de statut
    if (_filterStatus != 'all') {
      filtered = filtered.where((payment) => payment.status == _filterStatus).toList();
    }
    
    // Appliquer la recherche
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((payment) {
        final query = _searchQuery.toLowerCase();
        return payment.id.toLowerCase().contains(query) ||
            payment.transactionId?.toLowerCase().contains(query) == true;
      }).toList();
    }
    
    return filtered;
  }
}