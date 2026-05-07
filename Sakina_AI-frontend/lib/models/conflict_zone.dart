class ConflictZoneResponse {
  final List<ApiConflictZone> zones;
  final String generatedAt;

  ConflictZoneResponse({required this.zones, required this.generatedAt});

  factory ConflictZoneResponse.fromJson(Map<String, dynamic> json) =>
      ConflictZoneResponse(
        zones: (json['zones'] as List)
            .map((z) => ApiConflictZone.fromJson(z))
            .toList(),
        generatedAt: json['generatedAt'],
      );
}

class ApiConflictZone {
  final String id;
  final String title;
  final String description;
  final String category;
  final String severity;
  final List<String> affectedMetrics;
  final List<String> involvedTasks;

  ApiConflictZone({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.severity,
    required this.affectedMetrics,
    required this.involvedTasks,
  });

  factory ApiConflictZone.fromJson(Map<String, dynamic> json) => ApiConflictZone(
    id: json['id'],
    title: json['title'],
    description: json['description'],
    category: json['category'],
    severity: json['severity'],
    affectedMetrics: List<String>.from(json['affectedMetrics']),
    involvedTasks: List<String>.from(json['involvedTasks']),
  );
}
