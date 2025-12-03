import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'theme/app_theme.dart';
import 'services/auth_service.dart';
import 'screens/splash/splash_screen.dart';
import 'screens/welcome/welcome_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthService()),
      ],
      child: MaterialApp(
        title: 'Tozeur Estate',
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        home: AuthWrapper(),
        debugShowCheckedModeBanner: false,
        routes: {
          '/splash': (context) => SplashScreen(),
          '/welcome': (context) => WelcomeScreen(),
          '/login': (context) => LoginScreen(),
          '/home': (context) => HomeScreen(),
        },
      ),
    );
  }
}

// CORRECTION : AuthWrapper simplifié et efficace
class AuthWrapper extends StatefulWidget {
  @override
  _AuthWrapperState createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _initializeAuth();
  }

  Future<void> _initializeAuth() async {
    try {
      final authService = Provider.of<AuthService>(context, listen: false);
      await authService.checkAuth();
    } catch (e) {
      print('Erreur d\'initialisation auth: $e');
      // En cas d'erreur, on considère l'utilisateur comme non connecté
    } finally {
      if (mounted) {
        setState(() {
          _isInitialized = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    
    // Afficher le splash screen pendant l'initialisation
    if (!_isInitialized) {
      return SplashScreen();
    }

    // CORRECTION : Logique de redirection simplifiée
    // Si l'utilisateur est authentifié -> HomeScreen
    // Sinon -> WelcomeScreen
    return authService.isAuthenticated ? HomeScreen() : WelcomeScreen();
  }
}