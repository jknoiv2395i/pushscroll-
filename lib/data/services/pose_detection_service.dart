import 'dart:math';
import 'package:flutter/material.dart';

class PoseDetectionService {
  static const double _pushupThreshold = 0.3; // Distance threshold for pushup detection
  static const double _squatThreshold = 0.4; // Distance threshold for squat detection
  static const double _plankThreshold = 0.1; // Minimal movement for plank
  static const double _burpeeThreshold = 0.5; // Distance threshold for burpee
  static const double _jumpingJackThreshold = 0.3; // Distance threshold for jumping jacks

  // Simulated pose keypoints for demo purposes
  // In a real app, these would come from camera/ML Kit
  static Map<String, Point<double>> _generateSimulatedPose() {
    final random = Random();
    return {
      'nose': Point(random.nextDouble(), random.nextDouble()),
      'left_shoulder': Point(random.nextDouble(), random.nextDouble()),
      'right_shoulder': Point(random.nextDouble(), random.nextDouble()),
      'left_elbow': Point(random.nextDouble(), random.nextDouble()),
      'right_elbow': Point(random.nextDouble(), random.nextDouble()),
      'left_wrist': Point(random.nextDouble(), random.nextDouble()),
      'right_wrist': Point(random.nextDouble(), random.nextDouble()),
      'left_hip': Point(random.nextDouble(), random.nextDouble()),
      'right_hip': Point(random.nextDouble(), random.nextDouble()),
      'left_knee': Point(random.nextDouble(), random.nextDouble()),
      'right_knee': Point(random.nextDouble(), random.nextDouble()),
      'left_ankle': Point(random.nextDouble(), random.nextDouble()),
      'right_ankle': Point(random.nextDouble(), random.nextDouble()),
    };
  }

  static double _calculateDistance(Point<double> p1, Point<double> p2) {
    return sqrt(pow(p1.x - p2.x, 2) + pow(p1.y - p2.y, 2));
  }

  static double _calculateAngle(Point<double> p1, Point<double> p2, Point<double> p3) {
    final a = _calculateDistance(p2, p3);
    final b = _calculateDistance(p1, p3);
    final c = _calculateDistance(p1, p2);
    
    if (a == 0 || b == 0 || c == 0) return 0;
    
    final cosAngle = (a * a + b * b - c * c) / (2 * a * b);
    return acos(cosAngle.clamp(-1.0, 1.0)) * 180 / pi;
  }

  static ExerciseFormScore analyzeForm(String exerciseType, Map<String, Point<double>> pose) {
    switch (exerciseType.toLowerCase()) {
      case 'pushups':
        return _analyzePushupForm(pose);
      case 'squats':
        return _analyzeSquatForm(pose);
      case 'planks':
        return _analyzePlankForm(pose);
      case 'burpees':
        return _analyzeBurpeeForm(pose);
      case 'jumping_jacks':
        return _analyzeJumpingJackForm(pose);
      default:
        return ExerciseFormScore(
          score: 0.5,
          feedback: 'Exercise type not supported for form analysis',
          keyAngles: {},
        );
    }
  }

  static bool detectRep(String exerciseType, Map<String, Point<double>> currentPose, 
                       Map<String, Point<double>>? previousPose) {
    if (previousPose == null) return false;

    switch (exerciseType.toLowerCase()) {
      case 'pushups':
        return _detectPushupRep(currentPose, previousPose);
      case 'squats':
        return _detectSquatRep(currentPose, previousPose);
      case 'planks':
        return _detectPlankRep(currentPose, previousPose);
      case 'burpees':
        return _detectBurpeeRep(currentPose, previousPose);
      case 'jumping_jacks':
        return _detectJumpingJackRep(currentPose, previousPose);
      default:
        return false;
    }
  }

  static Map<String, Point<double>> generateSimulatedPose() {
    return _generateSimulatedPose();
  }

  // Pushup Analysis
  static ExerciseFormScore _analyzePushupForm(Map<String, Point<double>> pose) {
    final leftElbow = pose['left_elbow'];
    final leftShoulder = pose['left_shoulder'];
    final leftWrist = pose['left_wrist'];
    final rightElbow = pose['right_elbow'];
    final rightShoulder = pose['right_shoulder'];
    final rightWrist = pose['right_wrist'];

    if (leftElbow == null || leftShoulder == null || leftWrist == null ||
        rightElbow == null || rightShoulder == null || rightWrist == null) {
      return ExerciseFormScore(
        score: 0.0,
        feedback: 'Unable to detect key body points',
        keyAngles: {},
      );
    }

    final leftElbowAngle = _calculateAngle(leftShoulder, leftElbow, leftWrist);
    final rightElbowAngle = _calculateAngle(rightShoulder, rightElbow, rightWrist);
    
    double score = 0.5;
    String feedback = 'Good form!';

    // Check elbow angles (should be around 90-120 degrees for good form)
    if (leftElbowAngle < 60 || leftElbowAngle > 150) {
      score -= 0.2;
      feedback = 'Keep your elbows closer to your body';
    }

    if (rightElbowAngle < 60 || rightElbowAngle > 150) {
      score -= 0.2;
      feedback = 'Keep your elbows closer to your body';
    }

    return ExerciseFormScore(
      score: score.clamp(0.0, 1.0),
      feedback: feedback,
      keyAngles: {
        'left_elbow': leftElbowAngle,
        'right_elbow': rightElbowAngle,
      },
    );
  }

  static bool _detectPushupRep(Map<String, Point<double>> current, Map<String, Point<double>> previous) {
    final currentWrist = current['left_wrist'];
    final previousWrist = previous['left_wrist'];
    
    if (currentWrist == null || previousWrist == null) return false;
    
    final verticalDistance = (currentWrist.y - previousWrist.y).abs();
    return verticalDistance > _pushupThreshold;
  }

