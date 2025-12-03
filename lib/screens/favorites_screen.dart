// lib/screens/favorites_screen.dart
import 'package:flutter/material.dart';
import '../models/property.dart';
import '../services/api_service.dart';
import '../widgets/property_card.dart';
import '../widgets/loading_indicator.dart';
import './properties/property_detail_screen.dart';
import '../../theme/app_theme.dart';
class FavoritesScreen extends StatefulWidget {
  @override
  _FavoritesScreenState createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  final ApiService _apiService = ApiService();
  List<Property> _favorites = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    final response = await _apiService.getFavorites();

    if (response.success) {
      setState(() {
        _favorites = response.data!;
        _isLoading = false;
      });
    } else {
      setState(() {
        _error = response.error;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
                        onPressed: _loadFavorites,
                        child: Text('Réessayer'),
                      ),
                    ],
                  ),
                )
              : _favorites.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.favorite_border, size: 64, color: AppTheme.greyColor),
                          SizedBox(height: 16),
                          Text(
                            'Aucun favori',
                            style: TextStyle(
                              color: AppTheme.greyColor,
                              fontSize: 16,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Ajoutez des propriétés à vos favoris\npour les retrouver facilement',
                            style: TextStyle(color: AppTheme.greyColor),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _loadFavorites,
                      child: ListView.builder(
                        padding: EdgeInsets.all(16),
                        itemCount: _favorites.length,
                        itemBuilder: (context, index) {
                          final property = _favorites[index];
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
                          );
                        },
                      ),
                    ),
    );
  }
}