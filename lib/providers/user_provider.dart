import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/user_service.dart';

class UserProvider extends ChangeNotifier {
  final UserService _userService = UserService();

  List<UserModel> _users = [];
  List<UserModel> _friends = [];
  List<UserModel> _followers = [];
  List<UserModel> _following = [];
  List<UserModel> _suggestions = [];
  List<UserModel> _searchResults = [];
  bool _isLoading = false;
  String? _error;
  UserModel? _currentUser;

  // Getters
  List<UserModel> get users => _users;
  List<UserModel> get friends => _friends;
  List<UserModel> get followers => _followers;
  List<UserModel> get following => _following;
  List<UserModel> get suggestions => _suggestions;
  List<UserModel> get searchResults => _searchResults;
  bool get isLoading => _isLoading;
  String? get error => _error;
  UserModel? get currentUser => _currentUser;

  // Charger les utilisateurs
  Future<void> loadUsers() async {
    try {
      _setLoading(true);
      _setError(null);

      _users = await _userService.getAllUsers();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // Charger les amis
  Future<void> loadFriends(String userId) async {
    try {
      _setLoading(true);
      _setError(null);

      _friends = await _userService.getFriends(userId);
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // Charger les followers
  Future<void> loadFollowers(String userId) async {
    try {
      _setLoading(true);
      _setError(null);

      _followers = await _userService.getFollowers(userId);
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // Charger les following
  Future<void> loadFollowing(String userId) async {
    try {
      _setLoading(true);
      _setError(null);

      _following = await _userService.getFollowing(userId);
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // Charger les suggestions d'amis
  Future<void> loadSuggestions(String userId) async {
    try {
      _setLoading(true);
      _setError(null);

      _suggestions = await _userService.getFriendSuggestions(userId);
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // Envoyer une demande d'amitié
  Future<bool> sendFriendRequest(String fromUserId, String toUserId) async {
    try {
      await _userService.sendFriendRequest(fromUserId, toUserId);

      // Mettre à jour les suggestions
      await loadSuggestions(fromUserId);

      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  // Accepter une demande d'amitié
  Future<bool> acceptFriendRequest(String fromUserId, String toUserId) async {
    try {
      await _userService.acceptFriendRequest(fromUserId, toUserId);

      // Mettre à jour les listes locales
      await loadFriends(toUserId);
      await loadSuggestions(toUserId);

      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  // Refuser une demande d'amitié
  Future<bool> rejectFriendRequest(String fromUserId, String toUserId) async {
    try {
      await _userService.rejectFriendRequest(fromUserId, toUserId);

      // Mettre à jour les suggestions
      await loadSuggestions(toUserId);

      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  // Supprimer un ami
  Future<bool> removeFriend(String userId, String friendId) async {
    try {
      await _userService.removeFriend(userId, friendId);

      // Mettre à jour les listes locales
      await loadFriends(userId);

      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  // Suivre un utilisateur
  Future<bool> followUser(String followerId, String followingId) async {
    try {
      await _userService.followUser(followerId, followingId);

      // Mettre à jour les listes locales
      await loadFollowing(followerId);

      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  // Ne plus suivre un utilisateur
  Future<bool> unfollowUser(String followerId, String followingId) async {
    try {
      await _userService.unfollowUser(followerId, followingId);

      // Mettre à jour les listes locales
      await loadFollowing(followerId);

      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  // Rechercher des utilisateurs
  Future<void> searchUsers(String query) async {
    try {
      _setLoading(true);
      _setError(null);

      if (query.trim().isEmpty) {
        _searchResults = [];
        return;
      }

      _searchResults = await _userService.searchUsers(query);
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // Obtenir un utilisateur par ID
  Future<UserModel?> getUserById(String userId) async {
    try {
      return await _userService.getUserById(userId);
    } catch (e) {
      _setError(e.toString());
      return null;
    }
  }

  // Mettre à jour le profil utilisateur
  Future<bool> updateProfile(
    String userId,
    Map<String, dynamic> updates,
  ) async {
    try {
      await _userService.updateProfile(userId, updates);

      // Mettre à jour l'utilisateur courant si c'est le même
      if (_currentUser?.id == userId) {
        _currentUser = await _userService.getUserById(userId);
        notifyListeners();
      }

      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  // Définir l'utilisateur courant
  void setCurrentUser(UserModel user) {
    _currentUser = user;
    notifyListeners();
  }

  // Vérifier si deux utilisateurs sont amis
  bool areFriends(String userId1, String userId2) {
    return _friends.any(
      (friend) => friend.id == userId1 || friend.id == userId2,
    );
  }

  // Vérifier si un utilisateur suit un autre
  bool isFollowing(String followerId, String followingId) {
    return _following.any((user) => user.id == followingId);
  }

  // Obtenir les demandes d'amitié en attente
  Future<List<UserModel>> getPendingFriendRequests(String userId) async {
    try {
      return await _userService.getPendingFriendRequests(userId);
    } catch (e) {
      _setError(e.toString());
      return [];
    }
  }

  // Bloquer un utilisateur
  Future<bool> blockUser(String userId, String blockedUserId) async {
    try {
      await _userService.blockUser(userId, blockedUserId);
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  // Débloquer un utilisateur
  Future<bool> unblockUser(String userId, String blockedUserId) async {
    try {
      await _userService.unblockUser(userId, blockedUserId);
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  // Obtenir les utilisateurs bloqués
  Future<List<UserModel>> getBlockedUsers(String userId) async {
    try {
      return await _userService.getBlockedUsers(userId);
    } catch (e) {
      _setError(e.toString());
      return [];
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

  void clearSearchResults() {
    _searchResults = [];
    notifyListeners();
  }
}
