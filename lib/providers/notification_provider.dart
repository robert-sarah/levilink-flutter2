import 'package:flutter/foundation.dart';
import '../services/notification_service.dart';

class NotificationProvider extends ChangeNotifier {
  final NotificationService _notificationService = NotificationService();
  int _unreadCount = 0;

  int get unreadCount => _unreadCount;

  // Envoyer une notification de demande d'ami
  Future<void> sendFriendRequestNotification({
    required String senderId,
    required String receiverId,
    required String senderName,
  }) async {
    try {
      await _notificationService.sendFriendRequestNotification(
        senderId: senderId,
        receiverId: receiverId,
        senderName: senderName,
      );
    } catch (e) {
      debugPrint(
          'Erreur lors de l\'envoi de la notification de demande d\'ami: $e');
    }
  }

  // Envoyer une notification de nouveau message
  Future<void> sendNewMessageNotification({
    required String senderId,
    required String receiverId,
    required String senderName,
    required String message,
  }) async {
    try {
      await _notificationService.sendNewMessageNotification(
        senderId: senderId,
        receiverId: receiverId,
        senderName: senderName,
        message: message,
      );
    } catch (e) {
      debugPrint('Erreur lors de l\'envoi de la notification de message: $e');
    }
  }

  // Envoyer une notification de like
  Future<void> sendLikeNotification({
    required String postAuthorId,
    required String likerId,
    required String likerName,
  }) async {
    try {
      await _notificationService.sendLikeNotification(
        postAuthorId: postAuthorId,
        likerId: likerId,
        likerName: likerName,
      );
    } catch (e) {
      debugPrint('Erreur lors de l\'envoi de la notification de like: $e');
    }
  }

  // Envoyer une notification de commentaire
  Future<void> sendCommentNotification({
    required String postAuthorId,
    required String commenterId,
    required String commenterName,
  }) async {
    try {
      await _notificationService.sendCommentNotification(
        postAuthorId: postAuthorId,
        commenterId: commenterId,
        commenterName: commenterName,
      );
    } catch (e) {
      debugPrint(
          'Erreur lors de l\'envoi de la notification de commentaire: $e');
    }
  }

  // Mettre à jour le nombre de notifications non lues
  void updateUnreadCount(int count) {
    _unreadCount = count;
    notifyListeners();
  }

  // Marquer toutes les notifications comme lues
  void markAllAsRead() {
    _unreadCount = 0;
    notifyListeners();
  }
}
