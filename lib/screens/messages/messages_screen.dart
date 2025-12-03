// lib/screens/messages/messages_screen.dart
import 'package:flutter/material.dart';
import '../../models/message.dart';
import '../../services/api_service.dart';
import '../../widgets/loading_indicator.dart';
import 'chat_screen.dart';
import '../../theme/app_theme.dart';
import '../../models/user.dart';

class MessagesScreen extends StatefulWidget {
  @override
  _MessagesScreenState createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  final ApiService _apiService = ApiService();
  List<Message> _messages = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadMessages();
  }

  Future<void> _loadMessages() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    final response = await _apiService.getMessages();

    if (response.success) {
      setState(() {
        _messages = response.data!;
        _isLoading = false;
      });
    } else {
      setState(() {
        _error = response.error;
        _isLoading = false;
      });
    }
  }

  Map<int, List<Message>> _groupMessagesByConversation() {
    final Map<int, List<Message>> conversations = {};
    
    for (final message in _messages) {
      final otherUserId = message.senderId == _getCurrentUserId() 
          ? message.receiverId 
          : message.senderId;
      
      if (!conversations.containsKey(otherUserId)) {
        conversations[otherUserId] = [];
      }
      conversations[otherUserId]!.add(message);
    }

    // Trier les conversations par date du dernier message
    for (final conversation in conversations.values) {
      conversation.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    }

    return conversations;
  }

  int _getCurrentUserId() {
    // TODO: Récupérer l'ID de l'utilisateur connecté
    return 1; // Temporaire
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

  @override
  Widget build(BuildContext context) {
    final conversations = _groupMessagesByConversation();

    return Scaffold(
      appBar: AppBar(
        title: Text('Messages'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? Center(child: LoadingIndicator())
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error_outline, size: 64, color: AppTheme.greyColor),
                      SizedBox(height: 16),
                      Text(
                        _error!,
                        style: TextStyle(color: AppTheme.greyColor),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _loadMessages,
                        child: Text('Réessayer'),
                      ),
                    ],
                  ),
                )
              : conversations.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.message, size: 64, color: AppTheme.greyColor),
                          SizedBox(height: 16),
                          Text(
                            'Aucun message',
                            style: TextStyle(
                              color: AppTheme.greyColor,
                              fontSize: 16,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Vos conversations apparaîtront ici',
                            style: TextStyle(color: AppTheme.greyColor),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _loadMessages,
                      child: ListView.builder(
                        padding: EdgeInsets.all(16),
                        itemCount: conversations.length,
                        itemBuilder: (context, index) {
                          final otherUserId = conversations.keys.elementAt(index);
                          final conversation = conversations[otherUserId]!;
                          final lastMessage = conversation.first;
                          final otherUser = lastMessage.senderId == _getCurrentUserId()
                              ? lastMessage.receiver
                              : lastMessage.sender;

                          final unreadCount = conversation
                              .where((msg) => !msg.isRead && msg.receiverId == _getCurrentUserId())
                              .length;

                          return _ConversationTile(
                            user: otherUser,
                            lastMessage: lastMessage,
                            unreadCount: unreadCount,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ChatScreen(
                                    otherUser: otherUser,
                                    property: lastMessage.property,
                                  ),
                                ),
                              ).then((_) => _loadMessages());
                            },
                          );
                        },
                      ),
                    ),
    );
  }
}

class _ConversationTile extends StatelessWidget {
  final User user;
  final Message lastMessage;
  final int unreadCount;
  final VoidCallback onTap;

  const _ConversationTile({
    Key? key,
    required this.user,
    required this.lastMessage,
    required this.unreadCount,
    required this.onTap,
  }) : super(key: key);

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

  // MÉTHODE POUR CONSTRUIRE L'AVATAR COMME DANS MESSAGEBUBBLE
  Widget _buildUserAvatar() {
    final profileImageUrl = _buildProfileImageUrl(user.profilePicture);
    
    if (profileImageUrl.isNotEmpty) {
      // Si photo disponible, l'afficher comme dans chat_screen
      return CircleAvatar(
        radius: 24, // Un peu plus grand que dans MessageBubble pour mieux voir
        backgroundColor: Colors.white,
        backgroundImage: NetworkImage(profileImageUrl),
        onBackgroundImageError: (exception, stackTrace) {
          // En cas d'erreur, afficher l'avatar avec initiale
        },
        child: profileImageUrl.isEmpty 
            ? Text(
                user.fullName[0],
                style: TextStyle(color: Colors.white, fontSize: 14),
              )
            : null,
      );
    }

    // Si pas de photo, utiliser le même style que MessageBubble
    return CircleAvatar(
      radius: 24,
      backgroundColor: AppTheme.primaryColor,
      child: Text(
        user.fullName[0],
        style: TextStyle(color: Colors.white, fontSize: 14),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        contentPadding: EdgeInsets.all(16),
        leading: _buildUserAvatar(),
        title: Row(
          children: [
            Expanded(
              child: Text(
                user.fullName,
                style: TextStyle(
                  fontWeight: unreadCount > 0 ? FontWeight.bold : FontWeight.w600,
                  fontSize: 16,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (unreadCount > 0)
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  unreadCount.toString(),
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 4),
            Text(
              lastMessage.content,
              style: TextStyle(
                fontSize: 14,
                color: AppTheme.greyColor,
                fontWeight: unreadCount > 0 ? FontWeight.w600 : FontWeight.normal,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            SizedBox(height: 4),
            Text(
              _formatTime(lastMessage.createdAt),
              style: TextStyle(
                fontSize: 12,
                color: AppTheme.greyColor.withOpacity(0.7),
              ),
            ),
          ],
        ),
        onTap: onTap,
      ),
    );
  }

  String _formatTime(DateTime dateTime) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final messageDay = DateTime(dateTime.year, dateTime.month, dateTime.day);

    if (messageDay == today) {
      return 'Aujourd\'hui à ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
    } else if (messageDay == today.subtract(Duration(days: 1))) {
      return 'Hier à ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
    } else {
      return '${messageDay.day}/${messageDay.month}/${messageDay.year}';
    }
  }
}