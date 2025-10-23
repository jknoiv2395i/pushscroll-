import 'package:flutter/material.dart';
import 'package:camera/camera.dart';

import '../../../core/theme/app_theme.dart';

class CameraPreviewWidget extends StatelessWidget {
  final CameraController? cameraController;

  const CameraPreviewWidget({
    super.key,
    required this.cameraController,
  });

  @override
  Widget build(BuildContext context) {
    if (cameraController == null || !cameraController!.value.isInitialized) {
      return Container(
        color: Colors.black,
        child: const Center(
          child: CircularProgressIndicator(
            color: AppTheme.primary,
          ),
        ),
      );
    }

    return SizedBox.expand(
      child: FittedBox(
        fit: BoxFit.cover,
        child: SizedBox(
          width: cameraController!.value.previewSize!.height,
          height: cameraController!.value.previewSize!.width,
          child: CameraPreview(cameraController!),
        ),
      ),
    );
  }
}
