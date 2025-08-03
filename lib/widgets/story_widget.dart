import 'package:flutter/material.dart';

class StoryWidget extends StatelessWidget {
  const StoryWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 100,
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: 10, // Placeholder pour les stories
        itemBuilder: (context, index) {
          return _buildStoryItem(context, index);
        },
      ),
    );
  }

  Widget _buildStoryItem(BuildContext context, int index) {
    final isAddStory = index == 0;

    return Container(
      width: 80,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              gradient: isAddStory
                  ? null
                  : const LinearGradient(
                      colors: [Colors.purple, Colors.orange],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
              color: isAddStory ? Colors.grey[300] : null,
              shape: BoxShape.circle,
            ),
            child: Container(
              margin: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                image: isAddStory
                    ? null
                    : const DecorationImage(
                        image: NetworkImage('https://via.placeholder.com/56'),
                        fit: BoxFit.cover,
                      ),
              ),
              child: isAddStory ? const Icon(Icons.add, color: Colors.blue) : null,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            isAddStory ? 'Ajouter' : 'Story $index',
            style: const TextStyle(fontSize: 12),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
