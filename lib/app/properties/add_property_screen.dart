import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:fluttertelegram/app/services/property_service.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class AddPropertyScreen extends StatefulWidget {
  const AddPropertyScreen({super.key});

  @override
  State<AddPropertyScreen> createState() => _AddPropertyScreenState();
}

class _AddPropertyScreenState extends State<AddPropertyScreen> {
  final PropertyService _propertyService = PropertyService();
  final SupabaseClient _supabase = Supabase.instance.client;
  final _formKey = GlobalKey<FormState>();
  
  // Controllers
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _surfaceAreaController = TextEditingController();
  
  // Variables
  int _numberOfRooms = 1;
  bool _isAvailable = true;
  bool _isLoading = false;
  File? _image;
  final String _imageUrl = '';
  
  final ImagePicker _picker = ImagePicker();

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    _priceController.dispose();
    _surfaceAreaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ajouter une propriété'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildImagePicker(),
              const SizedBox(height: 16),
              _buildNameField(),
              const SizedBox(height: 16),
              _buildDescriptionField(),
              const SizedBox(height: 16),
              _buildLocationField(),
              const SizedBox(height: 16),
              _buildPriceField(),
              const SizedBox(height: 16),
              _buildSurfaceAreaField(),
              const SizedBox(height: 16),
              _buildNumberOfRoomsSelector(),
              const SizedBox(height: 16),
              _buildAvailabilitySwitch(),
              const SizedBox(height: 24),
              _buildSubmitButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImagePicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Image de la propriété',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: _pickImage,
          child: Container(
            height: 150,
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey),
            ),
            child: _image != null
                ? Image.file(_image!, fit: BoxFit.cover)
                : _imageUrl.isNotEmpty
                    ? Image.network(_imageUrl, fit: BoxFit.cover)
                    : const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_a_photo, size: 50, color: Colors.grey),
                          SizedBox(height: 8),
                          Text('Appuyer pour ajouter une image'),
                        ],
                      ),
          ),
        ),
      ],
    );
  }

  Widget _buildNameField() {
    return TextFormField(
      controller: _nameController,
      decoration: const InputDecoration(
        labelText: 'Nom de la propriété',
        border: OutlineInputBorder(),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Veuillez entrer le nom de la propriété';
        }
        return null;
      },
    );
  }

  Widget _buildDescriptionField() {
    return TextFormField(
      controller: _descriptionController,
      maxLines: 3,
      decoration: const InputDecoration(
        labelText: 'Description',
        border: OutlineInputBorder(),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Veuillez entrer une description';
        }
        return null;
      },
    );
  }

  Widget _buildLocationField() {
    return TextFormField(
      controller: _locationController,
      decoration: const InputDecoration(
        labelText: 'Localisation',
        border: OutlineInputBorder(),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Veuillez entrer la localisation';
        }
        return null;
      },
    );
  }

  Widget _buildPriceField() {
    return TextFormField(
      controller: _priceController,
      keyboardType: TextInputType.number,
      decoration: const InputDecoration(
        labelText: 'Prix (FCFA)',
        border: OutlineInputBorder(),
        prefixText: 'FCFA ',
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Veuillez entrer le prix';
        }
        if (double.tryParse(value) == null) {
          return 'Veuillez entrer un prix valide';
        }
        final price = double.parse(value);
        if (price <= 0) {
          return 'Le prix doit être supérieur à zéro';
        }
        return null;
      },
    );
  }

  Widget _buildSurfaceAreaField() {
    return TextFormField(
      controller: _surfaceAreaController,
      keyboardType: TextInputType.number,
      decoration: const InputDecoration(
        labelText: 'Surface (m²)',
        border: OutlineInputBorder(),
        suffixText: 'm²',
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Veuillez entrer la surface';
        }
        if (double.tryParse(value) == null) {
          return 'Veuillez entrer une surface valide';
        }
        final surface = double.parse(value);
        if (surface <= 0) {
          return 'La surface doit être supérieure à zéro';
        }
        return null;
      },
    );
  }

  Widget _buildNumberOfRoomsSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Nombre de pièces',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            IconButton(
              icon: const Icon(Icons.remove),
              onPressed: () {
                setState(() {
                  if (_numberOfRooms > 1) {
                    _numberOfRooms--;
                  }
                });
              },
            ),
            Text(
              _numberOfRooms.toString(),
              style: const TextStyle(fontSize: 18),
            ),
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: () {
                setState(() {
                  _numberOfRooms++;
                });
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAvailabilitySwitch() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'Disponible',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        Switch(
          value: _isAvailable,
          onChanged: (value) {
            setState(() {
              _isAvailable = value;
            });
          },
        ),
      ],
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _submitForm,
        child: _isLoading
            ? const CircularProgressIndicator()
            : const Text('Ajouter la propriété'),
      ),
    );
  }

  Future<void> _pickImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
      });
    }
  }

  Future<String> _uploadImage() async {
    if (_image == null) {
      // Retourner une URL d'image par défaut si aucune image n'est sélectionnée
      final propertyService = PropertyService();
      return propertyService.getPropertyImageUrl(_nameController.text);
    }

    try {
      // Générer un nom de fichier unique
      final fileName = 'property_${DateTime.now().millisecondsSinceEpoch}.jpg';
      
      // Télécharger l'image vers Supabase Storage
      await _supabase.storage
          .from('property-images')
          .upload(fileName, _image!);
      
      // Obtenir l'URL publique de l'image
      final url = _supabase.storage
          .from('property-images')
          .getPublicUrl(fileName);
      
      return url;
    } catch (e) {
      // En cas d'erreur, utiliser une image par défaut
      final propertyService = PropertyService();
      return propertyService.getPropertyImageUrl(_nameController.text);
    }
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Télécharger l'image et obtenir l'URL
      final imageUrl = await _uploadImage();
      
      final user = _supabase.auth.currentUser;
      if (user == null) {
        throw Exception('Utilisateur non authentifié');
      }

      // Créer la propriété
      final property = await _propertyService.createProperty(
        name: _nameController.text,
        description: _descriptionController.text,
        location: _locationController.text,
        price: double.parse(_priceController.text),
        surfaceArea: double.parse(_surfaceAreaController.text),
        numberOfRooms: _numberOfRooms,
        isAvailable: _isAvailable,
        ownerId: user.id,
        imageUrl: imageUrl, // Ajouter l'URL de l'image
      );

      if (!mounted) return;
      
      // Retourner à l'écran précédent avec la propriété créée
      Navigator.pop(context, property);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Propriété ajoutée avec succès')),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e')),
        );
      }
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }
}