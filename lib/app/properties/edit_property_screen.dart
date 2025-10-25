import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:fluttertelegram/app/models/property.dart';
import 'package:fluttertelegram/app/services/property_service.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class EditPropertyScreen extends StatefulWidget {
  final Property property;

  const EditPropertyScreen({super.key, required this.property});

  @override
  State<EditPropertyScreen> createState() => _EditPropertyScreenState();
}

class _EditPropertyScreenState extends State<EditPropertyScreen> {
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
  String _imageUrl = '';
  
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _initializeFields();
  }

  void _initializeFields() {
    _nameController.text = widget.property.name;
    _descriptionController.text = widget.property.description;
    _locationController.text = widget.property.location;
    _priceController.text = widget.property.price.toString();
    _surfaceAreaController.text = widget.property.surfaceArea.toString();
    _numberOfRooms = widget.property.numberOfRooms;
    _isAvailable = widget.property.isAvailable;
    _imageUrl = widget.property.imageUrl;
  }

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
        title: const Text('Modifier la propriété'),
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
                          Text('Appuyer pour changer l\'image'),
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
            : const Text('Enregistrer les modifications'),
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
      // Conserver l'image existante si aucune nouvelle image n'est sélectionnée
      return _imageUrl;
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
      // En cas d'erreur, conserver l'image existante
      return _imageUrl;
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
      // Télécharger l'image et obtenir l'URL (si une nouvelle image est sélectionnée)
      final imageUrl = await _uploadImage();
      
      // Mettre à jour la propriété
      final updatedProperty = await _propertyService.updateProperty(
        Property(
          id: widget.property.id,
          name: _nameController.text,
          description: _descriptionController.text,
          location: _locationController.text,
          price: double.parse(_priceController.text),
          surfaceArea: double.parse(_surfaceAreaController.text),
          numberOfRooms: _numberOfRooms,
          isAvailable: _isAvailable,
          ownerId: widget.property.ownerId,
          imageUrl: imageUrl, // Mettre à jour l'URL de l'image
        ),
      );

      if (!mounted) return;
      
      // Retourner à l'écran précédent avec la propriété mise à jour
      Navigator.pop(context, updatedProperty);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Propriété mise à jour avec succès')),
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