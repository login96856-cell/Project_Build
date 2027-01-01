// dart, flutter, lib/screens/create_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';
import '../../../../data/datasources/remote/api_service.dart';
import '../../../../shared/widgets/skeletons.dart';

class UploadScreen extends StatefulWidget {
  final File videoFile;
  final bool isShort;
  const UploadScreen({super.key, required this.videoFile, required this.isShort});
  @override
  State<UploadScreen> createState() => _UploadScreenState();
}

class _UploadScreenState extends State<UploadScreen> {
  final _title = TextEditingController();
  final _desc = TextEditingController();
  VideoPlayerController? _previewController;
  File? _thumbnail;
  bool _uploading = false;
  bool _previewLoading = true;
  String? _previewError;
  String? _error;

  @override
  void initState() {
    super.initState();
    _initializePreview();
  }

  Future<void> _initializePreview() async {
    final controller = VideoPlayerController.file(widget.videoFile);
    _previewController = controller;
    try {
      await controller.initialize();
      await controller.setLooping(true);
      if (mounted && controller == _previewController) {
        setState(() => _previewLoading = false);
      }
    } catch (error) {
      if (!mounted || controller != _previewController) return;
      await controller.dispose();
      setState(() {
        _previewController = null;
        _previewLoading = false;
        _previewError = error.toString();
      });
    }
  }

  Future<void> _submit() async {
    if (_title.text.trim().isEmpty) {
      setState(() => _error = 'Add a title before publishing.');
      return;
    }
    setState(() { _uploading = true; _error = null; });
    try {
      await ApiService.uploadVideo(
        videoFile: widget.videoFile,
        title: _title.text.trim(),
        description: _desc.text.trim(),
        isShort: widget.isShort,
        thumbnail: _thumbnail,
      );
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  Future<void> _pickThumbnail() async {
    try {
      final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
      if (picked != null && mounted) {
        setState(() => _thumbnail = File(picked.path));
      }
    } catch (error) {
      if (mounted) setState(() => _error = 'Could not select thumbnail: $error');
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _desc.dispose();
    final controller = _previewController;
    _previewController = null;
    controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.isShort ? 'Upload short' : 'Upload video')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _videoPreview(),
          const SizedBox(height: 18),
          TextField(
            controller: _title,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(labelText: 'Title'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _desc,
            maxLines: 4,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(labelText: 'Description'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _uploading ? null : _pickThumbnail,
            icon: const Icon(Icons.image_outlined),
            label: Text(_thumbnail == null ? 'Choose custom thumbnail' : 'Change thumbnail'),
          ),
          if (_thumbnail != null) ...[
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.file(
                _thumbnail!,
                height: 150,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
          ],
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ],
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _uploading ? null : _submit,
              child: _uploading
                  ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Publish'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _videoPreview() {
    if (_previewLoading) {
      return const AspectRatio(
        aspectRatio: 16 / 9,
        child: SkeletonShimmer(
          child: SkeletonBox(height: double.infinity, radius: 14),
        ),
      );
    }

    final controller = _previewController;
    if (_previewError != null || controller == null) {
      return AspectRatio(
        aspectRatio: 16 / 9,
        child: ColoredBox(
          color: Colors.black,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Could not preview this video.',
                  style: TextStyle(color: Colors.white),
                ),
                if (_previewError != null)
                  Text(
                    _previewError!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                TextButton(
                  onPressed: () {
                    setState(() {
                      _previewLoading = true;
                      _previewError = null;
                    });
                    _initializePreview();
                  },
                  child: const Text('Retry preview'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: AspectRatio(
        aspectRatio: controller.value.aspectRatio,
        child: Stack(
          alignment: Alignment.center,
          children: [
            VideoPlayer(controller),
            ValueListenableBuilder<VideoPlayerValue>(
              valueListenable: controller,
              builder: (context, value, _) => IconButton.filledTonal(
                onPressed: () => value.isPlaying
                    ? controller.pause()
                    : controller.play(),
                icon: Icon(value.isPlaying ? Icons.pause : Icons.play_arrow),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
