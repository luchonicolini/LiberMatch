import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';

/// Guided front-camera selfie capture with live oval framing and on-device
/// ML Kit face + basic liveness detection (blink or smile).
class SelfieVerificationCameraPage extends StatefulWidget {
  const SelfieVerificationCameraPage({super.key});

  @override
  State<SelfieVerificationCameraPage> createState() =>
      _SelfieVerificationCameraPageState();
}

class _SelfieVerificationCameraPageState
    extends State<SelfieVerificationCameraPage> {
  CameraController? _cameraController;
  CameraDescription? _cameraDescription;
  late final FaceDetector _faceDetector;

  bool _initializing = true;
  bool _processingFrame = false;
  bool _capturing = false;
  bool _livenessPassed = false;
  int _faceCount = 0;
  String? _error;

  @override
  void initState() {
    super.initState();
    _faceDetector = FaceDetector(
      options: FaceDetectorOptions(
        enableClassification: true,
        performanceMode: FaceDetectorMode.fast,
        minFaceSize: 0.25,
      ),
    );
    _initCamera();
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    _faceDetector.close();
    super.dispose();
  }

  Future<void> _initCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        if (mounted) {
          setState(() {
            _initializing = false;
            _error = 'No encontramos una cámara disponible en tu dispositivo.';
          });
        }
        return;
      }

      final frontCamera = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );

      final controller = CameraController(
        frontCamera,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: Platform.isAndroid
            ? ImageFormatGroup.nv21
            : ImageFormatGroup.bgra8888,
      );

      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }

      _cameraController = controller;
      _cameraDescription = frontCamera;
      await controller.startImageStream(_processCameraImage);

      if (mounted) {
        setState(() => _initializing = false);
      }
    } on CameraException catch (e) {
      if (mounted) {
        setState(() {
          _initializing = false;
          _error = e.code == 'CameraAccessDenied'
              ? 'Necesitamos permiso de cámara para verificar tu identidad.'
              : 'No pudimos iniciar la cámara. Revisá los permisos e intentá de nuevo.';
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _initializing = false;
          _error = 'No pudimos iniciar la cámara. Intentá de nuevo.';
        });
      }
    }
  }

  Future<void> _processCameraImage(CameraImage image) async {
    if (_processingFrame || _capturing || !mounted) return;
    final camera = _cameraDescription;
    final controller = _cameraController;
    if (camera == null || controller == null) return;

    _processingFrame = true;
    try {
      final inputImage = _toInputImage(image, camera, controller);
      if (inputImage == null) return;

      final faces = await _faceDetector.processImage(inputImage);
      if (!mounted) return;

      var liveness = _livenessPassed;
      if (faces.length == 1 && !liveness) {
        final face = faces.first;
        final leftEye = face.leftEyeOpenProbability;
        final rightEye = face.rightEyeOpenProbability;
        final smiling = face.smilingProbability;
        final blinked =
            leftEye != null &&
            rightEye != null &&
            leftEye < 0.35 &&
            rightEye < 0.35;
        final smiled = smiling != null && smiling > 0.65;
        if (blinked || smiled) {
          liveness = true;
          HapticFeedback.mediumImpact();
        }
      }

      if (faces.length != _faceCount || liveness != _livenessPassed) {
        setState(() {
          _faceCount = faces.length;
          _livenessPassed = liveness;
        });
      }
    } catch (_) {
      // Ignore transient frame conversion issues.
    } finally {
      _processingFrame = false;
    }
  }

  InputImage? _toInputImage(
    CameraImage image,
    CameraDescription camera,
    CameraController controller,
  ) {
    final sensorOrientation = camera.sensorOrientation;
    InputImageRotation? rotation;
    if (Platform.isIOS) {
      rotation = InputImageRotationValue.fromRawValue(sensorOrientation);
    } else if (Platform.isAndroid) {
      final deviceOrientation = controller.value.deviceOrientation;
      var rotationCompensation = switch (deviceOrientation) {
        DeviceOrientation.portraitUp => 0,
        DeviceOrientation.landscapeLeft => 90,
        DeviceOrientation.portraitDown => 180,
        DeviceOrientation.landscapeRight => 270,
      };
      if (camera.lensDirection == CameraLensDirection.front) {
        rotationCompensation = (sensorOrientation + rotationCompensation) % 360;
      } else {
        rotationCompensation =
            (sensorOrientation - rotationCompensation + 360) % 360;
      }
      rotation = InputImageRotationValue.fromRawValue(rotationCompensation);
    }
    if (rotation == null) return null;

    final format = InputImageFormatValue.fromRawValue(image.format.raw);
    if (format == null ||
        (Platform.isAndroid && format != InputImageFormat.nv21) ||
        (Platform.isIOS && format != InputImageFormat.bgra8888)) {
      return null;
    }
    if (image.planes.length != 1) return null;
    final plane = image.planes.first;

    return InputImage.fromBytes(
      bytes: plane.bytes,
      metadata: InputImageMetadata(
        size: Size(image.width.toDouble(), image.height.toDouble()),
        rotation: rotation,
        format: format,
        bytesPerRow: plane.bytesPerRow,
      ),
    );
  }

  Future<void> _captureSelfie() async {
    final controller = _cameraController;
    if (controller == null ||
        _capturing ||
        !_livenessPassed ||
        _faceCount != 1) {
      return;
    }

    setState(() => _capturing = true);
    try {
      if (controller.value.isStreamingImages) {
        await controller.stopImageStream();
      }
      final file = await controller.takePicture();
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      Navigator.of(context).pop<Uint8List>(bytes);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _capturing = false;
        _error = 'No pudimos capturar la selfie. Intentá de nuevo.';
      });
    }
  }

  String get _guidanceText {
    if (_faceCount == 0) return 'Centrá tu rostro dentro del óvalo';
    if (_faceCount > 1) return 'Asegurate de estar solo en el encuadre';
    if (!_livenessPassed) return 'Parpadeá o sonreí para confirmar';
    return '¡Perfecto! Tocá para sacar tu selfie';
  }

  Color get _ovalColor {
    if (_faceCount == 1 && _livenessPassed) return AppColors.lavender;
    if (_faceCount == 1) return AppColors.white;
    return AppColors.white.withValues(alpha: 0.45);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final canCapture = _faceCount == 1 && _livenessPassed && !_capturing;

    return Scaffold(
      backgroundColor: AppColors.ink,
      body: SafeArea(
        child: _initializing
            ? const Center(
                child: CircularProgressIndicator(color: AppColors.lavender),
              )
            : _error != null
            ? Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.videocam_off_outlined,
                      size: 48,
                      color: AppColors.white,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: AppColors.white,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    FilledButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.deepViolet,
                        foregroundColor: AppColors.white,
                      ),
                      child: const Text('Volver'),
                    ),
                  ],
                ),
              )
            : Stack(
                fit: StackFit.expand,
                children: [
                  if (_cameraController != null &&
                      _cameraController!.value.isInitialized)
                    Center(child: CameraPreview(_cameraController!)),
                  CustomPaint(
                    painter: _OvalOverlayPainter(borderColor: _ovalColor),
                  ),
                  Positioned(
                    top: AppSpacing.md,
                    left: AppSpacing.md,
                    right: AppSpacing.md,
                    child: Row(
                      children: [
                        IconButton(
                          tooltip: 'Cancelar',
                          onPressed: _capturing
                              ? null
                              : () => Navigator.of(context).pop(),
                          style: IconButton.styleFrom(
                            backgroundColor: AppColors.ink.withValues(
                              alpha: 0.55,
                            ),
                          ),
                          icon: const Icon(
                            Icons.close_rounded,
                            color: AppColors.white,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.ink.withValues(alpha: 0.72),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              _guidanceText,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: AppColors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    left: AppSpacing.lg,
                    right: AppSpacing.lg,
                    bottom: AppSpacing.xl,
                    child: FilledButton.icon(
                      onPressed: canCapture ? _captureSelfie : null,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.deepViolet,
                        disabledBackgroundColor: AppColors.white.withValues(
                          alpha: 0.16,
                        ),
                        foregroundColor: AppColors.white,
                        minimumSize: const Size.fromHeight(54),
                        shape: const StadiumBorder(),
                      ),
                      icon: _capturing
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.white,
                              ),
                            )
                          : const Icon(Icons.camera_alt_rounded),
                      label: Text(
                        _capturing ? 'Capturando...' : 'Sacar selfie',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: AppColors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _OvalOverlayPainter extends CustomPainter {
  const _OvalOverlayPainter({required this.borderColor});

  final Color borderColor;

  @override
  void paint(Canvas canvas, Size size) {
    final ovalRect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height * 0.44),
      width: size.width * 0.68,
      height: size.width * 0.88,
    );

    final backgroundPath = Path()
      ..addRect(Rect.fromLTWH(0, 0, size.width, size.height))
      ..addOval(ovalRect)
      ..fillType = PathFillType.evenOdd;

    canvas.drawPath(
      backgroundPath,
      Paint()..color = AppColors.ink.withValues(alpha: 0.62),
    );

    canvas.drawOval(
      ovalRect,
      Paint()
        ..color = borderColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
  }

  @override
  bool shouldRepaint(covariant _OvalOverlayPainter oldDelegate) =>
      oldDelegate.borderColor != borderColor;
}
