import 'dart:async';
import 'package:flutter/material.dart';
import '../models/auth_response.dart';
import '../models/metrics.dart';
import '../models/task_item.dart';
import '../models/burnout_risk.dart';
import '../models/conflict_zone.dart';
import '../models/environmental_influence.dart';
import '../models/recommendation.dart';
import 'api_client.dart';
import 'auth_service.dart';
import 'metrics_service.dart';
import 'task_service.dart';
import 'ai_service.dart';
import 'health_service.dart';
import 'screen_time_service.dart';
import 'commute_service.dart';
import 'mock_academic_data.dart';

enum AppLoadState { initializing, authenticated, unauthenticated }

class AppState extends ChangeNotifier {
  final ApiClient _api;
  late final AuthService _auth;
  late final MetricsService _metrics;
  late final TaskService _tasks;
  late final AIService _ai;

  final HealthService healthService = HealthService();
  final ScreenTimeService screenTimeService = ScreenTimeService();
  final CommuteService commuteService = CommuteService();
  final MockAcademicData mockAcademic = MockAcademicData();

  AppLoadState _loadState = AppLoadState.initializing;
  String? _errorMessage;
  bool _busy = false;

  AuthResponse? _user;
  MetricsResponse? _metricsData;
  List<TaskItem> _taskItems = [];
  BurnoutRiskResponse? _burnoutRisk;
  ConflictZoneResponse? _conflictZones;
  EnvironmentalInfluenceResponse? _environmentalInfluences;
  RecommendationResponse? _recommendations;

  AppState(this._api) {
    _auth = AuthService(_api);
    _metrics = MetricsService(_api);
    _tasks = TaskService(_api);
    _ai = AIService(_api);
  }

  AppLoadState get loadState => _loadState;
  String? get errorMessage => _errorMessage;
  bool get busy => _busy;
  bool get isAuthenticated => _loadState == AppLoadState.authenticated;

  bool get healthPermissionGranted => healthService.isAuthorized;
  bool get healthConnectInstalled => healthService.isHealthConnectInstalled;
  bool get screenTimePermissionGranted => screenTimeService.isPermissionGranted;
  bool get locationPermissionGranted => commuteService.isPermissionGranted;

  String get baseUrl => _api.baseUrl;
  Future<void> setBaseUrl(String url) => _api.setBaseUrl(url);

  AuthResponse? get user => _user;
  MetricsResponse? get metricsData => _metricsData;
  List<TaskItem> get taskItems => _taskItems;
  BurnoutRiskResponse? get burnoutRisk => _burnoutRisk;
  ConflictZoneResponse? get conflictZones => _conflictZones;
  EnvironmentalInfluenceResponse? get environmentalInfluences => _environmentalInfluences;
  RecommendationResponse? get recommendations => _recommendations;

  Future<void> initialize() async {
    _loadState = AppLoadState.initializing;
    _errorMessage = null;
    notifyListeners();

    try {
      final hasSession = await _api.hasValidSession();
      if (hasSession) {
        _user = await _auth.me();
        _loadState = AppLoadState.authenticated;
        notifyListeners();
        await loadAllData();
        await _checkPermissions();
        if (_metricsData != null) {
          await syncAllHealthData();
        } else {
          notifyListeners();
        }
      } else {
        _loadState = AppLoadState.unauthenticated;
        notifyListeners();
      }
    } catch (e) {
      _loadState = AppLoadState.unauthenticated;
      notifyListeners();
    }
  }

  Future<void> loadAllData() async {
    try {
      _metricsData = await _metrics.getMetrics();
      _taskItems = await _tasks.getTasks();

      if (_metricsData == null || _taskItems.isEmpty) {
        _seedMockData();
      }

      if (_metricsData != null) {
        _burnoutRisk = await _ai.getBurnoutRisk();
        _conflictZones = await _ai.getConflictZones();
        _environmentalInfluences = await _ai.getEnvironmentalInfluences();
        _recommendations = await _ai.getRecommendations();
      }
      notifyListeners();
    } catch (e) {
      notifyListeners();
    }
  }

