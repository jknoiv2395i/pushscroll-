import 'dart:async';
import 'dart:math';
import 'package:camera/camera.dart';
import 'package:google_ml_kit/google_ml_kit.dart';
import 'package:flutter/material.dart';

import '../models/exercise_session.dart';
import '../../core/constants/app_constants.dart';

class ExerciseDetectionService {
  CameraController? _cameraController;
  PoseDetector? _poseDetector;
  StreamSubscription<Pose>? _poseSubscription;
  
  // Exercise state tracking
  bool _isDetecting = false;
  ExerciseType _currentExerciseType = ExerciseType.pushups;
  List<RepData> _currentReps = [];
  int _currentRepCount = 0;
  double _currentFormScore = 0.0;
  
  // Callbacks
  Function(int repCount, double formScore, String feedback)? onRepDetected;
  Function(String error)? onError;
  Function()? onExerciseCompleted;
  
  // Exercise-specific tracking
  double _lastElbowAngle = 0.0;
  bool _isInDownPosition = false;
  bool _isInUpPosition = true;
  DateTime? _lastRepTime;
  
  bool get isDetecting => _isDetecting;
  int get currentRepCount => _currentRepCount;
  double get currentFormScore => _currentFormScore;
  List<RepData> get currentReps => _currentReps;
  CameraController? get cameraController => _cameraController;

