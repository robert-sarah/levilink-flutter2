import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../models/user_model.dart';
import '../../models/post_model.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  late TabController _tabController;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: _buildSearchField(),
        backgroundColor: Colors.transparent,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Tout'),
            Tab(text: 'Personnes'),
            Tab(text: 'Posts'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildAllResults(),
          _buildPeopleResults(),
          _buildPostsResults(),
        ],
      ),
    );
  }

  Widget _buildSearchField() {
    return TextField(
      controller: _searchController,
      decoration: InputDecoration(
        hintText: 'Rechercher...',
        prefixIcon: const Icon(Icons.search),
        suffixIcon: _searchQuery.isNotEmpty
            ? IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () {
                  _searchController.clear();
                  setState(() {
                    _searchQuery = '';
                  });
                },
              )
            : null,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(25),
          borderSide: BorderSide.none,
        ),
        filled: true,
        fillColor: Colors.grey[100],
      ),
      onChanged: (value) {
        setState(() {
          _searchQuery = value;
        });
        _performSearch();
      },
    );
  }

  Widget _buildAllResults() {
    if (_searchQuery.isEmpty) {
      return _buildSearchSuggestions();
    }

    return FutureBuilder<List<dynamic>>(
      future: _searchAll(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Text('Erreur: ${snapshot.error}'),
          );
        }

        final results = snapshot.data ?? [];
        if (results.isEmpty) {
          return _buildNoResults();
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: results.length,
          itemBuilder: (context, index) {
            final result = results[index];
            if (result is UserModel) {
              return _buildUserTile(result);
            } else if (result is PostModel) {
              return _buildPostTile(result);
            }
            return const SizedBox.shrink();
          },
        );
      },
    );
  }

  Widget _buildPeopleResults() {
    if (_searchQuery.isEmpty) {
      return _buildSearchSuggestions();
    }

    return FutureBuilder<List<UserModel>>(
      future: _searchUsers(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Text('Erreur: ${snapshot.error}'),
          );
        }

        final users = snapshot.data ?? [];
        if (users.isEmpty) {
          return _buildNoResults();
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: users.length,
          itemBuilder: (context, index) {
            return _buildUserTile(users[index]);
          },
        );
      },
    );
  }

  Widget _buildPostsResults() {
    if (_searchQuery.isEmpty) {
      return _buildSearchSuggestions();
    }

    return FutureBuilder<List<PostModel>>(
      future: _searchPosts(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Text('Erreur: ${snapshot.error}'),
          );
        }

        final posts = snapshot.data ?? [];
        if (posts.isEmpty) {
          return _buildNoResults();
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: posts.length,
          itemBuilder: (context, index) {
            return _buildPostTile(posts[index]);
          },
        );
      },
    );
  }

  Widget _buildSearchSuggestions() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Suggestions de recherche',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildSuggestionChip('Technologie'),
              _buildSuggestionChip('Sport'),
              _buildSuggestionChip('Musique'),
              _buildSuggestionChip('Voyage'),
              _buildSuggestionChip('Cuisine'),
              _buildSuggestionChip('Art'),
            ],
          ),
          const SizedBox(height: 24),
          const Text(
            'Recherches récentes',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          _buildRecentSearch('Flutter'),
          _buildRecentSearch('Dart'),
          _buildRecentSearch('Firebase'),
        ],
      ),
    );
  }

  Widget _buildSuggestionChip(String label) {
    return ActionChip(
      label: Text(label),
      onPressed: () {
        _searchController.text = label;
        setState(() {
          _searchQuery = label;
        });
        _performSearch();
      },
    );
  }

  Widget _buildRecentSearch(String query) {
    return ListTile(
      leading: const Icon(Icons.history),
      title: Text(query),
      onTap: () {
        _searchController.text = query;
        setState(() {
          _searchQuery = query;
        });
        _performSearch();
      },
    );
  }

  Widget _buildNoResults() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'Aucun résultat trouvé',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Essayez avec d\'autres mots-clés',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserTile(UserModel user) {
    return ListTile(
      leading: CircleAvatar(
        radius: 25,
        backgroundImage: user.profilePicture != null
            ? CachedNetworkImageProvider(user.profilePicture!)
            : null,
        backgroundColor: Theme.of(context).primaryColor,
        child: user.profilePicture == null
            ? Text(
                user.fullName.substring(0, 1).toUpperCase(),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              )
            : null,
      ),
      title: Text(
        user.fullName,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      subtitle: Text('@${user.username}'),
      trailing: ElevatedButton(
        onPressed: () => _addFriend(user.id),
        style: ElevatedButton.styleFrom(
          backgroundColor: Theme.of(context).primaryColor,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        child: const Text('Ajouter'),
      ),
      onTap: () => _navigateToUserProfile(user),
    );
  }

  Widget _buildPostTile(PostModel post) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundImage: post.author.profilePicture != null
              ? CachedNetworkImageProvider(post.author.profilePicture!)
              : null,
          backgroundColor: Theme.of(context).primaryColor,
          child: post.author.profilePicture == null
              ? Text(
                  post.author.fullName.substring(0, 1).toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                )
              : null,
        ),
        title: Text(
          post.author.fullName,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              post.content,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              _formatTimestamp(post.createdAt),
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
        onTap: () => _navigateToPost(post),
      ),
    );
  }

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inDays > 0) {
      return 'Il y a ${difference.inDays}j';
    } else if (difference.inHours > 0) {
      return 'Il y a ${difference.inHours}h';
    } else if (difference.inMinutes > 0) {
      return 'Il y a ${difference.inMinutes}min';
    } else {
      return 'À l\'instant';
    }
  }

  Future<void> _performSearch() async {
    if (_searchQuery.isEmpty) return;

    // Simuler un délai de recherche
    await Future.delayed(const Duration(milliseconds: 500));
  }

  Future<List<dynamic>> _searchAll() async {
    // Simuler une recherche combinée
    await Future.delayed(const Duration(milliseconds: 300));
    return [];
  }

  Future<List<UserModel>> _searchUsers() async {
    // Simuler une recherche d'utilisateurs
    await Future.delayed(const Duration(milliseconds: 300));
    return [];
  }

  Future<List<PostModel>> _searchPosts() async {
    // Simuler une recherche de posts
    await Future.delayed(const Duration(milliseconds: 300));
    return [];
  }

  void _addFriend(String userId) {
    // Todo: Implémenter l'ajout d'ami
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Demande d\'ami envoyée')),
    );
  }

  void _navigateToUserProfile(UserModel user) {
    // Todo: Navigation vers le profil utilisateur
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Profil de ${user.fullName}')),
    );
  }

  void _navigateToPost(PostModel post) {
    // Todo: Navigation vers le post
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Affichage du post')),
    );
  }
}
