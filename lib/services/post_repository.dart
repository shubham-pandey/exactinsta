import 'package:exactinsta/models/post_model.dart';
import 'package:exactinsta/models/story_model.dart';
import 'package:exactinsta/models/user_model.dart';

class PostRepository {
  static const int pageSize = 10;
  static const int simulatedDelay = 1500; // milliseconds

  // Mock data generation
  static List<UserModel> _generateMockUsers() {
    return [
      UserModel(
        id: '1',
        username: 'sarah_j',
        name: 'Sarah Johnson',
        profileImageUrl: 'https://i.pravatar.cc/150?img=1',
        isVerified: true,
      ),
      UserModel(
        id: '2',
        username: 'alex_photography',
        name: 'Alex Chen',
        profileImageUrl: 'https://i.pravatar.cc/150?img=2',
        isVerified: true,
      ),
      UserModel(
        id: '3',
        username: 'emma.wanderlust',
        name: 'Emma Wilson',
        profileImageUrl: 'https://i.pravatar.cc/150?img=3',
        isVerified: false,
      ),
      UserModel(
        id: '4',
        username: 'mike.tech',
        name: 'Mike Torres',
        profileImageUrl: 'https://i.pravatar.cc/150?img=4',
        isVerified: true,
      ),
      UserModel(
        id: '5',
        username: 'nicole.art',
        name: 'Nicole Brooks',
        profileImageUrl: 'https://i.pravatar.cc/150?img=5',
        isVerified: false,
      ),
    ];
  }

  static List<String> _getImageUrlsForPost(int postIndex) {
    final baseImages = [
      'https://images.pexels.com/photos/169191/pexels-photo-169191.jpeg?auto=compress&cs=tinysrgb&w=500&h=500&dpr=1',
      'https://images.pexels.com/photos/1323550/pexels-photo-1323550.jpeg?auto=compress&cs=tinysrgb&w=500&h=500&dpr=1',
      'https://images.pexels.com/photos/709552/pexels-photo-709552.jpeg?auto=compress&cs=tinysrgb&w=500&h=500&dpr=1',
      'https://images.pexels.com/photos/112460/pexels-photo-112460.jpeg?auto=compress&cs=tinysrgb&w=500&h=500&dpr=1',
      'https://images.pexels.com/photos/1382731/pexels-photo-1382731.jpeg?auto=compress&cs=tinysrgb&w=500&h=500&dpr=1',
      'https://images.pexels.com/photos/1402787/pexels-photo-1402787.jpeg?auto=compress&cs=tinysrgb&w=500&h=500&dpr=1',
      'https://images.pexels.com/photos/34950/pexels-photo.jpg?auto=compress&cs=tinysrgb&w=500&h=500&dpr=1',
      'https://images.pexels.com/photos/814499/pexels-photo-814499.jpeg?auto=compress&cs=tinysrgb&w=500&h=500&dpr=1',
    ];

    // Some posts are carousels (multiple images)
    if (postIndex % 3 == 0) {
      // Carousel post with 2-3 images
      final imageCount = 2 + (postIndex % 2);
      return [
        baseImages[postIndex % baseImages.length],
        baseImages[(postIndex + 1) % baseImages.length],
        if (imageCount == 3) baseImages[(postIndex + 2) % baseImages.length],
      ];
    }
    
    return [baseImages[postIndex % baseImages.length]];
  }

  static List<String> _getCaptions() {
    return [
      'Beautiful sunset today 🌅 #nature #photography',
      'Just finished this amazing project! 💻✨ #coding #webdev',
      'Coffee and contemplation ☕️ #reflections #coffeetime',
      'Adventure awaits! 🏔️ #wanderlust #explore',
      'Creating art everyday 🎨 #art #creativity',
      'Summer vibes all year ☀️ #sunshine #goodtimes',
      'Late night coding sessions 🌙💻 #hustle #developer',
      'Life is beautiful when you stop and appreciate it 💭 #mindfulness',
      'New adventure starts tomorrow! 🚀 #excited #newbeginnings',
      'Just love these moments 📸 #memories #cherish',
    ];
  }

  // Fetch paginated posts with simulated delay
  static Future<List<PostModel>> fetchPosts(int page) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: simulatedDelay));

    final users = _generateMockUsers();
    final captions = _getCaptions();
    final startIndex = page * pageSize;
    final endIndex = startIndex + pageSize;

    final posts = <PostModel>[];

    for (int i = startIndex; i < endIndex; i++) {
      final user = users[i % users.length];
      final imageUrls = _getImageUrlsForPost(i);
      final caption = captions[i % captions.length];

      posts.add(
        PostModel(
          id: 'post_$i',
          author: user,
          imageUrls: imageUrls,
          caption: caption,
          likesCount: 100 + (i * 15) % 5000,
          commentsCount: 10 + (i * 3) % 500,
          sharesCount: 5 + (i % 50),
          createdAt: DateTime.now().subtract(Duration(hours: i)),
          isLiked: false,
          isSaved: false,
        ),
      );
    }

    return posts;
  }

  // Fetch stories with simulated delay
  static Future<List<StoryModel>> fetchStories() async {
    await Future.delayed(const Duration(milliseconds: simulatedDelay));

    final users = _generateMockUsers();
    return users
        .asMap()
        .entries
        .map(
          (entry) => StoryModel(
            id: 'story_${entry.value.id}',
            user: entry.value,
            imageUrl: 'https://images.unsplash.com/photo-1506794778202-cad84cf45f1d?w=500&h=700&fit=crop',
            isViewed: entry.key > 2,
            createdAt: DateTime.now().subtract(Duration(hours: entry.key)),
          ),
        )
        .toList();
  }
}
