import 'dart:async';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart';
import 'package:health/health.dart';

class HealthDataResult {
  final double sleepDuration;
  final double sleepQuality;
  final double heartRate;
  final double physicalActivity;

  HealthDataResult({
    required this.sleepDuration,
    required this.sleepQuality,
    required this.heartRate,
    required this.physicalActivity,
  });
}

class HealthService {
  final Health _health = Health();

  bool _authorized = false;
  bool _isAvailable = false;
  bool _isHealthConnectInstalled = false;

  final List<HealthDataType> _typesToRead = [
    HealthDataType.SLEEP_ASLEEP,
    HealthDataType.SLEEP_AWAKE,
    if (Platform.isIOS) HealthDataType.SLEEP_IN_BED,
    HealthDataType.HEART_RATE,
    HealthDataType.STEPS,
    HealthDataType.ACTIVE_ENERGY_BURNED,
    HealthDataType.BASAL_ENERGY_BURNED,
  ];

  Future<bool> requestPermissions() async {
    try {
      _isHealthConnectInstalled = await _health.isHealthConnectAvailable();
      _isAvailable = _isHealthConnectInstalled;
      if (!_isHealthConnectInstalled) {
        _authorized = false;
        return false;
      }
      final authorized = await _health.requestAuthorization(_typesToRead);
      _authorized = authorized;
      return authorized;
    } catch (e) {
      debugPrint('HealthService requestPermissions error: $e');
      _authorized = false;
      _isAvailable = false;
      _isHealthConnectInstalled = false;
      return false;
    }
  }

  Future<void> checkExistingPermissions() async {
    try {
      _isHealthConnectInstalled = await _health.isHealthConnectAvailable();
      _isAvailable = _isHealthConnectInstalled;
      if (_isHealthConnectInstalled) {
        final hasExistingPerms = await _health.hasPermissions(_typesToRead);
        _authorized = hasExistingPerms ?? false;
      } else {
        _authorized = false;
      }
    } catch (e) {
      debugPrint('HealthService checkExistingPermissions error: $e');
      _authorized = false;
      _isAvailable = false;
      _isHealthConnectInstalled = false;
    }
  }

  bool get isAvailable => _isAvailable;
  bool get isAuthorized => _authorized;
  bool get isHealthConnectInstalled => _isHealthConnectInstalled;

  Future<bool> hasPermissions() async {
    try {
      final perms = await _health.hasPermissions(_typesToRead);
      _authorized = perms ?? false;
      return _authorized;
    } catch (e) {
      debugPrint('HealthService hasPermissions error: $e');
      return _authorized;
    }
  }

  Future<HealthDataResult> fetchHealthData() async {
    if (!await hasPermissions()) {
      return HealthDataResult(
        sleepDuration: 0,
        sleepQuality: 0,
        heartRate: 0,
        physicalActivity: 0,
      );
    }

    final now = DateTime.now();
    final yesterday = now.subtract(const Duration(days: 1));
    final weekAgo = now.subtract(const Duration(days: 7));

    double sleepDuration = 0;
    double sleepQuality = 0;
    double heartRate = 0;
    double physicalActivity = 0;

    try {
      final sleepTypes = <HealthDataType>[
        HealthDataType.SLEEP_ASLEEP,
        if (Platform.isIOS) HealthDataType.SLEEP_IN_BED,
        HealthDataType.SLEEP_AWAKE,
      ];
      final sleepData = await _health.getHealthDataFromTypes(
        startTime: yesterday,
        endTime: now,
        types: sleepTypes,
      );

      double totalAsleepMinutes = 0;
      double totalInBedMinutes = 0;
      double totalAwakeMinutes = 0;

      for (final entry in sleepData) {
        final minutes = switch (entry.value) {
          NumericHealthValue(:final numericValue) => numericValue,
          _ => 0.0,
        };
        if (entry.type == HealthDataType.SLEEP_ASLEEP) {
          totalAsleepMinutes += minutes;
        } else if (entry.type == HealthDataType.SLEEP_IN_BED) {
          totalInBedMinutes += minutes;
        } else if (entry.type == HealthDataType.SLEEP_AWAKE) {
          totalAwakeMinutes += minutes;
        }
      }

      sleepDuration = totalAsleepMinutes / 60.0;
      if (totalInBedMinutes > 0) {
        sleepQuality = (totalAsleepMinutes / totalInBedMinutes) * 10.0;
      } else if (totalAsleepMinutes + totalAwakeMinutes > 0) {
        sleepQuality = (totalAsleepMinutes / (totalAsleepMinutes + totalAwakeMinutes)) * 10.0;
      }
    } catch (e) {
      debugPrint('HealthService fetchSleepData error: $e');
    }

    try {
      final heartRateData = await _health.getHealthDataFromTypes(
        startTime: yesterday,
        endTime: now,
        types: [HealthDataType.HEART_RATE],
      );

      if (heartRateData.isNotEmpty) {
        final values = heartRateData
            .map((e) => switch (e.value) {
                  NumericHealthValue(:final numericValue) => numericValue,
                  _ => 0.0,
                })
            .where((v) => v > 0)
            .toList();
        if (values.isNotEmpty) {
          heartRate = values.reduce((a, b) => a + b) / values.length;
        }
      }
    } catch (e) {
      debugPrint('HealthService fetchHeartRate error: $e');
    }

    try {
      final stepsData = await _health.getHealthDataFromTypes(
        startTime: weekAgo,
        endTime: now,
        types: [HealthDataType.STEPS],
      );

      double totalSteps = 0;
      for (final entry in stepsData) {
        totalSteps += switch (entry.value) {
          NumericHealthValue(:final numericValue) => numericValue,
          _ => 0.0,
        };
      }

      final avgDailySteps = totalSteps / 7;
      physicalActivity = (avgDailySteps / 10000.0).clamp(0.0, 1.0);
    } catch (e) {
      debugPrint('HealthService fetchStepsData error: $e');
    }

    return HealthDataResult(
      sleepDuration: sleepDuration,
      sleepQuality: sleepQuality.clamp(0, 10),
      heartRate: heartRate,
      physicalActivity: physicalActivity,
    );
  }
}
