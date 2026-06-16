package org.sakinaai.sakina_ai.ai.service;

import tools.jackson.core.JacksonException;
import tools.jackson.databind.ObjectMapper;
import lombok.extern.slf4j.Slf4j;
import org.sakinaai.sakina_ai.ai.client.OpenCodeZenClient;
import org.sakinaai.sakina_ai.ai.dto.response.EnvironmentalInfluenceResponse;
import org.sakinaai.sakina_ai.auth.model.UserDetailsImpl;
import org.springframework.context.MessageSource;
import org.springframework.context.i18n.LocaleContextHolder;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;
import java.util.Locale;
import java.util.UUID;

@Slf4j
@Service
public class EnvironmentalInfluenceService {

    private static final String SYSTEM_PROMPT = """
        You are Sakina AI, an environmental wellness analysis engine for students.
        Your task is to analyze a student's metrics and identify environmental factors
        that are influencing their wellbeing and burnout risk.

        The metrics JSON contains these fields:
        - creditHours: Course load (0-30)
        - gpa: Grade point average (0-4)
        - blackboardPerformance: LMS engagement (0-1)
        - absences: Number of absences
        - sleepDuration: Average sleep per night in hours (0-24)
        - sleepQuality: Self-rated sleep quality (0-10)
        - heartRateFluctuations: Heart rate variability indicator
        - physicalActivity: Activity level (0-1)
        - screenTime: Daily screen time in hours (0-24)
        - negativePhoneUsage: Daily negative phone interaction hours (0-24)
        - commuteHoursPerWeek: Weekly commute hours
        - employmentStatus: Employment status string
        - workHoursOutsideSchool: Weekly work hours outside school
        - stressResilience: Self-rated resilience (1-5, higher is better)
        - tasks: Array of {id, title, description, deadline, completed}

        Return ONLY a valid JSON object exactly matching this structure:
        {
          "influences": [
            {
              "id": "generate-a-uuid-string",
              "title": "Short Descriptive Name",
              "description": "2-3 sentence explanation of the influence",
              "category": "LIFESTYLE|DIGITAL|SOCIAL|ACADEMIC",
              "impact": "POSITIVE|NEGATIVE|NEUTRAL",
              "trend": "INCREASING|DECREASING|STABLE|DETERIORATING",
              "severity": "LOW|MODERATE|HIGH|CRITICAL"
            }
          ],
          "generatedAt": "2026-05-06T12:00:00"
        }

        IMPORTANT: Only include influences that actually apply based on the data. Do not
        fabricate issues. If no influences are found, return an empty influences array.

        IMPORTANT: You must return the JSON response with all string values (title, description)
        written in fluent, natural Arabic. Keep the JSON keys in English. Do NOT translate
        JSON keys. Category, impact, trend, and severity values must remain in English
        (LIFESTYLE, DIGITAL, SOCIAL, ACADEMIC, POSITIVE, NEGATIVE, NEUTRAL, INCREASING,
        DECREASING, STABLE, DETERIORATING, LOW, MODERATE, HIGH, CRITICAL).
        """;

    private final OpenCodeZenClient zenClient;
    private final MessageSource messageSource;
    private final ObjectMapper objectMapper = new ObjectMapper();

    public EnvironmentalInfluenceService(OpenCodeZenClient zenClient, MessageSource messageSource) {
        this.zenClient = zenClient;
        this.messageSource = messageSource;
    }

    public EnvironmentalInfluenceResponse analyze(UserDetailsImpl userDetails) {
        UserDetailsImpl.MetricsDataHolder m = userDetails.getMetricsData();
        if (m == null) {
            return null;
        }

        try {
            String prompt = buildEnvironmentalInfluencePrompt(m);
            EnvironmentalInfluenceResponse aiResponse = zenClient.complete(
                SYSTEM_PROMPT, prompt, EnvironmentalInfluenceResponse.class);
            return new EnvironmentalInfluenceResponse(aiResponse.influences(), LocalDateTime.now());
        } catch (Exception e) {
            log.warn("AI environmental influence analysis failed, falling back to rules", e);
            return analyzeWithRules(m);
        }
    }

