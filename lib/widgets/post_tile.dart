import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:get/get.dart';
import 'package:vibration/vibration.dart';
import 'package:exactinsta/models/post_model.dart';
import 'package:exactinsta/providers/feed_controller.dart';
import 'carousel_post_image.dart';

class PostTile extends StatefulWidget {
  final PostModel post;
  final int index;
  final VoidCallback onCommentTap;
  final VoidCallback onShareTap;

  const PostTile({
    super.key,
    required this.post,
    required this.index,
    required this.onCommentTap,
    required this.onShareTap,
  });

  @override
  State<PostTile> createState() => _PostTileState();
}

class _PostTileState extends State<PostTile> with SingleTickerProviderStateMixin {
  late AnimationController _likeAnimationController;
  late Animation<double> _likeScale;
  bool _showLikeAnimation = false;
  bool _isCaptionExpanded = false;

  late bool _isLiked;
  late bool _isSaved;
  late int _likesCount;

  @override
  void initState() {
    super.initState();
    _isLiked = widget.post.isLiked;
    _isSaved = widget.post.isSaved;
    _likesCount = widget.post.likesCount;

    _likeAnimationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _likeScale = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _likeAnimationController, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _likeAnimationController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(PostTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.post != widget.post) {
      _isLiked = widget.post.isLiked;
      _isSaved = widget.post.isSaved;
      _likesCount = widget.post.likesCount;
    }
  }

  void _playLikeAnimation() {
    if (mounted) {
      setState(() => _showLikeAnimation = true);
    }
    _likeAnimationController.forward().then((_) {
      Future.delayed(const Duration(milliseconds: 300), () {
        if (mounted) {
          setState(() => _showLikeAnimation = false);
        }
        _likeAnimationController.reset();
      });
    });
  }

  void _triggerVibration({int duration = 50, int amplitude = 128}) async {
    bool? hasVibrator = await Vibration.hasVibrator();
    if (hasVibrator == true) {
      bool? hasAmplitude = await Vibration.hasAmplitudeControl();
      if (hasAmplitude == true) {
        Vibration.vibrate(duration: duration, amplitude: amplitude);
      } else {
        Vibration.vibrate(duration: duration);
      }
    }
  }

  void _handleDoubleTapLike() {
    final feedController = Get.find<FeedController>();
    if (!_isLiked) {
      _triggerVibration(duration: 80, amplitude: 200); // Stronger vibration for double tap
      _playLikeAnimation();
      setState(() {
        _isLiked = true;
        _likesCount++;
      });
      feedController.toggleLike(widget.index);
    } else {
      _triggerVibration(duration: 50, amplitude: 128); // Short vibration
      _playLikeAnimation(); // still show the heart on double tap even if already liked
    }
  }

  String _getTimeAgo(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inSeconds < 60) return 'now';
    if (difference.inMinutes < 60) return '${difference.inMinutes}m ago';
    if (difference.inHours < 24) return '${difference.inHours}h ago';
    if (difference.inDays < 7) return '${difference.inDays}d ago';
    if (difference.inDays < 30) return '${(difference.inDays / 7).floor()}w ago';

