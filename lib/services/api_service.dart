// lib/services/api_service.dart
import 'dart:convert';
import 'dart:io'; // Ajout pour File
import 'dart:math';
import 'package:http/http.dart' as http;
import '../models/user.dart';
import '../models/property.dart';
import '../models/message.dart';
import '../models/api_response.dart';
import 'storage_service.dart';
import '../../theme/app_theme.dart';
import 'package:cross_file/cross_file.dart';
class ApiService {
  static const String baseUrl = 'http://localhost:8000'; // Pour Android emulator
  // static const String baseUrl = 'http://localhost:8000'; // Pour iOS/Web
  // static const String baseUrl = 'http://192.168.1.XXX:8000'; // Pour device physique

  final StorageService _storageService = StorageService();

  Future<Map<String, String>> _getHeaders() async {
    final token = await _storageService.getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // Auth methods
  Future<ApiResponse<Map<String, dynamic>>> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/token'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'email': email,
          'password': password,
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        await _storageService.saveToken(data['access_token']);
        return ApiResponse.success(data);
      } else {
        return ApiResponse.error('Email ou mot de passe incorrect');
      }
    } catch (e) {
      return ApiResponse.error('Erreur de connexion: $e');
    }
  }

  Future<ApiResponse<User>> register(String email, String password, String fullName, String phone) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/register'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'email': email,
          'password': password,
          'full_name': fullName,
          'phone': phone,
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return ApiResponse.success(User.fromJson(data));
      } else {
        final error = json.decode(response.body);
        return ApiResponse.error(error['detail'] ?? 'Erreur d\'inscription');
      }
    } catch (e) {
      return ApiResponse.error('Erreur de connexion: $e');
    }
  }

  Future<ApiResponse<User>> getCurrentUser() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/users/me'),
        headers: await _getHeaders(),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return ApiResponse.success(User.fromJson(data));
      } else {
        return ApiResponse.error('Erreur de récupération du profil');
      }
    } catch (e) {
      return ApiResponse.error('Erreur de connexion: $e');
    }
  }

  // Property methods
  Future<ApiResponse<List<Property>>> getProperties({
  String? propertyType,
  String? transactionType,
  double? minPrice,
  double? maxPrice,
  String? city,
  int? rooms,
  bool? nearMe,
  double? latitude,
  double? longitude,
  double? radius,
}) async {
  try {
    final params = <String, String>{};
    if (propertyType != null) params['property_type'] = propertyType;
    if (transactionType != null) params['transaction_type'] = transactionType;
    if (minPrice != null) params['min_price'] = minPrice.toString();
    if (maxPrice != null) params['max_price'] = maxPrice.toString();
    if (city != null) params['city'] = city;
    if (rooms != null) params['rooms'] = rooms.toString();
    
    // Ajouter les paramètres de proximité
    if (nearMe == true && latitude != null && longitude != null) {
      params['near_me'] = 'true';
      params['latitude'] = latitude.toString();
      params['longitude'] = longitude.toString();
      if (radius != null) params['radius'] = radius.toString();
    }

    final uri = Uri.parse('$baseUrl/properties').replace(queryParameters: params);
    final response = await http.get(uri, headers: await _getHeaders());

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      List<Property> properties = data.map((json) => Property.fromJson(json)).toList();
      
      // Si recherche par proximité, trier par distance
      if (nearMe == true && latitude != null && longitude != null) {
        properties = _sortPropertiesByDistance(properties, latitude, longitude);
      }
      
      return ApiResponse.success(properties);
    } else {
      return ApiResponse.error('Erreur de chargement des propriétés');
    }
  } catch (e) {
    return ApiResponse.error('Erreur de connexion: $e');
  }
}



List<Property> _sortPropertiesByDistance(List<Property> properties, double userLat, double userLon) {
  // Créer une liste avec les propriétés et leurs distances
  final List<Map<String, dynamic>> propertiesWithDistance = properties.map((property) {
    double distance = 0.0;
    if (property.latitude != null && property.longitude != null) {
      distance = _calculateDistance(
        userLat, userLon, property.latitude!, property.longitude!
      );
    }
    return {
      'property': property,
      'distance': distance,
    };
  }).toList();

  // Trier par distance croissante
  propertiesWithDistance.sort((a, b) {
    return (a['distance'] as double).compareTo(b['distance'] as double);
  });

  // Retourner seulement les propriétés triées
  return propertiesWithDistance.map((item) => item['property'] as Property).toList();
}

