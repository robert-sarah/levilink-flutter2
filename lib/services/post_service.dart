import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/post_model.dart';

class PostService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Créer un nouveau post
  Future<String> createPost({
    required String content,
    required String authorId,
    List<String> mediaUrls = const [],
    bool isPublic = true,
  }) async {
    try {
      // Récupérer les données de l'auteur
      DocumentSnapshot authorDoc =
          await _firestore.collection('users').doc(authorId).get();

      if (!authorDoc.exists) {
        throw 'Utilisateur non trouvé';
      }

      DocumentReference docRef = await _firestore.collection('posts').add({
        'authorId': authorId,
        'content': content,
        'media': mediaUrls,
        'likes': [],
        'comments': [],
        'shares': [],
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        'isPublic': isPublic,
      });

      return docRef.id;
    } catch (e) {
      throw 'Erreur lors de la création du post: $e';
    }
  }

  // Obtenir tous les posts (feed principal)
  Stream<List<PostModel>> getFeedPosts() {
    return _firestore
        .collection('posts')
        .where('isPublic', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .limit(20)
        .snapshots()
        .asyncMap((snapshot) async {
      List<PostModel> posts = [];
      for (var doc in snapshot.docs) {
        Map<String, dynamic> data = doc.data();
        data['id'] = doc.id;

        // Récupérer les données de l'auteur
        DocumentSnapshot authorDoc =
            await _firestore.collection('users').doc(data['authorId']).get();

        if (authorDoc.exists) {
          Map<String, dynamic> authorData =
              authorDoc.data() as Map<String, dynamic>;
          authorData['id'] = authorDoc.id;
          data['author'] = authorData;

          posts.add(PostModel.fromJson(data));
        }
      }
      return posts;
    });
  }

  // Obtenir les posts d'un utilisateur spécifique
  Stream<List<PostModel>> getUserPosts(String userId) {
    return _firestore
        .collection('posts')
        .where('authorId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .asyncMap((snapshot) async {
      List<PostModel> posts = [];
      for (var doc in snapshot.docs) {
        Map<String, dynamic> data = doc.data();
        data['id'] = doc.id;

        // Récupérer les données de l'auteur
        DocumentSnapshot authorDoc =
            await _firestore.collection('users').doc(data['authorId']).get();

        if (authorDoc.exists) {
          Map<String, dynamic> authorData =
              authorDoc.data() as Map<String, dynamic>;
          authorData['id'] = authorDoc.id;
          data['author'] = authorData;

          posts.add(PostModel.fromJson(data));
        }
      }
      return posts;
    });
  }

  // Obtenir un post par ID
  Future<PostModel?> getPostById(String postId) async {
    try {
      DocumentSnapshot doc =
          await _firestore.collection('posts').doc(postId).get();

      if (doc.exists) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;

        // Récupérer les données de l'auteur
        DocumentSnapshot authorDoc =
            await _firestore.collection('users').doc(data['authorId']).get();

        if (authorDoc.exists) {
          Map<String, dynamic> authorData =
              authorDoc.data() as Map<String, dynamic>;
          authorData['id'] = authorDoc.id;
          data['author'] = authorData;

          return PostModel.fromJson(data);
        }
      }
      return null;
    } catch (e) {
      throw 'Erreur lors de la récupération du post: $e';
    }
  }

  // Liker un post
  Future<void> likePost(String postId, String userId) async {
    try {
      await _firestore.collection('posts').doc(postId).update({
        'likes': FieldValue.arrayUnion([userId]),
      });
    } catch (e) {
      throw 'Erreur lors du like du post: $e';
    }
  }

  // Ne plus liker un post
  Future<void> unlikePost(String postId, String userId) async {
    try {
      await _firestore.collection('posts').doc(postId).update({
        'likes': FieldValue.arrayRemove([userId]),
      });
    } catch (e) {
      throw 'Erreur lors du unlike du post: $e';
    }
  }

  // Ajouter un commentaire
  Future<void> addComment(
      String postId, String content, String authorId) async {
    try {
      // Récupérer les données de l'auteur
      DocumentSnapshot authorDoc =
          await _firestore.collection('users').doc(authorId).get();

      if (!authorDoc.exists) {
        throw 'Utilisateur non trouvé';
      }

      await _firestore
          .collection('posts')
          .doc(postId)
          .collection('comments')
          .add({
        'authorId': authorId,
        'content': content,
        'createdAt': FieldValue.serverTimestamp(),
        'likes': [],
      });
    } catch (e) {
      throw 'Erreur lors de l\'ajout du commentaire: $e';
    }
  }

  // Obtenir les commentaires d'un post
  Stream<List<Map<String, dynamic>>> getPostComments(String postId) {
    return _firestore
        .collection('posts')
        .doc(postId)
        .collection('comments')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = Map<String, dynamic>.from(doc.data());
        data['id'] = doc.id;
        return data;
      }).toList();
    });
  }

  // Supprimer un post
  Future<void> deletePost(String postId) async {
    try {
      await _firestore.collection('posts').doc(postId).delete();
    } catch (e) {
      throw 'Erreur lors de la suppression du post: $e';
    }
  }

  // Partager un post
  Future<void> sharePost(String postId, String userId) async {
    try {
      await _firestore.collection('posts').doc(postId).update({
        'shares': FieldValue.arrayUnion([userId]),
      });
    } catch (e) {
      throw 'Erreur lors du partage du post: $e';
    }
  }

  // Mettre à jour un post
  Future<void> updatePost(String postId, Map<String, dynamic> updates) async {
    try {
      await _firestore.collection('posts').doc(postId).update(updates);
    } catch (e) {
      throw 'Erreur lors de la mise à jour du post: $e';
    }
  }

  // Obtenir les posts populaires
  Stream<List<PostModel>> getPopularPosts() {
    return _firestore
        .collection('posts')
        .orderBy('likeCount', descending: true)
        .orderBy('createdAt', descending: true)
        .limit(10)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        Map<String, dynamic> data = doc.data();
        data['id'] = doc.id;
        return PostModel.fromJson(data);
      }).toList();
    });
  }

  // Rechercher des posts
  Future<List<PostModel>> searchPosts(String query) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('posts')
          .where('content', isGreaterThanOrEqualTo: query)
          .where('content', isLessThan: '$query\uf8ff')
          .limit(10)
          .get();

      List<PostModel> posts = [];
      for (var doc in snapshot.docs) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;

        // Récupérer les données de l'auteur
        DocumentSnapshot authorDoc =
            await _firestore.collection('users').doc(data['authorId']).get();

        if (authorDoc.exists) {
          Map<String, dynamic> authorData =
              authorDoc.data() as Map<String, dynamic>;
          authorData['id'] = authorDoc.id;
          data['author'] = authorData;

          posts.add(PostModel.fromJson(data));
        }
      }
      return posts;
    } catch (e) {
      throw 'Erreur lors de la recherche: ${e.toString()}';
    }
  }

  // Obtenir les posts avec des hashtags
  Future<List<PostModel>> getPostsByHashtag(String hashtag) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('posts')
          .where('hashtags', arrayContains: hashtag)
          .orderBy('createdAt', descending: true)
          .limit(20)
          .get();

      return snapshot.docs.map((doc) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return PostModel.fromJson(data);
      }).toList();
    } catch (e) {
      throw 'Erreur lors de la récupération des posts par hashtag: $e';
    }
  }

  // Signaler un post
  Future<void> reportPost(String postId, String userId, String reason) async {
    try {
      await _firestore.collection('reports').add({
        'postId': postId,
        'reporterId': userId,
        'reason': reason,
        'createdAt': FieldValue.serverTimestamp(),
        'status': 'pending',
      });
    } catch (e) {
      throw 'Erreur lors du signalement du post: $e';
    }
  }

  // Obtenir les posts sauvegardés d'un utilisateur
  Stream<List<PostModel>> getSavedPosts(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('savedPosts')
        .orderBy('savedAt', descending: true)
        .snapshots()
        .asyncMap((snapshot) async {
      List<PostModel> savedPosts = [];
      for (var doc in snapshot.docs) {
        String postId = doc['postId'];
        PostModel? post = await getPostById(postId);
        if (post != null) {
          savedPosts.add(post);
        }
      }
      return savedPosts;
    });
  }

  // Sauvegarder un post
  Future<void> savePost(String postId, String userId) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('savedPosts')
          .doc(postId)
          .set({'postId': postId, 'savedAt': FieldValue.serverTimestamp()});
    } catch (e) {
      throw 'Erreur lors de la sauvegarde du post: $e';
    }
  }

  // Supprimer un post sauvegardé
  Future<void> unsavePost(String postId, String userId) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('savedPosts')
          .doc(postId)
          .delete();
    } catch (e) {
      throw 'Erreur lors de la suppression du post sauvegardé: $e';
    }
  }
}
