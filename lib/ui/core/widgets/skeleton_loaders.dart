import 'package:flutter/material.dart';
import 'package:agapai/ui/core/themes/colors.dart';

/// A reusable skeleton loader widget that provides shimmer animation
/// and follows accessibility guidelines
class SkeletonLoader extends StatefulWidget {
  final double width;
  final double height;
  final BorderRadius? borderRadius;
  final EdgeInsetsGeometry? margin;
  final String? semanticLabel;

  const SkeletonLoader({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius,
    this.margin,
    this.semanticLabel,
  });

  @override
  State<SkeletonLoader> createState() => _SkeletonLoaderState();
}

class _SkeletonLoaderState extends State<SkeletonLoader>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat();

    _animation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: widget.semanticLabel ?? 'Loading content',
      excludeSemantics: true, // Don't announce as separate element
      child: AnimatedBuilder(
        animation: _animation,
        builder: (context, child) {
          return Container(
            width: widget.width,
            height: widget.height,
            margin: widget.margin,
            decoration: BoxDecoration(
              color: Color.lerp(
                AppColors.surfaceVariant,
                AppColors.surfaceVariant.withValues(alpha: 0.5),
                _animation.value,
              ),
              borderRadius: widget.borderRadius ?? BorderRadius.circular(8),
            ),
          );
        },
      ),
    );
  }
}

