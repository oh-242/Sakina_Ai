package org.sakinaai.sakina_ai.metrics.controller;

import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.sakinaai.sakina_ai.auth.model.UserDetailsImpl;
import org.sakinaai.sakina_ai.metrics.dto.request.MetricsRequest;
import org.sakinaai.sakina_ai.metrics.dto.response.MetricsResponse;
import org.sakinaai.sakina_ai.metrics.service.UserMetricsService;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/metrics")
@RequiredArgsConstructor
public class MetricsController {

    private final UserMetricsService userMetricsService;

    @GetMapping
    public ResponseEntity<MetricsResponse> getMetrics(@AuthenticationPrincipal UserDetailsImpl userDetails) {
        return userMetricsService.getMetrics(userDetails)
            .map(ResponseEntity::ok)
            .orElse(ResponseEntity.notFound().build());
    }

    @PutMapping
    public ResponseEntity<MetricsResponse> updateMetrics(
            @Valid @RequestBody MetricsRequest request,
            @AuthenticationPrincipal UserDetailsImpl userDetails) {
        if (userDetails.getRawPassword() == null) {
            return ResponseEntity.status(401).build();
        }
        MetricsResponse response = userMetricsService.updateMetrics(request, userDetails, userDetails.getRawPassword());
        return ResponseEntity.ok(response);
    }
}
