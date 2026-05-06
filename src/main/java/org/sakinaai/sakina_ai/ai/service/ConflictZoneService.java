package org.sakinaai.sakina_ai.ai.service;

import lombok.RequiredArgsConstructor;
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

@Service
@RequiredArgsConstructor
public class ConflictZoneService {

    public ConflictZoneResponse analyze(UserDetailsImpl userDetails) {
        UserDetailsImpl.MetricsDataHolder m = userDetails.getMetricsData();
        if (m == null) {
            return null;
        }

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
