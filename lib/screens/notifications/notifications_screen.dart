import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final List<NotificationItem> _notifications = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              // Todo: Paramètres des notifications
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _notifications.isEmpty
              ? _buildEmptyState()
              : _buildNotificationsList(),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.notifications_none,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'Aucune notification',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Vous recevrez des notifications ici',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationsList() {
    return ListView.builder(
      itemCount: _notifications.length,
      itemBuilder: (context, index) {
        return _buildNotificationTile(_notifications[index], index);
      },
    );
  }

  Widget _buildNotificationTile(NotificationItem notification, int index) {
    return Dismissible(
      key: Key(notification.id),
      background: Container(
        color: Colors.red,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(
          Icons.delete,
          color: Colors.white,
        ),
      ),
      direction: DismissDirection.endToStart,
      onDismissed: (direction) {
        setState(() {
          _notifications.removeAt(index);
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Notification supprimée')),
        );
      },
      child: ListTile(
        leading: CircleAvatar(
          radius: 25,
          backgroundImage: notification.sender.profilePicture != null
              ? CachedNetworkImageProvider(notification.sender.profilePicture!)
              : null,
          backgroundColor: Theme.of(context).primaryColor,
          child: notification.sender.profilePicture == null
              ? Text(
                  notification.sender.fullName.substring(0, 1).toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                )
              : null,
        ),
        title: RichText(
          text: TextSpan(
            style: DefaultTextStyle.of(context).style,
            children: [
              TextSpan(
                text: notification.sender.fullName,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              TextSpan(text: ' ${notification.message}'),
            ],
          ),
        ),
        subtitle: Text(
          _formatTimestamp(notification.timestamp),
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
        trailing: notification.isUnread
            ? Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: Colors.blue,
                  shape: BoxShape.circle,
                ),
              )
            : null,
        onTap: () => _handleNotificationTap(notification),
        onLongPress: () => _showNotificationOptions(notification),
      ),
    );
  }

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inDays > 0) {
      return DateFormat('dd/MM/yyyy').format(timestamp);
    } else if (difference.inHours > 0) {
      return 'Il y a ${difference.inHours}h';
    } else if (difference.inMinutes > 0) {
      return 'Il y a ${difference.inMinutes}min';
    } else {
      return 'À l\'instant';
    }
  }

  Future<void> _loadNotifications() async {
    setState(() {
      _isLoading = true;
    });

    // Simuler le chargement des notifications
    await Future.delayed(const Duration(milliseconds: 1000));

    setState(() {
      _notifications.clear();
      _notifications.addAll([
        NotificationItem(
          id: '1',
          type: NotificationType.like,
          sender: UserPreview(
            id: '1',
            fullName: 'Jean Dupont',
            profilePicture: 'https://via.placeholder.com/50',
          ),
          message: 'a aimé votre publication',
          timestamp: DateTime.now().subtract(const Duration(minutes: 5)),
          isUnread: true,
          targetId: 'post1',
        ),
        NotificationItem(
          id: '2',
          type: NotificationType.comment,
          sender: UserPreview(
            id: '2',
            fullName: 'Marie Martin',
            profilePicture: 'https://via.placeholder.com/50',
          ),
          message: 'a commenté votre publication',
          timestamp: DateTime.now().subtract(const Duration(hours: 1)),
          isUnread: true,
          targetId: 'post1',
        ),
        NotificationItem(
          id: '3',
          type: NotificationType.friendRequest,
          sender: UserPreview(
            id: '3',
            fullName: 'Pierre Durand',
            profilePicture: null,
          ),
          message: 'vous a envoyé une demande d\'ami',
          timestamp: DateTime.now().subtract(const Duration(days: 1)),
          isUnread: false,
          targetId: 'user3',
        ),
        NotificationItem(
          id: '4',
          type: NotificationType.follow,
          sender: UserPreview(
            id: '4',
            fullName: 'Sophie Bernard',
            profilePicture: 'https://via.placeholder.com/50',
          ),
          message: 'a commencé à vous suivre',
          timestamp: DateTime.now().subtract(const Duration(days: 2)),
          isUnread: false,
          targetId: 'user4',
        ),
      ]);
      _isLoading = false;
    });
  }

  void _handleNotificationTap(NotificationItem notification) {
    // Marquer comme lue
    setState(() {
      notification.isUnread = false;
    });

    // Naviguer selon le type de notification
    switch (notification.type) {
      case NotificationType.like:
      case NotificationType.comment:
        // Naviguer vers le post
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Navigation vers le post')),
        );
        break;
      case NotificationType.friendRequest:
        // Afficher les options de réponse
        _showFriendRequestOptions(notification);
        break;
      case NotificationType.follow:
        // Naviguer vers le profil
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Profil de ${notification.sender.fullName}')),
        );
        break;
    }
  }

  void _showFriendRequestOptions(NotificationItem notification) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.check, color: Colors.green),
            title: const Text('Accepter'),
            onTap: () {
              Navigator.pop(context);
              _acceptFriendRequest(notification);
            },
          ),
          ListTile(
            leading: const Icon(Icons.close, color: Colors.red),
            title: const Text('Refuser'),
            onTap: () {
              Navigator.pop(context);
              _rejectFriendRequest(notification);
            },
          ),
          ListTile(
            leading: const Icon(Icons.person),
            title: Text('Voir le profil de ${notification.sender.fullName}'),
            onTap: () {
              Navigator.pop(context);
              // todo: Voir le profil
            },
          ),
        ],
      ),
    );
  }

  void _acceptFriendRequest(NotificationItem notification) {
    setState(() {
      _notifications.remove(notification);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Demande d\'ami acceptée')),
    );
  }

  void _rejectFriendRequest(NotificationItem notification) {
    setState(() {
      _notifications.remove(notification);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Demande d\'ami refusée')),
    );
  }

  void _showNotificationOptions(NotificationItem notification) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.person),
            title: Text('Voir le profil de ${notification.sender.fullName}'),
            onTap: () {
              Navigator.pop(context);
              // Todo: Voir le profil
            },
          ),
          ListTile(
            leading: const Icon(Icons.notifications_off),
            title: const Text('Désactiver ce type de notification'),
            onTap: () {
              Navigator.pop(context);
              // Todo: Désactiver le type de notification
            },
          ),
          ListTile(
            leading: const Icon(Icons.delete, color: Colors.red),
            title: const Text('Supprimer', style: TextStyle(color: Colors.red)),
            onTap: () {
              Navigator.pop(context);
              setState(() {
                _notifications.remove(notification);
              });
            },
          ),
        ],
      ),
    );
  }
}

enum NotificationType {
  like,
  comment,
  friendRequest,
  follow,
}

class NotificationItem {
  final String id;
  final NotificationType type;
  final UserPreview sender;
  final String message;
  final DateTime timestamp;
  bool isUnread;
  final String targetId;

  NotificationItem({
    required this.id,
    required this.type,
    required this.sender,
    required this.message,
    required this.timestamp,
    required this.isUnread,
    required this.targetId,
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
