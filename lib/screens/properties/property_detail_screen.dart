// lib/screens/properties/property_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/property.dart';
import '../../services/api_service.dart';
import '../../services/auth_service.dart';
import '../../widgets/loading_indicator.dart';
import '../../theme/app_theme.dart';

class PropertyDetailScreen extends StatefulWidget {
  final Property property;

  const PropertyDetailScreen({Key? key, required this.property}) : super(key: key);

  @override
  _PropertyDetailScreenState createState() => _PropertyDetailScreenState();
}

class _PropertyDetailScreenState extends State<PropertyDetailScreen> {
  final ApiService _apiService = ApiService();
  final PageController _pageController = PageController();
  int _currentPage = 0;
  bool _isFavorite = false;
  bool _isLoadingFavorite = false;

  @override
  void initState() {
    super.initState();
    _checkIfFavorite();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _checkIfFavorite() async {
    setState(() {
      _isLoadingFavorite = true;
    });

    final response = await _apiService.getFavorites();
    if (response.success) {
      final favorites = response.data!;
      setState(() {
        _isFavorite = favorites.any((fav) => fav.id == widget.property.id);
        _isLoadingFavorite = false;
      });
    } else {
      setState(() {
        _isLoadingFavorite = false;
      });
    }
  }

  Future<void> _toggleFavorite() async {
    if (_isLoadingFavorite) return;

    setState(() {
      _isLoadingFavorite = true;
    });

    if (_isFavorite) {
      final response = await _apiService.removeFromFavorites(widget.property.id);
      if (response.success) {
        setState(() {
          _isFavorite = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Retiré des favoris')),
        );
      }
    } else {
      final response = await _apiService.addToFavorites(widget.property.id);
      if (response.success) {
        setState(() {
          _isFavorite = true;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ajouté aux favoris')),
        );
      }
    }

    setState(() {
      _isLoadingFavorite = false;
    });
  }

  void _contactOwner() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => ContactBottomSheet(property: widget.property),
    );
  }

  void _goToNextPage() {
    if (_currentPage < widget.property.images.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _goToPreviousPage() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  // Méthode pour construire l'URL de la photo de profil
  String _buildProfilePictureUrl(String? profilePicture) {
    if (profilePicture == null || profilePicture.isEmpty) {
      return '';
    }
    
    if (profilePicture.startsWith('http')) {
      return profilePicture;
    } else if (profilePicture.startsWith('/uploads')) {
      return 'http://localhost:8000$profilePicture';
    } else {
      return 'http://localhost:8000/uploads/$profilePicture';
    }
  }

  // Widget pour afficher la photo de profil du propriétaire
  Widget _buildOwnerAvatar() {
    final owner = widget.property.owner;
    final profilePictureUrl = _buildProfilePictureUrl(owner.profilePicture);

    if (profilePictureUrl.isNotEmpty) {
      return CircleAvatar(
        radius: 30,
        backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
        backgroundImage: NetworkImage(profilePictureUrl),
        onBackgroundImageError: (exception, stackTrace) {
          // En cas d'erreur de chargement de l'image, afficher l'avatar par défaut
          setState(() {});
        },
        child: profilePictureUrl.isEmpty 
            ? Text(
                owner.fullName[0],
                style: const TextStyle(
                  color: AppTheme.primaryColor,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              )
            : null,
      );
    } else {
      // Avatar par défaut avec la première lettre du nom
      return CircleAvatar(
        radius: 30,
        backgroundColor: AppTheme.primaryColor,
        child: Text(
          owner.fullName[0],
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
    }
  }

  Widget _buildImageCarousel() {
    final property = widget.property;
    final hasImages = property.images.isNotEmpty;
    final images = property.images;

    if (!hasImages) {
      return _buildPlaceholderImage();
    }

    return Stack(
      children: [
        // Carrousel d'images avec GestureDetector pour meilleure détection
        GestureDetector(
          onHorizontalDragEnd: (details) {
            if (details.primaryVelocity! > 0) {
              // Swipe vers la droite - image précédente
              _goToPreviousPage();
            } else if (details.primaryVelocity! < 0) {
              // Swipe vers la gauche - image suivante
              _goToNextPage();
            }
          },
          child: Container(
            height: 400,
            child: PageView.builder(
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
          ),
        ),
        
        // Gradient overlay pour améliorer la lisibilité
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: Container(
            height: 100,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withOpacity(0.5),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
        
        // Flèche gauche pour navigation
        if (images.length > 1 && _currentPage > 0)
          Positioned(
            left: 16,
            top: 0,
            bottom: 0,
            child: Center(
              child: GestureDetector(
                onTap: _goToPreviousPage,
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: const BoxDecoration(
                    color: Colors.black54,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.chevron_left,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
              ),
            ),
          ),
        
        // Flèche droite pour navigation
        if (images.length > 1 && _currentPage < images.length - 1)
          Positioned(
            right: 16,
            top: 0,
            bottom: 0,
            child: Center(
              child: GestureDetector(
                onTap: _goToNextPage,
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: const BoxDecoration(
                    color: Colors.black54,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.chevron_right,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
              ),
            ),
          ),
        
        // Indicateurs de page
        if (images.length > 1)
          Positioned(
            bottom: 20,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(images.length, (index) {
                return GestureDetector(
                  onTap: () {
                    _pageController.animateToPage(
                      index,
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                    );
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    width: _currentPage == index ? 20 : 8,
                    height: 8,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      shape: _currentPage == index ? BoxShape.rectangle : BoxShape.circle,
                      borderRadius: _currentPage == index ? BorderRadius.circular(4) : null,
                      color: _currentPage == index 
                        ? AppTheme.primaryColor 
                        : Colors.white.withOpacity(0.7),
                    ),
                  ),
                );
              }),
            ),
          ),
        
        // Compteur de photos
        if (images.length > 1)
          Positioned(
            top: MediaQuery.of(context).padding.top + 16,
            left: images.length > 1 ? 80 : 16, // Décaler si les flèches sont présentes
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                '${_currentPage + 1}/${images.length}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        
        // Bouton retour
        Positioned(
          top: MediaQuery.of(context).padding.top + 16,
          left: 16,
          child: Container(
            decoration: const BoxDecoration(
              color: Colors.black54,
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ),
        
        // Bouton favori
        Positioned(
          top: MediaQuery.of(context).padding.top + 16,
          right: 16,
          child: Container(
            decoration: const BoxDecoration(
              color: Colors.black54,
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: _isLoadingFavorite
                  ? const LoadingIndicator(size: 20)
                  : Icon(
                      _isFavorite ? Icons.favorite : Icons.favorite_border,
                      color: _isFavorite ? Colors.red : Colors.white,
                    ),
              onPressed: _toggleFavorite,
            ),
          ),
        ),
        
        // Badge type de transaction
        Positioned(
          bottom: 60,
          left: 16,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: _getTransactionTypeColor(property.transactionType),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              property.transactionType.toUpperCase(),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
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

    return Image.network(
      imageUrl,
      fit: BoxFit.cover,
      width: double.infinity,
      height: 400,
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
        return _buildPlaceholderImage();
      },
    );
  }

  Widget _buildPlaceholderImage() {
    return Container(
      height: 400,
      width: double.infinity,
      color: AppTheme.greyColor.withOpacity(0.1),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _getPropertyTypeIcon(widget.property.propertyType),
              size: 80,
              color: AppTheme.greyColor,
            ),
            const SizedBox(height: 16),
            const Text(
              'Aucune image disponible',
              style: TextStyle(
                color: AppTheme.greyColor,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final property = widget.property;

    return Scaffold(
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            expandedHeight: 400,
            flexibleSpace: LayoutBuilder(
              builder: (context, constraints) {
                return _buildImageCarousel();
              },
            ),
            pinned: true,
            floating: true,
            backgroundColor: Colors.transparent,
            elevation: 0,
            automaticallyImplyLeading: false,
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Titre et prix
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          property.title,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textColor,
                          ),
                        ),
                      ),
                      Text(
                        property.formattedPrice,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    property.typeDisplay,
                    style: const TextStyle(
                      fontSize: 16,
                      color: AppTheme.greyColor,
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // Détails principaux
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildDetailItem(
                          Icons.aspect_ratio, 
                          'Surface', 
                          '${property.surface.toInt()} m²'
                        ),
                        _buildDetailItem(
                          Icons.king_bed, 
                          'Pièces', 
                          '${property.rooms}'
                        ),
                        _buildDetailItem(
                          Icons.bathtub, 
                          'Salles de bain', 
                          '${property.bathrooms}'
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  
                  // Description
                  const Text(
                    'Description',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textColor,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      property.description,
                      style: const TextStyle(
                        fontSize: 16,
                        height: 1.5,
                        color: AppTheme.textColor,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  
                  // Adresse
                  const Text(
                    'Adresse',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textColor,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.location_on, color: AppTheme.primaryColor),
                    ),
                    title: Text(
                      property.address,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    subtitle: Text(
                      property.city,
                      style: const TextStyle(
                        color: AppTheme.greyColor,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  
                  // Propriétaire - SECTION CORRIGÉE
                  const Text(
                    'Propriétaire',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textColor,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        // Avatar avec photo de profil
                        _buildOwnerAvatar(),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                property.owner.fullName,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                property.owner.phone ?? 'Téléphone non renseigné',
                                style: const TextStyle(
                                  color: AppTheme.greyColor,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                property.owner.email,
                                style: const TextStyle(
                                  color: AppTheme.greyColor,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomBar(),
    );
  }

  Widget _buildDetailItem(IconData icon, String title, String value) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppTheme.primaryColor.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: AppTheme.primaryColor, size: 24),
        ),
        const SizedBox(height: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 12,
            color: AppTheme.greyColor,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppTheme.textColor,
          ),
        ),
      ],
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            // Bouton favori
            Container(
              decoration: BoxDecoration(
                color: AppTheme.greyColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: IconButton(
                icon: _isLoadingFavorite
                    ? const LoadingIndicator(size: 20)
                    : Icon(
                        _isFavorite ? Icons.favorite : Icons.favorite_border,
                        color: _isFavorite ? Colors.red : AppTheme.greyColor,
                        size: 24,
                      ),
                onPressed: _toggleFavorite,
              ),
            ),
            const SizedBox(width: 12),
            
            // Bouton contact
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _contactOwner,
                icon: const Icon(Icons.message, size: 20),
                label: const Text(
                  'Contacter le propriétaire',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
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

class ContactBottomSheet extends StatefulWidget {
  final Property property;

  const ContactBottomSheet({Key? key, required this.property}) : super(key: key);

  @override
  _ContactBottomSheetState createState() => _ContactBottomSheetState();
}

class _ContactBottomSheetState extends State<ContactBottomSheet> {
  final _messageController = TextEditingController();
  final _apiService = ApiService();
  bool _isSending = false;

  Future<void> _sendMessage() async {
    if (_messageController.text.isEmpty) return;

    setState(() {
      _isSending = true;
    });

    final response = await _apiService.sendMessage(
      widget.property.owner.id,
      widget.property.id,
      _messageController.text,
    );

    setState(() {
      _isSending = false;
    });

    if (response.success) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Message envoyé avec succès')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: ${response.error}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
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
          const SizedBox(height: 16),
          const Text(
            'Contacter le propriétaire',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppTheme.textColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Envoyez un message à ${widget.property.owner.fullName} concernant "${widget.property.title}"',
            style: const TextStyle(
              color: AppTheme.greyColor,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _messageController,
            maxLines: 5,
            decoration: InputDecoration(
              hintText: 'Bonjour, je suis intéressé par votre propriété...',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppTheme.greyColor),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppTheme.primaryColor),
              ),
              contentPadding: const EdgeInsets.all(16),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isSending ? null : _sendMessage,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: _isSending 
                  ? const LoadingIndicator()
                  : const Text(
                      'Envoyer le message',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
            ),
          ),
          SizedBox(height: MediaQuery.of(context).viewInsets.bottom),
        ],
      ),
    );
  }
}