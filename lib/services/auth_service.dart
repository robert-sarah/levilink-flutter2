import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  // Obtenir l'utilisateur actuel
  User? get currentUser => _auth.currentUser;

  // Stream pour écouter les changements d'authentification
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Inscription avec email et mot de passe
  Future<UserCredential> registerWithEmailAndPassword({
    required String email,
    required String password,
    required String fullName,
    String? phoneNumber,
  }) async {
    try {
      UserCredential userCredential =
          await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Créer le profil utilisateur dans Firestore
      await _createUserProfile(
        userCredential.user!.uid,
        fullName,
        email,
        phoneNumber,
      );

      return userCredential;
    } catch (e) {
      throw _handleAuthError(e);
    }
  }

  // Connexion avec email et mot de passe
  Future<UserCredential> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      return await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } catch (e) {
      throw _handleAuthError(e);
    }
  }

  // Connexion avec Google
  Future<UserCredential> signInWithGoogle() async {
    try {
      GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) throw 'Connexion Google annulée';

      GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      UserCredential userCredential =
          await _auth.signInWithCredential(credential);

      // Vérifier si c'est un nouvel utilisateur
      if (userCredential.additionalUserInfo?.isNewUser == true) {
        await _createUserProfile(
          userCredential.user!.uid,
          userCredential.user!.displayName ?? '',
          userCredential.user!.email ?? '',
          userCredential.user!.phoneNumber,
        );
      }

      return userCredential;
    } catch (e) {
      throw _handleAuthError(e);
    }
  }

  // Déconnexion
  Future<void> signOut() async {
    try {
      await Future.wait([
        _auth.signOut(),
        _googleSignIn.signOut(),
      ]);
    } catch (e) {
      throw 'Erreur lors de la déconnexion: $e';
    }
  }

  // Réinitialiser le mot de passe
  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } catch (e) {
      throw _handleAuthError(e);
    }
  }

  // Mettre à jour le mot de passe
  Future<void> updatePassword(String newPassword) async {
    try {
      await _auth.currentUser?.updatePassword(newPassword);
    } catch (e) {
      throw _handleAuthError(e);
    }
  }

  // Mettre à jour l'email
  Future<void> updateEmail(String newEmail) async {
    try {
      await _auth.currentUser?.verifyBeforeUpdateEmail(newEmail);

      // Mettre à jour l'email dans Firestore
      await _firestore.collection('users').doc(_auth.currentUser!.uid).update({
        'email': newEmail,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw _handleAuthError(e);
    }
  }

  // Supprimer le compte
  Future<void> deleteAccount() async {
    try {
      String userId = _auth.currentUser!.uid;

      // Supprimer les données utilisateur de Firestore
      await _firestore.collection('users').doc(userId).delete();

      // Supprimer le compte Firebase Auth
      await _auth.currentUser?.delete();
    } catch (e) {
      throw _handleAuthError(e);
    }
  }

  // Vérifier si l'email est vérifié
  bool get isEmailVerified => _auth.currentUser?.emailVerified ?? false;

  // Envoyer l'email de vérification
  Future<void> sendEmailVerification() async {
    try {
      await _auth.currentUser?.sendEmailVerification();
    } catch (e) {
      throw _handleAuthError(e);
    }
  }

  // Recharger l'utilisateur
  Future<void> reloadUser() async {
    try {
      await _auth.currentUser?.reload();
    } catch (e) {
      throw _handleAuthError(e);
    }
  }

  // Créer le profil utilisateur dans Firestore
  Future<void> _createUserProfile(
    String userId,
    String fullName,
    String email,
    String? phoneNumber,
  ) async {
    try {
      UserModel user = UserModel(
        id: userId,
        email: email,
        username: fullName.toLowerCase().replaceAll(' ', ''),
        fullName: fullName,
        phoneNumber: phoneNumber,
        profilePicture: '',
        bio: '',
        location: '',
        website: '',
        friends: [],
        posts: [],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await _firestore.collection('users').doc(userId).set(user.toJson());
    } catch (e) {
      throw 'Erreur lors de la création du profil utilisateur: $e';
    }
  }

  // Obtenir le profil utilisateur depuis Firestore
  Future<UserModel?> getUserProfile(String userId) async {
    try {
      DocumentSnapshot doc =
          await _firestore.collection('users').doc(userId).get();
      if (doc.exists) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return UserModel.fromJson(data);
      }
      return null;
    } catch (e) {
      throw 'Erreur lors de la récupération du profil utilisateur: $e';
    }
  }

  // Mettre à jour le profil utilisateur
  Future<void> updateUserProfile(
      String userId, Map<String, dynamic> updates) async {
    try {
      await _firestore.collection('users').doc(userId).update({
        ...updates,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw 'Erreur lors de la mise à jour du profil: $e';
    }
  }

  // Gérer les erreurs d'authentification
  String _handleAuthError(dynamic error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'user-not-found':
          return 'Aucun utilisateur trouvé avec cet email.';
        case 'wrong-password':
          return 'Mot de passe incorrect.';
        case 'email-already-in-use':
          return 'Cet email est déjà utilisé.';
        case 'weak-password':
          return 'Le mot de passe est trop faible.';
        case 'invalid-email':
          return 'Email invalide.';
        case 'user-disabled':
          return 'Ce compte a été désactivé.';
        case 'too-many-requests':
          return 'Trop de tentatives. Réessayez plus tard.';
        case 'operation-not-allowed':
          return 'Cette opération n\'est pas autorisée.';
        case 'network-request-failed':
          return 'Erreur de réseau. Vérifiez votre connexion.';
        default:
          return 'Une erreur s\'est produite: ${error.message}';
      }
    }
    return 'Une erreur inattendue s\'est produite.';
  }

  // Vérifier si l'utilisateur est connecté
  bool get isSignedIn => _auth.currentUser != null;

  // Obtenir l'ID de l'utilisateur actuel
  String? get currentUserId => _auth.currentUser?.uid;

  // Obtenir l'email de l'utilisateur actuel
  String? get currentUserEmail => _auth.currentUser?.email;

  // Obtenir le nom d'affichage de l'utilisateur actuel
  String? get currentUserDisplayName => _auth.currentUser?.displayName;

  // Obtenir la photo de profil de l'utilisateur actuel
  String? get currentUserPhotoURL => _auth.currentUser?.photoURL;
}
