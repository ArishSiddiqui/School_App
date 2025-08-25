import 'dart:io';
import 'package:flutter/material.dart';
import 'package:chewie/chewie.dart';
import 'package:video_player/video_player.dart';

import '../../core/const/color_const.dart';
import '../../core/custom/custom.dart';

class VideoPlayerPage extends StatefulWidget {
  final String path;
  final bool isNetwork;
  const VideoPlayerPage({
    super.key,
    required this.path,
    this.isNetwork = false,
  });

  @override
  State<VideoPlayerPage> createState() => _VideoPlayerPageState();
}

class _VideoPlayerPageState extends State<VideoPlayerPage> {
  VideoPlayerController? _videoPlayerController;
  ChewieController? _chewieController;

  final ChewieProgressColors colorData = ChewieProgressColors(
    handleColor: ColorsConst.primary,
    playedColor: ColorsConst.primary,
  );

  @override
  void initState() {
    super.initState();
    _initializePlayer();
  }

  Future<void> _initializePlayer() async {
    if (widget.isNetwork) {
      _videoPlayerController = VideoPlayerController.networkUrl(
        Uri.parse(widget.path),
      );
    } else {
      _videoPlayerController = VideoPlayerController.file(File(widget.path));
    }

    await _videoPlayerController!.initialize();

    _chewieController = ChewieController(
      videoPlayerController: _videoPlayerController!,
      autoPlay: false,
      looping: false,
      allowFullScreen: true,
      allowMuting: true,
      aspectRatio: _videoPlayerController!.value.aspectRatio,
      materialProgressColors: colorData,
      cupertinoProgressColors: colorData,
    );

    setState(() {});
  }

  @override
  void dispose() {
    _videoPlayerController?.dispose();
    _chewieController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(showBackButton: true),
      body: SafeArea(
        child:
            _chewieController != null &&
                _chewieController!.videoPlayerController.value.isInitialized
            ? Center(child: Chewie(controller: _chewieController!))
            : const CustomLoader(),
      ),
    );
  }
}
