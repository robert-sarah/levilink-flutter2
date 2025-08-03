import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/post_provider.dart';
import '../../widgets/create_post_widget.dart';
import '../../widgets/post_card.dart';
import '../../widgets/story_widget.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Charger les posts au démarrage
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<PostProvider>(context, listen: false).loadFeedPosts();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('LeviLink'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              // Navigation vers la recherche
            },
          ),
          IconButton(
            icon: const Icon(Icons.messenger_outline),
            onPressed: () {
              // Navigation vers les messages
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          // Recharger les posts
          await Provider.of<PostProvider>(
            context,
            listen: false,
          ).loadFeedPosts();
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Widget de création de post
            const CreatePostWidget(),

            const SizedBox(height: 16),

            // Stories
            const StoryWidget(),

            const SizedBox(height: 16),

            // Feed de posts
            Consumer<PostProvider>(
              builder: (context, postProvider, child) {
                if (postProvider.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (postProvider.posts.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.feed, size: 64, color: Colors.grey),
                        SizedBox(height: 16),
                        Text(
                          'Aucun post pour le moment',
                          style: TextStyle(fontSize: 18, color: Colors.grey),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Soyez le premier à partager quelque chose !',
                          style: TextStyle(fontSize: 14, color: Colors.grey),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  );
                }

                return Column(
                  children: postProvider.posts.map((post) {
                    return PostCard(post: post);
                  }).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
