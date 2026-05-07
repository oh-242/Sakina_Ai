class EnvironmentalInfluenceResponse {
  final List<EnvironmentalInfluence> influences;
  final String generatedAt;

  EnvironmentalInfluenceResponse({required this.influences, required this.generatedAt});

  factory EnvironmentalInfluenceResponse.fromJson(Map<String, dynamic> json) =>
      EnvironmentalInfluenceResponse(
        influences: (json['influences'] as List)
            .map((i) => EnvironmentalInfluence.fromJson(i))
            .toList(),
        generatedAt: json['generatedAt'],
      );
}

class EnvironmentalInfluence {
  final String id;
  final String title;
  final String description;
  final String category;
  final String impact;
  final String trend;
  final String severity;

  EnvironmentalInfluence({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.impact,
    required this.trend,
    required this.severity,
  });

  factory EnvironmentalInfluence.fromJson(Map<String, dynamic> json) =>
      EnvironmentalInfluence(
        id: json['id'],
        title: json['title'],
        description: json['description'],
        category: json['category'],
        impact: json['impact'],
        trend: json['trend'],
        severity: json['severity'],
      );
}
