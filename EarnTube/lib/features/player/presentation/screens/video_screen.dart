// Video screen implementation; existing project logic preserved.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';
import '../../../../data/models/video_model.dart';
import '../../../../data/datasources/remote/api_service.dart';
import '../../../../shared/widgets/skeletons.dart';
import '../../../../shared/widgets/video_card.dart';

class VideoScreen extends StatefulWidget {
  final VideoModel video;

  const VideoScreen({super.key, required this.video});

  @override
  State<VideoScreen> createState() => _VideoScreenState();
}

class _VideoScreenState extends State<VideoScreen> with WidgetsBindingObserver {
  VideoPlayerController? _controller;
  List<VideoModel> _related = [];
  String? _playbackError;
  String? _relatedError;
  bool _loading = true;
  bool _relatedLoading = true;
  bool _muted = false;
  bool _fullScreen = false;
  bool _pausedForLifecycle = false;
  double _speed = 1;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializePlayer();
    _loadRelated();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;
    if (state == AppLifecycleState.resumed) {
      if (_pausedForLifecycle) {
        _pausedForLifecycle = false;
        _performPlayerAction(controller.play);
      }
      return;
    }
    _pausedForLifecycle = controller.value.isPlaying;
    _performPlayerAction(controller.pause);
  }

  Future<void> _initializePlayer() async {
    setState(() {
      _loading = true;
      _playbackError = null;
    });
    final previous = _controller;
    final uri = Uri.tryParse(widget.video.videoUrl);
    if (uri == null || !uri.hasScheme || !uri.hasAuthority || uri.scheme != 'https') {
      _controller = null;
      await previous?.dispose();
      if (!mounted) return;
      setState(() {
        _loading = false;
        _playbackError = 'This video has no valid HTTPS streaming URL.';
      });
      return;
    }
    final controller = VideoPlayerController.networkUrl(uri);
    _controller = controller;
    try {
      await previous?.dispose();
      await controller.initialize();
      if (!mounted || controller != _controller) return;
      setState(() => _loading = false);
      if (WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) {
        await controller.play();
      }
    } catch (error) {
      if (!mounted || controller != _controller) return;
      await controller.dispose();
      setState(() {
        _loading = false;
        _playbackError = error.toString();
        _controller = null;
      });
    }
  }

  Future<void> _loadRelated() async {
    setState(() {
      _relatedLoading = true;
      _relatedError = null;
    });
    try {
      final videos = await ApiService.fetchFeed();
      if (!mounted) return;
      setState(() {
        _related = videos.where((video) => video.id != widget.video.id).toList();
        _relatedLoading = false;
      });
    } catch (error) {
      if (mounted) {
        setState(() {
          _relatedError = error.toString();
          _relatedLoading = false;
        });
      }
    }
  }

  Future<void> _toggleFullScreen() async {
    final entering = !_fullScreen;
    try {
      await SystemChrome.setPreferredOrientations(
        entering
            ? const [
                DeviceOrientation.landscapeLeft,
                DeviceOrientation.landscapeRight,
              ]
            : const [DeviceOrientation.portraitUp],
      );
      await SystemChrome.setEnabledSystemUIMode(
        entering ? SystemUiMode.immersiveSticky : SystemUiMode.edgeToEdge,
      );
      if (mounted) setState(() => _fullScreen = entering);
    } catch (error) {
      if (mounted) setState(() => _playbackError = error.toString());
    }
  }

  Future<void> _performPlayerAction(Future<void> Function() action) async {
    try {
      await action();
    } catch (error) {
      if (mounted) setState(() => _playbackError = error.toString());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    final controller = _controller;
    _controller = null;
    controller?.dispose();
    if (_fullScreen) {
      SystemChrome.setPreferredOrientations(const [DeviceOrientation.portraitUp]);
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    return Scaffold(
      backgroundColor: _fullScreen
          ? Colors.black
          : Theme.of(context).scaffoldBackgroundColor,
      appBar: _fullScreen ? null : AppBar(title: const Text('Now playing')),
      body: _fullScreen
          ? Center(child: _playerSurface(controller))
          : ListView(
              children: [
                _playerSurface(controller),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Text(
                    widget.video.title,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    '${widget.video.channelName} · ${widget.video.views} views',
                    style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(.65)),
                  ),
                ),
                if (widget.video.description.isNotEmpty)
                  Card(
                    margin: const EdgeInsets.all(16),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(widget.video.description),
                    ),
                  ),
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Text('Up next', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18)),
                ),
                if (_relatedLoading)
                  const Padding(
                    padding: EdgeInsets.all(12),
                    child: VideoFeedSkeleton(itemCount: 2),
                  )
                else if (_relatedError != null)
                  ListTile(
                    title: const Text('Could not load related videos'),
                    subtitle: Text(_relatedError!),
                    trailing: IconButton(
                      icon: const Icon(Icons.refresh),
                      onPressed: _loadRelated,
                    ),
                  )
                else if (_related.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: Text('No related videos yet.'),
                  )
                else
                  ..._related.map(
                    (video) => VideoCard(
                      video: video,
                      onTap: () => Navigator.of(context).pushReplacement(
                        MaterialPageRoute(builder: (_) => VideoScreen(video: video)),
                      ),
                      onMoreTap: null,
                    ),
                  ),
              ],
            ),
    );
  }

  Widget _playerSurface(VideoPlayerController? controller) {
    if (_loading) {
      return const AspectRatio(
        aspectRatio: 16 / 9,
        child: SkeletonShimmer(
          child: SkeletonBox(height: double.infinity, radius: 0),
        ),
      );
    }
    if (_playbackError != null || controller == null || !controller.value.isInitialized) {
      return AspectRatio(
        aspectRatio: 16 / 9,
        child: ColoredBox(
          color: Colors.black,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, color: Colors.white70),
                const SizedBox(height: 8),
                const Text('Video could not be played.', style: TextStyle(color: Colors.white)),
                if (_playbackError != null)
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: Text(
                      _playbackError!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ),
                TextButton(onPressed: _initializePlayer, child: const Text('Retry')),
              ],
            ),
          ),
        ),
      );
    }

    return AspectRatio(
      aspectRatio: _fullScreen ? controller.value.aspectRatio : 16 / 9,
      child: Stack(
        alignment: Alignment.center,
        children: [
          ColoredBox(color: Colors.black, child: VideoPlayer(controller)),
          ValueListenableBuilder<VideoPlayerValue>(
            valueListenable: controller,
            builder: (context, value, _) => IconButton.filledTonal(
              onPressed: () => _performPlayerAction(
                value.isPlaying ? controller.pause : controller.play,
              ),
              iconSize: 34,
              icon: Icon(value.isPlaying ? Icons.pause : Icons.play_arrow),
            ),
          ),
          Positioned(
            top: 8,
            right: 8,
            child: IconButton(
              onPressed: _toggleFullScreen,
              color: Colors.white,
              icon: Icon(_fullScreen ? Icons.fullscreen_exit : Icons.fullscreen),
            ),
          ),
          Positioned(
            left: 10,
            right: 10,
            bottom: 8,
            child: ValueListenableBuilder<VideoPlayerValue>(
              valueListenable: controller,
              builder: (context, value, _) => Row(
                children: [
                  Text(
                    _formatTime(value.position),
                    style: const TextStyle(color: Colors.white, fontSize: 11),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: VideoProgressIndicator(
                      controller,
                      allowScrubbing: true,
                      colors: const VideoProgressColors(
                        playedColor: Colors.white,
                        bufferedColor: Colors.white38,
                        backgroundColor: Colors.white24,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _formatTime(value.duration),
                    style: const TextStyle(color: Colors.white, fontSize: 11),
                  ),
                  IconButton(
                    onPressed: () {
                      final muted = !_muted;
                      setState(() => _muted = muted);
                      _performPlayerAction(
                        () => controller.setVolume(muted ? 0 : 1),
                      );
                    },
                    color: Colors.white,
                    icon: Icon(_muted ? Icons.volume_off : Icons.volume_up),
                  ),
                  PopupMenuButton<double>(
                    initialValue: _speed,
                    tooltip: 'Playback speed',
                    onSelected: (speed) {
                      setState(() => _speed = speed);
                      _performPlayerAction(
                        () => controller.setPlaybackSpeed(speed),
                      );
                    },
                    itemBuilder: (context) => const [
                      PopupMenuItem(value: 0.5, child: Text('0.5×')),
                      PopupMenuItem(value: 1, child: Text('Normal')),
                      PopupMenuItem(value: 1.25, child: Text('1.25×')),
                      PopupMenuItem(value: 1.5, child: Text('1.5×')),
                      PopupMenuItem(value: 2, child: Text('2×')),
                    ],
                    child: const Icon(Icons.speed, color: Colors.white),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(Duration time) {
    final hours = time.inHours;
    final minutes = time.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = time.inSeconds.remainder(60).toString().padLeft(2, '0');
    return hours > 0 ? '$hours:$minutes:$seconds' : '$minutes:$seconds';
  }
}
