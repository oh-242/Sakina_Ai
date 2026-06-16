package org.sakinaai.sakina_ai.ai.service;

import org.sakinaai.sakina_ai.ai.dto.response.BurnoutRiskResponse;
import org.sakinaai.sakina_ai.auth.model.UserDetailsImpl;
import org.springframework.context.MessageSource;
import org.springframework.context.i18n.LocaleContextHolder;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.List;
import java.util.Locale;

@Service
public class BurnoutRiskService {

    private static final double MAX_SCORE = 100.0;
    private final MessageSource messageSource;

    public BurnoutRiskService(MessageSource messageSource) {
        this.messageSource = messageSource;
    }

    public BurnoutRiskResponse calculate(UserDetailsImpl userDetails) {
        UserDetailsImpl.MetricsDataHolder m = userDetails.getMetricsData();
        if (m == null) {
            return null;
        }

        Locale locale = LocaleContextHolder.getLocale();
        List<BurnoutRiskResponse.RiskFactor> factors = new ArrayList<>();

        double sleepDebt = 1.0 - normalize(m.getSleepDuration(), 4.0, 9.0);
        double sleepScore = sleepDebt * 30.0;
        factors.add(new BurnoutRiskResponse.RiskFactor(
            messageSource.getMessage("burnout.factor.sleepDebt", null, locale),
            sleepScore, getSeverity(sleepScore)));

        double screenTime = normalize(m.getScreenTime(), 2.0, 12.0);
        double screenScore = screenTime * 5.0;
        factors.add(new BurnoutRiskResponse.RiskFactor(
            messageSource.getMessage("burnout.factor.screenTime", null, locale),
            screenScore, getSeverity(screenScore)));

        double workLoad = normalize(m.getCreditHours() + m.getWorkHoursOutsideSchool(), 0.0, 50.0);
        double workScore = workLoad * 20.0;
        factors.add(new BurnoutRiskResponse.RiskFactor(
            messageSource.getMessage("burnout.factor.workLoad", null, locale),
            workScore, getSeverity(workScore)));

        double resilience = 1.0 - normalize(m.getStressResilience(), 1.0, 5.0);
        double resilienceScore = resilience * 15.0;
        factors.add(new BurnoutRiskResponse.RiskFactor(
            messageSource.getMessage("burnout.factor.lowResilience", null, locale),
            resilienceScore, getSeverity(resilienceScore)));

        double absences = normalize(m.getAbsences(), 0.0, 10.0);
        double absencesScore = absences * 10.0;
        factors.add(new BurnoutRiskResponse.RiskFactor(
            messageSource.getMessage("burnout.factor.absences", null, locale),
            absencesScore, getSeverity(absencesScore)));

        double heartRate = normalize(m.getHeartRateFluctuations(), 40.0, 120.0);
        double heartScore = heartRate * 15.0;
        factors.add(new BurnoutRiskResponse.RiskFactor(
            messageSource.getMessage("burnout.factor.heartRate", null, locale),
            heartScore, getSeverity(heartScore)));

        double negativeUsage = normalize(m.getNegativePhoneUsage(), 0.0, 8.0);
        double phoneScore = negativeUsage * 5.0;
        factors.add(new BurnoutRiskResponse.RiskFactor(
            messageSource.getMessage("burnout.factor.negativePhone", null, locale),
            phoneScore, getSeverity(phoneScore)));

        double urgentTaskCount = 0;
        if (m.getTasks() != null) {
            LocalDateTime now = LocalDateTime.now();
            LocalDateTime threeDaysFromNow = now.plusDays(3);
            urgentTaskCount = m.getTasks().stream()
                .filter(t -> !t.completed() && t.deadline() != null && t.deadline().isBefore(threeDaysFromNow))
                .count();
        }
        double taskPressure = Math.min(1.0, urgentTaskCount / 5.0);
        double deadlineScore = taskPressure * 10.0;
        factors.add(new BurnoutRiskResponse.RiskFactor(
            messageSource.getMessage("burnout.factor.urgentDeadlines", null, locale),
            deadlineScore, getSeverity(deadlineScore)));

        double totalScore = factors.stream().mapToDouble(BurnoutRiskResponse.RiskFactor::contribution).sum();
        totalScore = Math.max(0, Math.min(MAX_SCORE, totalScore));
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

    private static double normalize(double value, double minVal, double maxVal) {
        value = Math.max(minVal, Math.min(value, maxVal));
        return (value - minVal) / (maxVal - minVal);
    }

    private static String getSeverity(double value) {
        if (value < 5) return "LOW";
        if (value < 15) return "MODERATE";
        if (value < 25) return "HIGH";
        return "CRITICAL";
    }
}