    return '${(difference.inDays / 30).floor()}mo ago';
  }

  String _formatCount(int count) {
    if (count >= 1000000) {
      return '${(count / 1000000).toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '')}M';
    } else if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '')}K';
    } else {
      return count.toString();
    }
  }

  void _showActionSnackbar(String action) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(action, style: const TextStyle(color: Colors.white)),
        duration: const Duration(seconds: 2),
        backgroundColor: Colors.grey[900],
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final feedController = Get.find<FeedController>();

    return Container(
      color: Colors.black,
      child: Column(
        children: [
          // Post Header
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundImage: CachedNetworkImageProvider(
                    widget.post.author.profileImageUrl,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            widget.post.author.username,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                          if (widget.post.author.isVerified) ...[
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.verified,
                              color: Colors.blue,
                              size: 14,
                            ),
                          ],
                        ],
                      ),
                      Text(
                        _getTimeAgo(widget.post.createdAt),
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.more_vert, color: Colors.white),
                  onPressed: () {
                    _showActionSnackbar('More options clicked');
                  },
                ),
              ],
            ),
          ),
          // Post Image(s) with Carousel
          Stack(
            alignment: Alignment.center,
            children: [
              CarouselPostImage(
                imageUrls: widget.post.imageUrls,
                onDoubleTap: _handleDoubleTapLike,
              ),
              // Like animation overlay
              if (_showLikeAnimation)
                Positioned.fill(
                  child: Center(
                    child: ScaleTransition(
                      scale: _likeScale,
                      child: Image.asset(
                        'assets/icons/redheart.png',
                        width: 100,
                        height: 100,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          // Post Actions
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            child: Row(
              children: [
                Row(
                  children: [
                    IconButton(
                      icon: Image.asset(
                        _isLiked ? 'assets/icons/redheart.png' : 'assets/icons/like.png',
                        color: _isLiked ? null : Colors.white,
                        width: 24,
                        height: 24,
                      ),
                      onPressed: () {
                        _triggerVibration(duration: 40, amplitude: 100);
                        if (!_isLiked) _playLikeAnimation();
                        setState(() {
                          _isLiked = !_isLiked;
                          _likesCount += _isLiked ? 1 : -1;
                        });
                        feedController.toggleLike(widget.index);
                      },
                    ),
                    if (_likesCount > 0)
                      Text(
                        _formatCount(_likesCount),
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                  ],
                ),
                const SizedBox(width: 4),
                Row(
                  children: [
                    IconButton(
                      icon: Image.asset('assets/icons/comment.png', color: Colors.white, width: 30, height: 30),
                      onPressed: () {
                        _triggerVibration(duration: 30, amplitude: 60);
                        _showActionSnackbar('Comments tapped');
                        widget.onCommentTap();
                      },
                    ),
                    if (widget.post.commentsCount > 0)
                      Text(
                        _formatCount(widget.post.commentsCount),
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                  ],
                ),
                const SizedBox(width: 4),
                Row(
                  children: [
                    IconButton(
                      icon: Image.asset('assets/icons/repost.png', color: Colors.white, width: 24, height: 24),
                      onPressed: () {
                        _triggerVibration(duration: 30, amplitude: 60);
                        _showActionSnackbar('Shared successfully');
                        widget.onShareTap();
                      },
                    ),
                    if (widget.post.sharesCount > 0)
                      Text(
                        _formatCount(widget.post.sharesCount),
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                  ],
                ),
                const Spacer(),
                IconButton(
                  icon: Image.asset(
                    _isSaved ? 'assets/icons/long-save.png' : 'assets/icons/save.png',
                    color: Colors.white,
                    width: 24,
                    height: 24,
                  ),
                  onPressed: () {
                    _triggerVibration(duration: 40, amplitude: 80);
                    setState(() {
                      _isSaved = !_isSaved;
                    });
                    feedController.toggleSave(widget.index);
                    _showActionSnackbar(_isSaved ? 'Saved to collection' : 'Removed from saved');
                  },
                ),
              ],
            ),
          ),
          // Caption
          if (widget.post.caption != null && widget.post.caption!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    _isCaptionExpanded = !_isCaptionExpanded;
                  });
                },
                child: SizedBox(
                  width: double.infinity,
                  child: RichText(
                    maxLines: _isCaptionExpanded ? null : 1,
                    overflow: _isCaptionExpanded ? TextOverflow.visible : TextOverflow.ellipsis,
                    text: TextSpan(
                      style: const TextStyle(color: Colors.white, fontSize: 14),
                      children: [
                        TextSpan(
                          text: '${widget.post.author.username} ',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        TextSpan(
                          text: widget.post.caption!,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          // Comments preview
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: GestureDetector(
                onTap: widget.onCommentTap,
                child: Text(
                  'View all ${widget.post.commentsCount} comments',
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
          ),
          const Divider(color: Colors.grey, height: 0.5, indent: 0, endIndent: 0),
        ],
      ),
    );
  }
}