/// Skeleton loader for session cards in horizontal lists
class SessionCardSkeleton extends StatelessWidget {
  const SessionCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Loading session card',
      excludeSemantics: true,
      child: Container(
        width: 280,
        margin: const EdgeInsets.only(right: 16),
        decoration: BoxDecoration(
          color: const Color.fromARGB(255, 250, 250, 255),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: AppColors.gray.withValues(alpha: 0.1),
            width: 1,
          ),
        ),
        child: const Padding(
          padding: EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Donut chart skeleton
              _CircularSkeleton(size: 64),
              SizedBox(width: 16),

              // Content skeleton
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Title
                    _RectSkeleton(width: double.infinity, height: 16),
                    SizedBox(height: 4),

                    // Uploader row
                    Row(
                      children: [
                        _CircularSkeleton(size: 18),
                        SizedBox(width: 8),
                        _RectSkeleton(width: 100, height: 12),
                      ],
                    ),
                    SizedBox(height: 10),

                    // Listens and duration row
                    Row(
                      children: [
                        _IconSkeleton(size: 14),
                        SizedBox(width: 4),
                        _RectSkeleton(width: 15, height: 12),
                        SizedBox(width: 16),
                        _IconSkeleton(size: 14),
                        SizedBox(width: 4),
                        _RectSkeleton(width: 30, height: 12),
                        SizedBox(width: 16),
                        _RectSkeleton(width: 50, height: 16, borderRadius: 8),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Circular skeleton for avatars/charts
class _CircularSkeleton extends StatelessWidget {
  final double size;

  const _CircularSkeleton({required this.size});

  @override
  Widget build(BuildContext context) {
    return SkeletonLoader(
      width: size,
      height: size,
      borderRadius: BorderRadius.circular(size / 2),
      semanticLabel: 'Loading circular element',
    );
  }
}

/// Rectangular skeleton for text/icons
class _RectSkeleton extends StatelessWidget {
  final double? width;
  final double height;
  final double borderRadius;

  const _RectSkeleton({
    this.width,
    required this.height,
    this.borderRadius = 4,
  });

  @override
  Widget build(BuildContext context) {
    return SkeletonLoader(
      width: width ?? double.infinity,
      height: height,
      borderRadius: BorderRadius.circular(borderRadius),
      semanticLabel: 'Loading text element',
    );
  }
}

/// Icon-sized skeleton
class _IconSkeleton extends StatelessWidget {
  final double size;

  const _IconSkeleton({required this.size});

  @override
  Widget build(BuildContext context) {
    return SkeletonLoader(
      width: size,
      height: size,
      borderRadius: BorderRadius.circular(2),
      semanticLabel: 'Loading icon',
    );
  }
}

/// Skeleton loader for category cards in grid
class CategoryCardSkeleton extends StatelessWidget {
  const CategoryCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Loading category card',
      excludeSemantics: true,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Icon placeholder
              Align(
                alignment: Alignment.topLeft,
                child: SkeletonLoader(
                  width: 26,
                  height: 26,
                  borderRadius: BorderRadius.circular(13),
                  semanticLabel: 'Loading category icon',
                ),
              ),

              const Spacer(),

              // Category name
              SkeletonLoader(
                width: double.infinity,
                height: 14,
                borderRadius: BorderRadius.circular(4),
                semanticLabel: 'Loading category name',
              ),
              const SizedBox(height: 4),

              // Session count
              SkeletonLoader(
                width: 80,
                height: 11,
                borderRadius: BorderRadius.circular(4),
                semanticLabel: 'Loading session count',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Horizontal list skeleton for sessions
class SessionsListSkeleton extends StatelessWidget {
  final int itemCount;

  const SessionsListSkeleton({
    super.key,
    this.itemCount = 3,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Loading sessions list',
      excludeSemantics: true,
      child: SizedBox(
        height: 120,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: itemCount,
          itemBuilder: (context, index) => const SessionCardSkeleton(),
        ),
      ),
    );
  }
}

/// Skeleton loader for trending sessions list items
class TrendingItemSkeleton extends StatelessWidget {
  const TrendingItemSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Loading trending session item',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(
            bottom: BorderSide(
              color: AppColors.lightgray,
              width: 0.5,
            ),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Position display with arrow below
            SizedBox(
              width: 60,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Position number
                  SkeletonLoader(
                    width: 20,
                    height: 16,
                    borderRadius: BorderRadius.circular(4),
                    semanticLabel: 'Loading position',
                  ),
                  const SizedBox(height: 2),
                  // Change indicator
                  SkeletonLoader(
                    width: 20,
                    height: 16,
                    borderRadius: BorderRadius.circular(2),
                    semanticLabel: 'Loading change indicator',
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),

            // Session thumbnail
            SkeletonLoader(
              width: 56,
              height: 56,
              borderRadius: BorderRadius.circular(8),
              semanticLabel: 'Loading session thumbnail',
            ),
            const SizedBox(width: 16),

            // Session details - Expanded
            Expanded(
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 56),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Title
                    SkeletonLoader(
                      width: double.infinity,
                      height: 16,
                      borderRadius: BorderRadius.circular(4),
                      semanticLabel: 'Loading session title',
                    ),
                    const SizedBox(height: 4),
                    // Username
                    SkeletonLoader(
                      width: 120,
                      height: 14,
                      borderRadius: BorderRadius.circular(4),
                      semanticLabel: 'Loading username',
                    ),
                    const SizedBox(height: 2),
                    // Stats row
                    Row(
                      children: [
                        // Headphones icon placeholder
                        SkeletonLoader(
                          width: 12,
                          height: 12,
                          borderRadius: BorderRadius.circular(2),
                          semanticLabel: 'Loading listens icon',
                        ),
                        const SizedBox(width: 4),
                        // Listens text
                        SkeletonLoader(
                          width: 25,
                          height: 12,
                          borderRadius: BorderRadius.circular(4),
                          semanticLabel: 'Loading listens count',
                        ),
                        const SizedBox(width: 12),
                        // Time icon placeholder
                        SkeletonLoader(
                          width: 12,
                          height: 12,
                          borderRadius: BorderRadius.circular(2),
                          semanticLabel: 'Loading duration icon',
                        ),
                        const SizedBox(width: 4),
                        // Duration text
                        SkeletonLoader(
                          width: 35,
                          height: 12,
                          borderRadius: BorderRadius.circular(4),
                          semanticLabel: 'Loading duration',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),

            // More options
            SizedBox(
              width: 32,
              height: 56,
              child: Center(
                child: SkeletonLoader(
                  width: 18,
                  height: 18,
                  borderRadius: BorderRadius.circular(2),
                  semanticLabel: 'Loading more options',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Vertical list skeleton for trending sessions
class TrendingListSkeleton extends StatelessWidget {
  final int itemCount;

  const TrendingListSkeleton({
    super.key,
    this.itemCount = 10,
  });

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: Column(
        children: List.generate(
          itemCount,
          (index) => const TrendingItemSkeleton(),
        ),
      ),
    );
  }
}

/// Grid skeleton for categories
class CategoriesGridSkeleton extends StatelessWidget {
  final int itemCount;

  const CategoriesGridSkeleton({
    super.key,
    this.itemCount = 6,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 360;
    final aspectRatio = isSmallScreen ? 1.1 : 1.4;

    return Semantics(
      label: 'Loading categories grid',
      excludeSemantics: true,
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: aspectRatio,
        ),
        itemCount: itemCount,
        itemBuilder: (context, index) => const CategoryCardSkeleton(),
      ),
    );
  }
}