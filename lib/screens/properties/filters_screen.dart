// lib/screens/properties/filters_screen.dart
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../../services/api_service.dart';
import '../../widgets/custom_textfield.dart';
import '../../theme/app_theme.dart';

class FiltersScreen extends StatefulWidget {
  final Map<String, dynamic> initialFilters;

  const FiltersScreen({Key? key, required this.initialFilters}) : super(key: key);

  @override
  _FiltersScreenState createState() => _FiltersScreenState();
}

class _FiltersScreenState extends State<FiltersScreen> {
  final ApiService _apiService = ApiService();
  final _formKey = GlobalKey<FormState>();

  String? _propertyType;
  String? _transactionType;
  String? _city;
  double? _minPrice;
  double? _maxPrice;
  int? _rooms;
  bool _nearMe = false;
  double? _radius;
  Position? _currentPosition;

  List<String> _cities = [];
  bool _isLoadingCities = true;
  bool _isLoadingLocation = false;

  // Contrôleurs pour les champs de texte
  final TextEditingController _minPriceController = TextEditingController();
  final TextEditingController _maxPriceController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadCities();
    _initializeFilters();
  }

  void _initializeFilters() {
    _propertyType = widget.initialFilters['property_type'];
    _transactionType = widget.initialFilters['transaction_type'];
    _city = widget.initialFilters['city'];
    _minPrice = widget.initialFilters['min_price'];
    _maxPrice = widget.initialFilters['max_price'];
    _rooms = widget.initialFilters['rooms'];
    _nearMe = widget.initialFilters['near_me'] ?? false;
    _radius = widget.initialFilters['radius'] ?? 10.0;

    // Initialiser les contrôleurs de texte
    if (_minPrice != null) {
      _minPriceController.text = _minPrice!.toStringAsFixed(0);
    }
    if (_maxPrice != null) {
      _maxPriceController.text = _maxPrice!.toStringAsFixed(0);
    }
  }

  Future<void> _loadCities() async {
    final response = await _apiService.getCities();
    if (response.success) {
      setState(() {
        _cities = response.data!;
        _isLoadingCities = false;
      });
    } else {
      setState(() {
        _isLoadingCities = false;
      });
    }
  }

  Future<void> _getCurrentLocation() async {
    setState(() {
      _isLoadingLocation = true;
    });

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Les services de localisation sont désactivés')),
        );
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Permission de localisation refusée')),
          );
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Permission de localisation définitivement refusée')),
        );
        return;
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
      );

      setState(() {
        _currentPosition = position;
        _nearMe = true;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Localisation obtenue avec succès')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur lors de la récupération de la localisation: $e')),
      );
    } finally {
      setState(() {
        _isLoadingLocation = false;
      });
    }
  }

  void _applyFilters() {
    final filters = <String, dynamic>{};
    if (_propertyType != null) filters['property_type'] = _propertyType;
    if (_transactionType != null) filters['transaction_type'] = _transactionType;
    if (_city != null) filters['city'] = _city;
    if (_minPrice != null) filters['min_price'] = _minPrice;
    if (_maxPrice != null) filters['max_price'] = _maxPrice;
    if (_rooms != null) filters['rooms'] = _rooms;
    
    // Ajouter les filtres de proximité
    if (_nearMe && _currentPosition != null) {
      filters['near_me'] = true;
      filters['latitude'] = _currentPosition!.latitude;
      filters['longitude'] = _currentPosition!.longitude;
      filters['radius'] = _radius ?? 10.0;
    }

    Navigator.pop(context, filters);
  }

  void _resetFilters() {
    setState(() {
      _propertyType = null;
      _transactionType = null;
      _city = null;
      _minPrice = null;
      _maxPrice = null;
      _rooms = null;
      _nearMe = false;
      _radius = 10.0;
      _currentPosition = null;
      
      // Réinitialiser les contrôleurs de texte
      _minPriceController.clear();
      _maxPriceController.clear();
    });
  }

  @override
  void dispose() {
    _minPriceController.dispose();
    _maxPriceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Filtres'),
        actions: [
          TextButton(
            onPressed: _resetFilters,
            child: const Text(
              'Réinitialiser',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Filtre de proximité
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.location_on, color: AppTheme.primaryColor),
                        const SizedBox(width: 8),
                        Text(
                          'Recherche par proximité',
                          style: Theme.of(context).textTheme.displayMedium,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    
                    // Bouton pour obtenir la localisation
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _isLoadingLocation ? null : _getCurrentLocation,
                            icon: _isLoadingLocation 
                                ? SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  )
                                : const Icon(Icons.my_location),
                            label: Text(_currentPosition != null 
                                ? 'Localisation obtenue' 
                                : 'Utiliser ma position'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    
                    // Switch pour activer/désactiver la recherche près de moi
                    SwitchListTile(
                      title: const Text('Rechercher près de moi'),
                      subtitle: _currentPosition != null
                          ? Text('Rayon: ${_radius?.toStringAsFixed(1)} km')
                          : const Text('Activez d\'abord votre localisation'),
                      value: _nearMe && _currentPosition != null,
                      onChanged: _currentPosition != null
                          ? (value) {
                              setState(() {
                                _nearMe = value;
                              });
                            }
                          : null,
                      secondary: const Icon(Icons.near_me),
                    ),
                    
                    // Sélecteur de rayon
                    if (_nearMe && _currentPosition != null) ...[
                      const SizedBox(height: 16),
                      const Text('Rayon de recherche (km)'),
                      Slider(
                        value: _radius ?? 10.0,
                        min: 1.0,
                        max: 50.0,
                        divisions: 49,
                        label: '${_radius?.toStringAsFixed(1)} km',
                        onChanged: (value) {
                          setState(() {
                            _radius = value;
                          });
                        },
                      ),
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('1 km'),
                          Text('25 km'),
                          Text('50 km'),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Type de propriété
            Text(
              'Type de propriété',
              style: Theme.of(context).textTheme.displayMedium,
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: _propertyType,
              items: const [
                DropdownMenuItem(value: null, child: Text('Tous les types')),
                DropdownMenuItem(value: 'Appartement', child: Text('Appartement')),
                DropdownMenuItem(value: 'Villa', child: Text('Villa')),
                DropdownMenuItem(value: 'Maison', child: Text('Maison')),
                DropdownMenuItem(value: 'Terrain', child: Text('Terrain')),
                DropdownMenuItem(value: 'Bureau', child: Text('Bureau')),
              ],
              onChanged: (value) {
                setState(() {
                  _propertyType = value;
                });
              },
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 0),
              ),
            ),
            const SizedBox(height: 16),

            // Type de transaction
            Text(
              'Type de transaction',
              style: Theme.of(context).textTheme.displayMedium,
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: _transactionType,
              items: const [
                DropdownMenuItem(value: null, child: Text('Toutes les transactions')),
                DropdownMenuItem(value: 'Vente', child: Text('Vente')),
                DropdownMenuItem(value: 'Location', child: Text('Location')),
              ],
              onChanged: (value) {
                setState(() {
                  _transactionType = value;
                });
              },
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 0),
              ),
            ),
            const SizedBox(height: 16),

            // Ville (désactivé si recherche par proximité)
            Text(
              'Ville',
              style: Theme.of(context).textTheme.displayMedium,
            ),
            const SizedBox(height: 8),
            _isLoadingCities
                ? const CircularProgressIndicator()
                : DropdownButtonFormField<String>(
                    value: _city,
                    items: [
                      const DropdownMenuItem(value: null, child: Text('Toutes les villes')),
                      ..._cities.map((city) => DropdownMenuItem(value: city, child: Text(city))),
                    ],
                    onChanged: _nearMe ? null : (value) {
                      setState(() {
                        _city = value;
                      });
                    },
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                    ),
                  ),
            if (_nearMe) 
              const Padding(
                padding: EdgeInsets.only(top: 4),
                child: Text(
                  'La recherche par ville est désactivée lorsque "Rechercher près de moi" est activé',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppTheme.greyColor,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            const SizedBox(height: 16),

            // Prix
            Text(
              'Prix (TND)',
              style: Theme.of(context).textTheme.displayMedium,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: CustomTextField(
                    controller: _minPriceController,
                    label: 'Min',
                    hintText: '0',
                    keyboardType: TextInputType.number,
                    onChanged: (value) {
                      _minPrice = value.isNotEmpty ? double.tryParse(value) : null;
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: CustomTextField(
                    controller: _maxPriceController,
                    label: 'Max',
                    hintText: '1000000',
                    keyboardType: TextInputType.number,
                    onChanged: (value) {
                      _maxPrice = value.isNotEmpty ? double.tryParse(value) : null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Nombre de pièces
            Text(
              'Nombre de pièces',
              style: Theme.of(context).textTheme.displayMedium,
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<int>(
              value: _rooms,
              items: const [
                DropdownMenuItem(value: null, child: Text('Toutes')),
                DropdownMenuItem(value: 1, child: Text('1 pièce')),
                DropdownMenuItem(value: 2, child: Text('2 pièces')),
                DropdownMenuItem(value: 3, child: Text('3 pièces')),
                DropdownMenuItem(value: 4, child: Text('4 pièces')),
                DropdownMenuItem(value: 5, child: Text('5 pièces et plus')),
              ],
              onChanged: (value) {
                setState(() {
                  _rooms = value;
                });
              },
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 0),
              ),
            ),
            const SizedBox(height: 32),

            // Boutons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Annuler'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _applyFilters,
                    child: const Text('Appliquer'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}