package org.sakinaai.sakina_ai.ai.dto.response;

import java.time.LocalDateTime;
import java.util.List;

public record BurnoutRiskResponse(
    String riskLevel,
    double riskScore,
    List<RiskFactor> factors,
    LocalDateTime generatedAt
) {
    public record RiskFactor(
        String name,
        double contribution,
        String severity
    ) {}
}
