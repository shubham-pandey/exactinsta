import 'package:get/get.dart';
import 'package:exactinsta/models/post_model.dart';
import 'package:exactinsta/models/story_model.dart';
import 'package:exactinsta/services/post_repository.dart';

class FeedController extends GetxController {
  final posts = <PostModel>[].obs;
  final stories = <StoryModel>[].obs;
  final isLoading = false.obs;
  final isLoadingMore = false.obs;
  final hasError = false.obs;
  final errorMessage = ''.obs;
  final RxBool isZooming = false.obs;
  int currentPage = 0;
  bool hasMorePosts = true;

  @override
  void onInit() {
    super.onInit();
    fetchInitialPosts();
    fetchStories();
  }

  Future<void> fetchInitialPosts() async {
    try {
      isLoading(true);
      hasError(false);
      currentPage = 0;
      posts.clear();
      
      final initialPosts = await PostRepository.fetchPosts(currentPage);
      posts.addAll(initialPosts);
      currentPage++;
    } catch (e) {
      hasError(true);
      errorMessage(e.toString());
    } finally {
      isLoading(false);
    }
  }

  Future<void> fetchMorePosts() async {
    if (!hasMorePosts || isLoadingMore.value) return;

    try {
      isLoadingMore(true);
      final morePosts = await PostRepository.fetchPosts(currentPage);
      
      if (morePosts.isEmpty || morePosts.length < PostRepository.pageSize) {
        hasMorePosts = false;
      }
      
      posts.addAll(morePosts);
      currentPage++;
    } catch (e) {
      errorMessage(e.toString());
    } finally {
      isLoadingMore(false);
    }
  }

  Future<void> fetchStories() async {
    try {
      final fetchedStories = await PostRepository.fetchStories();
      stories.assignAll(fetchedStories);
    } catch (e) {
      errorMessage(e.toString());
    }
  }

  void toggleLike(int postIndex) {
    final post = posts[postIndex];
    final updatedPost = post.copyWith(
      isLiked: !post.isLiked,
      likesCount: post.isLiked ? post.likesCount - 1 : post.likesCount + 1,
    );
    posts[postIndex] = updatedPost;
  }

  void toggleSave(int postIndex) {
    final post = posts[postIndex];
    final updatedPost = post.copyWith(
      isSaved: !post.isSaved,
    );
    posts[postIndex] = updatedPost;
  }

  void checkPaginationTrigger(int visibleIndex) {
    // Trigger pagination when 2 posts away from bottom
    if (visibleIndex >= posts.length - 2 && hasMorePosts && !isLoadingMore.value) {
      fetchMorePosts();
    }
  }

  Future<void> refreshFeed() async {
    await fetchInitialPosts();
  }
}