  // Squat Analysis
  static ExerciseFormScore _analyzeSquatForm(Map<String, Point<double>> pose) {
    final leftHip = pose['left_hip'];
    final leftKnee = pose['left_knee'];
    final leftAnkle = pose['left_ankle'];
    final rightHip = pose['right_hip'];
    final rightKnee = pose['right_knee'];
    final rightAnkle = pose['right_ankle'];

    if (leftHip == null || leftKnee == null || leftAnkle == null ||
        rightHip == null || rightKnee == null || rightAnkle == null) {
      return ExerciseFormScore(
        score: 0.0,
        feedback: 'Unable to detect key body points',
        keyAngles: {},
      );
    }

    final leftKneeAngle = _calculateAngle(leftHip, leftKnee, leftAnkle);
    final rightKneeAngle = _calculateAngle(rightHip, rightKnee, rightAnkle);
    
    double score = 0.5;
    String feedback = 'Good form!';

    // Check knee angles (should be around 90-120 degrees for good form)
    if (leftKneeAngle < 60 || leftKneeAngle > 150) {
      score -= 0.2;
      feedback = 'Keep your knees aligned with your toes';
    }

    if (rightKneeAngle < 60 || rightKneeAngle > 150) {
      score -= 0.2;
      feedback = 'Keep your knees aligned with your toes';
    }

    return ExerciseFormScore(
      score: score.clamp(0.0, 1.0),
      feedback: feedback,
      keyAngles: {
        'left_knee': leftKneeAngle,
        'right_knee': rightKneeAngle,
      },
    );
  }

  static bool _detectSquatRep(Map<String, Point<double>> current, Map<String, Point<double>> previous) {
    final currentHip = current['left_hip'];
    final previousHip = previous['left_hip'];
    
    if (currentHip == null || previousHip == null) return false;
    
    final verticalDistance = (currentHip.y - previousHip.y).abs();
    return verticalDistance > _squatThreshold;
  }

  // Plank Analysis
  static ExerciseFormScore _analyzePlankForm(Map<String, Point<double>> pose) {
    final leftShoulder = pose['left_shoulder'];
    final leftHip = pose['left_hip'];
    final leftAnkle = pose['left_ankle'];

    if (leftShoulder == null || leftHip == null || leftAnkle == null) {
      return ExerciseFormScore(
        score: 0.0,
        feedback: 'Unable to detect key body points',
        keyAngles: {},
      );
    }

    // Check if body is in straight line
    final shoulderHipDistance = _calculateDistance(leftShoulder, leftHip);
    final hipAnkleDistance = _calculateDistance(leftHip, leftAnkle);
    
    double score = 0.8; // Plank is generally easier to maintain
    String feedback = 'Hold steady!';

    return ExerciseFormScore(
      score: score,
      feedback: feedback,
      keyAngles: {
        'body_alignment': shoulderHipDistance / hipAnkleDistance,
      },
    );
  }

  static bool _detectPlankRep(Map<String, Point<double>> current, Map<String, Point<double>> previous) {
    // Plank doesn't have traditional reps, but we can detect micro-movements
    final currentHip = current['left_hip'];
    final previousHip = previous['left_hip'];
    
    if (currentHip == null || previousHip == null) return false;
    
    final movement = _calculateDistance(currentHip, previousHip);
    return movement > _plankThreshold;
  }

  // Burpee Analysis
  static ExerciseFormScore _analyzeBurpeeForm(Map<String, Point<double>> pose) {
    // Burpee is complex, simplified analysis
    return ExerciseFormScore(
      score: 0.6,
      feedback: 'Keep your movements controlled',
      keyAngles: {},
    );
  }

  static bool _detectBurpeeRep(Map<String, Point<double>> current, Map<String, Point<double>> previous) {
    final currentHip = current['left_hip'];
    final previousHip = previous['left_hip'];
    
    if (currentHip == null || previousHip == null) return false;
    
    final verticalDistance = (currentHip.y - previousHip.y).abs();
    return verticalDistance > _burpeeThreshold;
  }

  // Jumping Jack Analysis
  static ExerciseFormScore _analyzeJumpingJackForm(Map<String, Point<double>> pose) {
    final leftWrist = pose['left_wrist'];
    final rightWrist = pose['right_wrist'];
    final leftAnkle = pose['left_ankle'];
    final rightAnkle = pose['right_ankle'];

    if (leftWrist == null || rightWrist == null || leftAnkle == null || rightAnkle == null) {
      return ExerciseFormScore(
        score: 0.0,
        feedback: 'Unable to detect key body points',
        keyAngles: {},
      );
    }

    final armSpread = _calculateDistance(leftWrist, rightWrist);
    final legSpread = _calculateDistance(leftAnkle, rightAnkle);
    
    double score = 0.7;
    String feedback = 'Good rhythm!';

    return ExerciseFormScore(
      score: score,
      feedback: feedback,
      keyAngles: {
        'arm_spread': armSpread,
        'leg_spread': legSpread,
      },
    );
  }

  static bool _detectJumpingJackRep(Map<String, Point<double>> current, Map<String, Point<double>> previous) {
    final currentWrist = current['left_wrist'];
    final previousWrist = previous['left_wrist'];
    
    if (currentWrist == null || previousWrist == null) return false;
    
    final armMovement = _calculateDistance(currentWrist, previousWrist);
    return armMovement > _jumpingJackThreshold;
  }
}

class ExerciseFormScore {
  final double score;
  final String feedback;
  final Map<String, double> keyAngles;

  ExerciseFormScore({
    required this.score,
    required this.feedback,
    required this.keyAngles,
  });
}
