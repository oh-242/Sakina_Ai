class RecommendationResponse {
  final List<Recommendation> recommendations;
  final List<String> basedOnConflicts;
  final List<String> basedOnInfluences;
  final String generatedAt;

  RecommendationResponse({
    required this.recommendations,
    required this.basedOnConflicts,
    required this.basedOnInfluences,
    required this.generatedAt,
  });

  factory RecommendationResponse.fromJson(Map<String, dynamic> json) =>
      RecommendationResponse(
        recommendations: (json['recommendations'] as List)
            .map((r) => Recommendation.fromJson(r))
            .toList(),
        basedOnConflicts: List<String>.from(json['basedOnConflicts']),
        basedOnInfluences: List<String>.from(json['basedOnInfluences']),
        generatedAt: json['generatedAt'],
      );
}

class Recommendation {
  final String id;
  final String title;
  final String description;
  final String category;
  final String priority;
  final String actionableInsight;

  Recommendation({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.priority,
    required this.actionableInsight,
  });

  factory Recommendation.fromJson(Map<String, dynamic> json) => Recommendation(
    id: json['id'],
    title: json['title'],
    description: json['description'],
    category: json['category'],
    priority: json['priority'],
    actionableInsight: json['actionableInsight'],
  );
}
