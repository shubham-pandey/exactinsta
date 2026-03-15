import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:exactinsta/providers/feed_controller.dart';
import 'insta_app_bar.dart';
import 'stories_tray.dart';
import 'post_tile.dart';
import 'shimmer_loaders.dart';

class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key});

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  late ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    final feedController = Get.find<FeedController>();
    
    // Calculate how many posts are visible
    if (_scrollController.position.pixels > 0) {
      final itemHeight = 700.0; // Approximate height of one post with stories
      final visibleIndex = (_scrollController.offset / itemHeight).toInt();
      feedController.checkPaginationTrigger(visibleIndex);
    }
  }

  @override
  Widget build(BuildContext context) {
    final feedController = Get.find<FeedController>();

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: InstaAppBar(
        onNotificationsPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Notifications'),
              duration: const Duration(seconds: 2),
              backgroundColor: Colors.grey[900],
              behavior: SnackBarBehavior.floating,
              margin: const EdgeInsets.all(16),
            ),
          );
        },
      ),
      body: Obx(() {
        if (feedController.isLoading.value) {
          return ListView(
            children: [
              StoriesTray(
                stories: feedController.stories,
                isLoading: feedController.isLoading.value,
              ),
              ...List.generate(3, (index) => const PostShimmer()),
            ],
          );
        }

        if (feedController.hasError.value) {
          return RefreshIndicator(
            onRefresh: () => feedController.refreshFeed(),
            color: Colors.white,
            backgroundColor: Colors.grey[900],
            child: ListView(
              children: [
                SizedBox(
                  height: MediaQuery.of(context).size.height / 2,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.error_outline,
                          color: Colors.white54,
                          size: 48,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Failed to load feed',
                          style: TextStyle(
                            color: Colors.grey[400],
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          feedController.errorMessage.value,
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 12,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        return CustomScrollView(
          controller: _scrollController,
          physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
          slivers: [
            CupertinoSliverRefreshControl(
              onRefresh: () => feedController.refreshFeed(),
              builder: (
                BuildContext context,
                RefreshIndicatorMode refreshState,
                double pulledExtent,
                double refreshTriggerPullDistance,
                double refreshIndicatorExtent,
              ) {
                final double percentageComplete = 
                    (pulledExtent / refreshTriggerPullDistance).clamp(0.0, 1.0);

                return Container(
                  alignment: Alignment.center,
                  padding: const EdgeInsets.only(top: 10),
                  child: refreshState == RefreshIndicatorMode.drag ||
                         refreshState == RefreshIndicatorMode.armed
                      ? CupertinoActivityIndicator.partiallyRevealed(
                          radius: 14,
                          progress: percentageComplete,
                          color: Colors.white,
                        )
                      : const CupertinoActivityIndicator(
                          radius: 14,
                          color: Colors.white,
                        ),
                );
              },
            ),
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  // Stories tray at top
                  if (index == 0) {
                    return StoriesTray(
                      stories: feedController.stories,
                      isLoading: feedController.isLoading.value,
                    );
                  }

                  // Pagination loader
                  final postIndex = index - 1;
                  if (postIndex == feedController.posts.length) {
                    return Padding(
                      padding: const EdgeInsets.all(16),
                      child: Center(
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white.withValues(alpha: 0.6),
                          ),
                        ),
                      ),
                    );
                  }

                  final post = feedController.posts[postIndex];
                  return PostTile(
                    post: post,
                    index: postIndex,
                    onCommentTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: const Text('Opening comments...'),
                          duration: const Duration(seconds: 2),
                          backgroundColor: Colors.grey[900],
                          behavior: SnackBarBehavior.floating,
                          margin: const EdgeInsets.all(16),
                        ),
                      );
                    },
                    onShareTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: const Text('Post shared!'),
                          duration: const Duration(seconds: 2),
                          backgroundColor: Colors.grey[900],
                          behavior: SnackBarBehavior.floating,
                          margin: const EdgeInsets.all(16),
                        ),
                      );
                    },
                  );
                },
                childCount: feedController.posts.length +
                    (feedController.isLoadingMore.value ? 1 : 0) +
                    1, // +1 for stories
              ),
            ),
          ],
        );
      }),
    );
  }
}