  Future<void> initializeCamera() async {
    try {
      final cameras = await availableCameras();
      final frontCamera = cameras.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );

      _cameraController = CameraController(
        frontCamera,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.yuv420,
      );

      await _cameraController!.initialize();
      
      // Initialize pose detector
      _poseDetector = GoogleMlKit.vision.poseDetector();
      
    } catch (e) {
      onError?.call('Failed to initialize camera: $e');
    }
  }

  Future<void> startExerciseDetection(ExerciseType exerciseType) async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      await initializeCamera();
    }

    if (_cameraController == null) {
      onError?.call('Camera not available');
      return;
    }

    try {
      _currentExerciseType = exerciseType;
      _isDetecting = true;
      _currentReps.clear();
      _currentRepCount = 0;
      _currentFormScore = 0.0;
      _isInDownPosition = false;
      _isInUpPosition = true;
      _lastRepTime = null;

      // Start camera preview
      await _cameraController!.startImageStream(_processCameraImage);
      
    } catch (e) {
      _isDetecting = false;
      onError?.call('Failed to start exercise detection: $e');
    }
  }

  Future<void> stopExerciseDetection() async {
    try {
      _isDetecting = false;
      await _cameraController?.stopImageStream();
      await _poseSubscription?.cancel();
    } catch (e) {
      onError?.call('Failed to stop exercise detection: $e');
    }
  }

  Future<void> _processCameraImage(CameraImage image) async {
    if (!_isDetecting || _poseDetector == null) return;

    try {
      final inputImage = _inputImageFromCameraImage(image);
      if (inputImage == null) return;

      final poses = await _poseDetector!.processImage(inputImage);
      
      if (poses.isNotEmpty) {
        final pose = poses.first;
        _analyzePose(pose);
      }
    } catch (e) {
      onError?.call('Error processing camera image: $e');
    }
  }

  InputImage? _inputImageFromCameraImage(CameraImage image) {
    try {
      final camera = _cameraController!.description;
      final imageRotation = InputImageRotationValue.fromRawValue(
        camera.sensorOrientation,
      );
      
      if (imageRotation == null) return null;

      final format = InputImageFormatValue.fromRawValue(image.format.raw);
      if (format == null) return null;

      final plane = image.planes.first;
      final bytes = plane.bytes;
      final size = Size(image.width.toDouble(), image.height.toDouble());

      return InputImage.fromBytes(
        bytes: bytes,
        metadata: InputImageMetadata(
          size: size,
          rotation: imageRotation,
          format: format,
          bytesPerRow: plane.rowsPerRow,
        ),
      );
    } catch (e) {
      return null;
    }
  }

  void _analyzePose(Pose pose) {
    switch (_currentExerciseType) {
      case ExerciseType.pushups:
        _analyzePushups(pose);
        break;
      case ExerciseType.squats:
        _analyzeSquats(pose);
        break;
    }
  }

  void _analyzePushups(Pose pose) {
    final leftElbow = pose.landmarks[PoseLandmarkType.leftElbow];
    final rightElbow = pose.landmarks[PoseLandmarkType.rightElbow];
    final leftShoulder = pose.landmarks[PoseLandmarkType.leftShoulder];
    final rightShoulder = pose.landmarks[PoseLandmarkType.rightShoulder];
    final leftWrist = pose.landmarks[PoseLandmarkType.leftWrist];
    final rightWrist = pose.landmarks[PoseLandmarkType.rightWrist];

    if (leftElbow == null || rightElbow == null || 
        leftShoulder == null || rightShoulder == null ||
        leftWrist == null || rightWrist == null) {
      return;
    }

    // Calculate elbow angles
    final leftElbowAngle = _calculateAngle(
      leftShoulder.position,
      leftElbow.position,
      leftWrist.position,
    );
    
    final rightElbowAngle = _calculateAngle(
      rightShoulder.position,
      rightElbow.position,
      rightWrist.position,
    );

    final avgElbowAngle = (leftElbowAngle + rightElbowAngle) / 2;
    _lastElbowAngle = avgElbowAngle;

    // Determine position and form
    final formScore = _calculatePushupFormScore(pose);
    final feedback = _getPushupFeedback(avgElbowAngle, formScore);
    
    // Check for rep completion
    if (_isInUpPosition && avgElbowAngle < AppConstants.minElbowAngle) {
      _isInDownPosition = true;
      _isInUpPosition = false;
    } else if (_isInDownPosition && avgElbowAngle > AppConstants.maxElbowAngle) {
      _isInUpPosition = true;
      _isInDownPosition = false;
      _completeRep(formScore, feedback, {
        'left_elbow_angle': leftElbowAngle,
        'right_elbow_angle': rightElbowAngle,
        'avg_elbow_angle': avgElbowAngle,
      });
    }

    // Update current form score
    _currentFormScore = formScore;
  }

  void _analyzeSquats(Pose pose) {
    final leftHip = pose.landmarks[PoseLandmarkType.leftHip];
    final rightHip = pose.landmarks[PoseLandmarkType.rightHip];
    final leftKnee = pose.landmarks[PoseLandmarkType.leftKnee];
    final rightKnee = pose.landmarks[PoseLandmarkType.rightKnee];
    final leftAnkle = pose.landmarks[PoseLandmarkType.leftAnkle];
    final rightAnkle = pose.landmarks[PoseLandmarkType.rightAnkle];

    if (leftHip == null || rightHip == null || 
        leftKnee == null || rightKnee == null ||
        leftAnkle == null || rightAnkle == null) {
      return;
    }

    // Calculate knee angles
    final leftKneeAngle = _calculateAngle(
      leftHip.position,
      leftKnee.position,
      leftAnkle.position,
    );
    
    final rightKneeAngle = _calculateAngle(
      rightHip.position,
      rightKnee.position,
      rightAnkle.position,
    );

    final avgKneeAngle = (leftKneeAngle + rightKneeAngle) / 2;

    // Determine position and form
    final formScore = _calculateSquatFormScore(pose);
    final feedback = _getSquatFeedback(avgKneeAngle, formScore);
    
    // Check for rep completion
    if (_isInUpPosition && avgKneeAngle < AppConstants.minKneeAngle) {
      _isInDownPosition = true;
      _isInUpPosition = false;
    } else if (_isInDownPosition && avgKneeAngle > AppConstants.maxKneeAngle) {
      _isInUpPosition = true;
      _isInDownPosition = false;
      _completeRep(formScore, feedback, {
        'left_knee_angle': leftKneeAngle,
        'right_knee_angle': rightKneeAngle,
        'avg_knee_angle': avgKneeAngle,
      });
    }

    // Update current form score
    _currentFormScore = formScore;
  }

  double _calculateAngle(Point a, Point b, Point c) {
    final ab = Point(b.x - a.x, b.y - a.y);
    final cb = Point(b.x - c.x, b.y - c.y);
    
    final dot = ab.x * cb.x + ab.y * cb.y;
    final magAB = sqrt(ab.x * ab.x + ab.y * ab.y);
    final magCB = sqrt(cb.x * cb.x + cb.y * cb.y);
    
    final angle = acos(dot / (magAB * magCB));
    return angle * 180 / pi;
  }

  double _calculatePushupFormScore(Pose pose) {
    double score = 1.0;
    
    // Check body alignment
    final leftShoulder = pose.landmarks[PoseLandmarkType.leftShoulder];
    final rightShoulder = pose.landmarks[PoseLandmarkType.rightShoulder];
    final leftHip = pose.landmarks[PoseLandmarkType.leftHip];
    final rightHip = pose.landmarks[PoseLandmarkType.rightHip];
    
    if (leftShoulder != null && rightShoulder != null && 
        leftHip != null && rightHip != null) {
      // Check if body is straight
      final shoulderMidY = (leftShoulder.position.y + rightShoulder.position.y) / 2;
      final hipMidY = (leftHip.position.y + rightHip.position.y) / 2;
      final bodyAlignment = (shoulderMidY - hipMidY).abs();
      
      if (bodyAlignment > 0.1) {
        score -= 0.2; // Deduct for poor body alignment
      }
    }
    
    return max(0.0, min(1.0, score));
  }

  double _calculateSquatFormScore(Pose pose) {
    double score = 1.0;
    
    // Check back alignment
    final leftShoulder = pose.landmarks[PoseLandmarkType.leftShoulder];
    final rightShoulder = pose.landmarks[PoseLandmarkType.rightShoulder];
    final leftHip = pose.landmarks[PoseLandmarkType.leftHip];
    final rightHip = pose.landmarks[PoseLandmarkType.rightHip];
    
    if (leftShoulder != null && rightShoulder != null && 
        leftHip != null && rightHip != null) {
      // Check if back is upright
      final shoulderMidX = (leftShoulder.position.x + rightShoulder.position.x) / 2;
      final hipMidX = (leftHip.position.x + rightHip.position.x) / 2;
      final backAlignment = (shoulderMidX - hipMidX).abs();
      
      if (backAlignment > 0.15) {
        score -= 0.3; // Deduct for leaning forward/backward
      }
    }
    
    return max(0.0, min(1.0, score));
  }

  String _getPushupFeedback(double elbowAngle, double formScore) {
    if (formScore < 0.7) {
      return "Keep your body straight!";
    } else if (elbowAngle < AppConstants.minElbowAngle) {
      return "Go deeper!";
    } else if (elbowAngle > AppConstants.maxElbowAngle) {
      return "Perfect form!";
    } else {
      return "Good form!";
    }
  }

  String _getSquatFeedback(double kneeAngle, double formScore) {
    if (formScore < 0.7) {
      return "Keep your back straight!";
    } else if (kneeAngle < AppConstants.minKneeAngle) {
      return "Go deeper!";
    } else if (kneeAngle > AppConstants.maxKneeAngle) {
      return "Perfect form!";
    } else {
      return "Good form!";
    }
  }

  void _completeRep(double formScore, String feedback, Map<String, double> keyAngles) {
    _currentRepCount++;
    
    final repData = RepData(
      repNumber: _currentRepCount,
      timestamp: DateTime.now(),
      formScore: formScore,
      keyAngles: keyAngles,
      feedback: feedback,
    );
    
    _currentReps.add(repData);
    
    // Calculate average form score
    final totalScore = _currentReps.fold(0.0, (sum, rep) => sum + rep.formScore);
    _currentFormScore = totalScore / _currentReps.length;
    
    onRepDetected?.call(_currentRepCount, _currentFormScore, feedback);
  }

  Future<void> dispose() async {
    await stopExerciseDetection();
    await _cameraController?.dispose();
    await _poseDetector?.close();
  }
}
