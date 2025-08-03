import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'dart:io';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> initialize() async {
    // Demander les permissions
    NotificationSettings settings = await _firebaseMessaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      // Obtenir le token FCM
      String? token = await _firebaseMessaging.getToken();
      if (token != null) {
        await _saveFCMToken(token);
      }

      // Écouter les changements de token
      _firebaseMessaging.onTokenRefresh.listen(_saveFCMToken);

      // Configurer les notifications locales
      await _configureLocalNotifications();

      // Configurer les handlers de messages
      FirebaseMessaging.onMessage.listen(_handleForegroundMessage);
      FirebaseMessaging.onMessageOpenedApp.listen(_handleBackgroundMessage);
      FirebaseMessaging.onBackgroundMessage(_handleBackgroundMessage);
    }
  }

  Future<void> _configureLocalNotifications() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings();

    const InitializationSettings initializationSettings =
        InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
    );

    await _localNotifications.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );
  }

  Future<void> _saveFCMToken(String token) async {
    // Sauvegarder le token dans Firestore
    await _firestore.collection('fcm_tokens').doc(token).set({
      'token': token,
      'createdAt': FieldValue.serverTimestamp(),
      'platform': Platform.isAndroid ? 'android' : 'ios',
    });
  }

  void _handleForegroundMessage(RemoteMessage message) {
    _showLocalNotification(message);
  }

  static Future<void> _handleBackgroundMessage(RemoteMessage message) async {
    // Traitement des messages en arrière-plan
    debugPrint('Message reçu en arrière-plan: ${message.data}');
  }

  void _onNotificationTapped(NotificationResponse response) {
    // Navigation vers l'écran approprié basé sur les données de la notification
    debugPrint('Notification tapée: ${response.payload}');
  }

  Future<void> _showLocalNotification(RemoteMessage message) async {
    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      'levilink_channel',
      'LeviLink Notifications',
      channelDescription: 'Notifications de LeviLink',
      importance: Importance.max,
      priority: Priority.high,
    );

    const NotificationDetails platformChannelSpecifics =
        NotificationDetails(android: androidPlatformChannelSpecifics);

    await _localNotifications.show(
      message.hashCode,
      message.notification?.title ?? 'LeviLink',
      message.notification?.body ?? '',
      platformChannelSpecifics,
      payload: message.data.toString(),
    );
  }

  // Envoyer une notification à un utilisateur spécifique
  Future<void> sendNotification({
    required String userId,
    required String title,
    required String body,
    Map<String, dynamic>? data,
  }) async {
    try {
      // Récupérer le token FCM de l'utilisateur
      QuerySnapshot tokenDocs = await _firestore
          .collection('fcm_tokens')
          .where('userId', isEqualTo: userId)
          .get();

      for (var doc in tokenDocs.docs) {
        String token = doc['token'];
        await _sendFCMNotification(token, title, body, data);
      }
    } catch (e) {
      debugPrint('Erreur lors de l\'envoi de notification: $e');
    }
  }

  Future<void> _sendFCMNotification(
    String token,
    String title,
    String body,
    Map<String, dynamic>? data,
  ) async {
    // Ici, vous devriez utiliser votre serveur pour envoyer la notification FCM
    // Pour l'instant, nous simulons l'envoi
    debugPrint('Envoi de notification FCM à $token: $title - $body');
  }

  // Notifications spécifiques
  Future<void> sendFriendRequestNotification({
    required String senderId,
    required String receiverId,
    required String senderName,
  }) async {
    await sendNotification(
      userId: receiverId,
      title: 'Nouvelle demande d\'ami',
      body: '$senderName vous a envoyé une demande d\'ami',
      data: {
        'type': 'friend_request',
        'senderId': senderId,
      },
    );
  }

  Future<void> sendNewMessageNotification({
    required String senderId,
    required String receiverId,
    required String senderName,
    required String message,
  }) async {
    await sendNotification(
      userId: receiverId,
      title: 'Nouveau message',
      body: '$senderName: $message',
      data: {
        'type': 'new_message',
        'senderId': senderId,
      },
    );
  }

  Future<void> sendLikeNotification({
    required String postAuthorId,
    required String likerId,
    required String likerName,
  }) async {
    await sendNotification(
      userId: postAuthorId,
      title: 'Nouveau j\'aime',
      body: '$likerName a aimé votre publication',
      data: {
        'type': 'like',
        'postId': likerId,
      },
    );
  }

  Future<void> sendCommentNotification({
    required String postAuthorId,
    required String commenterId,
    required String commenterName,
  }) async {
    await sendNotification(
      userId: postAuthorId,
      title: 'Nouveau commentaire',
      body: '$commenterName a commenté votre publication',
      data: {
        'type': 'comment',
        'postId': commenterId,
      },
    );
  }

  // Marquer les notifications comme lues
  Future<void> markNotificationAsRead(String notificationId) async {
    await _firestore
        .collection('notifications')
        .doc(notificationId)
        .update({'isRead': true});
  }

  // Supprimer une notification
  Future<void> deleteNotification(String notificationId) async {
    await _firestore.collection('notifications').doc(notificationId).delete();
  }

  // Obtenir le nombre de notifications non lues
  Stream<int> getUnreadNotificationCount(String userId) {
    return _firestore
        .collection('notifications')
        .where('receiverId', isEqualTo: userId)
        .where('isRead', isEqualTo: false)
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }
}
