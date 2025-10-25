import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:fluttertelegram/app/models/property.dart';

class PropertyService {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Récupère toutes les propriétés d'un propriétaire
  Future<List<Property>> getPropertiesByOwner(String ownerId) async {
    try {
      final response = await _supabase
          .from('properties')
          .select()
          .eq('owner_id', ownerId)
          .order('created_at', ascending: false);

      return response.map((data) => Property.fromJson(data)).toList();
    } catch (e) {
      throw Exception('Erreur lors de la récupération des propriétés: $e');
    }
  }

  /// Récupère une propriété par son ID
  Future<Property> getPropertyById(String propertyId) async {
    try {
      final response = await _supabase
          .from('properties')
          .select()
          .eq('id', propertyId)
          .single();

      return Property.fromJson(response);
    } catch (e) {
      throw Exception('Erreur lors de la récupération de la propriété: $e');
    }
  }

  /// Crée une nouvelle propriété
  Future<Property> createProperty({
    required String name,
    required String description,
    required String location,
    required double price,
    required double surfaceArea,
    required int numberOfRooms,
    required bool isAvailable,
    required String ownerId,
    String imageUrl = '', // Ajout de l'URL de l'image
  }) async {
    try {
      final response = await _supabase.from('properties').insert({
        'name': name,
        'description': description,
        'location': location,
        'price': price,
        'surface_area': surfaceArea,
        'number_of_rooms': numberOfRooms,
        'is_available': isAvailable,
        'owner_id': ownerId,
        'image_url': imageUrl, // Ajout de l'URL de l'image
      }).select();

      return Property.fromJson(response.first);
    } catch (e) {
      throw Exception('Erreur lors de la création de la propriété: $e');
    }
  }

  /// Met à jour une propriété existante
  Future<Property> updateProperty(Property property) async {
    try {
      final response = await _supabase
          .from('properties')
          .update(property.toJson())
          .eq('id', property.id)
          .select();

      return Property.fromJson(response.first);
    } catch (e) {
      throw Exception('Erreur lors de la mise à jour de la propriété: $e');
    }
  }

  /// Supprime une propriété
  Future<void> deleteProperty(String propertyId) async {
    try {
      await _supabase.from('properties').delete().eq('id', propertyId);
    } catch (e) {
      throw Exception('Erreur lors de la suppression de la propriété: $e');
    }
  }

  /// Recherche des images illustratives pour les propriétés
  String getPropertyImageUrl(String propertyType) {
    // Liste des images locales
    final List<String> propertyImages = [
      'assets/images/1.BD.jpg',
      'assets/images/2.jpg',
      'assets/images/3.jpg',
      'assets/images/4.jpg',
      'assets/images/5.jpg',
      'assets/images/6.jpg',
      'assets/images/7.jpg',
      'assets/images/8.jpg',
      'assets/images/9.jpg',
      'assets/images/10.jpg',
      'assets/images/11.jpg',
      'assets/images/12.jpg',
      'assets/images/13.jpg',
      'assets/images/14.jpg',
      'assets/images/15.jpg',
      'assets/images/16.jpg',
      'assets/images/17.jpg',
      'assets/images/18.jpg',
      'assets/images/19.jpg',
      'assets/images/20.jpg',
    ];

    // Utiliser un hash du nom de la propriété pour sélectionner une image de manière déterministe
    final int hash = propertyType.hashCode.abs() % propertyImages.length;
    return propertyImages[hash];
  }

  /// Recherche avancée de propriétés
  Future<List<Property>> searchProperties({
    required Map<String, dynamic> filters,
    String sortOption = 'price_asc',
  }) async {
    try {
      // Construire la requête de base avec le type correct
      PostgrestFilterBuilder query = _supabase.from('properties').select();

      // Appliquer les filtres
      if (filters.containsKey('owner_id')) {
        query = query.eq('owner_id', filters['owner_id']);
      }

      if (filters.containsKey('keyword') && filters['keyword'] != null) {
        final keyword = filters['keyword'];
        query = query.or('name.ilike.%$keyword%,description.ilike.%$keyword%,location.ilike.%$keyword%');
      }

      if (filters.containsKey('min_price') && filters['min_price'] != null) {
        query = query.gte('price', filters['min_price']);
      }

      if (filters.containsKey('max_price') && filters['max_price'] != null) {
        query = query.lte('price', filters['max_price']);
      }

      if (filters.containsKey('min_surface') && filters['min_surface'] != null) {
        query = query.gte('surface_area', filters['min_surface']);
      }

      if (filters.containsKey('max_surface') && filters['max_surface'] != null) {
        query = query.lte('surface_area', filters['max_surface']);
      }

      if (filters.containsKey('min_rooms') && filters['min_rooms'] != null) {
        query = query.gte('number_of_rooms', filters['min_rooms']);
      }

      if (filters.containsKey('max_rooms') && filters['max_rooms'] != null) {
        query = query.lte('number_of_rooms', filters['max_rooms']);
      }

      if (filters.containsKey('is_available') && filters['is_available'] == true) {
        query = query.eq('is_available', true);
      }

      // Appliquer le tri selon l'option sélectionnée
      // Nous devons convertir le type pour les opérations de tri
      PostgrestTransformBuilder orderedQuery;
      switch (sortOption) {
        case 'price_asc':
          orderedQuery = query.order('price', ascending: true);
          break;
        case 'price_desc':
          orderedQuery = query.order('price', ascending: false);
          break;
        case 'surface_asc':
          orderedQuery = query.order('surface_area', ascending: true);
          break;
        case 'surface_desc':
          orderedQuery = query.order('surface_area', ascending: false);
          break;
        case 'rooms_asc':
          orderedQuery = query.order('number_of_rooms', ascending: true);
          break;
        case 'rooms_desc':
          orderedQuery = query.order('number_of_rooms', ascending: false);
          break;
        default:
          orderedQuery = query.order('created_at', ascending: false);
      }

      final response = await orderedQuery;

      return response.map((data) => Property.fromJson(data)).toList();
    } catch (e) {
      throw Exception('Erreur lors de la recherche de propriétés: $e');
    }
  }
}