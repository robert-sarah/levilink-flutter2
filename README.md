# LeviLink - Réseau Social Complet

LeviLink est une application de réseau social complète développée avec Flutter, offrant toutes les fonctionnalités essentielles d'un réseau social moderne comme Facebook.

## 🚀 Fonctionnalités

### ✅ Authentification & Sécurité
- **Connexion/Inscription** avec email et mot de passe
- **Vérification email** et récupération de mot de passe
- **Authentification sécurisée** avec Firebase Auth
- **Validation des données** et sécurité des mots de passe
- **Système de signalement** et modération automatique

### ✅ Profil Utilisateur
- **Profil complet** avec photo, bio, informations personnelles
- **Modification du profil** en temps réel
- **Paramètres de confidentialité** avancés
- **Statistiques utilisateur** et activité

### ✅ Feed & Posts
- **Feed de posts** avec likes, commentaires, partages
- **Création de posts** avec texte, images, vidéos
- **Hashtags** et mentions utilisateurs
- **Posts populaires** et tendances
- **Partage de contenu** sur d'autres plateformes

### ✅ Système Social
- **Système d'amis** (ajouter, accepter, refuser)
- **Demandes d'amis** et suggestions intelligentes
- **Bloquage d'utilisateurs** et gestion des conflits
- **Recherche d'utilisateurs** avancée

### ✅ Messagerie
- **Messagerie en temps réel** avec Firebase
- **Conversations privées** et groupes
- **Notifications de messages** push
- **Historique des conversations**

### ✅ Notifications
- **Notifications push** en temps réel
- **Notifications par email** pour les événements importants
- **Paramètres de notification** personnalisables
- **Centre de notifications** intégré

### ✅ Recherche & Découverte
- **Recherche globale** (utilisateurs, posts, hashtags)
- **Recherche avancée** avec filtres
- **Suggestions intelligentes** d'amis et contenu
- **Découverte de contenu** personnalisée

### ✅ Contenu & Médias
- **Upload d'images** avec compression automatique
- **Upload de vidéos** avec gestion de la durée
- **Sélection multiple** de médias
- **Galerie photos** intégrée
- **Partage de fichiers** divers

### ✅ Groupes & Événements
- **Création de groupes** publics et privés
- **Gestion des membres** et administrateurs
- **Événements** avec invitations
- **Participation aux événements**

### ✅ Sécurité & Modération
- **Modération automatique** du contenu
- **Système de signalement** complet
- **Contrôle parental** et filtres
- **Statistiques de sécurité**

### ✅ Performance & Cache
- **Cache intelligent** pour les données fréquentes
- **Optimisation des images** et médias
- **Lazy loading** pour les listes
- **Gestion de la connectivité**

## 🛠 Technologies Utilisées

### Frontend
- **Flutter** - Framework de développement cross-platform
- **Dart** - Langage de programmation
- **Material Design 3** - Design system moderne

### Backend & Services
- **Firebase Auth** - Authentification utilisateur
- **Cloud Firestore** - Base de données NoSQL
- **Firebase Storage** - Stockage de fichiers
- **Firebase Messaging** - Notifications push
- **Firebase Analytics** - Analyse d'utilisation

### État & Navigation
- **Provider** - Gestion d'état
- **GoRouter** - Navigation avancée
- **Flutter Secure Storage** - Stockage sécurisé

### Médias & UI
- **Image Picker** - Sélection de médias
- **Cached Network Image** - Cache d'images
- **Video Player** - Lecture de vidéos
- **Share Plus** - Partage de contenu

## 📱 Installation

### Prérequis
- Flutter SDK (version 3.2.3 ou supérieure)
- Dart SDK
- Android Studio / VS Code
- Compte Firebase

### Configuration Firebase
1. Créez un projet Firebase
2. Activez Authentication, Firestore, Storage, Messaging
3. Téléchargez `google-services.json` (Android) et `GoogleService-Info.plist` (iOS)
4. Placez les fichiers dans les dossiers appropriés

### Installation
```bash
# Cloner le projet
git clone https://github.com/votre-username/levilink.git
cd levilink

# Installer les dépendances
flutter pub get

# Configurer Firebase (voir ci-dessus)

# Lancer l'application
flutter run
```

## 🏗 Architecture

### Structure des Dossiers
```
lib/
├── models/          # Modèles de données
├── providers/       # Gestion d'état
├── screens/         # Écrans de l'application
├── services/        # Services métier
├── widgets/         # Widgets réutilisables
└── main.dart        # Point d'entrée
```

### Services Principaux
- **AuthService** - Authentification
- **UserService** - Gestion des utilisateurs
- **PostService** - Gestion des posts
- **MessageService** - Messagerie
- **NotificationService** - Notifications
- **MediaService** - Gestion des médias
- **SearchService** - Recherche
- **GroupService** - Groupes
- **EventService** - Événements
- **SecurityService** - Sécurité
- **CacheService** - Cache

## 🔧 Configuration

### Variables d'Environnement
Créez un fichier `.env` à la racine du projet :
```env
FIREBASE_PROJECT_ID=votre-projet-id
FIREBASE_API_KEY=votre-api-key
```

### Permissions Android
Ajoutez les permissions dans `android/app/src/main/AndroidManifest.xml` :
```xml
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.CAMERA" />
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" />
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE" />
<uses-permission android:name="android.permission.RECORD_AUDIO" />
```

## 🚀 Déploiement

### Build APK
```bash
# Build pour Android
flutter build apk --release

# Build pour iOS
flutter build ios --release
```

### Configuration de Production
1. Configurez les règles de sécurité Firestore
2. Activez la compression des images
3. Configurez les notifications push
4. Testez sur différents appareils

## 📊 Fonctionnalités Avancées

### Mode Sombre
- Support complet du thème sombre
- Transition fluide entre les thèmes
- Préférences utilisateur sauvegardées

### Accessibilité
- Support des lecteurs d'écran
- Navigation au clavier
- Tailles de police ajustables

### Internationalisation
- Support multilingue
- Formatage des dates localisé
- RTL (Right-to-Left) support

### Analytics
- Suivi des événements utilisateur
- Métriques de performance
- Rapports d'utilisation

## 🤝 Contribution

1. Fork le projet
2. Créez une branche feature (`git checkout -b feature/AmazingFeature`)
3. Commit vos changements (`git commit -m 'Add some AmazingFeature'`)
4. Push vers la branche (`git push origin feature/AmazingFeature`)
5. Ouvrez une Pull Request

## 📄 Licence

Ce projet est sous licence MIT. Voir le fichier `LICENSE` pour plus de détails.

## 📞 Support

Pour toute question ou problème :
- Ouvrez une issue sur GitHub
- Contactez l'équipe de développement
- Consultez la documentation Firebase

## 🎯 Roadmap

### Version 1.1
- [ ] Stories avec filtres
- [ ] Live streaming
- [ ] Marketplace
- [ ] Watch (vidéos)

### Version 1.2
- [ ] Appels vidéo/audio
- [ ] Messages vocaux
- [ ] Réactions aux messages
- [ ] Chatbot intégré

### Version 1.3
- [ ] IA pour suggestions
- [ ] Modération automatique avancée
- [ ] Analytics avancés
- [ ] API publique

---

**LeviLink** - Connectez-vous avec le monde 🌍
