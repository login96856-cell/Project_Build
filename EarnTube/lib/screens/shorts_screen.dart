// dart, flutter, lib/screens/shorts_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:video_player/video_player.dart';
import '../models/video.dart';
import '../services/api_service.dart';
import '../widgets/app_dialogs.dart';
import '../widgets/skeletons.dart';

class ShortsScreen extends StatefulWidget {
  final bool isActive;

  const ShortsScreen({super.key, this.isActive = true});
  @override
  State<ShortsScreen> createState() => _ShortsScreenState();
}

class _ShortsScreenState extends State<ShortsScreen> with AutomaticKeepAliveClientMixin {
  final List<VideoModel> _shorts = [];
  final PageController _page = PageController();
  int _loadedPage = 1;
  int _currentIndex = 0;
  bool _loading = false;
  bool _hasMore = true;
  String? _error;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    if (widget.isActive) _load();
  }

  @override
  void didUpdateWidget(covariant ShortsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !oldWidget.isActive && _shorts.isEmpty) {
      _load();
    }
  }

  Future<void> _load() async {
    if (_loading || !_hasMore) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final next = await ApiService.fetchShorts(page: _loadedPage);
      if (!mounted) return;
      setState(() {
        _shorts.addAll(next);
        _loadedPage++;
        _hasMore = next.isNotEmpty;
      });
    } catch (error) {
      if (mounted) {
        setState(() => _error = error.toString());
        await showAppErrorDialog(context, error.toString());
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }
  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Scaffold(
      backgroundColor: Colors.black,
      body: _shorts.isEmpty
          ? _error != null
              ? _ShortsMessage(
                  title: 'Couldn’t load Shorts',
                  message: 'Check your connection and try again.',
                  actionLabel: 'Try again',
                  onAction: _load,
                )
              : _loading
                  ? const ShortsSkeleton()
                  : const _ShortsMessage(
                      title: 'No Shorts yet',
                      message: 'Short videos will appear here when available.',
                    )
          : PageView.builder(
              controller: _page,
              scrollDirection: Axis.vertical,
              itemCount: _shorts.length + (_loading || _error != null ? 1 : 0),
              onPageChanged: (i) {
                setState(() => _currentIndex = i);
                if (i >= _shorts.length - 2 && !_loading) _load();
              },
              itemBuilder: (context, i) {
                if (i >= _shorts.length) {
                  return _error != null
                      ? _ShortsMessage(
                          title: 'Couldn’t load more Shorts',
                          message: 'Try again to continue watching.',
                          actionLabel: 'Retry',
                          onAction: _load,
                        )
                      : const ShortsSkeleton();
                }
                return _ShortPlayer(
                  video: _shorts[i],
                  active: widget.isActive && i == _currentIndex,
                );
              },
            ),
    );
  }

  @override
  void dispose() {
    _page.dispose();
    super.dispose();
  }
}

class _ShortsMessage extends StatelessWidget {
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _ShortsMessage({
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.play_circle_outline, color: Colors.white70, size: 44),
              const SizedBox(height: 16),
              Text(title, style: const TextStyle(color: Colors.white, fontSize: 18)),
              const SizedBox(height: 8),
              Text(message, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70)),
              if (actionLabel != null) ...[
                const SizedBox(height: 18),
                OutlinedButton(onPressed: onAction, child: Text(actionLabel!)),
              ],
            ],
          ),
        ),
      );
}

class _ShortPlayer extends StatefulWidget {
  final VideoModel video;
  final bool active;

  const _ShortPlayer({required this.video, required this.active});
  @override
  State<_ShortPlayer> createState() => _ShortPlayerState();
}

