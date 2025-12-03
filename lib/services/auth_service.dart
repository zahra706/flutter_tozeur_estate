import 'package:cross_file/cross_file.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import 'api_service.dart';
import '../../theme/app_theme.dart';
import 'storage_service.dart';

class AuthService with ChangeNotifier {
  final ApiService _apiService = ApiService();
  final StorageService _storageService = StorageService();
  
  User? _user;
  bool _isLoading = false;
  String? _error;

  User? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _user != null;

  Future<void> updateProfilePicture(XFile image) async {
    _isLoading = true;
    notifyListeners();

    final response = await _apiService.updateProfilePicture(image);

    if (response.success) {
      _user = _user?.copyWith(profilePicture: response.data);
    } else {
      _error = response.error;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> updateProfile({String? fullName, String? phone}) async {
    _isLoading = true;
    notifyListeners();

    final response = await _apiService.updateProfile(
      fullName: fullName,
      phone: phone,
    );

    if (response.success) {
      _user = response.data;
    } else {
      _error = response.error;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.login(email, password);

      if (response.success) {
        final userResponse = await _apiService.getCurrentUser();
        if (userResponse.success) {
          _user = userResponse.data;
          _isLoading = false;
          notifyListeners();
          return true;
        } else {
          _error = userResponse.error;
        }
      } else {
        _error = response.error;
      }
    } catch (e) {
      _error = 'Erreur de connexion: ${e.toString()}';
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<bool> register(String email, String password, String fullName, String phone) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.register(email, password, fullName, phone);

      if (response.success) {
        final loginSuccess = await login(email, password);
        return loginSuccess;
      } else {
        _error = response.error;
      }
    } catch (e) {
      _error = 'Erreur d\'inscription: ${e.toString()}';
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  // CORRECTION : Méthode logout avec délai pour laisser l'UI se mettre à jour
  Future<void> logout() async {
    try {
      print('🚀 Début de la déconnexion...');
      
      // 1. Supprimer les données de stockage d'abord
      await _storageService.clearStorage();
      print('✅ Stockage vidé');
      
      // 2. Réinitialiser l'état local
      _user = null;
      _error = null;
      _isLoading = false;
      
      // 3. Notifier les listeners
      notifyListeners();
      print('✅ Listeners notifiés');
      
      // 4. Petit délai pour s'assurer que l'UI a eu le temps de se mettre à jour
      await Future.delayed(Duration(milliseconds: 100));
      
      print('✅ Déconnexion complètement terminée');
      
    } catch (e) {
      print('❌ Erreur lors de la déconnexion: $e');
      
      // Forcer la réinitialisation même en cas d'erreur
      _user = null;
      _error = null;
      _isLoading = false;
      notifyListeners();
      
      // Essayer de vider le stockage
      try {
        await _storageService.clearStorage();
      } catch (_) {}
    }
  }

  Future<void> checkAuth() async {
    _isLoading = true;
    notifyListeners();
    
    try {
      final token = await _storageService.getToken();
      if (token != null) {
        final response = await _apiService.getCurrentUser();
        if (response.success) {
          _user = response.data;
        } else {
          await _storageService.clearStorage();
          _user = null;
        }
      } else {
        _user = null;
      }
    } catch (e) {
      _user = null;
      await _storageService.clearStorage();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}