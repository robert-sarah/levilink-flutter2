import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../models/post_model.dart';

class SearchService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Recherche d'utilisateurs
  Future<List<UserModel>> searchUsers(String query) async {
    try {
      if (query.isEmpty) return [];

      final snapshot = await _firestore
          .collection('users')
          .where('fullName', isGreaterThanOrEqualTo: query)
          .where('fullName', isLessThan: '$query\uf8ff')
          .limit(20)
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return UserModel.fromJson(data);
      }).toList();
    } catch (e) {
      throw 'Erreur lors de la recherche d\'utilisateurs: $e';
    }
  }

  // Recherche de posts
  Future<List<PostModel>> searchPosts(String query) async {
    try {
      if (query.isEmpty) return [];

      final snapshot = await _firestore
          .collection('posts')
          .where('content', isGreaterThanOrEqualTo: query)
          .where('content', isLessThan: '$query\uf8ff')
          .limit(20)
          .get();

      List<PostModel> posts = [];
      for (var doc in snapshot.docs) {
        final data = doc.data();
        data['id'] = doc.id;

        // Récupérer les données de l'auteur
        DocumentSnapshot authorDoc =
            await _firestore.collection('users').doc(data['authorId']).get();

        if (authorDoc.exists) {
          final authorData = authorDoc.data() as Map<String, dynamic>;
          authorData['id'] = authorDoc.id;
          data['author'] = authorData;

          posts.add(PostModel.fromJson(data));
        }
      }

      return posts;
    } catch (e) {
      throw 'Erreur lors de la recherche de posts: $e';
    }
  }

  // Recherche par hashtag
  Future<List<PostModel>> searchByHashtag(String hashtag) async {
    try {
      if (hashtag.isEmpty) return [];

      final snapshot = await _firestore
          .collection('posts')
          .where('hashtags', arrayContains: hashtag)
          .orderBy('createdAt', descending: true)
          .limit(20)
          .get();

      List<PostModel> posts = [];
      for (var doc in snapshot.docs) {
        final data = doc.data();
        data['id'] = doc.id;

        // Récupérer les données de l'auteur
        DocumentSnapshot authorDoc =
            await _firestore.collection('users').doc(data['authorId']).get();

        if (authorDoc.exists) {
          final authorData = authorDoc.data() as Map<String, dynamic>;
          authorData['id'] = authorDoc.id;
          data['author'] = authorData;

          posts.add(PostModel.fromJson(data));
        }
      }

      return posts;
    } catch (e) {
      throw 'Erreur lors de la recherche par hashtag: $e';
    }
  }

  // Recherche globale
  Future<Map<String, dynamic>> globalSearch(String query) async {
    try {
      if (query.isEmpty) return {};

      final results = <String, dynamic>{};

      // Recherche d'utilisateurs
      final users = await searchUsers(query);
      results['users'] = users;

      // Recherche de posts
      final posts = await searchPosts(query);
      results['posts'] = posts;

      // Recherche par hashtag
      final hashtagPosts = await searchByHashtag(query);
      results['hashtagPosts'] = hashtagPosts;

      return results;
    } catch (e) {
      throw 'Erreur lors de la recherche globale: $e';
    }
  }

  // Suggestions de recherche
  Future<List<String>> getSearchSuggestions(String query) async {
    try {
      if (query.isEmpty) return [];

      final suggestions = <String>{};

      // Suggestions d'utilisateurs
      final users = await searchUsers(query);
      for (var user in users) {
        suggestions.add(user.fullName);
      }

      // Suggestions de hashtags
      final hashtagSnapshot = await _firestore
          .collection('hashtags')
          .where('tag', isGreaterThanOrEqualTo: query)
          .where('tag', isLessThan: '$query\uf8ff')
          .limit(10)
          .get();

      for (var doc in hashtagSnapshot.docs) {
        final data = doc.data();
        suggestions.add(data['tag']);
      }

      return suggestions.toList();
    } catch (e) {
      return [];
    }
  }

  // Recherche avancée avec filtres
  Future<List<PostModel>> advancedSearch({
    String? query,
    String? authorId,
    DateTime? startDate,
    DateTime? endDate,
    List<String>? hashtags,
    String? location,
  }) async {
    try {
      Query queryRef = _firestore.collection('posts');

      // Filtres
      if (authorId != null) {
        queryRef = queryRef.where('authorId', isEqualTo: authorId);
      }

      if (startDate != null) {
        queryRef = queryRef.where('createdAt', isGreaterThanOrEqualTo: startDate);
      }

      if (endDate != null) {
        queryRef = queryRef.where('createdAt', isLessThanOrEqualTo: endDate);
      }

      if (hashtags != null && hashtags.isNotEmpty) {
        queryRef = queryRef.where('hashtags', arrayContainsAny: hashtags);
      }

      if (location != null) {
        queryRef = queryRef.where('location', isEqualTo: location);
      }

      final snapshot = await queryRef.orderBy('createdAt', descending: true).limit(50).get();

      List<PostModel> posts = [];
      for (var doc in snapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;

        // Récupérer les données de l'auteur
        DocumentSnapshot authorDoc =
            await _firestore.collection('users').doc(data['authorId']).get();

        if (authorDoc.exists) {
          final authorData = authorDoc.data() as Map<String, dynamic>;
          authorData['id'] = authorDoc.id;
          data['author'] = authorData;

          posts.add(PostModel.fromJson(data));
        }
      }

      return posts;
    } catch (e) {
      throw 'Erreur lors de la recherche avancée: $e';
    }
  }
} 