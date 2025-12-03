import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import 'package:geolocator/geolocator.dart';
import '../../models/property.dart';
import '../../services/api_service.dart';
import '../../widgets/loading_indicator.dart';
import '../../theme/app_theme.dart';

class PropertiesMapScreen extends StatefulWidget {
  @override
  _PropertiesMapScreenState createState() => _PropertiesMapScreenState();
}

class _PropertiesMapScreenState extends State<PropertiesMapScreen> {
  final ApiService _apiService = ApiService();
  MapController? _mapController;
  LatLng? _currentPosition;
  List<Property> _properties = [];
  bool _isLoading = true;
  String? _error;
  List<Marker> _markers = [];

  // Contrôleurs pour les filtres
  final TextEditingController _radiusController = TextEditingController(text: '5');
  String _selectedTransactionType = 'Tous';
  String _selectedPropertyType = 'Tous';

  @override
  void initState() {
    super.initState();
    _initializeMap();
  }

  Future<void> _initializeMap() async {
    try {
      // Vérifier les permissions de localisation
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() {
          _error = 'Les services de localisation sont désactivés';
          _isLoading = false;
        });
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() {
            _error = 'Permission de localisation refusée';
            _isLoading = false;
          });
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        setState(() {
          _error = 'Permission de localisation définitivement refusée';
          _isLoading = false;
        });
        return;
      }

      // Obtenir la position actuelle
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      setState(() {
        _currentPosition = LatLng(position.latitude, position.longitude);
        _mapController = MapController();
      });

      // Charger les propriétés
      await _loadProperties();
      
      setState(() {
        _isLoading = false;
      });
    } catch (e) {
      print('Erreur de géolocalisation: $e');
      // Position par défaut (Tozeur) si la géolocalisation échoue
      setState(() {
        _currentPosition = LatLng(33.9184, 8.1336); // Tozeur, Tunisie
        _mapController = MapController();
        _isLoading = false;
      });
      await _loadProperties();
    }
  }

  Future<void> _loadProperties() async {
    final response = await _apiService.getProperties();
    if (response.success) {
      setState(() {
        _properties = response.data!;
        _updateMarkers();
      });
    } else {
      setState(() {
        _error = response.error;
      });
    }
  }

  void _updateMarkers() {
    _markers.clear();

    // Marqueur pour la position actuelle
    if (_currentPosition != null) {
      _markers.add(
        Marker(
          point: _currentPosition!,
          width: 40,
          height: 40,
          builder: (ctx) => Container(
            child: Icon(
              Icons.location_pin,
              color: Colors.blue,
              size: 40,
            ),
          ),
        ),
      );
    }

    // Marqueurs pour les propriétés
    for (var property in _properties) {
      if (property.latitude != null && property.longitude != null) {
        // Appliquer les filtres
        if (_shouldShowProperty(property)) {
          _markers.add(
            Marker(
              point: LatLng(property.latitude!, property.longitude!),
              width: 40,
              height: 40,
              builder: (ctx) => GestureDetector(
                onTap: () => _showPropertyDetails(property),
                child: Container(
                  child: Icon(
                    Icons.location_on,
                    color: property.transactionType.toLowerCase() == 'vente' 
                        ? Colors.red 
                        : Colors.green,
                    size: 40,
                  ),
                ),
              ),
            ),
          );
        }
      }
    }

    setState(() {});
  }

  bool _shouldShowProperty(Property property) {
    // Filtrer par distance
    if (_radiusController.text.isNotEmpty && _currentPosition != null) {
      final radius = double.tryParse(_radiusController.text) ?? 5.0;
      final distance = _calculateDistance(
        _currentPosition!.latitude,
        _currentPosition!.longitude,
        property.latitude!,
        property.longitude!,
      );
      
      if (distance > radius) return false;
    }

    // Filtrer par type de transaction
    if (_selectedTransactionType != 'Tous' && 
        property.transactionType != _selectedTransactionType) {
      return false;
    }

    // Filtrer par type de propriété
    if (_selectedPropertyType != 'Tous' && 
        property.propertyType != _selectedPropertyType) {
      return false;
    }

    return true;
  }

  double _calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    const double earthRadius = 6371; // km

    double dLat = _toRadians(lat2 - lat1);
    double dLon = _toRadians(lon2 - lon1);

    double a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_toRadians(lat1)) * cos(_toRadians(lat2)) * sin(dLon / 2) * sin(dLon / 2);
    double c = 2 * atan2(sqrt(a), sqrt(1 - a));

    return earthRadius * c;
  }

  double _toRadians(double degree) {
    return degree * pi / 180;
  }

  void _showPropertyDetails(Property property) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => _PropertyDetailsSheet(property: property),
    );
  }

  void _centerMapOnLocation() {
    if (_mapController != null && _currentPosition != null) {
      _mapController!.move(_currentPosition!, 15.0);
    }
  }

  void _applyFilters() {
    _updateMarkers();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Carte des propriétés'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(Icons.my_location),
            onPressed: _centerMapOnLocation,
            tooltip: 'Centrer sur ma position',
          ),
          IconButton(
            icon: Icon(Icons.filter_alt),
            onPressed: _showFiltersDialog,
            tooltip: 'Filtres',
          ),
        ],
      ),
      body: _isLoading
          ? Center(child: LoadingIndicator())
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error_outline, size: 64, color: AppTheme.greyColor),
                      SizedBox(height: 16),
                      Text(
                        _error!,
                        style: TextStyle(color: AppTheme.greyColor),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _initializeMap,
                        child: Text('Réessayer'),
                      ),
                    ],
                  ),
                )
              : _buildMap(),
    );
  }

  Widget _buildMap() {
    return Stack(
      children: [
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            center: _currentPosition ?? LatLng(33.9184, 8.1336),
            zoom: 12.0,
            maxZoom: 18.0,
            minZoom: 5.0,
          ),
          children: [
            // Couche de tuiles OpenStreetMap
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.tozeurestate.app',
              subdomains: ['a', 'b', 'c'],
            ),
            // Couche de marqueurs
            MarkerLayer(markers: _markers),
          ],
        ),
        // Bouton de localisation
        Positioned(
          bottom: 100,
          right: 16,
          child: FloatingActionButton(
            onPressed: _centerMapOnLocation,
            backgroundColor: Colors.white,
            child: Icon(Icons.my_location, color: AppTheme.primaryColor),
          ),
        ),
        // Info sur le nombre de propriétés
        if (_markers.length > 1)
          Positioned(
            top: 16,
            left: 16,
            right: 16,
            child: Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                '${_markers.length - 1} propriété(s) trouvée(s)',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryColor,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
      ],
    );
  }

  void _showFiltersDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Filtres de recherche'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _radiusController,
                decoration: InputDecoration(
                  labelText: 'Rayon de recherche (km)',
                  hintText: 'Entrez le rayon en kilomètres',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
              SizedBox(height: 16),
              
              DropdownButtonFormField<String>(
                value: _selectedTransactionType,
                decoration: InputDecoration(
                  labelText: 'Type de transaction',
                  border: OutlineInputBorder(),
                ),
                items: ['Tous', 'Vente', 'Location'].map((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  setState(() {
                    _selectedTransactionType = newValue!;
                  });
                },
              ),
              SizedBox(height: 16),
              
              DropdownButtonFormField<String>(
                value: _selectedPropertyType,
                decoration: InputDecoration(
                  labelText: 'Type de propriété',
                  border: OutlineInputBorder(),
                ),
                items: [
                  'Tous',
                  'Appartement',
                  'Villa',
                  'Maison',
                  'Terrain',
                  'Bureau',
                  'Commerce',
                  'Garage'
                ].map((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  setState(() {
                    _selectedPropertyType = newValue!;
                  });
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _applyFilters();
            },
            child: Text('Appliquer'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _radiusController.dispose();
    super.dispose();
  }
}

class _PropertyDetailsSheet extends StatelessWidget {
  final Property property;

  const _PropertyDetailsSheet({Key? key, required this.property}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          SizedBox(height: 16),
          
          if (property.images.isNotEmpty)
            Container(
              height: 150,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: AppTheme.greyColor.withOpacity(0.1),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  property.images.first.startsWith('http')
                      ? property.images.first
                      : 'http://localhost:8000${property.images.first}',
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Center(
                      child: Icon(Icons.home, size: 50, color: AppTheme.greyColor),
                    );
                  },
                ),
              ),
            ),
          SizedBox(height: 16),
          
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  property.title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                property.formattedPrice,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryColor,
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          
          Text(
            '${property.propertyType} • ${property.transactionType}',
            style: TextStyle(
              color: AppTheme.greyColor,
            ),
          ),
          SizedBox(height: 12),
          
          Row(
            children: [
              _buildDetailChip(Icons.aspect_ratio, '${property.surface.toInt()} m²'),
              SizedBox(width: 8),
              _buildDetailChip(Icons.king_bed, '${property.rooms} pièces'),
              SizedBox(width: 8),
              _buildDetailChip(Icons.bathtub, '${property.bathrooms} sdb'),
            ],
          ),
          SizedBox(height: 16),
          
          Row(
            children: [
              Icon(Icons.location_on, size: 16, color: AppTheme.greyColor),
              SizedBox(width: 4),
              Expanded(
                child: Text(
                  property.address,
                  style: TextStyle(
                    color: AppTheme.greyColor,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    // TODO: Naviguer vers les détails complets
                  },
                  child: Text('Voir les détails'),
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    // TODO: Contacter le propriétaire
                  },
                  child: Text('Contacter'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDetailChip(IconData icon, String text) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.primaryColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppTheme.primaryColor),
          SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              fontSize: 12,
              color: AppTheme.primaryColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}