import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class SecurityService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Signaler un utilisateur
  Future<void> reportUser(String reporterId, String reportedUserId, String reason, String description) async {
    try {
      await _firestore.collection('reports').add({
        'reporterId': reporterId,
        'reportedUserId': reportedUserId,
        'type': 'user',
        'reason': reason,
        'description': description,
        'status': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw 'Erreur lors du signalement: $e';
    }
  }

  // Signaler un post
  Future<void> reportPost(String reporterId, String postId, String reason, String description) async {
    try {
      await _firestore.collection('reports').add({
        'reporterId': reporterId,
        'postId': postId,
        'type': 'post',
        'reason': reason,
        'description': description,
        'status': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw 'Erreur lors du signalement: $e';
    }
  }

  // Signaler un commentaire
  Future<void> reportComment(String reporterId, String commentId, String reason, String description) async {
    try {
      await _firestore.collection('reports').add({
        'reporterId': reporterId,
        'commentId': commentId,
        'type': 'comment',
        'reason': reason,
        'description': description,
        'status': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw 'Erreur lors du signalement: $e';
    }
  }

  // Bloquer un utilisateur
  Future<void> blockUser(String blockerId, String blockedUserId) async {
    try {
      await _firestore.collection('users').doc(blockerId).update({
        'blockedUsers': FieldValue.arrayUnion([blockedUserId]),
      });
    } catch (e) {
      throw 'Erreur lors du blocage: $e';
    }
  }

  // Débloquer un utilisateur
  Future<void> unblockUser(String blockerId, String blockedUserId) async {
    try {
      await _firestore.collection('users').doc(blockerId).update({
        'blockedUsers': FieldValue.arrayRemove([blockedUserId]),
      });
    } catch (e) {
      throw 'Erreur lors du déblocage: $e';
    }
  }

  // Vérifier si un utilisateur est bloqué
  Future<bool> isUserBlocked(String userId, String otherUserId) async {
    try {
      final userDoc = await _firestore.collection('users').doc(userId).get();
      if (userDoc.exists) {
        final userData = userDoc.data() as Map<String, dynamic>;
        final blockedUsers = List<String>.from(userData['blockedUsers'] ?? []);
        return blockedUsers.contains(otherUserId);
      }
      return false;
    } catch (e) {
      debugPrint('Erreur lors de la vérification du blocage: $e');
      return false;
    }
  }

  // Modération automatique du contenu
  Future<bool> moderateContent(String content) async {
    try {
      // Liste de mots interdits (à étendre)
      final forbiddenWords = [
        'spam', 'arnaque', 'fraude', 'harcèlement',
        'discrimination', 'violence', 'drogue', 'pornographie'
      ];

      final lowerContent = content.toLowerCase();
      for (final word in forbiddenWords) {
        if (lowerContent.contains(word)) {
          return false; // Contenu inapproprié
        }
      }

      return true; // Contenu approprié
    } catch (e) {
      debugPrint('Erreur lors de la modération: $e');
      return true; // En cas d'erreur, on autorise
    }
  }

  // Vérifier la sécurité du mot de passe
  bool isPasswordSecure(String password) {
    if (password.length < 8) return false;
    
    bool hasUppercase = false;
    bool hasLowercase = false;
    bool hasDigit = false;
    bool hasSpecialChar = false;

    for (int i = 0; i < password.length; i++) {
      final char = password[i];
      if (char.contains(RegExp(r'[A-Z]'))) hasUppercase = true;
      if (char.contains(RegExp(r'[a-z]'))) hasLowercase = true;
      if (char.contains(RegExp(r'[0-9]'))) hasDigit = true;
      if (char.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) hasSpecialChar = true;
    }

    return hasUppercase && hasLowercase && hasDigit && hasSpecialChar;
  }

  // Valider l'email
  bool isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  // Valider le numéro de téléphone
  bool isValidPhone(String phone) {
    return RegExp(r'^\+?[\d\s-]{10,}$').hasMatch(phone);
  }

  // Obtenir les statistiques de sécurité
  Future<Map<String, dynamic>> getSecurityStats(String userId) async {
    try {
      final reportsSnapshot = await _firestore
          .collection('reports')
          .where('reportedUserId', isEqualTo: userId)
          .get();

      final blockedUsersDoc = await _firestore.collection('users').doc(userId).get();
      final blockedUsers = blockedUsersDoc.exists 
          ? List<String>.from(blockedUsersDoc.data()?['blockedUsers'] ?? [])
          : [];

      return {
        'totalReports': reportsSnapshot.docs.length,
        'pendingReports': reportsSnapshot.docs.where((doc) => doc['status'] == 'pending').length,
        'resolvedReports': reportsSnapshot.docs.where((doc) => doc['status'] == 'resolved').length,
        'blockedUsersCount': blockedUsers.length,
      };
    } catch (e) {
      throw 'Erreur lors de la récupération des statistiques: $e';
    }
  }

  // Marquer un rapport comme résolu
  Future<void> resolveReport(String reportId, String moderatorId, String action) async {
    try {
      await _firestore.collection('reports').doc(reportId).update({
        'status': 'resolved',
        'moderatorId': moderatorId,
        'action': action,
        'resolvedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw 'Erreur lors de la résolution du rapport: $e';
    }
  }

  // Obtenir les rapports en attente
  Future<List<Map<String, dynamic>>> getPendingReports() async {
    try {
      final snapshot = await _firestore
          .collection('reports')
          .where('status', isEqualTo: 'pending')
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e) {
      throw 'Erreur lors de la récupération des rapports: $e';
    }
  }
} 