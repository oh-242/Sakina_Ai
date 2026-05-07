package org.sakinaai.sakina_ai.ai.controller;

import lombok.RequiredArgsConstructor;
import org.sakinaai.sakina_ai.ai.dto.response.BurnoutRiskResponse;
import org.sakinaai.sakina_ai.ai.dto.response.ConflictZoneResponse;
import org.sakinaai.sakina_ai.ai.dto.response.EnvironmentalInfluenceResponse;
import org.sakinaai.sakina_ai.ai.dto.response.RecommendationResponse;
import org.sakinaai.sakina_ai.ai.service.BurnoutRiskService;
import org.sakinaai.sakina_ai.ai.service.ConflictZoneService;
import org.sakinaai.sakina_ai.ai.service.EnvironmentalInfluenceService;
import org.sakinaai.sakina_ai.ai.service.RecommendationService;
import org.sakinaai.sakina_ai.auth.model.UserDetailsImpl;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/ai")
@RequiredArgsConstructor
public class AIController {

    private final BurnoutRiskService burnoutRiskService;
    private final ConflictZoneService conflictZoneService;
    private final EnvironmentalInfluenceService environmentalInfluenceService;
    private final RecommendationService recommendationService;

    @GetMapping("/burnout-risk")
    public ResponseEntity<BurnoutRiskResponse> getBurnoutRisk(@AuthenticationPrincipal UserDetailsImpl userDetails) {
        BurnoutRiskResponse response = burnoutRiskService.calculate(userDetails);
        if (response == null) {
            return ResponseEntity.notFound().build();
        }
        return ResponseEntity.ok(response);
    }

    @GetMapping("/conflict-zones")
    public ResponseEntity<ConflictZoneResponse> getConflictZones(@AuthenticationPrincipal UserDetailsImpl userDetails) {
        ConflictZoneResponse response = conflictZoneService.analyze(userDetails);
        if (response == null) {
            return ResponseEntity.notFound().build();
        }
        return ResponseEntity.ok(response);
    }

    @GetMapping("/environmental-influences")
    public ResponseEntity<EnvironmentalInfluenceResponse> getEnvironmentalInfluences(@AuthenticationPrincipal UserDetailsImpl userDetails) {
        EnvironmentalInfluenceResponse response = environmentalInfluenceService.analyze(userDetails);
        if (response == null) {
            return ResponseEntity.notFound().build();
        }
        return ResponseEntity.ok(response);
    }

    @GetMapping("/recommendations")
    public ResponseEntity<RecommendationResponse> getRecommendations(@AuthenticationPrincipal UserDetailsImpl userDetails) {
        RecommendationResponse response = recommendationService.generate(userDetails);
        if (response == null) {
            return ResponseEntity.notFound().build();
        }
        return ResponseEntity.ok(response);
    }
}
