import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:video_player/video_player.dart';
import 'package:video_editor/video_editor.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import '../../main.dart';

class VideoEditorScreen extends StatefulWidget {
  const VideoEditorScreen({super.key});

  @override
  State<VideoEditorScreen> createState() => _VideoEditorScreenState();
}

class _VideoEditorScreenState extends State<VideoEditorScreen> {
  VideoPlayerController? _controller;
  VideoEditorController? _editorController;
  bool _isInitialized = false;
  bool _isExporting = false;

  @override
  void initState() {
    super.initState();
    _initializeVideo();
  }

  Future<void> _initializeVideo() async {
    final videoPath = context.read<AppProvider>().selectedVideoPath;
    if (videoPath == null) return;

    try {
      _controller = VideoPlayerController.file(File(videoPath));
      await _controller!.initialize();

      _editorController = VideoEditorController.file(
        File(videoPath),
        minDuration: const Duration(seconds: 1),
        maxDuration: const Duration(minutes: 10),
      );

      await _editorController!.initialize();

      setState(() {
        _isInitialized = true;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading video: $e')),
        );
      }
    }
  }

  Future<void> _exportVideo() async {
    if (_editorController == null) return;

    setState(() {
      _isExporting = true;
    });

    try {
      final tempDir = await getTemporaryDirectory();
      final exportPath = path.join(
        tempDir.path,
        'edited_${DateTime.now().millisecondsSinceEpoch}.mp4',
      );

      await _editorController!.exportVideo(
        onProgress: (progress, _) {
          // You can show progress here
        },
        onCompleted: (_) {
          // Export completed
        },
      );

      final directory = await getApplicationDocumentsDirectory();
      final fileName = 'edited_${DateTime.now().millisecondsSinceEpoch}.mp4';
      final savedPath = path.join(directory.path, fileName);
      await File(exportPath).copy(savedPath);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Video saved to $savedPath')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error exporting video: $e')),
        );
      }
    } finally {
      setState(() {
        _isExporting = false;
      });
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    _editorController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Video Editor'),
        actions: [
          if (_isExporting)
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else
            IconButton(
              icon: const Icon(Icons.save),
              onPressed: _exportVideo,
              tooltip: 'Export',
            ),
        ],
      ),
      body: _isInitialized && _editorController != null
          ? Column(
              children: [
                Expanded(
                  flex: 3,
                  child: _buildVideoPlayer(),
                ),
                Expanded(
                  flex: 2,
                  child: _buildControls(),
                ),
              ],
            )
          : const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Loading video...'),
                ],
              ),
            ),
    );
  }

  Widget _buildVideoPlayer() {
    return Container(
      color: Colors.black,
      child: Center(
        child: _editorController != null
            ? VideoPlayer(_editorController!.video)
            : const CircularProgressIndicator(),
      ),
    );
  }

  Widget _buildControls() {
    if (_editorController == null) return const SizedBox();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(20),
        ),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Playback Speed',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildSpeedControls(),
          ],
        ),
      ),
    );
  }

  Widget _buildSpeedControls() {
    return Wrap(
      spacing: 8,
      children: [0.5, 1.0, 1.5, 2.0].map((speed) {
        return ChoiceChip(
          label: Text('${speed}x'),
          selected: _controller?.value.playbackSpeed == speed,
          onSelected: (selected) {
            if (selected) {
              _controller?.setPlaybackSpeed(speed);
            }
          },
        );
      }).toList(),
    );
  }
}
