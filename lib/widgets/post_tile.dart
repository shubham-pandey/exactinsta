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
  // 1. Added TickerProviderStateMixin to support our bounce animation
  State<PostTile> createState() => _PostTileState();
}

class _PostTileState extends State<PostTile> with TickerProviderStateMixin {
  bool _isCaptionExpanded = false;

  late bool _isLiked;
  late bool _isSaved;
  late int _likesCount;

  Offset _lastTapPosition = Offset.zero;
  final GlobalKey _likeButtonKey = GlobalKey();

  // 2. Add controllers for the small button bounce
  late AnimationController _smallLikeController;
  late Animation<double> _smallLikeScale;

  @override
  void initState() {
    super.initState();
    _isLiked = widget.post.isLiked;
    _isSaved = widget.post.isSaved;
    _likesCount = widget.post.likesCount;

    // Initialize the bounce animation (pops to 1.4x size, then back to 1.0)
    _smallLikeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
    _smallLikeScale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 1.0, end: 1.4).chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 50,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.4, end: 1.0).chain(CurveTween(curve: Curves.easeInCubic)),
        weight: 50,
      ),
    ]).animate(_smallLikeController);
  }

  @override
  void dispose() {
    _smallLikeController.dispose();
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
      _triggerVibration(duration: 80, amplitude: 200);
      setState(() {
        _isLiked = true;
        _likesCount++;
      });
      feedController.toggleLike(widget.index);
    } else {
      _triggerVibration(duration: 50, amplitude: 128);
    }
    
    _showFlyingHeartOverlay();
  }

  void _showFlyingHeartOverlay() {
    final RenderBox? likeButtonBox = _likeButtonKey.currentContext?.findRenderObject() as RenderBox?;
    if (likeButtonBox == null) return;

    final targetPosition = likeButtonBox.localToGlobal(
      Offset(likeButtonBox.size.width / 2, likeButtonBox.size.height / 2),
    );

    late OverlayEntry overlayEntry;
    overlayEntry = OverlayEntry(
      builder: (context) => _FlyingHeart(
        startPosition: _lastTapPosition,
        targetPosition: targetPosition,
        onComplete: () {
          overlayEntry.remove();
          // 3. Trigger the bounce right as the flying heart lands!
          _smallLikeController.forward(from: 0.0);
        },
      ),
    );

    Overlay.of(context).insert(overlayEntry);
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
                            const Icon(Icons.verified, color: Colors.blue, size: 14),
                          ],
                        ],
                      ),
                      Text(
                        _getTimeAgo(widget.post.createdAt),
                        style: const TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.more_vert, color: Colors.white),
                  onPressed: () => _showActionSnackbar('More options clicked'),
                ),
              ],
            ),
          ),
          
          Listener(
            onPointerDown: (event) {
              _lastTapPosition = event.position;
            },
            child: CarouselPostImage(
              imageUrls: widget.post.imageUrls,
              onDoubleTap: _handleDoubleTapLike,
            ),
          ),

          // Post Actions
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            child: Row(
              children: [
                Row(
                  children: [
                    // 4. Wrapped the IconButton in a ScaleTransition
                    ScaleTransition(
                      scale: _smallLikeScale,
                      child: IconButton(
                        key: _likeButtonKey,
                        icon: Image.asset(
                          _isLiked ? 'assets/icons/redheart.png' : 'assets/icons/like.png',
                          color: _isLiked ? null : Colors.white,
                          width: 24,
                          height: 24,
                        ),
                        onPressed: () {
                          _triggerVibration(duration: 40, amplitude: 100);
                          setState(() {
                            _isLiked = !_isLiked;
                            _likesCount += _isLiked ? 1 : -1;
                          });
                          
                          // Play the bounce when manually tapped too!
                          _smallLikeController.forward(from: 0.0);
                          
                          feedController.toggleLike(widget.index);
                        },
                      ),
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
                    setState(() => _isSaved = !_isSaved);
                    feedController.toggleSave(widget.index);
                  },
                ),
              ],
            ),
          ),
          
          if (widget.post.caption != null && widget.post.caption!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: GestureDetector(
                onTap: () {
                  setState(() => _isCaptionExpanded = !_isCaptionExpanded);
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
                        TextSpan(text: widget.post.caption!),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: GestureDetector(
                onTap: widget.onCommentTap,
                child: Text(
                  'View all ${widget.post.commentsCount} comments',
                  style: const TextStyle(color: Colors.grey, fontSize: 13),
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

class _FlyingHeart extends StatefulWidget {
  final Offset startPosition;
  final Offset targetPosition;
  final VoidCallback onComplete;

  const _FlyingHeart({
    required this.startPosition,
    required this.targetPosition,
    required this.onComplete,
  });

  @override
  State<_FlyingHeart> createState() => _FlyingHeartState();
}

class _FlyingHeartState extends State<_FlyingHeart> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleUp;
  late Animation<double> _scaleDown;
  late Animation<double> _translateX;
  late Animation<double> _translateY;
  late Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000), 
    );

    _scaleUp = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.2, curve: Curves.easeOutBack)),
    );

    _scaleDown = Tween<double>(begin: 1.0, end: 0.2).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.6, 1.0, curve: Curves.easeIn)),
    );

    _translateX = Tween<double>(begin: widget.startPosition.dx, end: widget.targetPosition.dx).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.6, 1.0, curve: Curves.easeInOut)),
    );
    _translateY = Tween<double>(begin: widget.startPosition.dy, end: widget.targetPosition.dy).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.6, 1.0, curve: Curves.easeInOut)),
    );

    _opacity = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.8, 1.0, curve: Curves.easeOut)),
    );

    _controller.forward().whenComplete(widget.onComplete);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final currentScale = _scaleUp.value * _scaleDown.value;

        return Positioned(
          left: _translateX.value - 50,
          top: _translateY.value - 50,
          child: Opacity(
            opacity: _opacity.value,
            child: Transform.scale(
              scale: currentScale,
              child: Image.asset(
                'assets/icons/redheart.png',
                width: 100,
                height: 100,
              ),
            ),
          ),
        );
      },
    );
  }
}