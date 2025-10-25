import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:fluttertelegram/app/models/property.dart';
import 'package:fluttertelegram/app/services/property_service.dart';
import 'package:fluttertelegram/app/widgets/property_card.dart';

class AdvancedSearchScreen extends StatefulWidget {
  const AdvancedSearchScreen({super.key});

  @override
  State<AdvancedSearchScreen> createState() => _AdvancedSearchScreenState();
}

class _AdvancedSearchScreenState extends State<AdvancedSearchScreen> {
  final PropertyService _propertyService = PropertyService();
  final SupabaseClient _supabase = Supabase.instance.client;
  
  // Controllers
  final TextEditingController _keywordController = TextEditingController();
  final TextEditingController _minPriceController = TextEditingController();
  final TextEditingController _maxPriceController = TextEditingController();
  final TextEditingController _minSurfaceController = TextEditingController();
  final TextEditingController _maxSurfaceController = TextEditingController();
  
  // Variables
  int _minRooms = 1;
  int _maxRooms = 10;
  bool _isAvailableOnly = false;
  String _sortOption = 'price_asc';
  List<Property> _searchResults = [];
  bool _isLoading = false;
  bool _hasSearched = false;

  final List<Map<String, String>> _sortOptions = [
    {'value': 'price_asc', 'label': 'Prix croissant'},
    {'value': 'price_desc', 'label': 'Prix décroissant'},
    {'value': 'surface_asc', 'label': 'Surface croissante'},
    {'value': 'surface_desc', 'label': 'Surface décroissante'},
    {'value': 'rooms_asc', 'label': 'Pièces croissantes'},
    {'value': 'rooms_desc', 'label': 'Pièces décroissantes'},
  ];

  @override
  void dispose() {
    _keywordController.dispose();
    _minPriceController.dispose();
    _maxPriceController.dispose();
    _minSurfaceController.dispose();
    _maxSurfaceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recherche avancée'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _resetForm,
          ),
        ],
      ),
      body: Column(
        children: [
          _buildSearchForm(),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _hasSearched
                    ? _searchResults.isEmpty
                        ? const Center(
                            child: Text(
                              'Aucun résultat trouvé',
                              style: TextStyle(fontSize: 16),
                            ),
                          )
                        : RefreshIndicator(
                            onRefresh: _performSearch,
                            child: ListView.builder(
                              itemCount: _searchResults.length,
                              itemBuilder: (context, index) {
                                final property = _searchResults[index];
                                return PropertyCard(
                                  property: property,
                                  onTap: () => _viewPropertyDetails(property),
                                  onEdit: () => _editProperty(property),
                                );
                              },
                            ),
                          )
                    : const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.search,
                              size: 60,
                              color: Colors.grey,
                            ),
                            SizedBox(height: 16),
                            Text(
                              'Utilisez les filtres pour rechercher des propriétés',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchForm() {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Critères de recherche',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _keywordController,
              decoration: const InputDecoration(
                labelText: 'Mots-clés',
                hintText: 'Nom, description, localisation...',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _minPriceController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Prix min (FCFA)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextField(
                    controller: _maxPriceController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Prix max (FCFA)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _minSurfaceController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Surface min (m²)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextField(
                    controller: _maxSurfaceController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Surface max (m²)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Text(
                  'Nombre de pièces',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 16),
                Text('$_minRooms'),
                const SizedBox(width: 8),
                Expanded(
                  child: RangeSlider(
                    values: RangeValues(_minRooms.toDouble(), _maxRooms.toDouble()),
                    min: 1,
                    max: 10,
                    divisions: 9,
                    labels: RangeLabels(
                      _minRooms.toString(),
                      _maxRooms.toString(),
                    ),
                    onChanged: (RangeValues values) {
                      setState(() {
                        _minRooms = values.start.round();
                        _maxRooms = values.end.round();
                      });
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Text('$_maxRooms'),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Disponibles uniquement',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Switch(
                  value: _isAvailableOnly,
                  onChanged: (value) {
                    setState(() {
                      _isAvailableOnly = value;
                    });
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Text(
                  'Trier par:',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _sortOption,
                    items: _sortOptions.map((option) {
                      return DropdownMenuItem(
                        value: option['value']!,
                        child: Text(option['label']!),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          _sortOption = value;
                        });
                      }
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _performSearch,
                child: const Text('Rechercher'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _performSearch() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return;

      // Construire les critères de recherche
      final Map<String, dynamic> filters = {
        'owner_id': user.id,
      };

      // Ajouter les filtres optionnels
      if (_keywordController.text.isNotEmpty) {
        filters['keyword'] = _keywordController.text;
      }

      if (_minPriceController.text.isNotEmpty) {
        filters['min_price'] = double.tryParse(_minPriceController.text);
      }

      if (_maxPriceController.text.isNotEmpty) {
        filters['max_price'] = double.tryParse(_maxPriceController.text);
      }

      if (_minSurfaceController.text.isNotEmpty) {
        filters['min_surface'] = double.tryParse(_minSurfaceController.text);
      }

      if (_maxSurfaceController.text.isNotEmpty) {
        filters['max_surface'] = double.tryParse(_maxSurfaceController.text);
      }

      filters['min_rooms'] = _minRooms;
      filters['max_rooms'] = _maxRooms;

      if (_isAvailableOnly) {
        filters['is_available'] = true;
      }

      // Effectuer la recherche
      final results = await _propertyService.searchProperties(
        filters: filters,
        sortOption: _sortOption,
      );

      setState(() {
        _searchResults = results;
        _hasSearched = true;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur lors de la recherche: $e')),
        );
      }
    }
  }

  void _resetForm() {
    _keywordController.clear();
    _minPriceController.clear();
    _maxPriceController.clear();
    _minSurfaceController.clear();
    _maxSurfaceController.clear();
    setState(() {
      _minRooms = 1;
      _maxRooms = 10;
      _isAvailableOnly = false;
      _sortOption = 'price_asc';
      _searchResults = [];
      _hasSearched = false;
    });
  }

  void _viewPropertyDetails(Property property) {
    // Navigation vers l'écran de détails de la propriété
    // À implémenter selon la navigation de l'application
  }

  void _editProperty(Property property) {
    // Navigation vers l'écran d'édition de la propriété
    // À implémenter selon la navigation de l'application
  }
}