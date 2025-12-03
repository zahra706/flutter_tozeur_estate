// lib/screens/splash/splash_screen.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../welcome/welcome_screen.dart';
import '../home_screen.dart';
import '../../theme/app_theme.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  late VideoPlayerController _controller;
  bool _isVideoInitialized = false;
  bool _hasError = false;
  late Timer _timeoutTimer;

  @override
  void initState() {
    super.initState();
    _initializeVideo();
    _startNavigationTimer();
  }

  Future<void> _initializeVideo() async {
    try {
      // Vidéo depuis assets
      _controller = VideoPlayerController.asset('assets/videos/tozeur.mp4');

      // Écouter les erreurs de la vidéo
      _controller.addListener(() {
        if (_controller.value.hasError) {
          _handleVideoError('Erreur vidéo: ${_controller.value.errorDescription}');
        }
      });

      // Initialiser avec timeout
      await _controller.initialize().timeout(
        const Duration(seconds: 5),
        onTimeout: () {
          throw TimeoutException('Timeout initialisation vidéo');
        },
      );

      if (_controller.value.hasError) {
        throw Exception(_controller.value.errorDescription);
      }

      // Pour un splash screen, on ne loop pas, on joue une fois
      await _controller.play();

      if (mounted) {
        setState(() {
          _isVideoInitialized = true;
          _hasError = false;
        });
      }

      // Naviguer à la fin de la vidéo ou après timeout
      _controller.addListener(() {
        if (_controller.value.position >= _controller.value.duration && 
            !_controller.value.isLooping) {
          _navigateToNextScreen();
        }
      });

    } catch (e) {
      _handleVideoError('Erreur de chargement de la vidéo: $e');
    }
  }

  void _handleVideoError(String error) {
    print(error);
    if (mounted) {
      setState(() {
        _hasError = true;
        _isVideoInitialized = false;
      });
    }
  }

  void _startNavigationTimer() {
    // Timeout de secours au cas où la vidéo ne se charge pas
    _timeoutTimer = Timer(const Duration(seconds: 4), _navigateToNextScreen);
  }

  Future<void> _navigateToNextScreen() async {
    // Éviter les navigations multiples
    if (_timeoutTimer.isActive) {
      _timeoutTimer.cancel();
    }

    // Arrêter la vidéo
    if (_isVideoInitialized && _controller.value.isPlaying) {
      await _controller.pause();
    }

    if (!mounted) return;

    // Petit délai pour une transition fluide
    await Future.delayed(const Duration(milliseconds: 300));

    if (!mounted) return;

    try {
      final authService = Provider.of<AuthService>(context, listen: false);
      await authService.checkAuth();

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          pageBuilder: (_, __, ___) => authService.isAuthenticated 
              ? HomeScreen()
              : WelcomeScreen(),
          transitionDuration: const Duration(milliseconds: 600),
          transitionsBuilder: (_, animation, __, child) {
            return FadeTransition(
              opacity: CurvedAnimation(
                parent: animation,
                curve: Curves.easeInOut,
              ),
              child: child,
            );
          },
        ),
      );
    } catch (e) {
      print('Erreur lors de la navigation: $e');
      // Fallback vers WelcomeScreen en cas d'erreur
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => WelcomeScreen()),
        );
      }
    }
  }

  @override
  void dispose() {
    _timeoutTimer.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: _buildSplashContent(),
    );
  }

  Widget _buildSplashContent() {
    // Si la vidéo est prête, on l'affiche en plein écran
    if (_isVideoInitialized) {
      return _buildVideoSplash();
    }
    
    // Sinon, on montre un écran de chargement simple
    return _buildLoadingSplash();
  }

  Widget _buildVideoSplash() {
    return Stack(
      children: [
        // Vidéo en plein écran
        SizedBox.expand(
          child: FittedBox(
            fit: BoxFit.cover,
            child: SizedBox(
              width: _controller.value.size.width,
              height: _controller.value.size.height,
              child: VideoPlayer(_controller),
            ),
          ),
        ),
        
        // Overlay optionnel pour améliorer la visibilité
        Container(
          color: Colors.black.withOpacity(0.1),
        ),
      ],
    );
  }

  Widget _buildLoadingSplash() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppTheme.primaryColor,
            AppTheme.secondaryColor,
          ],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.9),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(
                Icons.home_work,
                size: 50,
                color: AppTheme.primaryColor,
              ),
            ),
            
            const SizedBox(height: 30),
            
            // Indicateur de chargement
            SizedBox(
              width: 30,
              height: 30,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}