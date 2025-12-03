// lib/screens/welcome/welcome_screen.dart
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../auth/login_screen.dart';
import '../home_screen.dart';
import '../../theme/app_theme.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({Key? key}) : super(key: key);

  @override
  _WelcomeScreenState createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  int _currentPage = 0;
  final PageController _pageController = PageController();
  late VideoPlayerController _videoController;
  bool _isVideoInitialized = false;

  final List<WelcomePage> _welcomePages = [
    WelcomePage(
      title: 'Bienvenue à Tozeur Estate',
      description: 'Votre plateforme sécurisée pour trouver des biens immobiliers à Tozeur',
      image: 'assets/images/toz.jpg', // CHANGEMENT ICI
      color: Colors.white,
    ),
    WelcomePage(
      title: 'Recherche Avancée',
      description: 'Trouvez facilement des propriétés avec nos filtres intelligents et la recherche par localisation',
      image: Icons.search, // Garder l'icône pour les autres pages
      color: Colors.white,
    ),
    WelcomePage(
      title: 'Communication Directe',
      description: 'Contactez directement les propriétaires et gérez vos favoris en toute simplicité',
      image: Icons.message, // Garder l'icône pour les autres pages
      color: Colors.white,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _initializeVideo();
    _checkAuthStatus();
  }

  Future<void> _initializeVideo() async {
    try {
      _videoController = VideoPlayerController.asset('assets/images/tozeur.mp4')
        ..setLooping(true)
        ..setVolume(0.0);

      await _videoController.initialize();
      
      if (mounted) {
        setState(() {
          _isVideoInitialized = true;
        });
      }
      
      await _videoController.play();
    } catch (e) {
      print('Erreur de chargement de la vidéo: $e');
      if (mounted) {
        setState(() {
          _isVideoInitialized = false;
        });
      }
    }
  }

  void _checkAuthStatus() async {
    final authService = Provider.of<AuthService>(context, listen: false);
    await authService.checkAuth();
    
    if (authService.isAuthenticated && mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => HomeScreen()),
      );
    }
  }

  void _nextPage() {
    if (_currentPage < _welcomePages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    } else {
      _goToAuth();
    }
  }

  void _goToAuth() {
    _videoController.pause();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => LoginScreen()),
    );
  }

  void _skipToAuth() {
    _videoController.pause();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => LoginScreen()),
    );
  }

  @override
  void dispose() {
    _videoController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          _buildVideoBackground(),
          
          Container(
            color: Colors.black.withOpacity(0.5),
          ),
          
          SafeArea(
            child: Column(
              children: [
                Align(
                  alignment: Alignment.topRight,
                  child: Container(
                    margin: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: TextButton(
                      onPressed: _skipToAuth,
                      child: Text(
                        'Passer',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
                
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: _welcomePages.length,
                    onPageChanged: (int page) {
                      setState(() {
                        _currentPage = page;
                      });
                    },
                    itemBuilder: (context, index) {
                      return _buildWelcomePage(_welcomePages[index]);
                    },
                  ),
                ),
                
                Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(_welcomePages.length, (index) {
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            width: _currentPage == index ? 20 : 8,
                            height: 8,
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            decoration: BoxDecoration(
                              color: _currentPage == index 
                                  ? Colors.white 
                                  : Colors.white.withOpacity(0.5),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          );
                        }),
                      ),
                      
                      const SizedBox(height: 32),
                      
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _nextPage,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: AppTheme.primaryColor,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 4,
                          ),
                          child: Text(
                            _currentPage == _welcomePages.length - 1 
                                ? 'Commencer' 
                                : 'Suivant',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      
                      const SizedBox(height: 16),
                      
                      if (_currentPage == _welcomePages.length - 1)
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton(
                            onPressed: _skipToAuth,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              side: const BorderSide(color: Colors.white),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
                              'J\'ai déjà un compte',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVideoBackground() {
    if (_isVideoInitialized) {
      return SizedBox.expand(
        child: FittedBox(
          fit: BoxFit.cover,
          child: SizedBox(
            width: _videoController.value.size.width,
            height: _videoController.value.size.height,
            child: VideoPlayer(_videoController),
          ),
        ),
      );
    } else {
      return Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppTheme.primaryColor.withOpacity(0.8),
              AppTheme.secondaryColor.withOpacity(0.8),
            ],
          ),
        ),
      );
    }
  }

  Widget _buildWelcomePage(WelcomePage page) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Illustration avec image personnalisée ou icône
          Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withOpacity(0.3),
                width: 2,
              ),
            ),
            child: page.image is String 
                ? ClipOval( // Pour les images
                    child: Image.asset(
                      page.image as String,
                      width: 180,
                      height: 180,
                      fit: BoxFit.cover,
                    ),
                  )
                : Icon( // Pour les icônes
                    page.image as IconData,
                    size: 80,
                    color: page.color,
                  ),
          ),
          
          const SizedBox(height: 48),
          
          Text(
            page.title,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: 1.2,
            ),
            textAlign: TextAlign.center,
          ),
          
          const SizedBox(height: 24),
          
          Text(
            page.description,
            style: const TextStyle(
              fontSize: 16,
              color: Colors.white,
              height: 1.6,
              fontWeight: FontWeight.w300,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class WelcomePage {
  final String title;
  final String description;
  final dynamic image; // Peut être String (chemin d'image) ou IconData
  final Color color;

  WelcomePage({
    required this.title,
    required this.description,
    required this.image,
    required this.color,
  });
}