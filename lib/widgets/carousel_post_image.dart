import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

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
    final isSingleImage = widget.imageUrls.length == 1;

    return GestureDetector(
      onDoubleTap: widget.onDoubleTap,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Image carousel
          SizedBox(
            height: 500,
            width: double.infinity,
            child: isSingleImage
                ? _buildFeedImage(widget.imageUrls[0], context)
                : PageView.builder(
                    controller: _pageController,
                    onPageChanged: (page) {
                      setState(() => _currentPage = page);
                      widget.onPageChanged?.call(page);
                    },
                    itemCount: widget.imageUrls.length,
                    itemBuilder: (context, index) =>
                        _buildFeedImage(widget.imageUrls[index], context),
                  ),
          ),

          // Dot indicators (carousel)
          if (!isSingleImage)
            Positioned(
              bottom: 12,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  widget.imageUrls.length,
                  (index) => AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    height: 4,
                    width: _currentPage == index ? 24 : 6,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      color: _currentPage == index ? Colors.white : Colors.grey,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFeedImage(String imageUrl, BuildContext context) {
    int pointerCount = 0;

    return Listener(
      onPointerDown: (event) {
        pointerCount++;

        if (pointerCount == 2) {
          Navigator.of(context).push(
            PageRouteBuilder(
              opaque: false,
              barrierColor: Colors.black,
              pageBuilder: (_, _, _) => ZoomViewer(imageUrl: imageUrl),
            ),
          );
        }
      },
      onPointerUp: (event) {
        pointerCount--;
      },
      child: Hero(
        tag: imageUrl,
        child: CachedNetworkImage(
          imageUrl: imageUrl,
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

class ZoomViewer extends StatefulWidget {
  final String imageUrl;

  const ZoomViewer({super.key, required this.imageUrl});

  @override
  State<ZoomViewer> createState() => _ZoomViewerState();
}

class _ZoomViewerState extends State<ZoomViewer> {
  final TransformationController _controller = TransformationController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onTap: () => Navigator.pop(context),
        child: Center(
          child: InteractiveViewer(
            transformationController: _controller,
            minScale: 1,
            maxScale: 4,
            child: Hero(
              tag: widget.imageUrl,
              child: CachedNetworkImage(
                imageUrl: widget.imageUrl,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ),
      ),
    );
  }
}