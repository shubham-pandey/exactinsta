// file: carousel_post_image.dart
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:get/get.dart';
import 'package:exactinsta/providers/feed_controller.dart';

class CarouselPostImage extends StatefulWidget {
  final List<String> imageUrls;
  final ValueChanged<int>? onPageChanged;
  final VoidCallback? onDoubleTap;

  const CarouselPostImage({
    super.key,
    required this.imageUrls,
    this.onPageChanged,
    this.onDoubleTap,
  });

  @override
  State<CarouselPostImage> createState() => _CarouselPostImageState();
}

class _CarouselPostImageState extends State<CarouselPostImage> {
  late PageController _pageController;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isSingle = widget.imageUrls.length == 1;

    return Stack(
      alignment: Alignment.center,
      children: [
        SizedBox(
          height: 500,
          width: double.infinity,
          child: isSingle
              ? _buildFeedImage(0)
              : Obx(() {
                  // 1. Listen to the master switch from FeedController
                  final isZooming = Get.find<FeedController>().isZooming.value;
                  
                  return PageView.builder(
                    controller: _pageController,
                    // 2. Lock horizontal scrolling if a pinch is active
                    physics: isZooming 
                        ? const NeverScrollableScrollPhysics() 
                        : const AlwaysScrollableScrollPhysics(),
                    onPageChanged: (p) {
                      setState(() => _currentPage = p);
                      widget.onPageChanged?.call(p);
                    },
                    itemCount: widget.imageUrls.length,
                    itemBuilder: (context, index) => _buildFeedImage(index),
                  );
                }),
        ),
        if (!isSingle)
          Positioned(
            bottom: 12,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                widget.imageUrls.length,
                (i) => AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  height: 4,
                  width: _currentPage == i ? 24 : 6,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    color: _currentPage == i ? Colors.white : Colors.grey,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildFeedImage(int index) {
    return GestureDetector(
      onDoubleTap: widget.onDoubleTap,
      child: _InstagramPinchZoom(
        child: CachedNetworkImage(
          imageUrl: widget.imageUrls[index],
          fit: BoxFit.cover,
          fadeInDuration: Duration.zero,
          fadeOutDuration: Duration.zero,
          placeholder: (context, url) => Container(
            color: Colors.black,
            child: const Center(
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.grey),
              ),
            ),
          ),
          errorWidget: (context, url, error) => Container(
            color: Colors.black,
            child: const Center(
              child: Icon(Icons.broken_image, color: Colors.white54),
            ),
          ),
        ),
      ),
    );
  }
}

/// A reusable wrapper that provides the authentic Instagram pinch-to-zoom 
/// "peek" effect with snap-back physics.
class _InstagramPinchZoom extends StatefulWidget {
  final Widget child;

  const _InstagramPinchZoom({required this.child});

  @override
  State<_InstagramPinchZoom> createState() => _InstagramPinchZoomState();
}

class _InstagramPinchZoomState extends State<_InstagramPinchZoom> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  Animation<Matrix4>? _animation;
  
  OverlayEntry? _overlayEntry;
  final ValueNotifier<Matrix4> _transformNotifier = ValueNotifier(Matrix4.identity());
  
  bool _isZooming = false;
  Offset _initialFocalPoint = Offset.zero;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    )..addListener(() {
        if (_animation != null) {
          _transformNotifier.value = _animation!.value;
        }
      });
  }

  @override
  void dispose() {
    _animationController.dispose();
    _transformNotifier.dispose();
    super.dispose();
  }

  void _onScaleStart(ScaleStartDetails details) {
    if (details.pointerCount < 2) return;
    
    // 3. Turn ON the master switch to lock all app scrolling
    Get.find<FeedController>().isZooming.value = true;
    
    _animationController.stop();
    _initialFocalPoint = details.focalPoint;
    _transformNotifier.value = Matrix4.identity();
    _isZooming = true;
    
    _showOverlay();
    setState(() {}); // Hide the original widget
  }

  void _onScaleUpdate(ScaleUpdateDetails details) {
    if (!_isZooming) return;

    // Calculate how far the fingers have moved from the start
    final dx = details.focalPoint.dx - _initialFocalPoint.dx;
    final dy = details.focalPoint.dy - _initialFocalPoint.dy;

    // Apply translation (pan) and scale
    _transformNotifier.value = Matrix4.identity()
      ..translate(dx, dy)
      ..scale(details.scale, details.scale);
  }

  void _onScaleEnd(ScaleEndDetails details) {
    if (!_isZooming) return;

    // Animate the matrix back to normal
    _animation = Matrix4Tween(
      begin: _transformNotifier.value,
      end: Matrix4.identity(),
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    ));

    _animationController.forward(from: 0).whenComplete(() {
      _removeOverlay();
      _isZooming = false;
      
      // 4. Turn OFF the master switch to unlock app scrolling once snap-back completes
      Get.find<FeedController>().isZooming.value = false;
      
      if (mounted) setState(() {}); // Show the original widget again
    });
  }

  void _showOverlay() {
    final renderBox = context.findRenderObject() as RenderBox;
    final offset = renderBox.localToGlobal(Offset.zero);
    final size = renderBox.size;

    _overlayEntry = OverlayEntry(
      builder: (context) {
        return Stack(
          children: [
            // Darken the background based on zoom level
            Positioned.fill(
              child: ValueListenableBuilder<Matrix4>(
                valueListenable: _transformNotifier,
                builder: (context, matrix, child) {
                  final scale = matrix.getMaxScaleOnAxis();
                  // Fades to black up to 80% opacity as you zoom in
                  final alpha = ((scale - 1) / 1.5).clamp(0.0, 0.8);
                  return Container(
                    color: Colors.black.withValues(alpha: alpha),
                  );
                },
              ),
            ),
            // The actual transformed image
            Positioned(
              left: offset.dx,
              top: offset.dy,
              width: size.width,
              height: size.height,
              child: ValueListenableBuilder<Matrix4>(
                valueListenable: _transformNotifier,
                builder: (context, matrix, child) {
                  return Transform(
                    transform: matrix,
                    alignment: Alignment.center,
                    child: widget.child,
                  );
                },
              ),
            ),
          ],
        );
      },
    );

    Overlay.of(context).insert(_overlayEntry!);
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onScaleStart: _onScaleStart,
      onScaleUpdate: _onScaleUpdate,
      onScaleEnd: _onScaleEnd,
      // Hide the widget in the tree if it is currently popped out in the overlay
      child: Opacity(
        opacity: _isZooming ? 0.0 : 1.0,
        child: widget.child,
      ),
    );
  }
}