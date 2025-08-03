import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';
import '../models/post_model.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

class PostProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final AuthService _authService = AuthService();

  List<PostModel> _posts = [];
  bool _isLoading = false;
  String? _error;

  // Getters
  List<PostModel> get posts => _posts;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Charger les posts du feed
  Future<void> loadFeedPosts() async {
    _setLoading(true);
    try {
      final currentUser = _authService.currentUser;
      if (currentUser == null) {
        throw 'Utilisateur non connecté';
      }

      // Récupérer les posts publics et des amis
      QuerySnapshot snapshot = await _firestore
          .collection('posts')
          .where('isPublic', isEqualTo: true)
          .orderBy('createdAt', descending: true)
          .limit(20)
          .get();

      _posts = [];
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

          PostModel post = PostModel.fromJson(data);
          _posts.add(post);
        }
      }
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // Créer un nouveau post
  Future<void> createPost({
    required String content,
    List<String> mediaUrls = const [],
    bool isPublic = true,
  }) async {
    try {
      final currentUser = _authService.currentUser;
      if (currentUser == null) {
        throw 'Utilisateur non connecté';
      }

      // Créer l'objet UserModel pour l'auteur
      UserModel author = UserModel(
        id: currentUser.uid,
        fullName: currentUser.displayName ?? '',
        username:
            currentUser.displayName?.toLowerCase().replaceAll(' ', '') ?? '',
        email: currentUser.email ?? '',
        profilePicture: currentUser.photoURL,
        bio: '',
        friends: [],
        posts: [],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        phoneNumber: currentUser.phoneNumber,
        location: '',
        website: '',
      );

      PostModel post = PostModel(
        id: '',
        author: author,
        content: content,
        media: mediaUrls,
        likes: [],
        comments: [],
        shares: [],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        isPublic: isPublic,
      );

      // Sauvegarder dans Firestore
      DocumentReference docRef = await _firestore.collection('posts').add({
        'authorId': currentUser.uid,
        'content': content,
        'media': mediaUrls,
        'likes': [],
        'comments': [],
        'shares': [],
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        'isPublic': isPublic,
      });

      // Mettre à jour l'ID du post
      post = post.copyWith(id: docRef.id);

      // Ajouter au début de la liste
      _posts.insert(0, post);
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
      rethrow;
    }
  }

  // Upload des médias
  Future<List<String>> uploadMedia(List<File> files) async {
    List<String> urls = [];

    for (File file in files) {
      try {
        String fileName =
            '${DateTime.now().millisecondsSinceEpoch}_${file.path.split('/').last}';
        Reference ref = _storage.ref().child('posts/$fileName');

        UploadTask uploadTask = ref.putFile(file);
        TaskSnapshot snapshot = await uploadTask;

        String downloadUrl = await snapshot.ref.getDownloadURL();
        urls.add(downloadUrl);
      } catch (e) {
        throw 'Erreur lors de l\'upload: $e';
      }
    }

    return urls;
  }

  // Toggle like sur un post
  Future<void> toggleLike(String postId) async {
    try {
      final currentUser = _authService.currentUser;
      if (currentUser == null) {
        throw 'Utilisateur non connecté';
      }

      // Trouver le post dans la liste
      int postIndex = _posts.indexWhere((post) => post.id == postId);
      if (postIndex == -1) return;

      PostModel post = _posts[postIndex];
      List<String> newLikes = List.from(post.likes);

      if (newLikes.contains(currentUser.uid)) {
        newLikes.remove(currentUser.uid);
      } else {
        newLikes.add(currentUser.uid);
      }

      // Mettre à jour dans Firestore
      await _firestore.collection('posts').doc(postId).update({
        'likes': newLikes,
      });

      // Mettre à jour localement
      _posts[postIndex] = post.copyWith(likes: newLikes);
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    }
  }

  // Supprimer un post
  Future<void> deletePost(String postId) async {
    try {
      final currentUser = _authService.currentUser;
      if (currentUser == null) {
        throw 'Utilisateur non connecté';
      }

      // Vérifier que l'utilisateur est l'auteur du post
      PostModel? post = _posts.firstWhere((p) => p.id == postId);
      if (post.author.id != currentUser.uid) {
        throw 'Vous n\'êtes pas autorisé à supprimer ce post';
      }

      // Supprimer de Firestore
      await _firestore.collection('posts').doc(postId).delete();

      // Supprimer de la liste locale
      _posts.removeWhere((post) => post.id == postId);
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
      rethrow;
    }
  }

  // Ajouter un commentaire
  Future<void> addComment(String postId, String content) async {
    try {
      final currentUser = _authService.currentUser;
      if (currentUser == null) {
        throw 'Utilisateur non connecté';
      }

      // Créer l'objet UserModel pour l'auteur du commentaire
      UserModel author = UserModel(
        id: currentUser.uid,
        fullName: currentUser.displayName ?? '',
        username:
            currentUser.displayName?.toLowerCase().replaceAll(' ', '') ?? '',
        email: currentUser.email ?? '',
        profilePicture: currentUser.photoURL,
        bio: '',
        friends: [],
        posts: [],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        phoneNumber: currentUser.phoneNumber,
        location: '',
        website: '',
      );

      CommentModel comment = CommentModel(
        id: '',
        author: author,
        content: content,
        createdAt: DateTime.now(),
        likes: [],
      );

      // Ajouter le commentaire dans Firestore
      DocumentReference commentRef = await _firestore
          .collection('posts')
          .doc(postId)
          .collection('comments')
          .add({
        'authorId': currentUser.uid,
        'content': content,
        'createdAt': FieldValue.serverTimestamp(),
        'likes': [],
      });

      // Mettre à jour le commentaire avec l'ID
      comment = comment.copyWith(id: commentRef.id);

      // Mettre à jour localement
      int postIndex = _posts.indexWhere((post) => post.id == postId);
      if (postIndex != -1) {
        List<CommentModel> newComments = List.from(_posts[postIndex].comments);
        newComments.add(comment);
        _posts[postIndex] = _posts[postIndex].copyWith(comments: newComments);
        notifyListeners();
      }
    } catch (e) {
      _setError(e.toString());
      rethrow;
    }
  }

  // Méthodes privées
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String? error) {
    _error = error;
    notifyListeners();
  }

  void clearError() {
    _setError(null);
  }
}
