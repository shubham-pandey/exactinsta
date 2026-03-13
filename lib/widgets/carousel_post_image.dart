import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

class CarouselPostImage extends StatefulWidget {
  final List<String> imageUrls;
  final ValueChanged<int>? onPageChanged;

  const CarouselPostImage({
    super.key,
    required this.imageUrls,
    this.onPageChanged,
  });

  @override
  State<CarouselPostImage> createState() => _CarouselPostImageState();
}

class _CarouselPostImageState extends State<CarouselPostImage> {
  late PageController _pageController;
  int _currentPage = 0;
  double _scale = 1.0;
  Offset _offset = Offset.zero;
  late Offset _normalizedOffset;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _normalizedOffset = Offset.zero;
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onScaleStart(ScaleStartDetails details) {
    _normalizedOffset = details.localFocalPoint;
  }

  void _onScaleUpdate(ScaleUpdateDetails details) {
    setState(() {
      _scale = details.scale;
      _offset = details.localFocalPoint - _normalizedOffset;
    });
  }

  void _onScaleEnd(ScaleEndDetails details) {
    // Animate back to normal state
    Future.delayed(const Duration(milliseconds: 100), () {
      if (mounted) {
        setState(() {
          _scale = 1.0;
          _offset = Offset.zero;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isSingleImage = widget.imageUrls.length == 1;

    return GestureDetector(
      onScaleStart: _onScaleStart,
      onScaleUpdate: _onScaleUpdate,
      onScaleEnd: _onScaleEnd,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Image carousel
          Transform.scale(
            scale: _scale,
            alignment: Alignment.center,
            child: Transform.translate(
              offset: _offset * (_scale - 1) / 2,
              child: SizedBox(
                height: 500,
                width: double.infinity,
                child: isSingleImage
                    ? _buildImage(widget.imageUrls[0])
                    : PageView.builder(
                  controller: _pageController,
                  onPageChanged: (page) {
                    setState(() => _currentPage = page);
                    widget.onPageChanged?.call(page);
                  },
                  itemCount: widget.imageUrls.length,
                  itemBuilder: (context, index) =>
                      _buildImage(widget.imageUrls[index]),
                ),
              ),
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

  Widget _buildImage(String imageUrl) {
    return CachedNetworkImage(
      imageUrl: imageUrl,
      fit: BoxFit.cover,
      placeholder: (context, url) => Container(
        color: Colors.grey[900],
        child: const Center(
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
          ),
        ),
      ),
      errorWidget: (context, url, error) => Container(
        color: Colors.grey[900],
        child: const Center(
          child: Icon(Icons.broken_image, color: Colors.white54),
        ),
      ),
    );
  }
}
