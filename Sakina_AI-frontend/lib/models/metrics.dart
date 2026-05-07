import 'task_item.dart';

class MetricsRequest {
  final int creditHours;
  final double gpa;
  final double blackboardPerformance;
  final int absences;
  final double sleepDuration;
  final double sleepQuality;
  final double heartRateFluctuations;
  final double physicalActivity;
  final double screenTime;
  final double negativePhoneUsage;
  final double commuteHoursPerWeek;
  final String employmentStatus;
  final double workHoursOutsideSchool;
  final int stressResilience;
  final List<TaskItem>? tasks;

  MetricsRequest({
    required this.creditHours,
    required this.gpa,
    required this.blackboardPerformance,
    required this.absences,
    required this.sleepDuration,
    required this.sleepQuality,
    required this.heartRateFluctuations,
    required this.physicalActivity,
    required this.screenTime,
    required this.negativePhoneUsage,
    required this.commuteHoursPerWeek,
    required this.employmentStatus,
    required this.workHoursOutsideSchool,
    required this.stressResilience,
    this.tasks,
  });

  Map<String, dynamic> toJson() => {
    'creditHours': creditHours,
    'gpa': gpa,
    'blackboardPerformance': blackboardPerformance,
    'absences': absences,
    'sleepDuration': sleepDuration,
    'sleepQuality': sleepQuality,
    'heartRateFluctuations': heartRateFluctuations,
    'physicalActivity': physicalActivity,
    'screenTime': screenTime,
    'negativePhoneUsage': negativePhoneUsage,
    'commuteHoursPerWeek': commuteHoursPerWeek,
    'employmentStatus': employmentStatus,
    'workHoursOutsideSchool': workHoursOutsideSchool,
    'stressResilience': stressResilience,
    'tasks': tasks?.map((t) => t.toJson()).toList(),
  };

  MetricsRequest copyWith({
    int? creditHours,
    double? gpa,
    double? blackboardPerformance,
    int? absences,
    double? sleepDuration,
    double? sleepQuality,
    double? heartRateFluctuations,
    double? physicalActivity,
    double? screenTime,
    double? negativePhoneUsage,
    double? commuteHoursPerWeek,
    String? employmentStatus,
    double? workHoursOutsideSchool,
    int? stressResilience,
    List<TaskItem>? tasks,
  }) {
    return MetricsRequest(
      creditHours: creditHours ?? this.creditHours,
      gpa: gpa ?? this.gpa,
      blackboardPerformance: blackboardPerformance ?? this.blackboardPerformance,
      absences: absences ?? this.absences,
      sleepDuration: sleepDuration ?? this.sleepDuration,
      sleepQuality: sleepQuality ?? this.sleepQuality,
      heartRateFluctuations: heartRateFluctuations ?? this.heartRateFluctuations,
      physicalActivity: physicalActivity ?? this.physicalActivity,
      screenTime: screenTime ?? this.screenTime,
      negativePhoneUsage: negativePhoneUsage ?? this.negativePhoneUsage,
      commuteHoursPerWeek: commuteHoursPerWeek ?? this.commuteHoursPerWeek,
      employmentStatus: employmentStatus ?? this.employmentStatus,
      workHoursOutsideSchool: workHoursOutsideSchool ?? this.workHoursOutsideSchool,
      stressResilience: stressResilience ?? this.stressResilience,
      tasks: tasks ?? this.tasks,
    );
  }
}

class MetricsResponse {
  final MetricsData metrics;
  final String? lastUpdated;

  MetricsResponse({required this.metrics, this.lastUpdated});

  factory MetricsResponse.fromJson(Map<String, dynamic> json) => MetricsResponse(
    metrics: MetricsData.fromJson(json['metrics']),
    lastUpdated: json['lastUpdated'],
  );
}

class MetricsData {
  final int creditHours;
  final double gpa;
  final double blackboardPerformance;
  final int absences;
  final double sleepDuration;
  final double sleepQuality;
  final double heartRateFluctuations;
  final double physicalActivity;
  final double screenTime;
  final double negativePhoneUsage;
  final double commuteHoursPerWeek;
  final String employmentStatus;
  final double workHoursOutsideSchool;
  final int stressResilience;
  final List<TaskItem> tasks;

  MetricsData({
    required this.creditHours,
    required this.gpa,
    required this.blackboardPerformance,
    required this.absences,
    required this.sleepDuration,
    required this.sleepQuality,
    required this.heartRateFluctuations,
    required this.physicalActivity,
    required this.screenTime,
    required this.negativePhoneUsage,
    required this.commuteHoursPerWeek,
    required this.employmentStatus,
    required this.workHoursOutsideSchool,
    required this.stressResilience,
    required this.tasks,
  });

  factory MetricsData.fromJson(Map<String, dynamic> json) => MetricsData(
    creditHours: json['creditHours'],
    gpa: (json['gpa'] as num).toDouble(),
    blackboardPerformance: (json['blackboardPerformance'] as num).toDouble(),
    absences: json['absences'],
    sleepDuration: (json['sleepDuration'] as num).toDouble(),
    sleepQuality: (json['sleepQuality'] as num).toDouble(),
    heartRateFluctuations: (json['heartRateFluctuations'] as num).toDouble(),
    physicalActivity: (json['physicalActivity'] as num).toDouble(),
    screenTime: (json['screenTime'] as num).toDouble(),
    negativePhoneUsage: (json['negativePhoneUsage'] as num).toDouble(),
    commuteHoursPerWeek: (json['commuteHoursPerWeek'] as num).toDouble(),
    employmentStatus: json['employmentStatus'],
    workHoursOutsideSchool: (json['workHoursOutsideSchool'] as num).toDouble(),
    stressResilience: json['stressResilience'],
    tasks: (json['tasks'] as List?)?.map((t) => TaskItem.fromJson(t)).toList() ?? [],
  );

  MetricsRequest toRequest() => MetricsRequest(
    creditHours: creditHours,
    gpa: gpa,
    blackboardPerformance: blackboardPerformance,
    absences: absences,
    sleepDuration: sleepDuration,
    sleepQuality: sleepQuality,
    heartRateFluctuations: heartRateFluctuations,
    physicalActivity: physicalActivity,
    screenTime: screenTime,
    negativePhoneUsage: negativePhoneUsage,
    commuteHoursPerWeek: commuteHoursPerWeek,
    employmentStatus: employmentStatus,
    workHoursOutsideSchool: workHoursOutsideSchool,
    stressResilience: stressResilience,
    tasks: tasks,
  );
}
