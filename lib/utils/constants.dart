// lib/utils/constants.dart
class AppConstants {
  // URLs API
  static const String baseUrl = 'http://10.0.2.2:8000';
  
  // Storage keys
  static const String tokenKey = 'auth_token';
  static const String userKey = 'user_data';
  
  // Property types
  static const List<String> propertyTypes = [
    'Appartement',
    'Villa',
    'Maison',
    'Terrain',
    'Bureau',
    'Commerce',
    'Garage',
  ];
  
  // Transaction types
  static const List<String> transactionTypes = [
    'Vente',
    'Location',
  ];
  
  // Cities in Tozeur region
  static const List<String> cities = [
    'Tozeur',
    'Nefta',
    'Degache',
    'Hazoua',
    'Hezil',
    'Tamaghza',
  ];
  
  // Room options
  static const List<int> roomOptions = [1, 2, 3, 4, 5, 6];
  
  // Bathroom options
  static const List<int> bathroomOptions = [1, 2, 3, 4, 5];
}

class AppRoutes {
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String properties = '/properties';
  static const String propertyDetail = '/property-detail';
  static const String addProperty = '/add-property';
  static const String favorites = '/favorites';
  static const String messages = '/messages';
  static const String chat = '/chat';
  static const String profile = '/profile';
  static const String filters = '/filters';
}