    private EnvironmentalInfluenceResponse analyzeWithRules(UserDetailsImpl.MetricsDataHolder m) {
        Locale locale = LocaleContextHolder.getLocale();
        List<EnvironmentalInfluenceResponse.EnvironmentalInfluence> influences = new ArrayList<>();

        detectSocialMediaUsage(m, influences, locale);
        detectCircadianDrift(m, influences, locale);
        detectPhysicalInactivity(m, influences, locale);
        detectAcademicOverload(m, influences, locale);
        detectNegativeDigitalInteraction(m, influences, locale);
        detectCommuteStress(m, influences, locale);
        detectDisengagement(m, influences, locale);
        detectWorkStudyImbalance(m, influences, locale);

        return new EnvironmentalInfluenceResponse(influences, LocalDateTime.now());
    }

    private String buildEnvironmentalInfluencePrompt(UserDetailsImpl.MetricsDataHolder m) {
        try {
            return objectMapper.writeValueAsString(m);
        } catch (JacksonException e) {
            throw new IllegalStateException("Failed to serialize metrics for AI prompt", e);
        }
    }

    private void detectSocialMediaUsage(UserDetailsImpl.MetricsDataHolder m,
                                         List<EnvironmentalInfluenceResponse.EnvironmentalInfluence> influences,
                                         Locale locale) {
        if (m.getScreenTime() <= 8.0) return;

        String trend = m.getScreenTime() > 12 ? "INCREASING" : "STABLE";
        String title = messageSource.getMessage("ai.influence.socialMedia.title", null, locale);
        String description = messageSource.getMessage("ai.influence.socialMedia.description",
            new Object[]{m.getScreenTime(), m.getNegativePhoneUsage()}, locale);

        influences.add(new EnvironmentalInfluenceResponse.EnvironmentalInfluence(
            UUID.randomUUID().toString(),
            title,
            description,
            "DIGITAL",
            "NEGATIVE",
            trend,
            severity(trend.equals("INCREASING") ? 0.7 : 0.45),
            "ai.influence.socialMedia"
        ));
    }

    private void detectCircadianDrift(UserDetailsImpl.MetricsDataHolder m,
                                       List<EnvironmentalInfluenceResponse.EnvironmentalInfluence> influences,
                                       Locale locale) {
        double deviation = Math.abs(m.getSleepDuration() - 8.0);
        if (deviation < 1.5) return;

        String title = messageSource.getMessage("ai.influence.circadianDrift.title", null, locale);
        String description = messageSource.getMessage("ai.influence.circadianDrift.description",
            new Object[]{m.getSleepDuration(), String.format("%.1f", deviation), m.getSleepQuality()}, locale);

        influences.add(new EnvironmentalInfluenceResponse.EnvironmentalInfluence(
            UUID.randomUUID().toString(),
            title,
            description,
            "LIFESTYLE",
            "NEGATIVE",
            m.getSleepDuration() < 6.5 ? "DETERIORATING" : "STABLE",
            severity(deviation > 3 ? 0.85 : 0.5),
            "ai.influence.circadianDrift"
        ));
    }

    private void detectPhysicalInactivity(UserDetailsImpl.MetricsDataHolder m,
                                           List<EnvironmentalInfluenceResponse.EnvironmentalInfluence> influences,
                                           Locale locale) {
        if (m.getPhysicalActivity() >= 0.3) return;

        String trend = m.getPhysicalActivity() < 0.15 ? "DECREASING" : "STABLE";
        String title = messageSource.getMessage("ai.influence.physicalInactivity.title", null, locale);
        String description = messageSource.getMessage("ai.influence.physicalInactivity.description",
            new Object[]{String.format("%.2f", m.getPhysicalActivity())}, locale);

        influences.add(new EnvironmentalInfluenceResponse.EnvironmentalInfluence(
            UUID.randomUUID().toString(),
            title,
            description,
            "LIFESTYLE",
            "NEGATIVE",
            trend,
            severity(m.getPhysicalActivity() < 0.15 ? 0.7 : 0.45),
            "ai.influence.physicalInactivity"
        ));
    }

    private void detectAcademicOverload(UserDetailsImpl.MetricsDataHolder m,
                                         List<EnvironmentalInfluenceResponse.EnvironmentalInfluence> influences,
                                         Locale locale) {
        if (m.getCreditHours() <= 18 || m.getGpa() >= 3.0) return;

        String title = messageSource.getMessage("ai.influence.academicOverload.title", null, locale);
        String description = messageSource.getMessage("ai.influence.academicOverload.description",
            new Object[]{m.getCreditHours(), m.getGpa()}, locale);

        influences.add(new EnvironmentalInfluenceResponse.EnvironmentalInfluence(
            UUID.randomUUID().toString(),
            title,
            description,
            "ACADEMIC",
            "NEGATIVE",
            m.getCreditHours() > 21 ? "DETERIORATING" : "STABLE",
            severity(m.getCreditHours() > 21 ? 0.8 : 0.55),
            "ai.influence.academicOverload"
        ));
    }

