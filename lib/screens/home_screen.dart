// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import 'properties/properties_screen.dart';
import 'favorites_screen.dart';
import 'messages/messages_screen.dart';
import 'profile_screen.dart';
import 'maps/properties_map_screen.dart';
import 'properties/add_property_screen.dart';
import '../../theme/app_theme.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    PropertiesScreen(),
    FavoritesScreen(),
    MessagesScreen(),
    ProfileScreen(),
  ];

  final List<String> _titles = [
    'Recherche',
    'Favoris',
    'Messages',
    'Profil',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            // Logo personnalisé
            Container(
              width: 32,
              height: 32,
              margin: EdgeInsets.only(right: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                image: DecorationImage(
                  image: AssetImage('assets/images/toz.jpg'),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            // Texte modifié pour afficher "Tozeur Estate" et le slogan
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tozeur Estate',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Trouvez votre propriété idéale',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white.withOpacity(0.8),
                  ),
                ),
              ],
            ),
          ],
        ),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: _currentIndex == 0
            ? [
                IconButton(
                  icon: Icon(Icons.search),
                  onPressed: _showSearchDialog,
                ),
              ]
            : null,
      ),
      body: _screens[_currentIndex],
      // Deux FAB séparés et élégants
      floatingActionButton: _currentIndex == 0 ? _buildFloatingActions() : null,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppTheme.primaryColor,
        unselectedItemColor: AppTheme.greyColor,
        items: [
          BottomNavigationBarItem(
            icon: Icon(Icons.search),
            label: 'Recherche',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite_border),
            activeIcon: Icon(Icons.favorite),
            label: 'Favoris',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.message_outlined),
            activeIcon: Icon(Icons.message),
            label: 'Messages',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }

  Widget _buildFloatingActions() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // FAB pour la carte - EN DESSOUS
        Container(
          margin: EdgeInsets.only(bottom: 16),
          child: FloatingActionButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => PropertiesMapScreen()),
              );
            },
            heroTag: "map_fab", // Important pour éviter les conflits
            child: Icon(Icons.map, color: Colors.white),
            backgroundColor: AppTheme.accentColor,
            tooltip: 'Voir sur la carte',
            elevation: 4,
          ),
        ),
        // FAB principal pour ajouter une propriété
        FloatingActionButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => AddPropertyScreen()),
            );
          },
          heroTag: "add_fab", // Important pour éviter les conflits
          child: Icon(Icons.add, color: Colors.white),
          backgroundColor: AppTheme.primaryColor,
          tooltip: 'Ajouter une propriété',
          elevation: 6,
        ),
      ],
    );
  }

  void _showSearchDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Recherche avancée'),
        content: Text('Fonctionnalité en cours de développement...'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Fermer'),
          ),
        ],
      ),
    );
  }
}