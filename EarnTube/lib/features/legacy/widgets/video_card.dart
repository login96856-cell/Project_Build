// dart, flutter, lib/widgets/video_card.dart
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/video.dart';
import 'skeletons.dart';

class VideoCard extends StatelessWidget {
  final VideoModel video;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final VoidCallback? onMoreTap;
  const VideoCard({
    super.key,
    required this.video,
    required this.onTap,
    this.onLongPress,
    this.onMoreTap,
  });

  @override
  Widget build(BuildContext context) {
    final imageWidth =
        (MediaQuery.sizeOf(context).width *
                MediaQuery.devicePixelRatioOf(context))
            .round()
            .clamp(1, 1440)
            .toInt();
    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CachedNetworkImage(
                      imageUrl: video.thumbnailUrl,
                      fit: BoxFit.cover,
                      memCacheWidth: imageWidth,
                      memCacheHeight: (imageWidth * 9 / 16).round(),
                      placeholder: (_, __) => const SkeletonShimmer(
                        child: SkeletonBox(height: double.infinity, radius: 0),
                      ),
                      errorWidget: (_, __, ___) => Container(
                        color: Theme.of(context).cardColor,
                        child: const Icon(Icons.play_circle_outline, size: 42),
                      ),
                    ),
                    if (video.duration != null)
                      Positioned(
                        right: 8,
                        bottom: 8,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(.78),
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                            child: Text(
                              video.duration!,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundImage: video.channelAvatar.isNotEmpty
                        ? CachedNetworkImageProvider(
                            video.channelAvatar,
                            maxWidth: 144,
                            maxHeight: 144,
                          )
                        : null,
                    child: video.channelAvatar.isEmpty ? const Icon(Icons.person, size: 18) : null,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(video.title, maxLines: 2, overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                        const SizedBox(height: 2),
                        Text(
                          '${video.channelName} · ${_formatViews(video.views)} views${video.uploadedAt == null ? '' : ' · ${_formatDate(video.uploadedAt!)}'}',
                          style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(.62), fontSize: 12),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  if (onMoreTap != null)
                    IconButton(
                      icon: const Icon(Icons.more_vert, size: 20),
                      onPressed: onMoreTap,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                ],
              ),
            ),
          ],
        ),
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
