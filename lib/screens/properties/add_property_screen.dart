import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cross_file/cross_file.dart'; // AJOUTER CET IMPORT
import '../../models/property.dart';
import '../../services/api_service.dart';
import '../../utils/constants.dart';
import '../../utils/helpers.dart';
import '../../widgets/custom_textfield.dart';
import '../../widgets/loading_indicator.dart';
import '../../theme/app_theme.dart';
import '../../models/user.dart';

class AddPropertyScreen extends StatefulWidget {
  @override
  _AddPropertyScreenState createState() => _AddPropertyScreenState();
}

class _AddPropertyScreenState extends State<AddPropertyScreen> {
  final _formKey = GlobalKey<FormState>();
  final _apiService = ApiService();

  // Contrôleurs
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _surfaceController = TextEditingController();
  final _addressController = TextEditingController();
  final _roomsController = TextEditingController();
  final _bathroomsController = TextEditingController();

  // Variables du formulaire
  String? _selectedPropertyType;
  String? _selectedTransactionType;
  String? _selectedCity;
  double? _latitude;
  double? _longitude;

  // Gestion des images - MODIFIÉ: Utiliser XFile au lieu de File
  final List<XFile> _selectedImages = [];
  final ImagePicker _imagePicker = ImagePicker();
  bool _isLoading = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _surfaceController.dispose();
    _addressController.dispose();
    _roomsController.dispose();
    _bathroomsController.dispose();
    super.dispose();
  }

  Future<void> _pickImages() async {
    try {
      final List<XFile>? images = await _imagePicker.pickMultiImage(
        maxWidth: 1200,
        maxHeight: 1200,
        imageQuality: 80,
      );

      if (images != null && images.isNotEmpty) {
        setState(() {
          _selectedImages.addAll(images); // MODIFIÉ: Ajouter directement XFile
        });
      }
    } catch (e) {
      Helpers.showSnackBar(context, 'Erreur lors de la sélection des images', isError: true);
    }
  }

  Future<void> _takePhoto() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1200,
        maxHeight: 1200,
        imageQuality: 80,
      );

      if (image != null) {
        setState(() {
          _selectedImages.add(image); // MODIFIÉ: Ajouter directement XFile
        });
      }
    } catch (e) {
      Helpers.showSnackBar(context, 'Erreur lors de la prise de photo', isError: true);
    }
  }

  void _removeImage(int index) {
    setState(() {
      _selectedImages.removeAt(index);
    });
  }

  Future<void> _getCurrentLocation() async {
    // TODO: Implémenter la géolocalisation
    // Pour l'instant, on utilise des coordonnées par défaut pour Tozeur
    setState(() {
      _latitude = 33.9197;
      _longitude = 8.1335;
    });
    
    Helpers.showSnackBar(context, 'Localisation définie sur Tozeur');
  }

  Future<void> _submitProperty() async {
    if (!_formKey.currentState!.validate()) {
      Helpers.showSnackBar(context, 'Veuillez corriger les erreurs du formulaire', isError: true);
      return;
    }

    if (_selectedImages.isEmpty) {
      Helpers.showSnackBar(context, 'Veuillez ajouter au moins une photo', isError: true);
      return;
    }

    if (_selectedPropertyType == null) {
      Helpers.showSnackBar(context, 'Veuillez sélectionner le type de propriété', isError: true);
      return;
    }

    if (_selectedTransactionType == null) {
      Helpers.showSnackBar(context, 'Veuillez sélectionner le type de transaction', isError: true);
      return;
    }

    if (_selectedCity == null) {
      Helpers.showSnackBar(context, 'Veuillez sélectionner la ville', isError: true);
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Créer l'objet Property
      final property = Property(
        id: 0, // sera généré par le backend
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        price: double.parse(_priceController.text),
        propertyType: _selectedPropertyType!,
        transactionType: _selectedTransactionType!,
        surface: double.parse(_surfaceController.text),
        rooms: int.parse(_roomsController.text),
        bathrooms: int.parse(_bathroomsController.text),
        address: _addressController.text.trim(),
        city: _selectedCity!,
        latitude: _latitude,
        longitude: _longitude,
        images: [], // sera rempli par le backend après upload
        userId: 0, // sera rempli par le backend
        isAvailable: true,
        createdAt: DateTime.now(),
        owner: User(
          id: 0,
          email: '',
          fullName: '',
          isActive: true,
          createdAt: DateTime.now(),
        ),
      );

      // DEBUG: Afficher les données
      print('=== DONNÉES À ENVOYER ===');
      print('Titre: ${property.title}');
      print('Prix: ${property.price}');
      print('Type: ${property.propertyType}');
      print('Transaction: ${property.transactionType}');
      print('Ville: ${property.city}');
      print('Images: ${_selectedImages.length}');
      print('========================');

      // APPEL RÉEL À L'API - MODIFIÉ: Passer List<XFile>
      final response = await _apiService.createPropertyWithImages(property, _selectedImages);

      if (response.success) {
        print('✅ Propriété créée avec succès dans la BDD');
        Helpers.showSnackBar(context, 'Propriété créée avec succès !');
        Navigator.of(context).pop(true); // Retour à l'écran précédent avec succès
      } else {
        print('❌ Erreur API: ${response.error}');
        Helpers.showSnackBar(context, 'Erreur: ${response.error}', isError: true);
      }

    } catch (e) {
      print('❌ Exception complète: $e');
      Helpers.showSnackBar(context, 'Erreur lors de la création: $e', isError: true);
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Ajouter une propriété'),
        actions: [
          if (_isLoading) LoadingIndicator(),
        ],
      ),
      body: _isLoading
          ? Center(child: LoadingIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                padding: EdgeInsets.all(16),
                children: [
                  // Section Photos
                  _buildPhotosSection(),
                  SizedBox(height: 24),

                  // Informations de base
                  Text(
                    'Informations de base',
                    style: Theme.of(context).textTheme.displayMedium,
                  ),
                  SizedBox(height: 16),

                  CustomTextField(
                    controller: _titleController,
                    label: 'Titre de l\'annonce *',
                    hintText: 'Ex: Belle villa avec piscine à Tozeur',
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Le titre est obligatoire';
                      }
                      if (value.length < 10) {
                        return 'Le titre doit contenir au moins 10 caractères';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 16),

                  // Type de propriété et transaction
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Type de propriété *',
                              style: TextStyle(
                                fontWeight: FontWeight.w500,
                                color: AppTheme.textColor,
                              ),
                            ),
                            SizedBox(height: 4),
                            DropdownButtonFormField<String>(
                              value: _selectedPropertyType,
                              items: [
                                DropdownMenuItem(
                                  value: null,
                                  child: Text('Sélectionnez...', style: TextStyle(color: AppTheme.greyColor)),
                                ),
                                ...AppConstants.propertyTypes.map((type) {
                                  return DropdownMenuItem(
                                    value: type,
                                    child: Text(type),
                                  );
                                }),
                              ],
                              onChanged: (value) {
                                setState(() {
                                  _selectedPropertyType = value;
                                });
                              },
                              validator: (value) {
                                if (value == null) {
                                  return 'Ce champ est obligatoire';
                                }
                                return null;
                              },
                              decoration: InputDecoration(
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Type de transaction *',
                              style: TextStyle(
                                fontWeight: FontWeight.w500,
                                color: AppTheme.textColor,
                              ),
                            ),
                            SizedBox(height: 4),
                            DropdownButtonFormField<String>(
                              value: _selectedTransactionType,
                              items: [
                                DropdownMenuItem(
                                  value: null,
                                  child: Text('Sélectionnez...', style: TextStyle(color: AppTheme.greyColor)),
                                ),
                                ...AppConstants.transactionTypes.map((type) {
                                  return DropdownMenuItem(
                                    value: type,
                                    child: Text(type),
                                  );
                                }),
                              ],
                              onChanged: (value) {
                                setState(() {
                                  _selectedTransactionType = value;
                                });
                              },
                              validator: (value) {
                                if (value == null) {
                                  return 'Ce champ est obligatoire';
                                }
                                return null;
                              },
                              decoration: InputDecoration(
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16),

                  // Prix et surface
                  Row(
                    children: [
                      Expanded(
                        child: CustomTextField(
                          controller: _priceController,
                          label: 'Prix (TND) *',
                          hintText: 'Ex: 250000',
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Le prix est obligatoire';
                            }
                            final price = double.tryParse(value);
                            if (price == null || price <= 0) {
                              return 'Prix invalide';
                            }
                            return null;
                          },
                        ),
                      ),
                      SizedBox(width: 16),
                      Expanded(
                        child: CustomTextField(
                          controller: _surfaceController,
                          label: 'Surface (m²) *',
                          hintText: 'Ex: 120',
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'La surface est obligatoire';
                            }
                            final surface = double.tryParse(value);
                            if (surface == null || surface <= 0) {
                              return 'Surface invalide';
                            }
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16),

                  // Pièces et salles de bain
                  Row(
                    children: [
                      Expanded(
                        child: CustomTextField(
                          controller: _roomsController,
                          label: 'Nombre de pièces *',
                          hintText: 'Ex: 4',
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Ce champ est obligatoire';
                            }
                            final rooms = int.tryParse(value);
                            if (rooms == null || rooms <= 0) {
                              return 'Nombre invalide';
                            }
                            return null;
                          },
                        ),
                      ),
                      SizedBox(width: 16),
                      Expanded(
                        child: CustomTextField(
                          controller: _bathroomsController,
                          label: 'Salles de bain *',
                          hintText: 'Ex: 2',
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Ce champ est obligatoire';
                            }
                            final bathrooms = int.tryParse(value);
                            if (bathrooms == null || bathrooms <= 0) {
                              return 'Nombre invalide';
                            }
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16),

                  // Ville
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Ville *',
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                          color: AppTheme.textColor,
                        ),
                      ),
                      SizedBox(height: 4),
                      DropdownButtonFormField<String>(
                        value: _selectedCity,
                        items: [
                          DropdownMenuItem(
                            value: null,
                            child: Text('Sélectionnez une ville...', style: TextStyle(color: AppTheme.greyColor)),
                          ),
                          ...AppConstants.cities.map((city) {
                            return DropdownMenuItem(
                              value: city,
                              child: Text(city),
                            );
                          }),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _selectedCity = value;
                          });
                        },
                        validator: (value) {
                          if (value == null) {
                            return 'La ville est obligatoire';
                          }
                          return null;
                        },
                        decoration: InputDecoration(
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16),

                  // Adresse
                  CustomTextField(
                    controller: _addressController,
                    label: 'Adresse complète *',
                    hintText: 'Ex: Rue Habib Bourguiba, Tozeur',
                    maxLines: 2,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'L\'adresse est obligatoire';
                      }
                      if (value.length < 10) {
                        return 'L\'adresse doit être plus détaillée';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 16),

                  // Localisation
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Localisation',
                            style: Theme.of(context).textTheme.displayMedium,
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Ajoutez les coordonnées GPS pour afficher votre propriété sur la carte',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: AppTheme.greyColor,
                                ),
                          ),
                          SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  _latitude != null && _longitude != null
                                      ? '📍 Localisation définie'
                                      : '📍 Localisation non définie',
                                  style: TextStyle(
                                    color: _latitude != null && _longitude != null
                                        ? AppTheme.primaryColor
                                        : AppTheme.greyColor,
                                  ),
                                ),
                              ),
                              ElevatedButton.icon(
                                onPressed: _getCurrentLocation,
                                icon: Icon(Icons.location_on),
                                label: Text('Définir'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 16),

                  // Description
                  CustomTextField(
                    controller: _descriptionController,
                    label: 'Description détaillée *',
                    hintText: 'Décrivez votre propriété en détail...',
                    maxLines: 5,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'La description est obligatoire';
                      }
                      if (value.length < 50) {
                        return 'La description doit contenir au moins 50 caractères';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 32),

                  // Bouton de soumission
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _submitProperty,
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        backgroundColor: AppTheme.primaryColor,
                      ),
                      child: _isLoading
                          ? LoadingIndicator()
                          : Text(
                              'Publier l\'annonce',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                  SizedBox(height: 16),
                ],
              ),
            ),
    );
  }

  Widget _buildPhotosSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Photos de la propriété',
              style: Theme.of(context).textTheme.displayMedium,
            ),
            SizedBox(height: 8),
            Text(
              'Ajoutez des photos de qualité pour attirer plus d\'acheteurs/locataires',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppTheme.greyColor,
                  ),
            ),
            SizedBox(height: 16),

            // Boutons d'ajout de photos
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickImages,
                    icon: Icon(Icons.photo_library),
                    label: Text('Galerie'),
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _takePhoto,
                    icon: Icon(Icons.camera_alt),
                    label: Text('Appareil photo'),
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),

            // Aperçu des images sélectionnées - MODIFIÉ: Support XFile
            if (_selectedImages.isEmpty)
              Container(
                height: 120,
                decoration: BoxDecoration(
                  border: Border.all(color: AppTheme.greyColor.withOpacity(0.3)),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.photo, size: 40, color: AppTheme.greyColor),
                      SizedBox(height: 8),
                      Text(
                        'Aucune photo sélectionnée',
                        style: TextStyle(color: AppTheme.greyColor),
                      ),
                    ],
                  ),
                ),
              )
            else
              GridView.builder(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                  childAspectRatio: 1,
                ),
                itemCount: _selectedImages.length,
                itemBuilder: (context, index) {
                  return Stack(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          // MODIFIÉ: Utiliser NetworkImage pour XFile
                          image: DecorationImage(
                            image: NetworkImage(_selectedImages[index].path),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      Positioned(
                        top: 4,
                        right: 4,
                        child: GestureDetector(
                          onTap: () => _removeImage(index),
                          child: Container(
                            padding: EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: Colors.black54,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.close,
                              size: 16,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),

            SizedBox(height: 8),
            if (_selectedImages.isNotEmpty)
              Text(
                '${_selectedImages.length} photo${_selectedImages.length > 1 ? 's' : ''} sélectionnée${_selectedImages.length > 1 ? 's' : ''}',
                style: TextStyle(
                  color: AppTheme.greyColor,
                  fontSize: 12,
                ),
              ),
          ],
        ),
      ),
    );
  }
}