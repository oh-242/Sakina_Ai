package org.sakinaai.sakina_ai.ai.service;

import tools.jackson.core.JacksonException;
import tools.jackson.databind.ObjectMapper;
import lombok.extern.slf4j.Slf4j;
import org.sakinaai.sakina_ai.ai.client.OpenCodeZenClient;
import org.sakinaai.sakina_ai.ai.dto.response.ConflictZoneResponse;
import org.sakinaai.sakina_ai.auth.model.UserDetailsImpl;
import org.sakinaai.sakina_ai.metrics.dto.TaskItem;
import org.springframework.context.MessageSource;
import org.springframework.context.i18n.LocaleContextHolder;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.time.temporal.ChronoUnit;
import java.util.ArrayList;
import java.util.List;
import java.util.Locale;
import java.util.UUID;
import java.util.stream.Collectors;

@Slf4j
@Service
public class ConflictZoneService {

    private static final String SYSTEM_PROMPT = """
        You are Sakina AI, a mental health conflict zone detection engine for students.
        Your task is to analyze a student's metrics and identify conflict zones where multiple
        factors combine to elevate burnout risk.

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
          "zones": [
            {
              "id": "generate-a-uuid-string",
              "title": "Short Descriptive Name",
              "description": "2-3 sentence explanation of the conflict",
              "category": "ACADEMIC|HEALTH|DIGITAL|WORK_LIFE",
              "severity": "LOW|MODERATE|HIGH|CRITICAL",
              "affectedMetrics": ["metricFieldName1", "metricFieldName2"],
              "involvedTasks": ["task-uuid-or-empty-list"]
            }
          ],
          "generatedAt": "2026-05-06T12:00:00"
        }

        IMPORTANT: Only include zones that actually apply based on the data. Do not
        fabricate issues that don't exist. If no conflicts are found, return empty zones array.

        IMPORTANT: You must return the JSON response with all string values (title, description)
        written in fluent, natural Arabic. Keep the JSON keys in English. Do NOT translate
        JSON keys. Category and severity values must remain in English (ACADEMIC, HEALTH,
        DIGITAL, WORK_LIFE, LOW, MODERATE, HIGH, CRITICAL).
        """;

    private final OpenCodeZenClient zenClient;
    private final MessageSource messageSource;
    private final ObjectMapper objectMapper = new ObjectMapper();

    public ConflictZoneService(OpenCodeZenClient zenClient, MessageSource messageSource) {
        this.zenClient = zenClient;
        this.messageSource = messageSource;
    }

    public ConflictZoneResponse analyze(UserDetailsImpl userDetails) {
        UserDetailsImpl.MetricsDataHolder m = userDetails.getMetricsData();
        if (m == null) {
            return null;
        }

        try {
            String prompt = buildConflictZonePrompt(m);
            ConflictZoneResponse aiResponse = zenClient.complete(SYSTEM_PROMPT, prompt, ConflictZoneResponse.class);
            return new ConflictZoneResponse(aiResponse.zones(), LocalDateTime.now());
        } catch (Exception e) {
            log.warn("AI conflict zone analysis failed, falling back to rules", e);
            return analyzeWithRules(m);
        }
    }

    private ConflictZoneResponse analyzeWithRules(UserDetailsImpl.MetricsDataHolder m) {
        Locale locale = LocaleContextHolder.getLocale();
        List<ConflictZoneResponse.ConflictZone> zones = new ArrayList<>();
        List<TaskItem> tasks = m.getTasks() != null ? m.getTasks() : List.of();

        detectSleepVsDeadlines(m, tasks, zones, locale);
        detectDigitalOverload(m, zones, locale);
        detectOverlappingDeadlines(tasks, zones, locale);
        detectNoRecoveryGaps(m, zones, locale);
        detectAttendanceCrisis(m, zones, locale);
        detectStressCascade(m, zones, locale);

        return new ConflictZoneResponse(zones, LocalDateTime.now());
    }

    private String buildConflictZonePrompt(UserDetailsImpl.MetricsDataHolder m) {
        try {
            return objectMapper.writeValueAsString(m);
        } catch (JacksonException e) {
            throw new IllegalStateException("Failed to serialize metrics for AI prompt", e);
        }
    }

    private void detectSleepVsDeadlines(UserDetailsImpl.MetricsDataHolder m, List<TaskItem> tasks,
                                         List<ConflictZoneResponse.ConflictZone> zones, Locale locale) {
        if (m.getSleepDuration() >= 6.0) return;

        LocalDateTime now = LocalDateTime.now();
        LocalDateTime threeDaysFromNow = now.plusDays(3);
        List<String> urgentTasks = tasks.stream()
            .filter(t -> !t.completed() && t.deadline() != null && t.deadline().isBefore(threeDaysFromNow))
            .map(t -> t.id().toString())
            .collect(Collectors.toList());

        if (urgentTasks.isEmpty()) return;

        String title = messageSource.getMessage("ai.conflict.sleepVsDeadlines.title", null, locale);
        String description = messageSource.getMessage("ai.conflict.sleepVsDeadlines.description",
            new Object[]{m.getSleepDuration(), urgentTasks.size()}, locale);

        zones.add(new ConflictZoneResponse.ConflictZone(
            UUID.randomUUID().toString(),
            title,
            description,
            "HEALTH",
            severity(m.getSleepDuration() < 4 ? 0.85 : 0.6),
            List.of("sleepDuration", "screenTime", "sleepQuality"),
            urgentTasks,
            "ai.conflict.sleepVsDeadlines"
        ));
    }

