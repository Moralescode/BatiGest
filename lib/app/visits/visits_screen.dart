import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:fluttertelegram/app/models/visit.dart';
import 'package:fluttertelegram/app/models/property.dart';
import 'package:fluttertelegram/app/models/tenant.dart';
import 'package:fluttertelegram/app/services/visit_service.dart';
import 'package:fluttertelegram/app/services/property_service.dart';
import 'package:fluttertelegram/app/services/tenant_service.dart';
import 'package:fluttertelegram/app/visits/visit_detail_screen.dart';
import 'package:fluttertelegram/app/visits/schedule_visit_screen.dart';
import 'package:intl/intl.dart';
import 'package:timeago/timeago.dart' as timeago;

class VisitsScreen extends StatefulWidget {
  const VisitsScreen({super.key});

  @override
  State<VisitsScreen> createState() => _VisitsScreenState();
}

class _VisitsScreenState extends State<VisitsScreen> {
  final VisitService _visitService = VisitService();
  final PropertyService _propertyService = PropertyService();
  final TenantService _tenantService = TenantService();
  final SupabaseClient _supabase = Supabase.instance.client;

  List<Visit> _visits = [];
  List<Property> _properties = [];
  List<Tenant> _tenants = [];
  Map<String, Property> _propertyMap = {};
  Map<String, Tenant> _tenantMap = {};
  bool _isLoading = true;
  String _filterStatus = 'all'; // all, pending, confirmed, completed, cancelled

  @override
  void initState() {
    super.initState();
    _loadVisits();
  }

  Future<void> _loadVisits() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return;

      // Load all data concurrently
      final results = await Future.wait([
        _visitService.getAllVisits(),
        _propertyService.getPropertiesByOwner(user.id),
        _tenantService.getTenantsByOwner(user.id),
      ]);

      final visits = results[0] as List<Visit>;
      final properties = results[1] as List<Property>;
      final tenants = results[2] as List<Tenant>;

      // Create maps for easy lookup
      final propertyMap = {for (var property in properties) property.id: property};
      final tenantMap = {for (var tenant in tenants) tenant.id: tenant};

      setState(() {
        _visits = visits;
        _properties = properties;
        _tenants = tenants;
        _propertyMap = propertyMap;
        _tenantMap = tenantMap;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur lors du chargement des visites: $e')),
        );
      }
    }
  }

  Future<void> _refreshVisits() async {
    setState(() {
      _isLoading = true;
    });
    await _loadVisits();
  }

  void _filterVisits(String status) {
    setState(() {
      _filterStatus = status;
    });
  }

  List<Visit> _getFilteredVisits() {
    if (_filterStatus == 'all') {
      return _visits;
    }
    return _visits.where((visit) => visit.status == _filterStatus).toList();
  }

  void _scheduleVisit() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ScheduleVisitScreen(
          properties: _properties,
          tenants: _tenants,
        ),
      ),
    );

    if (result == true) {
      _refreshVisits();
    }
  }

  void _viewVisitDetails(Visit visit) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => VisitDetailScreen(
          visit: visit,
          property: _propertyMap[visit.propertyId],
          tenant: _tenantMap[visit.tenantId],
        ),
      ),
    ).then((value) {
      if (value == true) {
        _refreshVisits();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final filteredVisits = _getFilteredVisits();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Visites'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshVisits,
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter buttons
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                FilterChip(
                  label: const Text('Toutes'),
                  selected: _filterStatus == 'all',
                  onSelected: (_) => _filterVisits('all'),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('En attente'),
                  selected: _filterStatus == 'pending',
                  onSelected: (_) => _filterVisits('pending'),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('Confirmées'),
                  selected: _filterStatus == 'confirmed',
                  onSelected: (_) => _filterVisits('confirmed'),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('Terminées'),
                  selected: _filterStatus == 'completed',
                  onSelected: (_) => _filterVisits('completed'),
                ),
              ],
            ),
          ),
          // Visits list
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: _refreshVisits,
                    child: ListView.builder(
                      itemCount: filteredVisits.length,
                      itemBuilder: (context, index) {
                        final visit = filteredVisits[index];
                        final property = _propertyMap[visit.propertyId];
                        final tenant = _tenantMap[visit.tenantId];

                        return Card(
                          margin: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          child: ListTile(
                            title: Text(
                                property?.name ?? 'Propriété inconnue'),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(tenant?.name ?? 'Locataire inconnu'),
                                const SizedBox(height: 4),
                                Text(
                                  timeago.format(visit.visitDate, locale: 'fr'),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                _buildStatusChip(visit.status),
                              ],
                            ),
                            trailing: const Icon(Icons.arrow_forward_ios),
                            onTap: () => _viewVisitDetails(visit),
                          ),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _scheduleVisit,
        child: const Icon(Icons.add),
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
          fontSize: 12,
        ),
      ),
    );
  }
}