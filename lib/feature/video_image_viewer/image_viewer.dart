import 'dart:io';
import 'package:flutter/material.dart';

import '../../config/navigation/navigator.dart';
import '../../core/const/color_const.dart';

class ImageViewerPage extends StatefulWidget {
  final String path;
  final bool isNetwork;

  const ImageViewerPage({
    super.key,
    required this.path,
    this.isNetwork = false,
  });

  @override
  State<ImageViewerPage> createState() => _ImageViewerPageState();
}

class _ImageViewerPageState extends State<ImageViewerPage> {
  final TransformationController _transformationController =
      TransformationController();
  TapDownDetails? _doubleTapDetails;

  @override
  void dispose() {
    _transformationController.dispose();
    super.dispose();
  }

  void _handleDoubleTap() {
    if (_transformationController.value != Matrix4.identity()) {
      // Zoom out
      _transformationController.value = Matrix4.identity();
    } else {
      // Zoom in on double tap location
      final position = _doubleTapDetails!.localPosition;
      _transformationController.value = Matrix4.identity()
        ..translate(-position.dx * 2, -position.dy * 2)
        ..scale(3.0); // zoom scale
    }
  }

  @override
  Widget build(BuildContext context) {
    final imageWidget = widget.isNetwork
        ? Image.network(widget.path, fit: BoxFit.contain)
        : Image.file(File(widget.path), fit: BoxFit.contain);

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        leading: IconButton(
          icon: const Icon(
            Icons.keyboard_backspace_rounded,
            color: ColorsConst.white,
          ),
          onPressed: () => Head.back(),
        ),
      ),
      body: GestureDetector(
        onDoubleTapDown: (details) => _doubleTapDetails = details,
        onDoubleTap: _handleDoubleTap,
        child: InteractiveViewer(
          transformationController: _transformationController,
          clipBehavior: Clip.none,
          panEnabled: true,
          scaleEnabled: true,
          minScale: 1.0,
          maxScale: 5.0,
          child: Center(child: imageWidget),
        ),
      ),
    );
  }
}
