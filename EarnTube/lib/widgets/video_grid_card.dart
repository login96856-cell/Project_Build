// dart, flutter, lib/widgets/video_grid_card.dart
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/video.dart';
import '../theme/app_theme.dart';
import 'skeletons.dart';

class VideoGridCard extends StatelessWidget {
  final VideoModel video;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final VoidCallback? onMoreTap;

  const VideoGridCard({
    super.key,
    required this.video,
    required this.onTap,
    this.onLongPress,
    this.onMoreTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.earnColors;
    final imageWidth =
        ((MediaQuery.sizeOf(context).width - 40) *
                MediaQuery.devicePixelRatioOf(context) /
                2)
            .round()
            .clamp(1, 1024)
            .toInt();
    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      borderRadius: BorderRadius.circular(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 16 / 10,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CachedNetworkImage(
                    imageUrl: video.thumbnailUrl,
                    fit: BoxFit.cover,
                    memCacheWidth: imageWidth,
                    memCacheHeight: (imageWidth * 10 / 16).round(),
                    placeholder: (_, __) => const SkeletonShimmer(child: SkeletonBox(height: double.infinity, radius: 0)),
                    errorWidget: (_, __, ___) => Container(
                      color: colors.surfaceAlt,
                      child: const Icon(Icons.play_circle_outline_rounded, color: Colors.white54, size: 36),
                    ),
                  ),
                  if (video.duration != null)
                    Positioned(
                      right: 6,
                      bottom: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2.5),
                        decoration: BoxDecoration(color: Colors.black.withOpacity(0.82), borderRadius: BorderRadius.circular(5)),
                        child: Text(
                          video.duration!,
                          style: const TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  video.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: colors.textPrimary, height: 1.25),
                ),
              ),
              if (onMoreTap != null)
                GestureDetector(
                  onTap: onMoreTap,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 2),
                    child: Icon(Icons.more_vert_rounded, size: 16, color: colors.textSecondary),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 7),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 11,
                backgroundColor: colors.chipBg,
                backgroundImage: video.channelAvatar.isNotEmpty
                    ? CachedNetworkImageProvider(
                        video.channelAvatar,
                        maxWidth: 88,
                        maxHeight: 88,
                      )
                    : null,
                child: video.channelAvatar.isEmpty ? Icon(Icons.person, size: 13, color: colors.textSecondary) : null,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      video.channelName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: colors.textPrimary),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${_formatViews(video.views)} views${video.uploadedAt == null ? '' : ' • ${_formatDate(video.uploadedAt!)}'}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 10.5, color: colors.textSecondary, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatViews(int v) {
    if (v >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}M';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(1)}K';
    return '$v';
  }

  String _formatDate(DateTime date) {
    final days = DateTime.now().difference(date).inDays;
    if (days < 1) return 'today';
    if (days == 1) return '1 day ago';
    if (days < 30) return '$days days ago';
    final months = (days / 30).floor();
    if (months == 1) return '1 month ago';
    if (months < 12) return '$months months ago';
    final years = (months / 12).floor();
    return years == 1 ? '1 year ago' : '$years years ago';
  }
}
