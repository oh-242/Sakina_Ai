package org.sakinaai.sakina_ai.ai.service;

import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.datatype.jsr310.JavaTimeModule;
import lombok.extern.slf4j.Slf4j;
import org.sakinaai.sakina_ai.ai.client.OpenCodeZenClient;
import org.sakinaai.sakina_ai.ai.dto.response.EnvironmentalInfluenceResponse;
import org.sakinaai.sakina_ai.auth.model.UserDetailsImpl;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;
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
        """;

    private final OpenCodeZenClient zenClient;
    private final ObjectMapper objectMapper = new ObjectMapper().registerModule(new JavaTimeModule());

    public EnvironmentalInfluenceService(OpenCodeZenClient zenClient) {
        this.zenClient = zenClient;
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
        List<EnvironmentalInfluenceResponse.EnvironmentalInfluence> influences = new ArrayList<>();

        detectSocialMediaUsage(m, influences);
        detectCircadianDrift(m, influences);
        detectPhysicalInactivity(m, influences);
        detectAcademicOverload(m, influences);
        detectNegativeDigitalInteraction(m, influences);
        detectCommuteStress(m, influences);
        detectDisengagement(m, influences);
        detectWorkStudyImbalance(m, influences);

        return new EnvironmentalInfluenceResponse(influences, LocalDateTime.now());
    }

    private String buildEnvironmentalInfluencePrompt(UserDetailsImpl.MetricsDataHolder m) {
        try {
            return objectMapper.writeValueAsString(m);
        } catch (JsonProcessingException e) {
            throw new IllegalStateException("Failed to serialize metrics for AI prompt", e);
        }
    }

    private void detectSocialMediaUsage(UserDetailsImpl.MetricsDataHolder m,
                                         List<EnvironmentalInfluenceResponse.EnvironmentalInfluence> influences) {
        if (m.getScreenTime() <= 8.0) return;

        String trend = m.getScreenTime() > 12 ? "INCREASING" : "STABLE";
        influences.add(new EnvironmentalInfluenceResponse.EnvironmentalInfluence(
            UUID.randomUUID().toString(),
            "Rising Social Media Usage",
            "Screen time is at " + m.getScreenTime() + " hours/day, with " + m.getNegativePhoneUsage() +
                " hours identified as negative usage. Extended screen exposure, especially before bedtime, " +
                "disrupts melatonin production and contributes to circadian rhythm disruption.",
            "DIGITAL",
            "NEGATIVE",
            trend,
            severity(trend.equals("INCREASING") ? 0.7 : 0.45)
        ));
    }

    private void detectCircadianDrift(UserDetailsImpl.MetricsDataHolder m,
                                       List<EnvironmentalInfluenceResponse.EnvironmentalInfluence> influences) {
        double deviation = Math.abs(m.getSleepDuration() - 8.0);
        if (deviation < 1.5) return;

        influences.add(new EnvironmentalInfluenceResponse.EnvironmentalInfluence(
            UUID.randomUUID().toString(),
            "Circadian Drift",
            "Sleep duration is " + m.getSleepDuration() + " hours, deviating " + String.format("%.1f", deviation) +
                " hours from the recommended 7-9 hours. Combined with a sleep quality score of " +
                m.getSleepQuality() + "/10, this indicates your circadian rhythm is drifting from its natural cycle.",
            "LIFESTYLE",
            "NEGATIVE",
            m.getSleepDuration() < 6.5 ? "DETERIORATING" : "STABLE",
            severity(deviation > 3 ? 0.85 : 0.5)
        ));
    }

    private void detectPhysicalInactivity(UserDetailsImpl.MetricsDataHolder m,
                                           List<EnvironmentalInfluenceResponse.EnvironmentalInfluence> influences) {
        if (m.getPhysicalActivity() >= 0.3) return;

        String trend = m.getPhysicalActivity() < 0.15 ? "DECREASING" : "STABLE";
        influences.add(new EnvironmentalInfluenceResponse.EnvironmentalInfluence(
            UUID.randomUUID().toString(),
            "Physical Inactivity",
            "Physical activity level is at " + String.format("%.2f", m.getPhysicalActivity()) +
                ", significantly below the recommended threshold. Regular physical activity is crucial for " +
                "stress regulation, cognitive function, and maintaining healthy sleep patterns.",
            "LIFESTYLE",
            "NEGATIVE",
            trend,
            severity(m.getPhysicalActivity() < 0.15 ? 0.7 : 0.45)
        ));
    }

    private void detectAcademicOverload(UserDetailsImpl.MetricsDataHolder m,
                                         List<EnvironmentalInfluenceResponse.EnvironmentalInfluence> influences) {
        if (m.getCreditHours() <= 18 || m.getGpa() >= 3.0) return;

        influences.add(new EnvironmentalInfluenceResponse.EnvironmentalInfluence(
            UUID.randomUUID().toString(),
            "Academic Overload",
            "You are carrying " + m.getCreditHours() + " credit hours with a GPA of " + m.getGpa() +
                ". This heavy course load combined with underperformance signals that the academic environment " +
                "is exceeding your current capacity.",
            "ACADEMIC",
            "NEGATIVE",
            m.getCreditHours() > 21 ? "DETERIORATING" : "STABLE",
            severity(m.getCreditHours() > 21 ? 0.8 : 0.55)
        ));
    }

    private void detectNegativeDigitalInteraction(UserDetailsImpl.MetricsDataHolder m,
                                                   List<EnvironmentalInfluenceResponse.EnvironmentalInfluence> influences) {
        if (m.getNegativePhoneUsage() <= 4.0) return;

        influences.add(new EnvironmentalInfluenceResponse.EnvironmentalInfluence(
            UUID.randomUUID().toString(),
            "Negative Digital Interaction Pattern",
            "You are spending " + m.getNegativePhoneUsage() + " hours/day on negative phone interactions. " +
                "This pattern is associated with increased anxiety, social comparison, and reduced self-esteem.",
            "SOCIAL",
            "NEGATIVE",
            m.getNegativePhoneUsage() > 8 ? "INCREASING" : "STABLE",
            severity(m.getNegativePhoneUsage() > 8 ? 0.8 : 0.5)
        ));
    }

    private void detectCommuteStress(UserDetailsImpl.MetricsDataHolder m,
                                      List<EnvironmentalInfluenceResponse.EnvironmentalInfluence> influences) {
        if (m.getCommuteHoursPerWeek() <= 10.0) return;

        influences.add(new EnvironmentalInfluenceResponse.EnvironmentalInfluence(
            UUID.randomUUID().toString(),
            "Commute Stress",
            "You spend " + m.getCommuteHoursPerWeek() + " hours per week commuting. Long commutes are linked " +
                "to elevated cortisol levels, reduced leisure time, and lower overall life satisfaction.",
            "LIFESTYLE",
            "NEGATIVE",
            m.getCommuteHoursPerWeek() > 20 ? "DETERIORATING" : "STABLE",
            severity(m.getCommuteHoursPerWeek() > 20 ? 0.8 : 0.5)
        ));
    }

    private void detectDisengagement(UserDetailsImpl.MetricsDataHolder m,
                                      List<EnvironmentalInfluenceResponse.EnvironmentalInfluence> influences) {
        if (m.getBlackboardPerformance() >= 0.5) return;

        influences.add(new EnvironmentalInfluenceResponse.EnvironmentalInfluence(
            UUID.randomUUID().toString(),
            "Academic Disengagement",
            "Blackboard engagement is at " + String.format("%.0f%%", m.getBlackboardPerformance() * 100) +
                " with " + m.getAbsences() + " recorded absences. This disengagement pattern often precedes " +
                "significant academic decline and may indicate underlying motivation or mental health challenges.",
            "ACADEMIC",
            "NEGATIVE",
            "DETERIORATING",
            severity(m.getBlackboardPerformance() < 0.3 ? 0.85 : 0.55)
        ));
    }

    private void detectWorkStudyImbalance(UserDetailsImpl.MetricsDataHolder m,
                                           List<EnvironmentalInfluenceResponse.EnvironmentalInfluence> influences) {
        if ("None".equalsIgnoreCase(m.getEmploymentStatus()) || "Unemployed".equalsIgnoreCase(m.getEmploymentStatus())) return;
        if (m.getWorkHoursOutsideSchool() <= 20.0) return;

        influences.add(new EnvironmentalInfluenceResponse.EnvironmentalInfluence(
            UUID.randomUUID().toString(),
            "Work-Study Imbalance",
            "You are working " + m.getWorkHoursOutsideSchool() + " hours/week as a " + m.getEmploymentStatus() +
                " employee while carrying " + m.getCreditHours() + " credit hours. This dual workload creates " +
                "competing demands that compromise both academic performance and personal wellbeing.",
            "SOCIAL",
            "NEGATIVE",
            m.getWorkHoursOutsideSchool() > 30 ? "DETERIORATING" : "STABLE",
            severity(m.getWorkHoursOutsideSchool() > 30 ? 0.85 : 0.55)
        ));
    }

    private String severity(double normalized) {
        if (normalized <= 0.25) return "LOW";
        if (normalized <= 0.5) return "MODERATE";
        if (normalized <= 0.75) return "HIGH";
        return "CRITICAL";
    }
}
