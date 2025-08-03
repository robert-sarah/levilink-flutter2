import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter/foundation.dart';

class CacheService {
  static const FlutterSecureStorage _storage = FlutterSecureStorage();
  static const int _maxCacheSize = 100; // Nombre maximum d'éléments en cache

  // Cache en mémoire pour les données fréquemment accédées
  static final Map<String, dynamic> _cache = {};
  static final List<String> _cacheOrder = [];

  // Sauvegarder des données dans le cache sécurisé
  static Future<void> saveSecureData(String key, dynamic data) async {
    try {
      final jsonData = jsonEncode(data);
      await _storage.write(key: key, value: jsonData);
    } catch (e) {
      debugPrint('Erreur lors de la sauvegarde sécurisée: $e');
    }
  }

  // Récupérer des données du cache sécurisé
  static Future<dynamic> getSecureData(String key) async {
    try {
      final data = await _storage.read(key: key);
      if (data != null) {
        return jsonDecode(data);
      }
      return null;
    } catch (e) {
      debugPrint('Erreur lors de la récupération sécurisée: $e');
      return null;
    }
  }

  // Sauvegarder des données dans le cache mémoire
  static void saveToCache(String key, dynamic data) {
    try {
      // Si le cache est plein, supprimer l'élément le plus ancien
      if (_cache.length >= _maxCacheSize) {
        final oldestKey = _cacheOrder.removeAt(0);
        _cache.remove(oldestKey);
      }

      _cache[key] = data;
      _cacheOrder.add(key);
    } catch (e) {
      debugPrint('Erreur lors de la sauvegarde en cache: $e');
    }
  }

  // Récupérer des données du cache mémoire
  static dynamic getFromCache(String key) {
    try {
      final data = _cache[key];
      if (data != null) {
        // Déplacer l'élément en fin de liste (LRU)
        _cacheOrder.remove(key);
        _cacheOrder.add(key);
      }
      return data;
    } catch (e) {
      debugPrint('Erreur lors de la récupération du cache: $e');
      return null;
    }
  }

  // Vérifier si une clé existe dans le cache
  static bool hasCacheKey(String key) {
    return _cache.containsKey(key);
  }

  // Supprimer une clé du cache
  static void removeFromCache(String key) {
    try {
      _cache.remove(key);
      _cacheOrder.remove(key);
    } catch (e) {
      debugPrint('Erreur lors de la suppression du cache: $e');
    }
  }

  // Vider le cache mémoire
  static void clearCache() {
    try {
      _cache.clear();
      _cacheOrder.clear();
    } catch (e) {
      debugPrint('Erreur lors du vidage du cache: $e');
    }
  }

  // Obtenir la taille du cache
  static int getCacheSize() {
    return _cache.length;
  }

  // Sauvegarder des données utilisateur
  static Future<void> saveUserData(
      String userId, Map<String, dynamic> userData) async {
    await saveSecureData('user_$userId', userData);
    saveToCache('user_$userId', userData);
  }

  // Récupérer des données utilisateur
  static Future<Map<String, dynamic>?> getUserData(String userId) async {
    // Essayer d'abord le cache mémoire
    final cachedData = getFromCache('user_$userId');
    if (cachedData != null) {
      return cachedData as Map<String, dynamic>;
    }

    // Sinon, essayer le cache sécurisé
    final secureData = await getSecureData('user_$userId');
    if (secureData != null) {
      saveToCache('user_$userId', secureData);
      return secureData as Map<String, dynamic>;
    }

    return null;
  }

  // Sauvegarder des posts
  static void savePosts(String key, List<Map<String, dynamic>> posts) {
    saveToCache('posts_$key', posts);
  }

  // Récupérer des posts
  static List<Map<String, dynamic>>? getPosts(String key) {
    final cachedData = getFromCache('posts_$key');
    return cachedData as List<Map<String, dynamic>>?;
  }

  // Sauvegarder des images
  static void saveImageUrl(String imageId, String url) {
    saveToCache('image_$imageId', url);
  }

  // Récupérer une URL d'image
  static String? getImageUrl(String imageId) {
    return getFromCache('image_$imageId') as String?;
  }

  // Sauvegarder des paramètres
  static Future<void> saveSettings(Map<String, dynamic> settings) async {
    await saveSecureData('settings', settings);
    saveToCache('settings', settings);
  }

  // Récupérer des paramètres
  static Future<Map<String, dynamic>?> getSettings() async {
    // Essayer d'abord le cache mémoire
    final cachedData = getFromCache('settings');
    if (cachedData != null) {
      return cachedData as Map<String, dynamic>;
    }

    // Sinon, essayer le cache sécurisé
    final secureData = await getSecureData('settings');
    if (secureData != null) {
      saveToCache('settings', secureData);
      return secureData as Map<String, dynamic>;
    }

    return null;
  }

  // Sauvegarder un token d'authentification
  static Future<void> saveAuthToken(String token) async {
    await saveSecureData('auth_token', token);
  }

  // Récupérer un token d'authentification
  static Future<String?> getAuthToken() async {
    return await _storage.read(key: 'auth_token');
  }

  // Supprimer un token d'authentification
  static Future<void> removeAuthToken() async {
    await _storage.delete(key: 'auth_token');
  }

  // Sauvegarder des données de session
  static Future<void> saveSessionData(Map<String, dynamic> sessionData) async {
    await saveSecureData('session_data', sessionData);
  }

  // Récupérer des données de session
  static Future<Map<String, dynamic>?> getSessionData() async {
    final data = await getSecureData('session_data');
    return data as Map<String, dynamic>?;
  }

  // Nettoyer les données expirées
  static void cleanExpiredCache() {
    try {
      final now = DateTime.now();
      final keysToRemove = <String>[];

      for (final entry in _cache.entries) {
        if (entry.value is Map<String, dynamic>) {
          final data = entry.value as Map<String, dynamic>;
          if (data.containsKey('expiresAt')) {
            final expiresAt = DateTime.parse(data['expiresAt']);
            if (now.isAfter(expiresAt)) {
              keysToRemove.add(entry.key);
            }
          }
        }
      }

      for (final key in keysToRemove) {
        removeFromCache(key);
      }
    } catch (e) {
      debugPrint('Erreur lors du nettoyage du cache: $e');
    }
  }

  // Obtenir les statistiques du cache
  static Map<String, dynamic> getCacheStats() {
    return {
      'memoryCacheSize': _cache.length,
      'maxCacheSize': _maxCacheSize,
      'cacheHitRate':
          _cache.isNotEmpty ? _cacheOrder.length / _cache.length : 0.0,
    };
  }
}
