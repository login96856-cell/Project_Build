// Skeletons implementation; existing project logic preserved.
import 'package:flutter/material.dart';

class SkeletonShimmer extends StatefulWidget {
  final Widget child;

  const SkeletonShimmer({super.key, required this.child});

  @override
  State<SkeletonShimmer> createState() => _SkeletonShimmerState();
}

class _SkeletonShimmerState extends State<SkeletonShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1250),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final base = dark ? const Color(0xFF1B1B1B) : const Color(0xFFE7E7E7);
    final highlight = dark ? const Color(0xFF292929) : const Color(0xFFF4F4F4);

    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) => ShaderMask(
        blendMode: BlendMode.srcATop,
        shaderCallback: (bounds) {
          final shift = _controller.value * 2 - 1;
          return LinearGradient(
            begin: Alignment(-1 + shift, 0),
            end: Alignment(1 + shift, 0),
            colors: [base, highlight, base],
            stops: const [0.2, 0.5, 0.8],
          ).createShader(bounds);
        },
        child: child,
      ),
    );
  }
}

class SkeletonBox extends StatelessWidget {
  final double? width;
  final double height;
  final double radius;

  const SkeletonBox({
    super.key,
    this.width,
    required this.height,
    this.radius = 8,
  });

  @override
  Widget build(BuildContext context) => Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.dark
              ? const Color(0xFF1B1B1B)
              : const Color(0xFFE7E7E7),
          borderRadius: BorderRadius.circular(radius),
        ),
      );
}

class VideoFeedSkeleton extends StatelessWidget {
  final int itemCount;

  const VideoFeedSkeleton({super.key, this.itemCount = 3});

  @override
  Widget build(BuildContext context) => SkeletonShimmer(
        child: Column(
          children: List.generate(
            itemCount,
            (index) => const Padding(
              padding: EdgeInsets.only(bottom: 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AspectRatio(
                    aspectRatio: 16 / 9,
                    child: SkeletonBox(height: 180, radius: 14),
                  ),
                  SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SkeletonBox(width: 38, height: 38, radius: 24),
                      SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SkeletonBox(height: 15, radius: 5),
                            SizedBox(height: 8),
                            SkeletonBox(width: 180, height: 12, radius: 5),
                            SizedBox(height: 6),
                            SkeletonBox(width: 115, height: 11, radius: 5),
                          ],
                        ),
                      ),
                      SizedBox(width: 28, height: 28),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}

class CategoryChipsSkeleton extends StatelessWidget {
  const CategoryChipsSkeleton({super.key});

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 44,
        child: SkeletonShimmer(
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            children: const [
              SkeletonBox(width: 56, height: 30, radius: 20),
              SizedBox(width: 8),
              SkeletonBox(width: 104, height: 30, radius: 20),
              SizedBox(width: 8),
              SkeletonBox(width: 78, height: 30, radius: 20),
              SizedBox(width: 8),
              SkeletonBox(width: 88, height: 30, radius: 20),
              SizedBox(width: 8),
              SkeletonBox(width: 68, height: 30, radius: 20),
            ],
          ),
        ),
      );
}

class ProfileSkeleton extends StatelessWidget {
  const ProfileSkeleton({super.key});

  @override
  Widget build(BuildContext context) => SkeletonShimmer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                SkeletonBox(width: 76, height: 76, radius: 40),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SkeletonBox(width: 170, height: 18),
                      SizedBox(height: 10),
                      SkeletonBox(width: 120, height: 13),
                      SizedBox(height: 8),
                      SkeletonBox(width: 145, height: 12),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            const SkeletonBox(height: 44, radius: 14),
            const SizedBox(height: 28),
            ...List.generate(
              5,
              (index) => const Padding(
                padding: EdgeInsets.only(bottom: 20),
                child: SkeletonBox(height: 20, radius: 6),
              ),
            ),
          ],
        ),
      );
}

class ShortsSkeleton extends StatelessWidget {
  const ShortsSkeleton({super.key});

  @override
  Widget build(BuildContext context) => SkeletonShimmer(
        child: Stack(
          fit: StackFit.expand,
          children: [
            const SkeletonBox(height: double.infinity, radius: 0),
            Positioned(
              left: 18,
              right: 92,
              bottom: 36,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      SkeletonBox(width: 40, height: 40, radius: 24),
                      SizedBox(width: 10),
                      SkeletonBox(width: 120, height: 14),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const SkeletonBox(width: 220, height: 14),
                  const SizedBox(height: 8),
                  const SkeletonBox(width: 170, height: 14),
                ],
              ),
            ),
          ],
        ),
      );
}

class EarningsSkeleton extends StatelessWidget {
  const EarningsSkeleton({super.key});

  @override
  Widget build(BuildContext context) => SkeletonShimmer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SkeletonBox(height: 100, radius: 16),
            const SizedBox(height: 14),
            const SkeletonBox(height: 100, radius: 16),
            const SizedBox(height: 26),
            const SkeletonBox(width: 150, height: 18),
            const SizedBox(height: 14),
            ...List.generate(
              3,
              (index) => const Padding(
                padding: EdgeInsets.only(bottom: 14),
                child: SkeletonBox(height: 64, radius: 14),
              ),
            ),
          ],
        ),
      );
}
