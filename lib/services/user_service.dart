import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class UserService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Obtenir un utilisateur par ID
  Future<UserModel?> getUserById(String userId) async {
    try {
      DocumentSnapshot doc = await _firestore
          .collection('users')
          .doc(userId)
          .get();
      if (doc.exists) {
        return UserModel.fromJson(doc.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      throw 'Erreur lors de la récupération de l\'utilisateur: $e';
    }
  }

  // Obtenir un utilisateur par ID (alias pour compatibilité)
  Future<UserModel?> getUser(String userId) async {
    return await getUserById(userId);
  }

  // Obtenir tous les utilisateurs
  Future<List<UserModel>> getAllUsers() async {
    try {
      QuerySnapshot snapshot = await _firestore.collection('users').get();
      return snapshot.docs.map((doc) {
        return UserModel.fromJson(doc.data() as Map<String, dynamic>);
      }).toList();
    } catch (e) {
      throw 'Erreur lors de la récupération des utilisateurs: $e';
    }
  }

  // Stream pour obtenir un utilisateur par ID
  Stream<UserModel?> getUserStream(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .snapshots()
        .map((snapshot) {
          if (snapshot.exists) {
            return UserModel.fromJson(snapshot.data() as Map<String, dynamic>);
          }
          return null;
        });
  }

  // Rechercher des utilisateurs
  Future<List<UserModel>> searchUsers(String query) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('users')
          .where('fullName', isGreaterThanOrEqualTo: query)
          .where('fullName', isLessThan: '$query\uf8ff')
          .limit(10)
          .get();
      
      return snapshot.docs.map((doc) {
        return UserModel.fromJson(doc.data() as Map<String, dynamic>);
      }).toList();
    } catch (e) {
      throw 'Erreur lors de la recherche d\'utilisateurs: $e';
    }
  }

  // Obtenir les amis d'un utilisateur
  Future<List<UserModel>> getFriends(String userId) async {
    try {
      DocumentSnapshot userDoc = await _firestore
          .collection('users')
          .doc(userId)
          .get();
      
      if (userDoc.exists) {
        Map<String, dynamic> data = userDoc.data() as Map<String, dynamic>;
        List<String> friendIds = List<String>.from(data['friends'] ?? []);
        
        List<UserModel> friends = [];
        for (String friendId in friendIds) {
          UserModel? friend = await getUserById(friendId);
          if (friend != null) {
            friends.add(friend);
          }
        }
        return friends;
      }
      return [];
    } catch (e) {
      throw 'Erreur lors de la récupération des amis: $e';
    }
  }

  // Obtenir les followers d'un utilisateur
  Future<List<UserModel>> getFollowers(String userId) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('followers')
          .where('followingId', isEqualTo: userId)
          .get();
      
      List<String> followerIds = snapshot.docs.map((doc) => doc['followerId'] as String).toList();
      
      List<UserModel> followers = [];
      for (String followerId in followerIds) {
        UserModel? follower = await getUserById(followerId);
        if (follower != null) {
          followers.add(follower);
        }
      }
      return followers;
    } catch (e) {
      throw 'Erreur lors de la récupération des followers: $e';
    }
  }

  // Obtenir les utilisateurs suivis
  Future<List<UserModel>> getFollowing(String userId) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('followers')
          .where('followerId', isEqualTo: userId)
          .get();
      
      List<String> followingIds = snapshot.docs.map((doc) => doc['followingId'] as String).toList();
      
      List<UserModel> following = [];
      for (String followingId in followingIds) {
        UserModel? user = await getUserById(followingId);
        if (user != null) {
          following.add(user);
        }
      }
      return following;
    } catch (e) {
      throw 'Erreur lors de la récupération des utilisateurs suivis: $e';
    }
  }

  // Obtenir les suggestions d'amis
  Future<List<UserModel>> getFriendSuggestions(String userId) async {
    try {
      // Obtenir les amis actuels
      List<UserModel> currentFriends = await getFriends(userId);
      List<String> currentFriendIds = currentFriends.map((f) => f.id).toList();
      
      // Obtenir tous les utilisateurs sauf l'utilisateur actuel et ses amis
      QuerySnapshot snapshot = await _firestore
          .collection('users')
          .where(FieldPath.documentId, isNotEqualTo: userId)
          .limit(20)
          .get();
      
      List<UserModel> suggestions = [];
      for (var doc in snapshot.docs) {
        UserModel user = UserModel.fromJson(doc.data() as Map<String, dynamic>);
        if (!currentFriendIds.contains(user.id)) {
          suggestions.add(user);
        }
      }
      
      return suggestions;
    } catch (e) {
      throw 'Erreur lors de la récupération des suggestions: $e';
    }
  }

  // Envoyer une demande d'amitié
  Future<void> sendFriendRequest(String fromUserId, String toUserId) async {
    try {
      await _firestore.collection('friendRequests').add({
        'fromUserId': fromUserId,
        'toUserId': toUserId,
        'status': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw 'Erreur lors de l\'envoi de la demande d\'amitié: $e';
    }
  }

  // Accepter une demande d'amitié
  Future<void> acceptFriendRequest(String fromUserId, String toUserId) async {
    try {
      await _firestore.runTransaction((transaction) async {
        // Mettre à jour le statut de la demande
        QuerySnapshot requests = await _firestore
            .collection('friendRequests')
            .where('fromUserId', isEqualTo: fromUserId)
            .where('toUserId', isEqualTo: toUserId)
            .where('status', isEqualTo: 'pending')
            .get();
        
        for (var doc in requests.docs) {
          transaction.update(doc.reference, {'status': 'accepted'});
        }
        
        // Ajouter aux amis
        transaction.update(
          _firestore.collection('users').doc(fromUserId),
          {'friends': FieldValue.arrayUnion([toUserId])},
        );
        
        transaction.update(
          _firestore.collection('users').doc(toUserId),
          {'friends': FieldValue.arrayUnion([fromUserId])},
        );
      });
    } catch (e) {
      throw 'Erreur lors de l\'acceptation de la demande d\'amitié: $e';
    }
  }

  // Refuser une demande d'amitié
  Future<void> rejectFriendRequest(String fromUserId, String toUserId) async {
    try {
      QuerySnapshot requests = await _firestore
          .collection('friendRequests')
          .where('fromUserId', isEqualTo: fromUserId)
          .where('toUserId', isEqualTo: toUserId)
          .where('status', isEqualTo: 'pending')
          .get();
      
      for (var doc in requests.docs) {
        await doc.reference.update({'status': 'rejected'});
      }
    } catch (e) {
      throw 'Erreur lors du refus de la demande d\'amitié: $e';
    }
  }

  // Suivre un utilisateur
  Future<void> followUser(String followerId, String followingId) async {
    try {
      await _firestore.collection('followers').add({
        'followerId': followerId,
        'followingId': followingId,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw 'Erreur lors du suivi de l\'utilisateur: $e';
    }
  }

  // Ne plus suivre un utilisateur
  Future<void> unfollowUser(String followerId, String followingId) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('followers')
          .where('followerId', isEqualTo: followerId)
          .where('followingId', isEqualTo: followingId)
          .get();
      
      for (var doc in snapshot.docs) {
        await doc.reference.delete();
      }
    } catch (e) {
      throw 'Erreur lors du désabonnement: $e';
    }
  }

  // Obtenir les demandes d'amitié en attente
  Future<List<UserModel>> getPendingFriendRequests(String userId) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('friendRequests')
          .where('toUserId', isEqualTo: userId)
          .where('status', isEqualTo: 'pending')
          .get();
      
      List<String> fromUserIds = snapshot.docs.map((doc) => doc['fromUserId'] as String).toList();
      
      List<UserModel> users = [];
      for (String fromUserId in fromUserIds) {
        UserModel? user = await getUserById(fromUserId);
        if (user != null) {
          users.add(user);
        }
      }
      return users;
    } catch (e) {
      throw 'Erreur lors de la récupération des demandes d\'amitié: $e';
    }
  }

  // Bloquer un utilisateur
  Future<void> blockUser(String userId, String blockedUserId) async {
    try {
      await _firestore.collection('blocks').add({
        'userId': userId,
        'blockedUserId': blockedUserId,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw 'Erreur lors du blocage de l\'utilisateur: $e';
    }
  }

  // Débloquer un utilisateur
  Future<void> unblockUser(String userId, String blockedUserId) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('blocks')
          .where('userId', isEqualTo: userId)
          .where('blockedUserId', isEqualTo: blockedUserId)
          .get();
      
      for (var doc in snapshot.docs) {
        await doc.reference.delete();
      }
    } catch (e) {
      throw 'Erreur lors du déblocage de l\'utilisateur: $e';
    }
  }

  // Obtenir les utilisateurs bloqués
  Future<List<UserModel>> getBlockedUsers(String userId) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('blocks')
          .where('userId', isEqualTo: userId)
          .get();
      
      List<String> blockedUserIds = snapshot.docs.map((doc) => doc['blockedUserId'] as String).toList();
      
      List<UserModel> users = [];
      for (String blockedUserId in blockedUserIds) {
        UserModel? user = await getUserById(blockedUserId);
        if (user != null) {
          users.add(user);
        }
      }
      return users;
    } catch (e) {
      throw 'Erreur lors de la récupération des utilisateurs bloqués: $e';
    }
  }

  // Mettre à jour le profil utilisateur
  Future<void> updateProfile(String userId, Map<String, dynamic> updates) async {
    try {
      await _firestore.collection('users').doc(userId).update(updates);
    } catch (e) {
      throw 'Erreur lors de la mise à jour du profil: $e';
    }
  }

  // Ajouter un ami (alias pour compatibilité)
  Future<void> addFriend(String userId, String friendId) async {
    try {
      await _firestore.runTransaction((transaction) async {
        // Ajouter l'ami à la liste des amis de l'utilisateur
        transaction.update(
          _firestore.collection('users').doc(userId),
          {'friends': FieldValue.arrayUnion([friendId])},
        );
        
        // Ajouter l'utilisateur à la liste des amis de l'ami
        transaction.update(
          _firestore.collection('users').doc(friendId),
          {'friends': FieldValue.arrayUnion([userId])},
        );
      });
    } catch (e) {
      throw 'Erreur lors de l\'ajout d\'ami: $e';
    }
  }

  // Supprimer un ami
  Future<void> removeFriend(String userId, String friendId) async {
    try {
      await _firestore.runTransaction((transaction) async {
        // Retirer l'ami de la liste des amis de l'utilisateur
        transaction.update(
          _firestore.collection('users').doc(userId),
          {'friends': FieldValue.arrayRemove([friendId])},
        );
        
        // Retirer l'utilisateur de la liste des amis de l'ami
        transaction.update(
          _firestore.collection('users').doc(friendId),
          {'friends': FieldValue.arrayRemove([userId])},
        );
      });
    } catch (e) {
      throw 'Erreur lors de la suppression d\'ami: $e';
    }
  }
} 