  Future<void> _seedMockData() async {
    final mockTasks = mockAcademic.generateMockTasks();
    try {
      for (final task in mockTasks) {
        task.id = null;
        final created = await _tasks.addTask(task);
        _taskItems.add(created);
      }
    } catch (_) {
      _taskItems = mockTasks;
    }

    if (_metricsData == null) {
      try {
        final request = MetricsRequest(
          creditHours: mockAcademic.creditHours,
          gpa: mockAcademic.gpa,
          blackboardPerformance: mockAcademic.blackboardPerformance,
          absences: mockAcademic.absences,
          sleepDuration: 0,
          sleepQuality: 0,
          heartRateFluctuations: 0,
          physicalActivity: 0,
          screenTime: 0,
          negativePhoneUsage: 0,
          commuteHoursPerWeek: 0,
          employmentStatus: mockAcademic.employmentStatus,
          workHoursOutsideSchool: mockAcademic.workHoursOutsideSchool,
          stressResilience: mockAcademic.stressResilience,
        );
        _metricsData = await _metrics.updateMetrics(request);
      } catch (_) {}
    }
  }

  Future<String?> login(String username, String password) async {
    _busy = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _user = await _auth.login(username, password);
      _loadState = AppLoadState.authenticated;
      _errorMessage = null;
      _busy = false;
      notifyListeners();
      await loadAllData();
      return null;
    } catch (e) {
      _errorMessage = _extractErrorMessage(e);
      _busy = false;
      notifyListeners();
      return _errorMessage;
    }
  }

  Future<String?> register({
    required String name,
    required String username,
    required String email,
    required String password,
    required String birthdate,
    required String sex,
  }) async {
    _busy = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _auth.register(
        name: name,
        username: username,
        email: email,
        password: password,
        birthdate: birthdate,
        sex: sex,
      );
      _user = await _auth.login(username, password);
      _loadState = AppLoadState.authenticated;
      _errorMessage = null;
      _busy = false;
      notifyListeners();
      await loadAllData();
      return null;
    } catch (e) {
      _errorMessage = _extractErrorMessage(e);
      _busy = false;
      notifyListeners();
      return _errorMessage;
    }
  }

  Future<void> logout() async {
    try {
      await _auth.logout();
    } catch (_) {}
    _user = null;
    _metricsData = null;
    _taskItems = [];
    _burnoutRisk = null;
    _conflictZones = null;
    _environmentalInfluences = null;
    _recommendations = null;
    _loadState = AppLoadState.unauthenticated;
    _errorMessage = null;
    notifyListeners();
  }

  Future<String?> changePassword(String oldPassword, String newPassword) async {
    try {
      await _auth.changePassword(oldPassword, newPassword);
      return null;
    } catch (e) {
      return _extractErrorMessage(e);
    }
  }

  Future<void> refreshMetrics() async {
    _metricsData = await _metrics.getMetrics();
    notifyListeners();
  }

  Future<void> updateMetrics(MetricsRequest request) async {
    _metricsData = await _metrics.updateMetrics(request);
    notifyListeners();
  }

  Future<void> syncAllHealthData() async {
    final existing = _metricsData?.metrics;

    final healthData = await healthService.fetchHealthData().timeout(const Duration(seconds: 15), onTimeout: () => throw TimeoutException('Health data fetch timed out'));
    final screenData = await screenTimeService.fetchScreenTime().timeout(const Duration(seconds: 10), onTimeout: () => throw TimeoutException('Screen time fetch timed out'));
    final commuteData = await commuteService.getCommuteThisWeek().timeout(const Duration(seconds: 10), onTimeout: () => throw TimeoutException('Commute data fetch timed out'));

    final request = MetricsRequest(
      creditHours: existing?.creditHours ?? mockAcademic.creditHours,
      gpa: existing?.gpa ?? mockAcademic.gpa,
      blackboardPerformance: existing?.blackboardPerformance ?? mockAcademic.blackboardPerformance,
      absences: existing?.absences ?? mockAcademic.absences,
      sleepDuration: healthData.sleepDuration > 0 ? healthData.sleepDuration : (existing?.sleepDuration ?? 0),
      sleepQuality: healthData.sleepQuality > 0 ? healthData.sleepQuality : (existing?.sleepQuality ?? 0),
      heartRateFluctuations: healthData.heartRate > 0 ? healthData.heartRate : (existing?.heartRateFluctuations ?? 0),
      physicalActivity: healthData.physicalActivity > 0 ? healthData.physicalActivity : (existing?.physicalActivity ?? 0),
      screenTime: screenData.totalScreenTimeHours > 0 ? screenData.totalScreenTimeHours : (existing?.screenTime ?? 0),
      negativePhoneUsage: screenData.socialMediaHours > 0 ? screenData.socialMediaHours : (existing?.negativePhoneUsage ?? 0),
      commuteHoursPerWeek: commuteData.commuteHoursThisWeek > 0 ? commuteData.commuteHoursThisWeek : (existing?.commuteHoursPerWeek ?? 0),
      employmentStatus: existing?.employmentStatus ?? mockAcademic.employmentStatus,
      workHoursOutsideSchool: existing?.workHoursOutsideSchool ?? mockAcademic.workHoursOutsideSchool,
      stressResilience: existing?.stressResilience ?? mockAcademic.stressResilience,
    );

    _metricsData = await _metrics.updateMetrics(request);
    await refreshAIData();
    notifyListeners();
  }

  Future<void> syncAcademicData() async {
    final existing = _metricsData?.metrics;
    final request = MetricsRequest(
      creditHours: mockAcademic.creditHours,
      gpa: mockAcademic.gpa,
      blackboardPerformance: mockAcademic.blackboardPerformance,
      absences: mockAcademic.absences,
      sleepDuration: existing?.sleepDuration ?? 0,
      sleepQuality: existing?.sleepQuality ?? 0,
      heartRateFluctuations: existing?.heartRateFluctuations ?? 0,
      physicalActivity: existing?.physicalActivity ?? 0,
      screenTime: existing?.screenTime ?? 0,
      negativePhoneUsage: existing?.negativePhoneUsage ?? 0,
      commuteHoursPerWeek: existing?.commuteHoursPerWeek ?? 0,
      employmentStatus: mockAcademic.employmentStatus,
      workHoursOutsideSchool: mockAcademic.workHoursOutsideSchool,
      stressResilience: mockAcademic.stressResilience,
    );

    _metricsData = await _metrics.updateMetrics(request);
    await refreshAIData();
    notifyListeners();
  }

  Future<void> addTask(TaskItem task) async {
    final created = await _tasks.addTask(task);
    _taskItems.add(created);
    notifyListeners();
  }

  Future<void> updateTask(String taskId, TaskItem task) async {
    final updated = await _tasks.updateTask(taskId, task);
    final index = _taskItems.indexWhere((t) => t.id == taskId);
    if (index != -1) {
      _taskItems[index] = updated;
    }
    notifyListeners();
  }

  Future<void> deleteTask(String taskId) async {
    await _tasks.deleteTask(taskId);
    _taskItems.removeWhere((t) => t.id == taskId);
    notifyListeners();
  }

  Future<void> toggleTaskComplete(String taskId) async {
    final updated = await _tasks.toggleComplete(taskId);
    final index = _taskItems.indexWhere((t) => t.id == taskId);
    if (index != -1) {
      _taskItems[index] = updated;
    }
    notifyListeners();
  }

  Future<void> refreshAIData() async {
    final results = await Future.wait([
      _ai.getBurnoutRisk(),
      _ai.getConflictZones(),
      _ai.getEnvironmentalInfluences(),
      _ai.getRecommendations(),
    ]);
    _burnoutRisk = results[0] as BurnoutRiskResponse?;
    _conflictZones = results[1] as ConflictZoneResponse?;
    _environmentalInfluences = results[2] as EnvironmentalInfluenceResponse?;
    _recommendations = results[3] as RecommendationResponse?;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> _checkPermissions() async {
    await healthService.checkExistingPermissions();
    await screenTimeService.checkExistingPermission();
    await commuteService.hasPermission();
  }

  String _extractErrorMessage(dynamic e) {
    if (e is Exception) {
      final s = e.toString();
      if (s.contains('DioException')) {
        return 'Connection error. Please check your network.';
      }
      return s.replaceAll('Exception: ', '');
    }
    return 'An unexpected error occurred.';
  }
}
