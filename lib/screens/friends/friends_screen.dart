import 'package:flutter/material.dart';

class FriendsScreen extends StatelessWidget {
  const FriendsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Amis'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.person_add),
            onPressed: () {
              // Navigation vers l'ajout d'amis
            },
          ),
        ],
      ),
      body: DefaultTabController(
        length: 3,
        child: Column(
          children: [
            const TabBar(
              tabs: [
                Tab(text: 'Mes amis'),
                Tab(text: 'Demandes'),
                Tab(text: 'Suggestions'),
              ],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _buildFriendsTab(),
                  _buildRequestsTab(),
                  _buildSuggestionsTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFriendsTab() {
    return ListView.builder(
      itemCount: 5, // Placeholder
      itemBuilder: (context, index) {
        return ListTile(
          leading: CircleAvatar(
            backgroundImage: const NetworkImage('https://via.placeholder.com/40'),
            child: Text('U${index + 1}'),
          ),
          title: Text('Ami ${index + 1}'),
          subtitle: const Text('En ligne'),
          trailing: PopupMenuButton<String>(
            onSelected: (value) {
              // Gérer les actions
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'message',
                child: Row(
                  children: [
                    Icon(Icons.message),
                    SizedBox(width: 8),
                    Text('Message'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'profile',
                child: Row(
                  children: [
                    Icon(Icons.person),
                    SizedBox(width: 8),
                    Text('Voir le profil'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'remove',
                child: Row(
                  children: [
                    Icon(Icons.person_remove, color: Colors.red),
                    SizedBox(width: 8),
                    Text(
                      'Retirer des amis',
                      style: TextStyle(color: Colors.red),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildRequestsTab() {
    return ListView.builder(
      itemCount: 3, // Placeholder
      itemBuilder: (context, index) {
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      backgroundImage: const NetworkImage(
                        'https://via.placeholder.com/40',
                      ),
                      child: Text('U${index + 1}'),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Demande ${index + 1}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            'Vous a envoyé une demande d\'ami',
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          // Accepter la demande
                        },
                        child: const Text('Accepter'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          // Refuser la demande
                        },
                        child: const Text('Refuser'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSuggestionsTab() {
    return ListView.builder(
      itemCount: 8, // Placeholder
      itemBuilder: (context, index) {
        return ListTile(
          leading: CircleAvatar(
            backgroundImage: const NetworkImage('https://via.placeholder.com/40'),
            child: Text('U${index + 1}'),
          ),
          title: Text('Suggestion ${index + 1}'),
          subtitle: Text('${5 + index} amis en commun'),
          trailing: ElevatedButton(
            onPressed: () {
              // Envoyer une demande d'ami
            },
            child: const Text('Ajouter'),
          ),
        );
      },
    );
  }
}
