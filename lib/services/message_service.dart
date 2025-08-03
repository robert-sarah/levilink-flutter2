import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/message_model.dart';
import '../models/user_model.dart';
import 'notification_service.dart';

class MessageService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final NotificationService _notificationService = NotificationService();

  // Créer ou obtenir une conversation
  Future<String> getOrCreateConversation(String user1Id, String user2Id) async {
    try {
      // Vérifier si une conversation existe déjà
      QuerySnapshot existingConversations = await _firestore
          .collection('conversations')
          .where('participants', arrayContains: user1Id)
          .get();

      for (var doc in existingConversations.docs) {
        List<String> participants = List<String>.from(doc['participants']);
        if (participants.contains(user2Id)) {
          return doc.id;
        }
      }

      // Créer une nouvelle conversation
      DocumentReference conversationRef =
          await _firestore.collection('conversations').add({
        'participants': [user1Id, user2Id],
        'lastMessage': '',
        'lastMessageTime': FieldValue.serverTimestamp(),
        'createdAt': FieldValue.serverTimestamp(),
      });

      return conversationRef.id;
    } catch (e) {
      throw 'Erreur lors de la création de la conversation: $e';
    }
  }

  // Envoyer un message
  Future<void> sendMessage({
    required String conversationId,
    required String senderId,
    required String content,
    String? mediaUrl,
  }) async {
    try {
      // Ajouter le message
      await _firestore
          .collection('conversations')
          .doc(conversationId)
          .collection('messages')
          .add({
        'senderId': senderId,
        'content': content,
        'mediaUrl': mediaUrl,
        'createdAt': FieldValue.serverTimestamp(),
        'isRead': false,
      });

      // Mettre à jour la conversation
      await _firestore.collection('conversations').doc(conversationId).update({
        'lastMessage': content,
        'lastMessageTime': FieldValue.serverTimestamp(),
      });

      // Envoyer une notification
      await _sendMessageNotification(conversationId, senderId, content);
    } catch (e) {
      throw 'Erreur lors de l\'envoi du message: $e';
    }
  }

  // Obtenir les messages d'une conversation
  Stream<List<MessageModel>> getMessages(String conversationId) {
    return _firestore
        .collection('conversations')
        .doc(conversationId)
        .collection('messages')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .asyncMap((snapshot) async {
      List<MessageModel> messages = [];
      for (var doc in snapshot.docs) {
        Map<String, dynamic> data = doc.data();
        data['id'] = doc.id;

        // Récupérer les données de l'expéditeur
        DocumentSnapshot senderDoc =
            await _firestore.collection('users').doc(data['senderId']).get();

        if (senderDoc.exists) {
          Map<String, dynamic> senderData =
              senderDoc.data() as Map<String, dynamic>;
          senderData['id'] = senderDoc.id;
          data['sender'] = senderData;

          messages.add(MessageModel.fromJson(data));
        }
      }
      return messages;
    });
  }

  // Obtenir les conversations d'un utilisateur
  Stream<List<ConversationModel>> getUserConversations(String userId) {
    return _firestore
        .collection('conversations')
        .where('participants', arrayContains: userId)
        .orderBy('lastMessageTime', descending: true)
        .snapshots()
        .asyncMap((snapshot) async {
      List<ConversationModel> conversations = [];
      for (var doc in snapshot.docs) {
        Map<String, dynamic> data = doc.data();
        data['id'] = doc.id;

        // Récupérer les données de l'autre participant
        List<String> participants = List<String>.from(data['participants']);
        String otherUserId = participants.firstWhere((id) => id != userId);

        DocumentSnapshot otherUserDoc =
            await _firestore.collection('users').doc(otherUserId).get();

        if (otherUserDoc.exists) {
          Map<String, dynamic> otherUserData =
              otherUserDoc.data() as Map<String, dynamic>;
          otherUserData['id'] = otherUserDoc.id;
          data['otherUser'] = otherUserData;

          conversations.add(ConversationModel.fromJson(data));
        }
      }
      return conversations;
    });
  }

  // Marquer les messages comme lus
  Future<void> markMessagesAsRead(String conversationId, String userId) async {
    try {
      QuerySnapshot unreadMessages = await _firestore
          .collection('conversations')
          .doc(conversationId)
          .collection('messages')
          .where('senderId', isNotEqualTo: userId)
          .where('isRead', isEqualTo: false)
          .get();

      for (var doc in unreadMessages.docs) {
        await doc.reference.update({'isRead': true});
      }
    } catch (e) {
      throw 'Erreur lors du marquage des messages comme lus: $e';
    }
  }

  // Supprimer une conversation
  Future<void> deleteConversation(String conversationId) async {
    try {
      // Supprimer tous les messages
      QuerySnapshot messages = await _firestore
          .collection('conversations')
          .doc(conversationId)
          .collection('messages')
          .get();

      for (var doc in messages.docs) {
        await doc.reference.delete();
      }

      // Supprimer la conversation
      await _firestore.collection('conversations').doc(conversationId).delete();
    } catch (e) {
      throw 'Erreur lors de la suppression de la conversation: $e';
    }
  }

  // Obtenir le nombre de messages non lus
  Stream<int> getUnreadMessageCount(String userId) {
    return _firestore
        .collection('conversations')
        .where('participants', arrayContains: userId)
        .snapshots()
        .asyncMap((conversationsSnapshot) async {
      int totalUnread = 0;
      for (var conversationDoc in conversationsSnapshot.docs) {
        QuerySnapshot unreadMessages = await _firestore
            .collection('conversations')
            .doc(conversationDoc.id)
            .collection('messages')
            .where('senderId', isNotEqualTo: userId)
            .where('isRead', isEqualTo: false)
            .get();
        totalUnread += unreadMessages.docs.length;
      }
      return totalUnread;
    });
  }

  // Envoyer un indicateur de frappe
  Future<void> sendTypingIndicator(
      String conversationId, String userId, bool isTyping) async {
    try {
      await _firestore.collection('conversations').doc(conversationId).update({
        'typingUsers': isTyping
            ? FieldValue.arrayUnion([userId])
            : FieldValue.arrayRemove([userId]),
      });
    } catch (e) {
      throw 'Erreur lors de l\'envoi de l\'indicateur de frappe: $e';
    }
  }

  // Obtenir les indicateurs de frappe
  Stream<List<String>> getTypingIndicators(String conversationId) {
    return _firestore
        .collection('conversations')
        .doc(conversationId)
        .snapshots()
        .map((doc) {
      if (doc.exists) {
        List<dynamic> typingUsers = doc.data()?['typingUsers'] ?? [];
        return typingUsers.cast<String>();
      }
      return <String>[];
    });
  }

  // Envoyer une notification de message
  Future<void> _sendMessageNotification(
      String conversationId, String senderId, String content) async {
    try {
      // Récupérer les participants de la conversation
      DocumentSnapshot conversationDoc = await _firestore
          .collection('conversations')
          .doc(conversationId)
          .get();

      if (conversationDoc.exists) {
        List<String> participants = List<String>.from(
            (conversationDoc.data() as Map<String, dynamic>)['participants'] ??
                []);

        // Récupérer les informations de l'expéditeur
        DocumentSnapshot senderDoc =
            await _firestore.collection('users').doc(senderId).get();

        if (senderDoc.exists) {
          Map<String, dynamic> senderData =
              senderDoc.data() as Map<String, dynamic>;
          String senderName = senderData['fullName'] ?? 'Utilisateur';

          // Envoyer des notifications à tous les autres participants
          for (String participantId in participants) {
            if (participantId != senderId) {
              await _notificationService.sendNewMessageNotification(
                senderId: senderId,
                receiverId: participantId,
                senderName: senderName,
                message: content,
              );
            }
          }
        }
      }
    } catch (e) {
      debugPrint('Erreur lors de l\'envoi de la notification de message: $e');
    }
  }
}

class ConversationModel {
  final String id;
  final List<String> participants;
  final String lastMessage;
  final DateTime lastMessageTime;
  final DateTime createdAt;
  final UserModel? otherUser;

  ConversationModel({
    required this.id,
    required this.participants,
    required this.lastMessage,
    required this.lastMessageTime,
    required this.createdAt,
    this.otherUser,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'participants': participants,
      'lastMessage': lastMessage,
      'lastMessageTime': lastMessageTime.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'otherUser': otherUser?.toJson(),
    };
  }

  factory ConversationModel.fromJson(Map<String, dynamic> json) {
    return ConversationModel(
      id: json['id'] ?? '',
      participants: List<String>.from(json['participants'] ?? []),
      lastMessage: json['lastMessage'] ?? '',
      lastMessageTime: DateTime.parse(
          json['lastMessageTime'] ?? DateTime.now().toIso8601String()),
      createdAt:
          DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      otherUser: json['otherUser'] != null
          ? UserModel.fromJson(json['otherUser'])
          : null,
    );
  }
}
