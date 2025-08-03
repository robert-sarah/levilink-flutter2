import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/group_model.dart';
import '../models/user_model.dart';

class GroupService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Créer un groupe
  Future<String> createGroup(GroupModel group) async {
    try {
      final docRef = await _firestore.collection('groups').add(group.toJson());
      return docRef.id;
    } catch (e) {
      throw 'Erreur lors de la création du groupe: $e';
    }
  }

  // Obtenir un groupe par ID
  Future<GroupModel?> getGroupById(String groupId) async {
    try {
      final doc = await _firestore.collection('groups').doc(groupId).get();
      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return GroupModel.fromJson(data);
      }
      return null;
    } catch (e) {
      throw 'Erreur lors de la récupération du groupe: $e';
    }
  }

  // Obtenir les groupes de l'utilisateur
  Future<List<GroupModel>> getUserGroups(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('groups')
          .where('members', arrayContains: userId)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return GroupModel.fromJson(data);
      }).toList();
    } catch (e) {
      throw 'Erreur lors de la récupération des groupes: $e';
    }
  }

  // Rechercher des groupes
  Future<List<GroupModel>> searchGroups(String query) async {
    try {
      if (query.isEmpty) return [];

      final snapshot = await _firestore
          .collection('groups')
          .where('name', isGreaterThanOrEqualTo: query)
          .where('name', isLessThan: '$query\uf8ff')
          .where('isPrivate', isEqualTo: false)
          .limit(20)
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return GroupModel.fromJson(data);
      }).toList();
    } catch (e) {
      throw 'Erreur lors de la recherche de groupes: $e';
    }
  }

  // Rejoindre un groupe
  Future<void> joinGroup(String groupId, String userId) async {
    try {
      await _firestore.collection('groups').doc(groupId).update({
        'members': FieldValue.arrayUnion([userId]),
        'memberCount': FieldValue.increment(1),
      });
    } catch (e) {
      throw 'Erreur lors de la jointure du groupe: $e';
    }
  }

  // Quitter un groupe
  Future<void> leaveGroup(String groupId, String userId) async {
    try {
      await _firestore.collection('groups').doc(groupId).update({
        'members': FieldValue.arrayRemove([userId]),
        'memberCount': FieldValue.increment(-1),
      });
    } catch (e) {
      throw 'Erreur lors du départ du groupe: $e';
    }
  }

  // Ajouter un admin
  Future<void> addAdmin(String groupId, String userId) async {
    try {
      await _firestore.collection('groups').doc(groupId).update({
        'admins': FieldValue.arrayUnion([userId]),
      });
    } catch (e) {
      throw 'Erreur lors de l\'ajout d\'admin: $e';
    }
  }

  // Retirer un admin
  Future<void> removeAdmin(String groupId, String userId) async {
    try {
      await _firestore.collection('groups').doc(groupId).update({
        'admins': FieldValue.arrayRemove([userId]),
      });
    } catch (e) {
      throw 'Erreur lors du retrait d\'admin: $e';
    }
  }

  // Supprimer un membre
  Future<void> removeMember(String groupId, String userId) async {
    try {
      await _firestore.collection('groups').doc(groupId).update({
        'members': FieldValue.arrayRemove([userId]),
        'admins': FieldValue.arrayRemove([userId]),
        'memberCount': FieldValue.increment(-1),
      });
    } catch (e) {
      throw 'Erreur lors du retrait du membre: $e';
    }
  }

  // Mettre à jour le groupe
  Future<void> updateGroup(String groupId, Map<String, dynamic> updates) async {
    try {
      await _firestore.collection('groups').doc(groupId).update(updates);
    } catch (e) {
      throw 'Erreur lors de la mise à jour du groupe: $e';
    }
  }

  // Supprimer un groupe
  Future<void> deleteGroup(String groupId) async {
    try {
      await _firestore.collection('groups').doc(groupId).delete();
    } catch (e) {
      throw 'Erreur lors de la suppression du groupe: $e';
    }
  }

  // Obtenir les membres du groupe
  Future<List<UserModel>> getGroupMembers(String groupId) async {
    try {
      final group = await getGroupById(groupId);
      if (group == null) return [];

      List<UserModel> members = [];
      for (String memberId in group.members) {
        final userDoc = await _firestore.collection('users').doc(memberId).get();
        if (userDoc.exists) {
          final userData = userDoc.data() as Map<String, dynamic>;
          userData['id'] = userDoc.id;
          members.add(UserModel.fromJson(userData));
        }
      }

      return members;
    } catch (e) {
      throw 'Erreur lors de la récupération des membres: $e';
    }
  }

  // Vérifier si l'utilisateur est membre
  Future<bool> isMember(String groupId, String userId) async {
    try {
      final group = await getGroupById(groupId);
      return group?.members.contains(userId) ?? false;
    } catch (e) {
      return false;
    }
  }

  // Vérifier si l'utilisateur est admin
  Future<bool> isAdmin(String groupId, String userId) async {
    try {
      final group = await getGroupById(groupId);
      return group?.admins.contains(userId) ?? false;
    } catch (e) {
      return false;
    }
  }
} 