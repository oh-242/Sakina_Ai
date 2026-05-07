class BurnoutRiskResponse {
  final String riskLevel;
  final double riskScore;
  final List<RiskFactor> factors;
  final String generatedAt;

  BurnoutRiskResponse({
    required this.riskLevel,
    required this.riskScore,
    required this.factors,
    required this.generatedAt,
  });

  factory BurnoutRiskResponse.fromJson(Map<String, dynamic> json) =>
      BurnoutRiskResponse(
        riskLevel: json['riskLevel'],
        riskScore: (json['riskScore'] as num).toDouble(),
        factors: (json['factors'] as List)
            .map((f) => RiskFactor.fromJson(f))
            .toList(),
        generatedAt: json['generatedAt'],
      );
}

class RiskFactor {
  final String name;
  final double contribution;
  final String severity;

  RiskFactor({required this.name, required this.contribution, required this.severity});

  factory RiskFactor.fromJson(Map<String, dynamic> json) => RiskFactor(
    name: json['name'],
    contribution: (json['contribution'] as num).toDouble(),
    severity: json['severity'],
  );
}
