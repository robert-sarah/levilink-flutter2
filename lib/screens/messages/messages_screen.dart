import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';

class MessagesScreen extends StatefulWidget {
  const MessagesScreen({super.key});

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  final List<ChatPreview> _chats = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadChats();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Messages'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              // Todo: Nouveau message
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _chats.isEmpty
              ? _buildEmptyState()
              : _buildChatsList(),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Todo: Nouveau message
        },
        child: const Icon(Icons.message),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.message_outlined,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'Aucun message',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Commencez une conversation',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {
              // Todo: Nouveau message
            },
            child: const Text('Nouveau message'),
          ),
        ],
      ),
    );
  }

  Widget _buildChatsList() {
    return ListView.builder(
      itemCount: _chats.length,
      itemBuilder: (context, index) {
        return _buildChatTile(_chats[index]);
      },
    );
  }

  Widget _buildChatTile(ChatPreview chat) {
    return ListTile(
      leading: Stack(
        children: [
          CircleAvatar(
            radius: 25,
            backgroundImage: chat.user.profilePicture != null
                ? CachedNetworkImageProvider(chat.user.profilePicture!)
                : null,
            backgroundColor: Theme.of(context).primaryColor,
            child: chat.user.profilePicture == null
                ? Text(
                    chat.user.fullName.substring(0, 1).toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  )
                : null,
          ),
          if (chat.isOnline)
            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: Colors.green,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
              ),
            ),
        ],
      ),
      title: Row(
        children: [
          Expanded(
            child: Text(
              chat.user.fullName,
              style: TextStyle(
                fontWeight: chat.unreadCount > 0 ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
          Text(
            _formatTimestamp(chat.lastMessageTime),
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
      subtitle: Row(
        children: [
          Expanded(
            child: Text(
              chat.lastMessage,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: chat.unreadCount > 0 ? Colors.black : Colors.grey[600],
                fontWeight: chat.unreadCount > 0 ? FontWeight.w500 : FontWeight.normal,
              ),
            ),
          ),
          if (chat.unreadCount > 0)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                chat.unreadCount.toString(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
      onTap: () => _openChat(chat),
      onLongPress: () => _showChatOptions(chat),
    );
  }

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inDays > 0) {
      return DateFormat('dd/MM').format(timestamp);
    } else if (difference.inHours > 0) {
      return 'Il y a ${difference.inHours}h';
    } else if (difference.inMinutes > 0) {
      return 'Il y a ${difference.inMinutes}min';
    } else {
      return 'À l\'instant';
    }
  }

  Future<void> _loadChats() async {
    setState(() {
      _isLoading = true;
    });

    // Simuler le chargement des chats
    await Future.delayed(const Duration(milliseconds: 1000));

    setState(() {
      _chats.clear();
      _chats.addAll([
        ChatPreview(
          user: UserPreview(
            id: '1',
            fullName: 'Jean Dupont',
            profilePicture: 'https://via.placeholder.com/50',
          ),
          lastMessage: 'Salut ! Comment ça va ?',
          lastMessageTime: DateTime.now().subtract(const Duration(minutes: 5)),
          unreadCount: 2,
          isOnline: true,
        ),
        ChatPreview(
          user: UserPreview(
            id: '2',
            fullName: 'Marie Martin',
            profilePicture: 'https://via.placeholder.com/50',
          ),
          lastMessage: 'Merci pour le partage !',
          lastMessageTime: DateTime.now().subtract(const Duration(hours: 1)),
          unreadCount: 0,
          isOnline: false,
        ),
        ChatPreview(
          user: UserPreview(
            id: '3',
            fullName: 'Pierre Durand',
            profilePicture: null,
          ),
          lastMessage: 'On se voit demain ?',
          lastMessageTime: DateTime.now().subtract(const Duration(days: 1)),
          unreadCount: 1,
          isOnline: true,
        ),
      ]);
      _isLoading = false;
    });
  }

  void _openChat(ChatPreview chat) {
    // Todo: Ouvrir la conversation
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Ouverture de la conversation avec ${chat.user.fullName}')),
    );
  }

  void _showChatOptions(ChatPreview chat) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.person),
            title: Text('Voir le profil de ${chat.user.fullName}'),
            onTap: () {
              Navigator.pop(context);
              // Todo: Voir le profil
            },
          ),
          ListTile(
            leading: const Icon(Icons.notifications_off),
            title: const Text('Désactiver les notifications'),
            onTap: () {
              Navigator.pop(context);
              // Todo: Désactiver les notifications
            },
          ),
          ListTile(
            leading: const Icon(Icons.delete, color: Colors.red),
            title: const Text('Supprimer la conversation', style: TextStyle(color: Colors.red)),
            onTap: () {
              Navigator.pop(context);
              _showDeleteDialog(chat);
            },
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog(ChatPreview chat) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer la conversation'),
        content: Text('Êtes-vous sûr de vouloir supprimer la conversation avec ${chat.user.fullName} ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _chats.remove(chat);
              });
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Conversation supprimée')),
              );
            },
            child: const Text(
              'Supprimer',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}

class ChatPreview {
  final UserPreview user;
  final String lastMessage;
  final DateTime lastMessageTime;
  final int unreadCount;
  final bool isOnline;

  ChatPreview({
    required this.user,
    required this.lastMessage,
    required this.lastMessageTime,
    required this.unreadCount,
    required this.isOnline,
  });
}

class UserPreview {
  final String id;
  final String fullName;
  final String? profilePicture;

  UserPreview({
    required this.id,
    required this.fullName,
    this.profilePicture,
  });
}
