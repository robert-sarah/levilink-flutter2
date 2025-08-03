import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import 'notification_service.dart';

class FriendService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final NotificationService _notificationService = NotificationService();

  // Envoyer une demande d'ami
  Future<void> sendFriendRequest(String senderId, String receiverId) async {
    try {
      // Vérifier si une demande existe déjà
      QuerySnapshot existingRequest = await _firestore
          .collection('friend_requests')
          .where('senderId', isEqualTo: senderId)
          .where('receiverId', isEqualTo: receiverId)
          .where('status', isEqualTo: 'pending')
          .get();

      if (existingRequest.docs.isNotEmpty) {
        throw 'Une demande d\'ami a déjà été envoyée';
      }

      // Créer la demande d'ami
      await _firestore.collection('friend_requests').add({
        'senderId': senderId,
        'receiverId': receiverId,
        'status': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
      });

      // Envoyer une notification
      await _sendFriendRequestNotification(senderId, receiverId);
    } catch (e) {
      throw 'Erreur lors de l\'envoi de la demande d\'ami: $e';
    }
  }

  // Accepter une demande d'ami
  Future<void> acceptFriendRequest(String requestId) async {
    try {
      // Récupérer les détails de la demande
      DocumentSnapshot requestDoc =
          await _firestore.collection('friend_requests').doc(requestId).get();

      if (!requestDoc.exists) {
        throw 'Demande d\'ami non trouvée';
      }

      Map<String, dynamic> requestData =
          requestDoc.data() as Map<String, dynamic>;
      String senderId = requestData['senderId'];
      String receiverId = requestData['receiverId'];

      // Mettre à jour le statut de la demande
      await _firestore.collection('friend_requests').doc(requestId).update({
        'status': 'accepted',
        'acceptedAt': FieldValue.serverTimestamp(),
      });

      // Ajouter les utilisateurs comme amis
      await _addFriend(senderId, receiverId);
      await _addFriend(receiverId, senderId);
    } catch (e) {
      throw 'Erreur lors de l\'acceptation de la demande d\'ami: $e';
    }
  }

  // Refuser une demande d'ami
  Future<void> rejectFriendRequest(String requestId) async {
    try {
      await _firestore.collection('friend_requests').doc(requestId).update({
        'status': 'rejected',
        'rejectedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw 'Erreur lors du refus de la demande d\'ami: $e';
    }
  }

  // Supprimer un ami
  Future<void> removeFriend(String userId, String friendId) async {
    try {
      await _removeFriendFromUser(userId, friendId);
      await _removeFriendFromUser(friendId, userId);
    } catch (e) {
      throw 'Erreur lors de la suppression de l\'ami: $e';
    }
  }

  // Obtenir la liste des amis
  Stream<List<UserModel>> getFriends(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .snapshots()
        .asyncMap((userDoc) async {
      if (!userDoc.exists) return [];

      Map<String, dynamic> userData = userDoc.data() as Map<String, dynamic>;
      List<String> friendIds = List<String>.from(userData['friends'] ?? []);

      List<UserModel> friends = [];
      for (String friendId in friendIds) {
        DocumentSnapshot friendDoc =
            await _firestore.collection('users').doc(friendId).get();

        if (friendDoc.exists) {
          Map<String, dynamic> friendData =
              friendDoc.data() as Map<String, dynamic>;
          friendData['id'] = friendDoc.id;
          friends.add(UserModel.fromJson(friendData));
        }
      }
      return friends;
    });
  }

  // Obtenir les demandes d'ami en attente
  Stream<List<FriendRequestModel>> getPendingFriendRequests(String userId) {
    return _firestore
        .collection('friend_requests')
        .where('receiverId', isEqualTo: userId)
        .where('status', isEqualTo: 'pending')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .asyncMap((snapshot) async {
      List<FriendRequestModel> requests = [];
      for (var doc in snapshot.docs) {
        Map<String, dynamic> data = doc.data();
        data['id'] = doc.id;

        // Récupérer les informations de l'expéditeur
        DocumentSnapshot senderDoc =
            await _firestore.collection('users').doc(data['senderId']).get();

        if (senderDoc.exists) {
          Map<String, dynamic> senderData =
              senderDoc.data() as Map<String, dynamic>;
          senderData['id'] = senderDoc.id;
          data['sender'] = senderData;

          requests.add(FriendRequestModel.fromJson(data));
        }
      }
      return requests;
    });
  }

  // Obtenir les suggestions d'amis
  Future<List<UserModel>> getFriendSuggestions(String userId) async {
    try {
      // Récupérer les amis actuels
      DocumentSnapshot userDoc =
          await _firestore.collection('users').doc(userId).get();

      if (!userDoc.exists) return [];

      Map<String, dynamic> userData = userDoc.data() as Map<String, dynamic>;
      List<String> currentFriends =
          List<String>.from(userData['friends'] ?? []);
      currentFriends.add(userId); // Exclure l'utilisateur lui-même

      // Récupérer les utilisateurs qui ne sont pas encore amis
      QuerySnapshot suggestionsSnapshot = await _firestore
          .collection('users')
          .where(FieldPath.documentId,
              whereNotIn: currentFriends.isEmpty ? [''] : currentFriends)
          .limit(10)
          .get();

      List<UserModel> suggestions = [];
      for (var doc in suggestionsSnapshot.docs) {
        Map<String, dynamic> userData = doc.data() as Map<String, dynamic>;
        userData['id'] = doc.id;
        suggestions.add(UserModel.fromJson(userData));
      }

      return suggestions;
    } catch (e) {
      throw 'Erreur lors de la récupération des suggestions d\'amis: $e';
    }
  }

  // Bloquer un utilisateur
  Future<void> blockUser(String userId, String blockedUserId) async {
    try {
      await _firestore.collection('users').doc(userId).update({
        'blockedUsers': FieldValue.arrayUnion([blockedUserId]),
      });
    } catch (e) {
      throw 'Erreur lors du blocage de l\'utilisateur: $e';
    }
  }

  // Débloquer un utilisateur
  Future<void> unblockUser(String userId, String blockedUserId) async {
    try {
      await _firestore.collection('users').doc(userId).update({
        'blockedUsers': FieldValue.arrayRemove([blockedUserId]),
      });
    } catch (e) {
      throw 'Erreur lors du déblocage de l\'utilisateur: $e';
    }
  }

  // Vérifier si un utilisateur est bloqué
  Future<bool> isUserBlocked(String userId, String otherUserId) async {
    try {
      DocumentSnapshot userDoc =
          await _firestore.collection('users').doc(userId).get();

      if (!userDoc.exists) return false;

      Map<String, dynamic> userData = userDoc.data() as Map<String, dynamic>;
      List<String> blockedUsers =
          List<String>.from(userData['blockedUsers'] ?? []);

      return blockedUsers.contains(otherUserId);
    } catch (e) {
      return false;
    }
  }

  // Méthodes privées
  Future<void> _addFriend(String userId, String friendId) async {
    await _firestore.collection('users').doc(userId).update({
      'friends': FieldValue.arrayUnion([friendId]),
    });
  }

  Future<void> _removeFriendFromUser(String userId, String friendId) async {
    await _firestore.collection('users').doc(userId).update({
      'friends': FieldValue.arrayRemove([friendId]),
    });
  }

  Future<void> _sendFriendRequestNotification(
      String senderId, String receiverId) async {
    try {
      // Récupérer les informations de l'expéditeur
      DocumentSnapshot senderDoc =
          await _firestore.collection('users').doc(senderId).get();

      if (senderDoc.exists) {
        Map<String, dynamic> senderData =
            senderDoc.data() as Map<String, dynamic>;
        String senderName = senderData['fullName'] ?? 'Utilisateur';

        await _notificationService.sendFriendRequestNotification(
          senderId: senderId,
          receiverId: receiverId,
          senderName: senderName,
        );
      }
    } catch (e) {
      debugPrint(
          'Erreur lors de l\'envoi de la notification de demande d\'ami: $e');
    }
  }
}

class FriendRequestModel {
  final String id;
  final String senderId;
  final String receiverId;
  final String status;
  final DateTime createdAt;
  final DateTime? acceptedAt;
  final DateTime? rejectedAt;
  final UserModel? sender;

  FriendRequestModel({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.status,
    required this.createdAt,
    this.acceptedAt,
    this.rejectedAt,
    this.sender,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'senderId': senderId,
      'receiverId': receiverId,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
      'acceptedAt': acceptedAt?.toIso8601String(),
      'rejectedAt': rejectedAt?.toIso8601String(),
      'sender': sender?.toJson(),
    };
  }

  factory FriendRequestModel.fromJson(Map<String, dynamic> json) {
    return FriendRequestModel(
      id: json['id'] ?? '',
      senderId: json['senderId'] ?? '',
      receiverId: json['receiverId'] ?? '',
      status: json['status'] ?? '',
      createdAt:
          DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      acceptedAt: json['acceptedAt'] != null
          ? DateTime.parse(json['acceptedAt'])
          : null,
      rejectedAt: json['rejectedAt'] != null
          ? DateTime.parse(json['rejectedAt'])
          : null,
      sender:
          json['sender'] != null ? UserModel.fromJson(json['sender']) : null,
    );
  }
}
