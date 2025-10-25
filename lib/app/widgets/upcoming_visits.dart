import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:fluttertelegram/app/models/visit.dart';
import 'package:fluttertelegram/app/services/visit_service.dart';
import 'package:intl/intl.dart';

class UpcomingVisits extends StatefulWidget {
  const UpcomingVisits({super.key});

  @override
  State<UpcomingVisits> createState() => _UpcomingVisitsState();
}

class _UpcomingVisitsState extends State<UpcomingVisits> {
  final VisitService _visitService = VisitService();
  final SupabaseClient _supabase = Supabase.instance.client;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Visit>>(
      stream: _visitService.getUpcomingVisitsStream(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(
            child: Text('Erreur lors du chargement des visites'),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        final visits = snapshot.data ?? [];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Visites à venir',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            if (visits.isEmpty)
              const Center(
                child: Text('Aucune visite prévue'),
              )
            else
              SizedBox(
                height: 200,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: visits.length > 5 ? 5 : visits.length, // Show max 5 visits
                  itemBuilder: (context, index) {
                    final visit = visits[index];
                    return _buildVisitCard(visit);
                  },
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildVisitCard(Visit visit) {
    return Card(
      margin: const EdgeInsets.only(right: 16),
      child: Container(
        width: 150,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              DateFormat('dd/MM').format(visit.visitDate),
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              DateFormat('HH:mm').format(visit.visitDate),
              style: const TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 8),
            const Divider(),
            const SizedBox(height: 8),
            const Icon(
              Icons.home,
              size: 24,
              color: Colors.blue,
            ),
            const SizedBox(height: 4),
            const Text(
              'Visite',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            _buildStatusChip(visit.status),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    Color color;
    String text;

    switch (status) {
      case 'pending':
        color = Colors.orange;
        text = 'En attente';
        break;
      case 'confirmed':
        color = Colors.green;
        text = 'Confirmée';
        break;
      case 'cancelled':
        color = Colors.red;
        text = 'Annulée';
        break;
      case 'completed':
        color = Colors.blue;
        text = 'Terminée';
        break;
      default:
        color = Colors.grey;
        text = status;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 10,
        ),
      ),
    );
  }
}