class _ShortPlayerState extends State<_ShortPlayer>
    with WidgetsBindingObserver {
  VideoPlayerController? _controller;
  bool _ready = false;
  bool _pausedForLifecycle = false;
  String? _error;

  @override
  void didUpdateWidget(covariant _ShortPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_ready || oldWidget.active == widget.active) return;
    _performPlayerAction(
      widget.active ? _controller!.play : _controller!.pause,
    );
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initialize();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final controller = _controller;
    if (!_ready || controller == null) return;
    if (state == AppLifecycleState.resumed) {
      if (widget.active && _pausedForLifecycle) {
        _pausedForLifecycle = false;
        _performPlayerAction(controller.play);
      }
      return;
    }
    _pausedForLifecycle = controller.value.isPlaying;
    _performPlayerAction(controller.pause);
  }

  Future<void> _initialize() async {
    final uri = Uri.tryParse(widget.video.videoUrl);
    if (uri == null || !uri.hasScheme || !uri.hasAuthority || uri.scheme != 'https') {
      final previous = _controller;
      _controller = null;
      await previous?.dispose();
      if (!mounted) return;
      setState(() {
        _ready = false;
        _error = 'This Short has no valid HTTPS streaming URL.';
      });
      await showAppErrorDialog(context, _error!);
      return;
    }
    final controller = VideoPlayerController.networkUrl(
      uri,
    );
    final previous = _controller;
    _controller = controller;
    _ready = false;
    _error = null;
    if (mounted) setState(() {});
    try {
      await previous?.dispose();
      await controller.initialize();
      await controller.setLooping(true);
      if (!mounted || controller != _controller) return;
      setState(() => _ready = true);
      if (widget.active &&
          WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) {
        await controller.play();
      }
    } catch (error) {
      if (!mounted || controller != _controller) return;
      await controller.dispose();
      setState(() {
        _controller = null;
        _ready = false;
        _error = error.toString();
      });
      await showAppErrorDialog(context, error.toString());
    }
  }

  Future<void> _performPlayerAction(Future<void> Function() action) async {
    try {
      await action();
    } catch (error) {
      if (mounted) {
        setState(() {
          _ready = false;
          _error = error.toString();
        });
        await showAppErrorDialog(context, error.toString());
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    final controller = _controller;
    _controller = null;
    controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    return GestureDetector(
      onTap: !_ready
          ? null
          : () => _performPlayerAction(
                controller!.value.isPlaying
                    ? controller.pause
                    : controller.play,
              ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          _ready && controller != null
              ? FittedBox(
                  fit: BoxFit.cover,
                  child: SizedBox(
                    width: controller.value.size.width,
                    height: controller.value.size.height,
                    child: VideoPlayer(controller),
                  ),
                )
              : _error == null
                  ? const ShortsSkeleton()
                  : Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            'This Short could not be played.',
                            style: TextStyle(color: Colors.white),
                          ),
                          const SizedBox(height: 8),
                          TextButton(
                            onPressed: _initialize,
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
          Positioned(
            left: 16,
            top: MediaQuery.paddingOf(context).top + 10,
            child: const Row(
              children: [
                Icon(Icons.play_circle_fill_rounded, color: Colors.white, size: 25),
                SizedBox(width: 8),
                Text(
                  'Shorts',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    shadows: [Shadow(color: Colors.black87, blurRadius: 8)],
                  ),
                ),
              ],
            ),
          ),
          if (widget.video.title.isNotEmpty)
            Positioned(
              left: 18,
              right: 18,
              top: MediaQuery.sizeOf(context).height * 0.24,
              child: IgnorePointer(
                child: Text(
                  widget.video.title,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    height: 1.08,
                    shadows: [
                      Shadow(color: Colors.black, blurRadius: 10),
                      Shadow(color: Colors.black, blurRadius: 18),
                    ],
                  ),
                ),
              ),
            ),
          Positioned(
            right: 12,
            bottom: 88,
            child: Column(
              children: [
                const Icon(Icons.visibility_outlined, color: Colors.white, size: 26),
                const SizedBox(height: 4),
                Text(
                  _formatCount(widget.video.views),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    shadows: [Shadow(color: Colors.black87, blurRadius: 4)],
                  ),
                ),
                const SizedBox(height: 18),
                IconButton(
                  tooltip: 'Copy video link',
                  onPressed: _shareVideo,
                  icon: const Icon(Icons.share_rounded, color: Colors.white, size: 27),
                ),
                const Text(
                  'Share',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    shadows: [Shadow(color: Colors.black87, blurRadius: 4)],
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            left: 12,
            right: 76,
            bottom: 20,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundImage: widget.video.channelAvatar.isEmpty
                          ? null
                          : CachedNetworkImageProvider(
                              widget.video.channelAvatar,
                            ),
                      child: widget.video.channelAvatar.isEmpty
                          ? const Icon(Icons.person, size: 18)
                          : null,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        widget.video.channelName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  widget.video.description.isEmpty
                      ? widget.video.title
                      : widget.video.description,
                  style: const TextStyle(color: Colors.white),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          if (_ready && controller != null)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: VideoProgressIndicator(
                controller,
                allowScrubbing: false,
                colors: const VideoProgressColors(
                  playedColor: Colors.white,
                  bufferedColor: Colors.white38,
                  backgroundColor: Colors.white24,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _shareVideo() async {
    final uri = Uri.tryParse(widget.video.videoUrl);
    if (uri == null || uri.scheme != 'https' || !uri.hasAuthority) {
      await showAppErrorDialog(
        context,
        'This Short has no shareable video link.',
      );
      return;
    }
    try {
      await Clipboard.setData(ClipboardData(text: uri.toString()));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Video link copied to clipboard.')),
      );
    } catch (error) {
      if (!mounted) return;
      await showAppErrorDialog(context, 'Could not copy the video link: $error');
    }
  }
}

String _formatCount(int count) {
  if (count >= 1000000) return '${(count / 1000000).toStringAsFixed(1)}M';
  if (count >= 1000) return '${(count / 1000).toStringAsFixed(1)}K';
  return count.toString();
}