    private void detectDigitalOverload(UserDetailsImpl.MetricsDataHolder m,
                                        List<ConflictZoneResponse.ConflictZone> zones, Locale locale) {
        if (m.getScreenTime() <= 10.0) return;

        double sev = m.getScreenTime() > 14 ? 0.8 : 0.55;
        String title = messageSource.getMessage("ai.conflict.digitalOverload.title", null, locale);
        String description = messageSource.getMessage("ai.conflict.digitalOverload.description",
            new Object[]{m.getScreenTime(), m.getNegativePhoneUsage()}, locale);

        zones.add(new ConflictZoneResponse.ConflictZone(
            UUID.randomUUID().toString(),
            title,
            description,
            "DIGITAL",
            severity(sev),
            List.of("screenTime", "negativePhoneUsage", "sleepQuality"),
            List.of(),
            "ai.conflict.digitalOverload"
        ));
    }

    private void detectOverlappingDeadlines(List<TaskItem> tasks,
                                             List<ConflictZoneResponse.ConflictZone> zones, Locale locale) {
        List<TaskItem> active = tasks.stream()
            .filter(t -> !t.completed() && t.deadline() != null)
            .toList();

        List<String> overlappingIds = new ArrayList<>();
        for (int i = 0; i < active.size(); i++) {
            for (int j = i + 1; j < active.size(); j++) {
                long hoursBetween = Math.abs(ChronoUnit.HOURS.between(
                    active.get(i).deadline(), active.get(j).deadline()));
                if (hoursBetween <= 48) {
                    if (!overlappingIds.contains(active.get(i).id().toString()))
                        overlappingIds.add(active.get(i).id().toString());
                    if (!overlappingIds.contains(active.get(j).id().toString()))
                        overlappingIds.add(active.get(j).id().toString());
                }
            }
        }

        if (overlappingIds.isEmpty()) return;

        String title = messageSource.getMessage("ai.conflict.overlappingDeadlines.title", null, locale);
        String description = messageSource.getMessage("ai.conflict.overlappingDeadlines.description",
            new Object[]{overlappingIds.size()}, locale);

        zones.add(new ConflictZoneResponse.ConflictZone(
            UUID.randomUUID().toString(),
            title,
            description,
            "ACADEMIC",
            severity(overlappingIds.size() >= 3 ? 0.75 : 0.5),
            List.of("creditHours", "absences", "gpa"),
            overlappingIds,
            "ai.conflict.overlappingDeadlines"
        ));
    }

    private void detectNoRecoveryGaps(UserDetailsImpl.MetricsDataHolder m,
                                       List<ConflictZoneResponse.ConflictZone> zones, Locale locale) {
        double dailyLoad = m.getWorkHoursOutsideSchool() + m.getCommuteHoursPerWeek() / 7.0 + m.getCreditHours() * 2.0;

        if (dailyLoad <= 16.0) return;

        double sev = dailyLoad > 24 ? 0.85 : 0.55;
        String title = messageSource.getMessage("ai.conflict.noRecoveryGaps.title", null, locale);
        String description = messageSource.getMessage("ai.conflict.noRecoveryGaps.description",
            new Object[]{String.format("%.1f", dailyLoad)}, locale);

        zones.add(new ConflictZoneResponse.ConflictZone(
            UUID.randomUUID().toString(),
            title,
            description,
            "WORK_LIFE",
            severity(sev),
            List.of("workHoursOutsideSchool", "commuteHoursPerWeek", "creditHours", "sleepDuration", "physicalActivity"),
            List.of(),
            "ai.conflict.noRecoveryGaps"
        ));
    }

    private void detectAttendanceCrisis(UserDetailsImpl.MetricsDataHolder m,
                                         List<ConflictZoneResponse.ConflictZone> zones, Locale locale) {
        if (m.getAbsences() <= 5 || m.getGpa() >= 2.5) return;

        String title = messageSource.getMessage("ai.conflict.attendanceCrisis.title", null, locale);
        String description = messageSource.getMessage("ai.conflict.attendanceCrisis.description",
            new Object[]{m.getAbsences(), m.getGpa()}, locale);

        zones.add(new ConflictZoneResponse.ConflictZone(
            UUID.randomUUID().toString(),
            title,
            description,
            "ACADEMIC",
            severity(m.getAbsences() > 10 ? 0.9 : 0.6),
            List.of("absences", "gpa", "blackboardPerformance"),
            List.of(),
            "ai.conflict.attendanceCrisis"
        ));
    }

    private void detectStressCascade(UserDetailsImpl.MetricsDataHolder m,
                                      List<ConflictZoneResponse.ConflictZone> zones, Locale locale) {
        if (m.getHeartRateFluctuations() <= 80.0 || m.getSleepQuality() >= 4.0) return;

        String title = messageSource.getMessage("ai.conflict.stressCascade.title", null, locale);
        String description = messageSource.getMessage("ai.conflict.stressCascade.description",
            new Object[]{m.getHeartRateFluctuations(), m.getSleepQuality()}, locale);

        zones.add(new ConflictZoneResponse.ConflictZone(
            UUID.randomUUID().toString(),
            title,
            description,
            "HEALTH",
            severity(0.75),
            List.of("heartRateFluctuations", "sleepQuality", "sleepDuration", "stressResilience"),
            List.of(),
            "ai.conflict.stressCascade"
        ));
    }

    private String severity(double normalized) {
        if (normalized <= 0.25) return "LOW";
        if (normalized <= 0.5) return "MODERATE";
        if (normalized <= 0.75) return "HIGH";
        return "CRITICAL";
    }
}
