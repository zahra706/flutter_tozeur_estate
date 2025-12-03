// lib/screens/properties/properties_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/property.dart';
import '../../services/api_service.dart';
import '../../widgets/property_card.dart';
import '../../widgets/loading_indicator.dart';
import 'filters_screen.dart';
import 'property_detail_screen.dart';
import 'add_property_screen.dart';
import '../../theme/app_theme.dart';

class PropertiesScreen extends StatefulWidget {
  @override
  _PropertiesScreenState createState() => _PropertiesScreenState();
}

class _PropertiesScreenState extends State<PropertiesScreen> {
  final ApiService _apiService = ApiService();
  List<Property> _properties = [];
  bool _isLoading = true;
  String? _error;

  Map<String, dynamic> _filters = {};

  @override
  void initState() {
    super.initState();
    _loadProperties();
  }

  Future<void> _loadProperties() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    final response = await _apiService.getProperties(
      propertyType: _filters['property_type'],
      transactionType: _filters['transaction_type'],
      minPrice: _filters['min_price'],
      maxPrice: _filters['max_price'],
      city: _filters['city'],
      rooms: _filters['rooms'],
      nearMe: _filters['near_me'],
      latitude: _filters['latitude'],
      longitude: _filters['longitude'],
      radius: _filters['radius'],
    );

    if (response.success) {
      setState(() {
        _properties = response.data!;
        _isLoading = false;
      });
    } else {
      setState(() {
        _error = response.error;
        _isLoading = false;
      });
    }
  }

  void _applyFilters(Map<String, dynamic> filters) {
    setState(() {
      _filters = filters;
    });
    _loadProperties();
  }

  String _getFilterSummary() {
    final List<String> activeFilters = [];
    
    if (_filters['property_type'] != null) {
      activeFilters.add(_filters['property_type']);
    }
    if (_filters['transaction_type'] != null) {
      activeFilters.add(_filters['transaction_type']);
    }
    if (_filters['city'] != null) {
      activeFilters.add(_filters['city']);
    }
    if (_filters['near_me'] == true) {
      activeFilters.add('Proche de moi (${_filters['radius']?.toStringAsFixed(1)} km)');
    }
    if (_filters['min_price'] != null || _filters['max_price'] != null) {
      final min = _filters['min_price'] ?? 0;
      final max = _filters['max_price'] ?? '∞';
      activeFilters.add('Prix: $min - $max TND');
    }
    if (_filters['rooms'] != null) {
      activeFilters.add('${_filters['rooms']} pièce(s)');
    }

    return activeFilters.isEmpty ? 'Aucun filtre actif' : activeFilters.join(' • ');
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            _filters['near_me'] == true ? Icons.location_off : Icons.home_work, 
            size: 64, 
            color: AppTheme.greyColor
          ),
          SizedBox(height: 16),
          Text(
            _filters['near_me'] == true 
                ? 'Aucune propriété dans ce rayon'
                : 'Aucune propriété trouvée',
            style: TextStyle(
              color: AppTheme.greyColor,
              fontSize: 16,
            ),
          ),
          SizedBox(height: 8),
          Text(
            _filters['near_me'] == true
                ? 'Élargissez le rayon de recherche ou modifiez les filtres'
                : 'Modifiez vos filtres ou réessayez plus tard',
            style: TextStyle(color: AppTheme.greyColor),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _filters = {};
              });
              _loadProperties();
            },
            child: Text('Réinitialiser les filtres'),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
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
            onPressed: _loadProperties,
            child: Text('Réessayer'),
          ),
        ],
      ),
    );
  }

  Widget _buildPropertiesList() {
    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: 16),
      itemCount: _properties.length,
      itemBuilder: (context, index) {
        final property = _properties[index];
        return PropertyCard(
          property: property,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => PropertyDetailScreen(property: property),
              ),
            );
          },
          showDistance: _filters['near_me'] == true,
          userLatitude: _filters['latitude'],
          userLongitude: _filters['longitude'],
        );
      },
    );
  }

  Widget _buildSearchHeader() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 50,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 4,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'Rechercher une propriété...',
                      prefixIcon: Icon(Icons.search, color: AppTheme.greyColor),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(horizontal: 16),
                    ),
                    onChanged: (value) {
                      // TODO: Implement search functionality
                      if (value.length >= 3) {
                        // Déclencher la recherche après 3 caractères
                      }
                    },
                  ),
                ),
              ),
              SizedBox(width: 12),
              Container(
                height: 50,
                width: 50,
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: IconButton(
                  icon: Icon(Icons.filter_list, color: Colors.white),
                  onPressed: () async {
                    final filters = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => FiltersScreen(initialFilters: _filters),
                      ),
                    );
                    if (filters != null) {
                      _applyFilters(filters);
                    }
                  },
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          // Résumé des filtres actifs
          if (_filters.isNotEmpty)
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.filter_alt, size: 16, color: AppTheme.primaryColor),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _getFilterSummary(),
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.primaryColor,
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _filters = {};
                      });
                      _loadProperties();
                    },
                    child: Icon(Icons.close, size: 16, color: AppTheme.primaryColor),
                  ),
                ],
              ),
            ),
          // Indicateur de recherche par proximité
          if (_filters['near_me'] == true)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                children: [
                  Icon(Icons.my_location, size: 14, color: AppTheme.primaryColor),
                  SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      'Affichage des propriétés triées par distance',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.primaryColor,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _filters['near_me'] == true ? 'Propriétés près de moi' : 'Recherche',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => AddPropertyScreen()),
          ).then((success) {
            if (success == true) {
              _loadProperties();
            }
          });
        },
        backgroundColor: AppTheme.primaryColor,
        child: Icon(Icons.add, color: Colors.white),
        tooltip: 'Ajouter une propriété',
      ),
      body: Column(
        children: [
          _buildSearchHeader(),
          Expanded(
            child: _isLoading
                ? Center(child: LoadingIndicator())
                : _error != null
                    ? _buildErrorState()
                    : _properties.isEmpty
                        ? _buildEmptyState()
                        : _buildPropertiesList(),
          ),
        ],
      ),
    );
  }
}