// lib/screens/messages/chat_screen.dart
import 'package:flutter/material.dart';
import '../../models/user.dart';
import '../../models/property.dart';
import '../../models/message.dart';
import '../../services/api_service.dart';
import '../../widgets/message_bubble.dart';
import '../../widgets/loading_indicator.dart';
import '../../theme/app_theme.dart';

class ChatScreen extends StatefulWidget {
  final User otherUser;
  final Property property;

  const ChatScreen({
    Key? key,
    required this.otherUser,
    required this.property,
  }) : super(key: key);

  @override
  _ChatScreenState createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final ApiService _apiService = ApiService();
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  List<Message> _messages = [];
  bool _isLoading = true;
  bool _isSending = false;

  @override
  void initState() {
    super.initState();
    _loadMessages();
  }

  Future<void> _loadMessages() async {
    setState(() {
      _isLoading = true;
    });

    final response = await _apiService.getMessages();
    
    if (response.success) {
      final allMessages = response.data!;
      setState(() {
        _messages = allMessages.where((msg) {
          return (msg.senderId == _getCurrentUserId() && msg.receiverId == widget.otherUser.id) ||
                 (msg.senderId == widget.otherUser.id && msg.receiverId == _getCurrentUserId());
        }).toList();
        
        _messages.sort((a, b) => a.createdAt.compareTo(b.createdAt));
        _isLoading = false;
      });

      // Scroll to bottom
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      });
    } else {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _sendMessage() async {
    if (_messageController.text.isEmpty || _isSending) return;

    setState(() {
      _isSending = true;
    });

    final response = await _apiService.sendMessage(
      widget.otherUser.id,
      widget.property.id,
      _messageController.text,
    );

    setState(() {
      _isSending = false;
    });

    if (response.success) {
      _messageController.clear();
      _loadMessages(); // Recharger les messages
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: ${response.error}')),
      );
    }
  }

  int _getCurrentUserId() {
    // TODO: Récupérer l'ID de l'utilisateur connecté
    return 1; // Temporaire
  }

  // Méthode pour construire l'URL de l'image de propriété
  String _buildPropertyImageUrl(String imagePath) {
    if (imagePath.startsWith('http')) {
      return imagePath;
    } else if (imagePath.startsWith('/uploads')) {
      return 'http://localhost:8000$imagePath';
    } else {
      return 'http://localhost:8000/uploads/$imagePath';
    }
  }

  // MÉTHODE AJOUTÉE : Pour construire l'URL de l'image de profil
  String _buildProfileImageUrl(String? imagePath) {
    if (imagePath == null || imagePath.isEmpty) {
      return '';
    }
    
    if (imagePath.startsWith('http')) {
      return imagePath;
    } else if (imagePath.startsWith('/uploads')) {
      return 'http://localhost:8000$imagePath';
    } else {
      return 'http://localhost:8000/uploads/$imagePath';
    }
  }

  // MÉTHODE AJOUTÉE : Pour construire l'image de profil de l'utilisateur avec photo réelle
  Widget _buildUserProfileImage(User user) {
    final imageUrl = _buildProfileImageUrl(user.profilePicture);
    
    if (imageUrl.isEmpty) {
      // Si pas de photo, utiliser l'avatar avec initiale comme dans MessageBubble
      return CircleAvatar(
        radius: 16,
        backgroundColor: AppTheme.primaryColor,
        child: Text(
          user.fullName[0],
          style: TextStyle(color: Colors.white, fontSize: 12),
        ),
      );
    }

    // Si photo disponible, l'afficher
    return CircleAvatar(
      radius: 16,
      backgroundColor: Colors.white,
      backgroundImage: NetworkImage(imageUrl),
      onBackgroundImageError: (exception, stackTrace) {
        // En cas d'erreur, l'avatar avec initiale sera affiché
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            // Photo de profil dans l'appBar - AVEC PHOTO RÉELLE
            _buildUserProfileImage(widget.otherUser),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.otherUser.fullName,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    widget.property.title,
                    style: TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          // En-tête de la propriété
          Container(
            padding: EdgeInsets.all(16),
            color: Colors.grey[50],
            child: Row(
              children: [
                // Image de la propriété
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: AppTheme.greyColor.withOpacity(0.1),
                  ),
                  child: _buildPropertyImage(),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.property.title,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: 4),
                      Text(
                        widget.property.formattedPrice,
                        style: TextStyle(
                          color: AppTheme.primaryColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        '${widget.property.propertyType} • ${widget.property.transactionType}',
                        style: TextStyle(
                          color: AppTheme.greyColor,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? Center(child: LoadingIndicator())
                : _messages.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.message, size: 64, color: AppTheme.greyColor),
                            SizedBox(height: 16),
                            Text(
                              'Aucun message',
                              style: TextStyle(color: AppTheme.greyColor),
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Envoyez le premier message !',
                              style: TextStyle(color: AppTheme.greyColor),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        controller: _scrollController,
                        padding: EdgeInsets.all(16),
                        itemCount: _messages.length,
                        itemBuilder: (context, index) {
                          final message = _messages[index];
                          final isMe = message.senderId == _getCurrentUserId();

                          return MessageBubble(
                            message: message,
                            isMe: isMe,
                          );
                        },
                      ),
          ),
          // Input message
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 8,
                  offset: Offset(0, -2),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    decoration: InputDecoration(
                      hintText: 'Tapez votre message...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                SizedBox(width: 8),
                Container(
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor,
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: _isSending
                        ? LoadingIndicator(size: 20)
                        : Icon(Icons.send, color: Colors.white),
                    onPressed: _sendMessage,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPropertyImage() {
    final hasImages = widget.property.images.isNotEmpty;
    
    if (!hasImages) {
      return _buildPlaceholderImage();
    }

    // Prendre la première image
    final firstImage = widget.property.images.first;
    final imageUrl = _buildPropertyImageUrl(firstImage);

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image.network(
        imageUrl,
        fit: BoxFit.cover,
        width: 60,
        height: 60,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Center(
            child: CircularProgressIndicator(
              value: loadingProgress.expectedTotalBytes != null
                  ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                  : null,
              strokeWidth: 2,
              color: AppTheme.primaryColor,
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) {
          return _buildPlaceholderImage();
        },
      ),
    );
  }

  Widget _buildPlaceholderImage() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: AppTheme.greyColor.withOpacity(0.1),
      ),
      child: Center(
        child: Icon(
          _getPropertyTypeIcon(widget.property.propertyType),
          color: AppTheme.greyColor,
          size: 24,
        ),
      ),
    );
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