// dart, flutter, lib/models/video.dart
class VideoModel {
  final int id;
  final String title;
  final String description;
  final String thumbnailUrl;
  final String videoUrl;
  final String channelName;
  final String channelAvatar;
  final int views;
  final DateTime? uploadedAt;
  final String? duration;
  final bool isShort;

  VideoModel({
    required this.id,
    required this.title,
    required this.thumbnailUrl,
    required this.videoUrl,
    required this.channelName,
    required this.channelAvatar,
    required this.views,
    required this.uploadedAt,
    this.isShort = false,
    this.duration,
  });

  factory VideoModel.fromJson(Map<String, dynamic> json) {
    final channel = json['channel'];
    final duration = json['duration'];
    final id = _toInt(json['id']);
    if (id <= 0) throw const FormatException('Video record is missing a valid id.');
    return VideoModel(
      id: id,
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      thumbnailUrl: json['thumbnail_url']?.toString() ?? '',
      videoUrl: json['video_url']?.toString() ?? '',
      channelName: channel is Map
          ? channel['name']?.toString() ?? 'Unknown'
          : 'Unknown',
      channelAvatar: channel is Map
          ? channel['avatar_url']?.toString() ?? ''
          : '',
      views: _toInt(json['views']),
      uploadedAt: DateTime.tryParse(json['created_at']?.toString() ?? ''),
      isShort: _toBool(json['is_short']),
      duration: _formatDuration(duration),
    );
  }

  static int _toInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static bool _toBool(dynamic value) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    final normalized = value?.toString().toLowerCase();
    return normalized == 'true' || normalized == '1';
  }

  static String? _formatDuration(dynamic value) {
    if (value is String && value.contains(':')) return value;
    final seconds = value is num ? value.toInt() : int.tryParse(value?.toString() ?? '');
    if (seconds == null || seconds < 0) return null;
    final duration = Duration(seconds: seconds);
    final minutes = duration.inMinutes;
    final remainingSeconds = duration.inSeconds.remainder(60);
    if (minutes >= 60) {
      final hours = duration.inHours;
      final remainingMinutes = minutes.remainder(60).toString().padLeft(2, '0');
      return '$hours:$remainingMinutes:${remainingSeconds.toString().padLeft(2, '0')}';
    }
    return '$minutes:${remainingSeconds.toString().padLeft(2, '0')}';
  }
}