// Méthode utilitaire pour calculer la distance entre deux points GPS
double _calculateDistance(double lat1, double lon1, double lat2, double lon2) {
  const double earthRadius = 6371; // Rayon de la Terre en km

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

  Future<ApiResponse<Property>> getProperty(int id) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/properties/$id'),
        headers: await _getHeaders(),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return ApiResponse.success(Property.fromJson(data));
      } else {
        return ApiResponse.error('Propriété non trouvée');
      }
    } catch (e) {
      return ApiResponse.error('Erreur de connexion: $e');
    }
  }

  /*Future<ApiResponse<Property>> createProperty(Property property) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/properties'),
        headers: await _getHeaders(),
        body: json.encode(property.toJson()),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return ApiResponse.success(Property.fromJson(data));
      } else {
        return ApiResponse.error('Erreur de création de la propriété');
      }
    } catch (e) {
      return ApiResponse.error('Erreur de connexion: $e');
    }
  }*/
// Méthode pour mettre à jour la photo de profil
Future<ApiResponse<String>> updateProfilePicture(XFile image) async {
  try {
    var request = http.MultipartRequest('PUT', Uri.parse('$baseUrl/users/me/profile-picture'));
    
    // Headers avec token
    final token = await _storageService.getToken();
    if (token != null) {
      request.headers['Authorization'] = 'Bearer $token';
    }
    
    // Ajouter l'image
    final bytes = await image.readAsBytes();
    final multipartFile = http.MultipartFile.fromBytes(
      'image',
      bytes,
      filename: 'profile_${DateTime.now().millisecondsSinceEpoch}.jpg',
    );
    
    request.files.add(multipartFile);
    
    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);
    
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return ApiResponse.success(data['profile_picture']);
    } else {
      return ApiResponse.error('Erreur de mise à jour de la photo de profil');
    }
  } catch (e) {
    return ApiResponse.error('Erreur de connexion: $e');
  }
}