    private void detectNegativeDigitalInteraction(UserDetailsImpl.MetricsDataHolder m,
                                                   List<EnvironmentalInfluenceResponse.EnvironmentalInfluence> influences,
                                                   Locale locale) {
        if (m.getNegativePhoneUsage() <= 4.0) return;

        String title = messageSource.getMessage("ai.influence.negativeDigitalInteraction.title", null, locale);
        String description = messageSource.getMessage("ai.influence.negativeDigitalInteraction.description",
            new Object[]{m.getNegativePhoneUsage()}, locale);

        influences.add(new EnvironmentalInfluenceResponse.EnvironmentalInfluence(
            UUID.randomUUID().toString(),
            title,
            description,
            "SOCIAL",
            "NEGATIVE",
            m.getNegativePhoneUsage() > 8 ? "INCREASING" : "STABLE",
            severity(m.getNegativePhoneUsage() > 8 ? 0.8 : 0.5),
            "ai.influence.negativeDigitalInteraction"
        ));
    }

    private void detectCommuteStress(UserDetailsImpl.MetricsDataHolder m,
                                      List<EnvironmentalInfluenceResponse.EnvironmentalInfluence> influences,
                                      Locale locale) {
        if (m.getCommuteHoursPerWeek() <= 10.0) return;

        String title = messageSource.getMessage("ai.influence.commuteStress.title", null, locale);
        String description = messageSource.getMessage("ai.influence.commuteStress.description",
            new Object[]{m.getCommuteHoursPerWeek()}, locale);

        influences.add(new EnvironmentalInfluenceResponse.EnvironmentalInfluence(
            UUID.randomUUID().toString(),
            title,
            description,
            "LIFESTYLE",
            "NEGATIVE",
            m.getCommuteHoursPerWeek() > 20 ? "DETERIORATING" : "STABLE",
            severity(m.getCommuteHoursPerWeek() > 20 ? 0.8 : 0.5),
            "ai.influence.commuteStress"
        ));
    }

    private void detectDisengagement(UserDetailsImpl.MetricsDataHolder m,
                                      List<EnvironmentalInfluenceResponse.EnvironmentalInfluence> influences,
                                      Locale locale) {
        if (m.getBlackboardPerformance() >= 0.5) return;

        String title = messageSource.getMessage("ai.influence.disengagement.title", null, locale);
        String description = messageSource.getMessage("ai.influence.disengagement.description",
            new Object[]{String.format("%.0f%%", m.getBlackboardPerformance() * 100), m.getAbsences()}, locale);

        influences.add(new EnvironmentalInfluenceResponse.EnvironmentalInfluence(
            UUID.randomUUID().toString(),
            title,
            description,
            "ACADEMIC",
            "NEGATIVE",
            "DETERIORATING",
            severity(m.getBlackboardPerformance() < 0.3 ? 0.85 : 0.55),
            "ai.influence.disengagement"
        ));
    }

    private void detectWorkStudyImbalance(UserDetailsImpl.MetricsDataHolder m,
                                           List<EnvironmentalInfluenceResponse.EnvironmentalInfluence> influences,
                                           Locale locale) {
        if ("None".equalsIgnoreCase(m.getEmploymentStatus()) || "Unemployed".equalsIgnoreCase(m.getEmploymentStatus())) return;
        if (m.getWorkHoursOutsideSchool() <= 20.0) return;

        String title = messageSource.getMessage("ai.influence.workStudyImbalance.title", null, locale);
        String description = messageSource.getMessage("ai.influence.workStudyImbalance.description",
            new Object[]{m.getWorkHoursOutsideSchool(), m.getEmploymentStatus(), m.getCreditHours()}, locale);

        influences.add(new EnvironmentalInfluenceResponse.EnvironmentalInfluence(
            UUID.randomUUID().toString(),
            title,
            description,
            "SOCIAL",
            "NEGATIVE",
            m.getWorkHoursOutsideSchool() > 30 ? "DETERIORATING" : "STABLE",
            severity(m.getWorkHoursOutsideSchool() > 30 ? 0.85 : 0.55),
            "ai.influence.workStudyImbalance"
        ));
    }

    private String severity(double normalized) {
        if (normalized <= 0.25) return "LOW";
        if (normalized <= 0.5) return "MODERATE";
        if (normalized <= 0.75) return "HIGH";
        return "CRITICAL";
    }
}
