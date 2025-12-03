// lib/widgets/property_card.dart
import 'dart:math';
import 'package:flutter/material.dart';
import '../models/property.dart';
import '../../theme/app_theme.dart';

class PropertyCard extends StatefulWidget {
  final Property property;
  final VoidCallback onTap;
  final bool showFavoriteIcon;
  final VoidCallback? onFavoriteTap;
  final bool isFavorite;
  final bool showDistance;
  final double? userLatitude;
  final double? userLongitude;

  const PropertyCard({
    Key? key,
    required this.property,
    required this.onTap,
    this.showFavoriteIcon = false,
    this.onFavoriteTap,
    this.isFavorite = false,
    this.showDistance = false,
    this.userLatitude,
    this.userLongitude,
  }) : super(key: key);

  @override
  _PropertyCardState createState() => _PropertyCardState();
}

class _PropertyCardState extends State<PropertyCard> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  // Méthode pour calculer la distance entre l'utilisateur et la propriété
  double? _calculateDistance() {
    if (widget.userLatitude == null || 
        widget.userLongitude == null || 
        widget.property.latitude == null || 
        widget.property.longitude == null) {
      return null;
    }

    const double earthRadius = 6371; // Rayon de la Terre en km

    double dLat = _toRadians(widget.property.latitude! - widget.userLatitude!);
    double dLon = _toRadians(widget.property.longitude! - widget.userLongitude!);

    double a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_toRadians(widget.userLatitude!)) * 
        cos(_toRadians(widget.property.latitude!)) * 
        sin(dLon / 2) * sin(dLon / 2);
    double c = 2 * atan2(sqrt(a), sqrt(1 - a));

    return earthRadius * c;
  }

  double _toRadians(double degree) {
    return degree * pi / 180;
  }

  // Formater la distance pour l'affichage
  String _formatDistance(double distance) {
    if (distance < 1) {
      return '${(distance * 1000).toInt()} m';
    } else if (distance < 10) {
      return '${distance.toStringAsFixed(1)} km';
    } else {
      return '${distance.toInt()} km';
    }
  }

  @override
  Widget build(BuildContext context) {
    final double? distance = widget.showDistance ? _calculateDistance() : null;

    return Card(
      elevation: 2,
      margin: EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: widget.onTap,
        borderRadius: BorderRadius.circular(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Section Carrousel d'images
            Container(
              height: 200,
              width: double.infinity,
              child: _buildImageCarousel(distance),
            ),
            
            // Contenu informatif
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Titre et prix
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          widget.property.title,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textColor,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        widget.property.formattedPrice,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryColor,
                        ),
                      ),
                    ],
                  ),
                  
                  SizedBox(height: 4),
                  
                  // Type de propriété et ville
                  Row(
                    children: [
                      Icon(Icons.category, size: 14, color: AppTheme.greyColor),
                      SizedBox(width: 4),
                      Text(
                        widget.property.propertyType,
                        style: TextStyle(
                          fontSize: 14,
                          color: AppTheme.greyColor,
                        ),
                      ),
                      SizedBox(width: 8),
                      Icon(Icons.location_on, size: 14, color: AppTheme.greyColor),
                      SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          widget.property.city,
                          style: TextStyle(
                            fontSize: 14,
                            color: AppTheme.greyColor,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  
                  SizedBox(height: 12),
                  
                  // Détails (surface, pièces, salles de bain)
                  Row(
                    children: [
                      _buildDetailItem(
                        icon: Icons.aspect_ratio,
                        text: '${widget.property.surface.toInt()} m²',
                      ),
                      SizedBox(width: 16),
                      _buildDetailItem(
                        icon: Icons.king_bed,
                        text: '${widget.property.rooms} pièce${widget.property.rooms > 1 ? 's' : ''}',
                      ),
                      SizedBox(width: 16),
                      _buildDetailItem(
                        icon: Icons.bathtub,
                        text: '${widget.property.bathrooms} sdb',
                      ),
                    ],
                  ),
                  
                  SizedBox(height: 8),
                  
                  // Adresse et distance
                  Row(
                    children: [
                      Icon(Icons.pin_drop, size: 14, color: AppTheme.greyColor),
                      SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          widget.property.address,
                          style: TextStyle(
                            color: AppTheme.greyColor,
                            fontSize: 12,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  
                  // Affichage de la distance si disponible
                  if (distance != null) ...[
                    SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.near_me, size: 12, color: AppTheme.primaryColor),
                        SizedBox(width: 4),
                        Text(
                          'À ${_formatDistance(distance)} de vous',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppTheme.primaryColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageCarousel(double? distance) {
    final hasImages = widget.property.images.isNotEmpty;
    final images = widget.property.images;

    if (!hasImages) {
      return _buildPlaceholderImage();
    }

    return Stack(
      children: [
        // Carrousel d'images
        PageView.builder(
          controller: _pageController,
          itemCount: images.length,
          onPageChanged: (int page) {
            setState(() {
              _currentPage = page;
            });
          },
          itemBuilder: (context, index) {
            return _buildNetworkImage(images[index]);
          },
        ),
        
        // Indicateurs de page
        if (images.length > 1)
          Positioned(
            bottom: distance != null ? 28 : 12, // Ajuster la position si distance affichée
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(images.length, (index) {
                return Container(
                  width: 8,
                  height: 8,
                  margin: EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _currentPage == index 
                      ? Colors.white 
                      : Colors.white.withOpacity(0.5),
                  ),
                );
              }),
            ),
          ),
        
        // Badge nombre de photos
        if (images.length > 1)
          Positioned(
            top: 12,
            left: 12,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${_currentPage + 1}/${images.length}',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        
        // Badge type de transaction
        Positioned(
          top: 12,
          right: 12,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: _getTransactionTypeColor(widget.property.transactionType),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              widget.property.transactionType.toUpperCase(),
              style: TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        
        // Badge de distance
        if (distance != null)
          Positioned(
            bottom: 12,
            left: 12,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withOpacity(0.9),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.near_me, size: 12, color: Colors.white),
                  SizedBox(width: 4),
                  Text(
                    _formatDistance(distance),
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        
        // Icone favori
        if (widget.showFavoriteIcon)
          Positioned(
            top: 50,
            right: 12,
            child: GestureDetector(
              onTap: widget.onFavoriteTap,
              child: Container(
                padding: EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 4,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Icon(
                  widget.isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: widget.isFavorite ? Colors.red : AppTheme.greyColor,
                  size: 20,
                ),
              ),
            ),
          ),
        
        // Indicateur de disponibilité
        if (!widget.property.isAvailable)
          Positioned(
            bottom: distance != null ? 50 : 40,
            left: 12,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.9),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'NON DISPONIBLE',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildNetworkImage(String imagePath) {
    String imageUrl;
    if (imagePath.startsWith('http')) {
      imageUrl = imagePath;
    } else if (imagePath.startsWith('/uploads')) {
      imageUrl = 'http://localhost:8000$imagePath';
    } else {
      imageUrl = 'http://localhost:8000/uploads/$imagePath';
    }

    return ClipRRect(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      child: Image.network(
        imageUrl,
        fit: BoxFit.cover,
        width: double.infinity,
        height: 200,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Container(
            color: AppTheme.greyColor.withOpacity(0.1),
            child: Center(
              child: CircularProgressIndicator(
                value: loadingProgress.expectedTotalBytes != null
                    ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                    : null,
                color: AppTheme.primaryColor,
              ),
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) {
          print('❌ Erreur image: $error');
          return _buildPlaceholderImage();
        },
      ),
    );
  }

  Widget _buildPlaceholderImage() {
    return Container(
      height: 200,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        color: AppTheme.greyColor.withOpacity(0.1),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _getPropertyTypeIcon(widget.property.propertyType),
              size: 50,
              color: AppTheme.greyColor,
            ),
            SizedBox(height: 8),
            Text(
              'Aucune image disponible',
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

  Widget _buildDetailItem({required IconData icon, required String text}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: AppTheme.greyColor),
        SizedBox(width: 4),
        Text(
          text,
          style: TextStyle(
            fontSize: 14,
            color: AppTheme.textColor,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Color _getTransactionTypeColor(String transactionType) {
    switch (transactionType.toLowerCase()) {
      case 'vente':
        return Colors.green;
      case 'location':
        return Colors.blue;
      default:
        return AppTheme.primaryColor;
    }
  }

  IconData _getPropertyTypeIcon(String propertyType) {
    switch (propertyType.toLowerCase()) {
      case 'appartement':
        return Icons.apartment;
      case 'villa':
        return Icons.villa;
      case 'maison':
        return Icons.house;
      case 'terrain':
        return Icons.landscape;
      case 'bureau':
        return Icons.business_center;
      case 'commerce':
        return Icons.store;
      case 'garage':
        return Icons.garage;
      default:
        return Icons.home;
    }
  }
}