// Méthode pour mettre à jour le profil
Future<ApiResponse<User>> updateProfile({
  String? fullName,
  String? phone,
}) async {
  try {
    final response = await http.put(
      Uri.parse('$baseUrl/users/me'),
      headers: await _getHeaders(),
      body: json.encode({
        if (fullName != null) 'full_name': fullName,
        if (phone != null) 'phone': phone,
      }),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return ApiResponse.success(User.fromJson(data));
    } else {
      return ApiResponse.error('Erreur de mise à jour du profil');
    }
  } catch (e) {
    return ApiResponse.error('Erreur de connexion: $e');
  }
}
  // Nouvelle méthode pour créer une propriété avec images
  Future<ApiResponse<Property>> createPropertyWithImages(
  Property property, 
  List<XFile> images
) async {
  try {
    var request = http.MultipartRequest('POST', Uri.parse('$baseUrl/properties'));
    
    // Headers avec token
    final token = await _storageService.getToken();
    if (token != null) {
      request.headers['Authorization'] = 'Bearer $token';
    }
    
    // Ajouter les champs du formulaire
    request.fields['title'] = property.title;
    request.fields['description'] = property.description;
    request.fields['price'] = property.price.toString();
    request.fields['property_type'] = property.propertyType;
    request.fields['transaction_type'] = property.transactionType;
    request.fields['surface'] = property.surface.toString();
    request.fields['rooms'] = property.rooms.toString();
    request.fields['bathrooms'] = property.bathrooms.toString();
    request.fields['address'] = property.address;
    request.fields['city'] = property.city;
    if (property.latitude != null) {
      request.fields['latitude'] = property.latitude.toString();
    }
    if (property.longitude != null) {
      request.fields['longitude'] = property.longitude.toString();
    }
    
    // Ajouter les images - VERSION COMPATIBLE WEB
    for (var image in images) {
      try {
        // Lire les bytes de l'image
        final bytes = await image.readAsBytes();
        
        // Créer le MultipartFile avec les bytes
        final multipartFile = http.MultipartFile.fromBytes(
          'images',
          bytes,
          filename: 'property_${DateTime.now().millisecondsSinceEpoch}_${images.indexOf(image)}.jpg',
        );
        
        request.files.add(multipartFile);
        print('✅ Image ajoutée: ${bytes.length} bytes');
      } catch (e) {
        print('❌ Erreur image: $e');
        return ApiResponse.error('Erreur avec l\'image: $e');
      }
    }
    
    // Vérifier qu'au moins une image a été ajoutée
    if (request.files.isEmpty) {
      return ApiResponse.error('Aucune image valide n\'a pu être ajoutée');
    }
    
    print('🚀 Envoi de la requête avec ${request.files.length} images...');
    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);
    
    print('📥 Réponse reçue: ${response.statusCode}');
    
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      print('✅ Propriété créée avec ID: ${data['id']}');
      return ApiResponse.success(Property.fromJson(data));
    } else {
      print('❌ Erreur HTTP: ${response.statusCode}');
      final errorBody = response.body;
      print('❌ Body d\'erreur: $errorBody');
      
      try {
        final error = json.decode(errorBody);
        return ApiResponse.error(error['detail'] ?? 'Erreur de création de la propriété');
      } catch (e) {
        return ApiResponse.error('Erreur HTTP ${response.statusCode}: $errorBody');
      }
    }
  } catch (e) {
    print('❌ Exception dans createPropertyWithImages: $e');
    return ApiResponse.error('Erreur de connexion: $e');
  }
}

  // Favorite methods
  Future<ApiResponse<void>> addToFavorites(int propertyId) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/favorites/$propertyId'),
        headers: await _getHeaders(),
      );

      if (response.statusCode == 200) {
        return ApiResponse.success(null);
      } else {
        return ApiResponse.error('Erreur d\'ajout aux favoris');
      }
    } catch (e) {
      return ApiResponse.error('Erreur de connexion: $e');
    }
  }

  Future<ApiResponse<void>> removeFromFavorites(int propertyId) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/favorites/$propertyId'),
        headers: await _getHeaders(),
      );

      if (response.statusCode == 200) {
        return ApiResponse.success(null);
      } else {
        return ApiResponse.error('Erreur de suppression des favoris');
      }
    } catch (e) {
      return ApiResponse.error('Erreur de connexion: $e');
    }
  }

  Future<ApiResponse<List<Property>>> getFavorites() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/favorites'),
        headers: await _getHeaders(),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        final properties = data.map((json) => Property.fromJson(json)).toList();
        return ApiResponse.success(properties);
      } else {
        return ApiResponse.error('Erreur de chargement des favoris');
      }
    } catch (e) {
      return ApiResponse.error('Erreur de connexion: $e');
    }
  }

  // Message methods
  Future<ApiResponse<Message>> sendMessage(int receiverId, int propertyId, String content) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/messages'),
        headers: await _getHeaders(),
        body: json.encode({
          'receiver_id': receiverId,
          'property_id': propertyId,
          'content': content,
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return ApiResponse.success(Message.fromJson(data));
      } else {
        return ApiResponse.error('Erreur d\'envoi du message');
      }
    } catch (e) {
      return ApiResponse.error('Erreur de connexion: $e');
    }
  }

  Future<ApiResponse<List<Message>>> getMessages() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/messages'),
        headers: await _getHeaders(),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        final messages = data.map((json) => Message.fromJson(json)).toList();
        return ApiResponse.success(messages);
      } else {
        return ApiResponse.error('Erreur de chargement des messages');
      }
    } catch (e) {
      return ApiResponse.error('Erreur de connexion: $e');
    }
  }

  // Search methods
  Future<ApiResponse<List<Property>>> searchProperties(String query) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/search/properties?q=$query'),
        headers: await _getHeaders(),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        final properties = data.map((json) => Property.fromJson(json)).toList();
        return ApiResponse.success(properties);
      } else {
        return ApiResponse.error('Erreur de recherche');
      }
    } catch (e) {
      return ApiResponse.error('Erreur de connexion: $e');
    }
  }

  // Cities methods
  Future<ApiResponse<List<String>>> getCities() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/cities'),
        headers: await _getHeaders(),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        final cities = data.map((city) => city.toString()).toList();
        return ApiResponse.success(cities);
      } else {
        return ApiResponse.error('Erreur de chargement des villes');
      }
    } catch (e) {
      return ApiResponse.error('Erreur de connexion: $e');
    }
  }

  // Logout method
  Future<void> logout() async {
    await _storageService.deleteToken();
  }
}