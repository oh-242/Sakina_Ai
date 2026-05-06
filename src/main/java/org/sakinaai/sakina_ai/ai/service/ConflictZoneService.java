package org.sakinaai.sakina_ai.ai.service;

import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.datatype.jsr310.JavaTimeModule;
import lombok.extern.slf4j.Slf4j;
import org.sakinaai.sakina_ai.ai.client.OpenCodeZenClient;
import org.sakinaai.sakina_ai.ai.dto.response.ConflictZoneResponse;
import org.sakinaai.sakina_ai.auth.model.UserDetailsImpl;
import org.sakinaai.sakina_ai.metrics.dto.TaskItem;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.time.temporal.ChronoUnit;
import java.util.ArrayList;
import java.util.List;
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
        """;

    private final OpenCodeZenClient zenClient;
    private final ObjectMapper objectMapper = new ObjectMapper().registerModule(new JavaTimeModule());

    public ConflictZoneService(OpenCodeZenClient zenClient) {
        this.zenClient = zenClient;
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
        List<ConflictZoneResponse.ConflictZone> zones = new ArrayList<>();
        List<TaskItem> tasks = m.getTasks() != null ? m.getTasks() : List.of();

        detectSleepVsDeadlines(m, tasks, zones);
        detectDigitalOverload(m, zones);
        detectOverlappingDeadlines(tasks, zones);
        detectNoRecoveryGaps(m, zones);
        detectAttendanceCrisis(m, zones);
        detectStressCascade(m, zones);

        return new ConflictZoneResponse(zones, LocalDateTime.now());
    }

    private String buildConflictZonePrompt(UserDetailsImpl.MetricsDataHolder m) {
        try {
            return objectMapper.writeValueAsString(m);
        } catch (JsonProcessingException e) {
            throw new IllegalStateException("Failed to serialize metrics for AI prompt", e);
        }
    }

    private void detectSleepVsDeadlines(UserDetailsImpl.MetricsDataHolder m, List<TaskItem> tasks,
                                         List<ConflictZoneResponse.ConflictZone> zones) {
        if (m.getSleepDuration() >= 6.0) return;

        LocalDateTime now = LocalDateTime.now();
        LocalDateTime threeDaysFromNow = now.plusDays(3);
        List<String> urgentTasks = tasks.stream()
            .filter(t -> !t.completed() && t.deadline() != null && t.deadline().isBefore(threeDaysFromNow))
            .map(t -> t.id().toString())
            .collect(Collectors.toList());

        if (urgentTasks.isEmpty()) return;

        zones.add(new ConflictZoneResponse.ConflictZone(
            UUID.randomUUID().toString(),
            "Sleep Debt \u00d7 Approaching Project Deadline",
            "You are averaging only " + m.getSleepDuration() + " hours of sleep while facing " +
                urgentTasks.size() + " urgent deadline(s) within 3 days. This combination significantly " +
                "increases cognitive errors and burnout risk.",
            "HEALTH",
            severity(m.getSleepDuration() < 4 ? 0.85 : 0.6),
            List.of("sleepDuration", "screenTime", "sleepQuality"),
            urgentTasks
        ));
    }

    private void detectDigitalOverload(UserDetailsImpl.MetricsDataHolder m,
                                        List<ConflictZoneResponse.ConflictZone> zones) {
        if (m.getScreenTime() <= 10.0) return;

        double sev = m.getScreenTime() > 14 ? 0.8 : 0.55;
        zones.add(new ConflictZoneResponse.ConflictZone(
            UUID.randomUUID().toString(),
            "Digital Overload",
            "Screen time is at " + m.getScreenTime() + " hours/day, well above the healthy threshold. " +
                "Combined with " + m.getNegativePhoneUsage() + " hours of negative phone usage, this creates " +
                "significant mental fatigue and reduces sleep quality.",
            "DIGITAL",
            severity(sev),
            List.of("screenTime", "negativePhoneUsage", "sleepQuality"),
            List.of()
        ));
    }

    private void detectOverlappingDeadlines(List<TaskItem> tasks,
                                             List<ConflictZoneResponse.ConflictZone> zones) {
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

        zones.add(new ConflictZoneResponse.ConflictZone(
            UUID.randomUUID().toString(),
            "Overlapping Deadlines",
            overlappingIds.size() + " tasks have deadlines within 48 hours of each other. " +
                "This scheduling conflict creates unnecessary stress and reduces the quality of work across all tasks.",
            "ACADEMIC",
            severity(overlappingIds.size() >= 3 ? 0.75 : 0.5),
            List.of("creditHours", "absences", "gpa"),
            overlappingIds
        ));
    }

    private void detectNoRecoveryGaps(UserDetailsImpl.MetricsDataHolder m,
                                       List<ConflictZoneResponse.ConflictZone> zones) {
        double dailyLoad = m.getWorkHoursOutsideSchool() + m.getCommuteHoursPerWeek() / 7.0 + m.getCreditHours() * 2.0;

        if (dailyLoad <= 16.0) return;

        double sev = dailyLoad > 24 ? 0.85 : 0.55;
        zones.add(new ConflictZoneResponse.ConflictZone(
            UUID.randomUUID().toString(),
            "No Recovery Gaps",
            "Your daily load factor is " + String.format("%.1f", dailyLoad) + " (work + commute + academic), " +
                "leaving insufficient time for rest and recovery. Without recovery gaps, stress accumulates and " +
                "leads to diminished cognitive performance.",
            "WORK_LIFE",
            severity(sev),
            List.of("workHoursOutsideSchool", "commuteHoursPerWeek", "creditHours", "sleepDuration", "physicalActivity"),
            List.of()
        ));
    }

    private void detectAttendanceCrisis(UserDetailsImpl.MetricsDataHolder m,
                                         List<ConflictZoneResponse.ConflictZone> zones) {
        if (m.getAbsences() <= 5 || m.getGpa() >= 2.5) return;

        zones.add(new ConflictZoneResponse.ConflictZone(
            UUID.randomUUID().toString(),
            "Attendance Crisis",
            "You have " + m.getAbsences() + " absences combined with a GPA of " + m.getGpa() + ". " +
                "This pattern often signals disengagement or overwhelming external pressures.",
            "ACADEMIC",
            severity(m.getAbsences() > 10 ? 0.9 : 0.6),
            List.of("absences", "gpa", "blackboardPerformance"),
            List.of()
        ));
    }

    private void detectStressCascade(UserDetailsImpl.MetricsDataHolder m,
                                      List<ConflictZoneResponse.ConflictZone> zones) {
        if (m.getHeartRateFluctuations() <= 80.0 || m.getSleepQuality() >= 4.0) return;

        zones.add(new ConflictZoneResponse.ConflictZone(
            UUID.randomUUID().toString(),
            "Stress Cascade",
            "High heart rate fluctuations (" + m.getHeartRateFluctuations() + ") combined with poor sleep quality (" +
                m.getSleepQuality() + "/10) indicate your body is in a sustained stress state that prevents proper recovery.",
            "HEALTH",
            severity(0.75),
            List.of("heartRateFluctuations", "sleepQuality", "sleepDuration", "stressResilience"),
            List.of()
        ));
    }

    private String severity(double normalized) {
        if (normalized <= 0.25) return "LOW";
        if (normalized <= 0.5) return "MODERATE";
        if (normalized <= 0.75) return "HIGH";
        return "CRITICAL";
    }
}
