import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:fluttertelegram/app/models/property.dart';
import 'package:fluttertelegram/app/services/property_service.dart';
import 'package:fluttertelegram/app/properties/add_property_screen.dart';
import 'package:fluttertelegram/app/properties/edit_property_screen.dart';
import 'package:fluttertelegram/app/widgets/property_card.dart';
import 'package:fluttertelegram/core/routes/app_routes.dart';

class PropertiesScreen extends StatefulWidget {
  const PropertiesScreen({super.key});

  @override
  State<PropertiesScreen> createState() => _PropertiesScreenState();
}

class _PropertiesScreenState extends State<PropertiesScreen> {
  final PropertyService _propertyService = PropertyService();
  final SupabaseClient _supabase = Supabase.instance.client;
  
  List<Property> _properties = [];
  bool _isLoading = true;
  String _searchQuery = '';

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
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur lors du chargement des propriétés: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Propriétés'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _addProperty,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Rechercher une propriété...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredProperties.isEmpty
                    ? const Center(
                        child: Text(
                          'Aucune propriété trouvée',
                          style: TextStyle(fontSize: 16),
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadProperties,
                        child: ListView.builder(
                          itemCount: _filteredProperties.length,
                          itemBuilder: (context, index) {
                            final property = _filteredProperties[index];
                            return PropertyCard(
                              property: property,
                              onTap: () => _viewPropertyDetails(property),
                              onEdit: () => _editProperty(property),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  List<Property> get _filteredProperties {
    if (_searchQuery.isEmpty) {
      return _properties;
    } else {
      return _properties.where((property) {
        final query = _searchQuery.toLowerCase();
        return property.name.toLowerCase().contains(query) ||
            property.location.toLowerCase().contains(query) ||
            property.description.toLowerCase().contains(query);
      }).toList();
    }
  }

  void _addProperty() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddPropertyScreen(),
      ),
    );

    if (result != null) {
      _loadProperties();
    }
  }

  void _editProperty(Property property) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditPropertyScreen(property: property),
      ),
    );

    if (result != null) {
      _loadProperties();
    }
  }

  void _viewPropertyDetails(Property property) {
    Navigator.pushNamed(
      context,
      AppRoutes.propertyDetail,
      arguments: {'property': property},
    );
  }
}