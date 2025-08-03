import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class ShareScreen extends StatefulWidget {
  final String postId;
  final String postContent;

  const ShareScreen({
    super.key,
    required this.postId,
    required this.postContent,
  });

  @override
  State<ShareScreen> createState() => _ShareScreenState();
}

class _ShareScreenState extends State<ShareScreen> {
  final TextEditingController _commentController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Partager'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          TextButton(
            onPressed: _isLoading ? null : _sharePost,
            child: _isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text(
                    'Partager',
                    style: TextStyle(
                      color: Colors.blue,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Zone de commentaire
          _buildCommentSection(),

          const Divider(height: 1),

          // Options de partage
          Expanded(
            child: _buildShareOptions(),
          ),
        ],
      ),
    );
  }

  Widget _buildCommentSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: Theme.of(context).primaryColor,
                child: const Icon(
                  Icons.person,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Votre profil',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      'Publique',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                onSelected: (value) {
                  // Todo: Changer la visibilité
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'public',
                    child: Row(
                      children: [
                        Icon(Icons.public),
                        SizedBox(width: 8),
                        Text('Publique'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'friends',
                    child: Row(
                      children: [
                        Icon(Icons.people),
                        SizedBox(width: 8),
                        Text('Amis'),
                      ],
                    ),
                  ),
                ],
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey[300]!),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.public, size: 16),
                      SizedBox(width: 4),
                      Text('Publique', style: TextStyle(fontSize: 12)),
                      Icon(Icons.arrow_drop_down, size: 16),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _commentController,
            decoration: const InputDecoration(
              hintText: 'Écrivez quelque chose...',
              border: InputBorder.none,
            ),
            maxLines: 4,
            style: const TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Container(
                  width: 4,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.grey[400],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    widget.postContent,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShareOptions() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Partager sur',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),

        // Options de partage principales
        _buildShareOption(
          icon: Icons.person,
          title: 'Mon profil',
          subtitle: 'Partager sur votre profil',
          onTap: () => _shareToProfile(),
        ),
        _buildShareOption(
          icon: Icons.message,
          title: 'Message privé',
          subtitle: 'Envoyer en message privé',
          onTap: () => _shareToMessage(),
        ),
        _buildShareOption(
          icon: Icons.group,
          title: 'Groupe',
          subtitle: 'Partager dans un groupe',
          onTap: () => _shareToGroup(),
        ),

        const SizedBox(height: 24),
        const Text(
          'Autres options',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),

        // Options de partage externes
        _buildShareOption(
          icon: Icons.copy,
          title: 'Copier le lien',
          subtitle: 'Copier le lien du post',
          onTap: () => _copyLink(),
        ),
        _buildShareOption(
          icon: Icons.share,
          title: 'Autres applications',
          subtitle: 'Partager via d\'autres apps',
          onTap: () => _shareViaOther(),
        ),

        const SizedBox(height: 24),
        const Text(
          'Applications populaires',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),

        // Applications populaires
        _buildShareOption(
          icon: Icons.message,
          title: 'WhatsApp',
          subtitle: 'Partager sur WhatsApp',
          onTap: () => _shareToWhatsApp(),
        ),
        _buildShareOption(
          icon: Icons.telegram,
          title: 'Telegram',
          subtitle: 'Partager sur Telegram',
          onTap: () => _shareToTelegram(),
        ),
        _buildShareOption(
          icon: Icons.email,
          title: 'Email',
          subtitle: 'Envoyer par email',
          onTap: () => _shareViaEmail(),
        ),
      ],
    );
  }

  Widget _buildShareOption({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Container(
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(
          icon,
          color: Theme.of(context).primaryColor,
        ),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 16,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          color: Colors.grey[600],
          fontSize: 14,
        ),
      ),
      onTap: onTap,
    );
  }

  void _shareToProfile() {
    // Todo: Partager sur le profil
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Partagé sur votre profil')),
    );
    Navigator.pop(context);
  }

  void _shareToMessage() {
    // Todo: Partager en message privé
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Partagé en message privé')),
    );
    Navigator.pop(context);
  }

  void _shareToGroup() {
    // Todo: Partager dans un groupe
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Partagé dans un groupe')),
    );
    Navigator.pop(context);
  }

  void _copyLink() async {
    final link = 'https://levilink.app/post/${widget.postId}';
    await Share.share(link);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lien copié dans le presse-papiers')),
      );
    }
  }

  void _shareViaOther() async {
    final text =
        '${_commentController.text.isNotEmpty ? "${_commentController.text}\n\n" : ""}${widget.postContent}';
    await Share.share(text);
  }

  void _shareToWhatsApp() async {
    final text =
        '${_commentController.text.isNotEmpty ? "${_commentController.text}\n\n" : ""}${widget.postContent}';
    final url = 'whatsapp://send?text=${Uri.encodeComponent(text)}';

    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('WhatsApp n\'est pas installé')),
        );
      }
    }
  }

  void _shareToTelegram() async {
    final text =
        '${_commentController.text.isNotEmpty ? "${_commentController.text}\n\n" : ""}${widget.postContent}';
    final url = 'tg://msg?text=${Uri.encodeComponent(text)}';

    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Telegram n\'est pas installé')),
        );
      }
    }
  }

  void _shareViaEmail() async {
    const subject = 'Post partagé depuis LeviLink';
    final body =
        '${_commentController.text.isNotEmpty ? "${_commentController.text}\n\n" : ""}${widget.postContent}';
    final url =
        'mailto:?subject=${Uri.encodeComponent(subject)}&body=${Uri.encodeComponent(body)}';

    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Aucune application email trouvée')),
        );
      }
    }
  }

  Future<void> _sharePost() async {
    if (_commentController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez ajouter un commentaire')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Todo: Implémenter le partage réel
      await Future.delayed(const Duration(seconds: 1));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Post partagé avec succès !')),
        );
      }

      Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur lors du partage: $e')),
        );
      }
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }
}
