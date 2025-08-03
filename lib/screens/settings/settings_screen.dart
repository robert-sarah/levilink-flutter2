import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Paramètres'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: ListView(
        children: [
          // Section Compte
          _buildSectionHeader('Compte'),
          _buildSettingsTile(
            icon: Icons.person,
            title: 'Modifier le profil',
            subtitle: 'Modifier vos informations personnelles',
            onTap: () {
              // Navigation vers l'édition du profil
            },
          ),
          _buildSettingsTile(
            icon: Icons.lock,
            title: 'Sécurité',
            subtitle: 'Mot de passe et authentification',
            onTap: () {
              // Navigation vers la sécurité
            },
          ),
          _buildSettingsTile(
            icon: Icons.notifications,
            title: 'Notifications',
            subtitle: 'Gérer vos notifications',
            onTap: () {
              // Navigation vers les notifications
            },
          ),

          const SizedBox(height: 16),

          // Section Confidentialité
          _buildSectionHeader('Confidentialité'),
          _buildSettingsTile(
            icon: Icons.privacy_tip,
            title: 'Confidentialité',
            subtitle: 'Contrôler qui peut voir vos posts',
            onTap: () {
              // Navigation vers la confidentialité
            },
          ),
          _buildSettingsTile(
            icon: Icons.block,
            title: 'Utilisateurs bloqués',
            subtitle: 'Gérer vos utilisateurs bloqués',
            onTap: () {
              // Navigation vers les utilisateurs bloqués
            },
          ),

          const SizedBox(height: 16),

          // Section Application
          _buildSectionHeader('Application'),
          _buildSettingsTile(
            icon: Icons.language,
            title: 'Langue',
            subtitle: 'Français',
            onTap: () {
              // Navigation vers la sélection de langue
            },
          ),
          _buildSettingsTile(
            icon: Icons.dark_mode,
            title: 'Thème',
            subtitle: 'Mode sombre',
            onTap: () {
              // Navigation vers les thèmes
            },
          ),
          _buildSettingsTile(
            icon: Icons.storage,
            title: 'Stockage',
            subtitle: 'Gérer l\'espace de stockage',
            onTap: () {
              // Navigation vers le stockage
            },
          ),

          const SizedBox(height: 16),

          // Section Support
          _buildSectionHeader('Support'),
          _buildSettingsTile(
            icon: Icons.help,
            title: 'Aide',
            subtitle: 'Centre d\'aide et support',
            onTap: () {
              // Navigation vers l'aide
            },
          ),
          _buildSettingsTile(
            icon: Icons.feedback,
            title: 'Envoyer un commentaire',
            subtitle: 'Partagez votre avis',
            onTap: () {
              // Navigation vers le feedback
            },
          ),
          _buildSettingsTile(
            icon: Icons.info,
            title: 'À propos',
            subtitle: 'Version 1.0.0',
            onTap: () {
              // Navigation vers les informations
            },
          ),

          const SizedBox(height: 16),

          // Section Déconnexion
          _buildSectionHeader('Compte'),
          _buildSettingsTile(
            icon: Icons.logout,
            title: 'Se déconnecter',
            subtitle: 'Déconnectez-vous de votre compte',
            onTap: () async {
              final authProvider = Provider.of<AuthProvider>(
                context,
                listen: false,
              );
              await authProvider.signOut();
              if (context.mounted) {
                Navigator.of(context).pushReplacementNamed('/login');
              }
            },
            isDestructive: true,
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Colors.grey,
        ),
      ),
    );
  }

  Widget _buildSettingsTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    return ListTile(
      leading: Icon(icon, color: isDestructive ? Colors.red : null),
      title: Text(
        title,
        style: TextStyle(color: isDestructive ? Colors.red : null),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          color: isDestructive
              ? Colors.red.withValues(alpha: 0.7)
              : Colors.grey[600],
        ),
      ),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap,
    );
  }
}
