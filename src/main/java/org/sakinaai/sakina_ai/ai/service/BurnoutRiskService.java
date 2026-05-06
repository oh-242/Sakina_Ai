package org.sakinaai.sakina_ai.ai.service;

import lombok.RequiredArgsConstructor;
import org.sakinaai.sakina_ai.ai.dto.response.BurnoutRiskResponse;
import org.sakinaai.sakina_ai.auth.model.UserDetailsImpl;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.List;

@Service
@RequiredArgsConstructor
public class BurnoutRiskService {

    private static final double MAX_SCORE = 100.0;
    private static final double IDEAL_SLEEP = 8.0;
    private static final double MAX_STRESS_RESILIENCE = 5.0;

    public BurnoutRiskResponse calculate(UserDetailsImpl userDetails) {
        UserDetailsImpl.MetricsDataHolder m = userDetails.getMetricsData();
        if (m == null) {
            return null;
        }

        List<BurnoutRiskResponse.RiskFactor> factors = new ArrayList<>();

        double sleepDebt = Math.max(0, IDEAL_SLEEP - m.getSleepDuration());
        double sleepScore = (sleepDebt / IDEAL_SLEEP) * 25.0;
        factors.add(new BurnoutRiskResponse.RiskFactor(
            "Sleep Debt", sleepScore, severity(sleepScore / 25.0)));

        double screenScore = (m.getScreenTime() / 24.0) * 15.0;
        factors.add(new BurnoutRiskResponse.RiskFactor(
            "Screen Time", screenScore, severity(screenScore / 15.0)));

        double workLoad = m.getWorkHoursOutsideSchool() + m.getCreditHours() * 1.5 + m.getCommuteHoursPerWeek() / 7.0;
        double workScore = Math.min(workLoad / 40.0, 1.0) * 15.0;
        factors.add(new BurnoutRiskResponse.RiskFactor(
            "Work/Academic Load", workScore, severity(workScore / 15.0)));

        double resilienceScore = ((MAX_STRESS_RESILIENCE - m.getStressResilience()) / MAX_STRESS_RESILIENCE) * 15.0;
        factors.add(new BurnoutRiskResponse.RiskFactor(
            "Low Stress Resilience", resilienceScore, severity(resilienceScore / 15.0)));

        double deadlineScore = 0;
        if (m.getTasks() != null) {
            LocalDateTime now = LocalDateTime.now();
            LocalDateTime threeDaysFromNow = now.plusDays(3);
            long urgentCount = m.getTasks().stream()
                .filter(t -> !t.completed() && t.deadline() != null && t.deadline().isBefore(threeDaysFromNow))
                .count();
            deadlineScore = Math.min(urgentCount * 5.0, 10.0);
        }
        factors.add(new BurnoutRiskResponse.RiskFactor(
            "Urgent Deadlines", deadlineScore, severity(deadlineScore / 10.0)));

        double heartScore = (m.getHeartRateFluctuations() / 120.0) * 10.0;
        factors.add(new BurnoutRiskResponse.RiskFactor(
            "Heart Rate Fluctuations", heartScore, severity(heartScore / 10.0)));

        double phoneScore = (m.getNegativePhoneUsage() / 24.0) * 10.0;
        factors.add(new BurnoutRiskResponse.RiskFactor(
            "Negative Phone Usage", phoneScore, severity(phoneScore / 10.0)));

        double totalScore = factors.stream().mapToDouble(BurnoutRiskResponse.RiskFactor::contribution).sum();
        totalScore = Math.min(totalScore, MAX_SCORE);
        totalScore = Math.round(totalScore * 10.0) / 10.0;

        String riskLevel;
        if (totalScore <= 25) {
            riskLevel = "LOW";
        } else if (totalScore <= 50) {
            riskLevel = "MODERATE";
        } else if (totalScore <= 75) {
            riskLevel = "HIGH";
        } else {
            riskLevel = "CRITICAL";
        }

        List<BurnoutRiskResponse.RiskFactor> sortedFactors = factors.stream()
            .sorted(Comparator.comparingDouble(BurnoutRiskResponse.RiskFactor::contribution).reversed())
            .toList();

        return new BurnoutRiskResponse(riskLevel, totalScore, sortedFactors, LocalDateTime.now());
    }

    private String severity(double normalized) {
        if (normalized <= 0.25) return "LOW";
        if (normalized <= 0.5) return "MODERATE";
        if (normalized <= 0.75) return "HIGH";
        return "CRITICAL";
    }
}
