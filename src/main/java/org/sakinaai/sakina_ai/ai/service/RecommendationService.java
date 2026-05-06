package org.sakinaai.sakina_ai.ai.service;

import lombok.RequiredArgsConstructor;
import org.sakinaai.sakina_ai.ai.dto.response.ConflictZoneResponse;
import org.sakinaai.sakina_ai.ai.dto.response.EnvironmentalInfluenceResponse;
import org.sakinaai.sakina_ai.ai.dto.response.RecommendationResponse;
import org.sakinaai.sakina_ai.auth.model.UserDetailsImpl;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.*;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class RecommendationService {

    private final ConflictZoneService conflictZoneService;
    private final EnvironmentalInfluenceService environmentalInfluenceService;

    private static final Map<String, List<RecommendationTemplate>> RECOMMENDATIONS = new HashMap<>();

    static {
        RECOMMENDATIONS.put("Sleep Debt", List.of(
            new RecommendationTemplate("Consistent Sleep Schedule", "Set a fixed bedtime and wake-up time, even on weekends. Aim for 7-9 hours nightly.", "SLEEP", "HIGH", "Go to bed by 11 PM tonight and set an alarm for 7 AM."),
            new RecommendationTemplate("Wind-Down Routine", "Establish a 1-hour wind-down routine before bed: dim lights, avoid screens, and practice relaxation techniques.", "SLEEP", "MEDIUM", "Put your phone away 1 hour before your target bedtime.")
        ));
        RECOMMENDATIONS.put("Digital Overload", List.of(
            new RecommendationTemplate("Screen-Free Blocks", "Schedule 2-hour blocks of screen-free time, especially before bedtime and during meals.", "DIGITAL_WELLNESS", "HIGH", "Set Screen Time limits to lock apps at 10 PM tonight."),
            new RecommendationTemplate("Grayscale Mode", "Enable grayscale mode on your phone during evening hours to reduce visual stimulation.", "DIGITAL_WELLNESS", "LOW", "Turn on Digital Wellbeing Wind Down in your phone settings.")
        ));
        RECOMMENDATIONS.put("Overlapping Deadlines", List.of(
            new RecommendationTemplate("Stagger Milestones", "Break large projects into smaller milestones with staggered internal due dates to distribute the workload.", "TIME_MANAGEMENT", "HIGH", "For each task, create 3 sub-milestones spread across the remaining timeline."),
            new RecommendationTemplate("Priority Matrix", "Use the Eisenhower Matrix to categorize tasks by urgency and importance. Delegate or defer low-priority items.", "TIME_MANAGEMENT", "MEDIUM", "List all tasks and place each in one of four quadrants: Do First, Schedule, Delegate, Eliminate.")
        ));
        RECOMMENDATIONS.put("No Recovery Gaps", List.of(
            new RecommendationTemplate("Daily Recovery Block", "Block at least 1-2 hours of non-negotiable personal time daily for activities you enjoy.", "SLEEP", "HIGH", "Open your calendar and block 7-9 PM as personal recovery time."),
            new RecommendationTemplate("Micro-Breaks", "Take 5-minute breaks every 25 minutes using the Pomodoro Technique.", "TIME_MANAGEMENT", "MEDIUM", "Set a timer for 25 minutes of focused work followed by a 5-minute walk break.")
        ));
        RECOMMENDATIONS.put("Attendance Crisis", List.of(
            new RecommendationTemplate("Attendance Recovery Plan", "Meet with your academic advisor to create a structured attendance recovery plan with accountability checkpoints.", "ACADEMIC", "HIGH", "Schedule a meeting with your academic advisor this week."),
            new RecommendationTemplate("Peer Accountability", "Find a study partner to help maintain accountability for class attendance.", "SOCIAL", "MEDIUM", "Ask a classmate to be your attendance buddy and check in daily.")
        ));
        RECOMMENDATIONS.put("Stress Cascade", List.of(
            new RecommendationTemplate("Breathing Exercises", "Practice box breathing (4 seconds in, 4 hold, 4 out, 4 hold) for 5 minutes, 3 times daily.", "EXERCISE", "HIGH", "Do box breathing right now: inhale 4s, hold 4s, exhale 4s, hold 4s. Repeat 5 times."),
            new RecommendationTemplate("Heart Rate Monitoring", "Track your resting heart rate each morning. A downward trend over 2 weeks indicates improving stress levels.", "EXERCISE", "MEDIUM", "Check your resting heart rate first thing tomorrow morning and note it down.")
        ));
        RECOMMENDATIONS.put("Rising Social Media Usage", List.of(
            new RecommendationTemplate("App Time Limits", "Set daily time limits on social media apps to curb passive scrolling.", "DIGITAL_WELLNESS", "HIGH", "Set a 30-minute daily limit on Instagram, TikTok, and Twitter."),
            new RecommendationTemplate("Notification Detox", "Disable all non-essential notifications. Check apps intentionally rather than reactively.", "DIGITAL_WELLNESS", "MEDIUM", "Turn off social media notifications in your phone settings right now.")
        ));
        RECOMMENDATIONS.put("Circadian Drift", List.of(
            new RecommendationTemplate("Morning Light Exposure", "Get 15-30 minutes of natural sunlight exposure within 30 minutes of waking to reset your circadian clock.", "SLEEP", "HIGH", "Step outside for a 15-minute walk first thing tomorrow morning."),
            new RecommendationTemplate("Consistent Meal Times", "Maintain consistent meal times to reinforce your body's internal clock.", "SLEEP", "MEDIUM", "Eat breakfast, lunch, and dinner at the same time each day for the next week.")
        ));
        RECOMMENDATIONS.put("Physical Inactivity", List.of(
            new RecommendationTemplate("Daily Walk", "Take a 20-minute brisk walk daily. Walking outdoors has additional mental health benefits.", "EXERCISE", "HIGH", "Go for a 20-minute walk right after your next meal."),
            new RecommendationTemplate("Desk Exercises", "Incorporate simple stretches and exercises at your desk every hour.", "EXERCISE", "LOW", "Set an hourly reminder to stand, stretch, and do 10 desk push-ups.")
        ));
        RECOMMENDATIONS.put("Academic Overload", List.of(
            new RecommendationTemplate("Course Load Review", "Meet with your academic advisor to evaluate whether your current course load is sustainable.", "ACADEMIC", "HIGH", "Schedule a meeting with your advisor to discuss your course load."),
            new RecommendationTemplate("Study Techniques", "Adopt active recall and spaced repetition study methods instead of passive rereading.", "ACADEMIC", "MEDIUM", "Create flashcards for your current topics and review them using the spaced repetition method.")
        ));
        RECOMMENDATIONS.put("Negative Digital Interaction Pattern", List.of(
            new RecommendationTemplate("Curate Your Feed", "Unfollow or mute accounts that trigger negative emotions. Follow accounts that inspire or educate.", "SOCIAL", "HIGH", "Unfollow 5 accounts that make you feel anxious or inadequate."),
            new RecommendationTemplate("Positive Content Creation", "Shift from passive consumption to active creation. Share something positive or creative.", "SOCIAL", "MEDIUM", "Post or share one piece of positive, uplifting content today.")
        ));
        RECOMMENDATIONS.put("Commute Stress", List.of(
            new RecommendationTemplate("Commute Enrichment", "Transform commute time into learning or relaxation time: listen to audiobooks, podcasts, or calming music.", "TIME_MANAGEMENT", "MEDIUM", "Download a podcast or audiobook for your next commute."),
            new RecommendationTemplate("Remote Days", "If possible, negotiate 1-2 remote work/study days per week to reduce commute burden.", "TIME_MANAGEMENT", "HIGH", "Check if your employer or university offers flexible remote options.")
        ));
        RECOMMENDATIONS.put("Academic Disengagement", List.of(
            new RecommendationTemplate("Reconnect with Purpose", "Reflect on your original motivation for your field of study. Write down 3 reasons why your education matters to you.", "ACADEMIC", "HIGH", "Take 10 minutes to journal about what excites you in your field."),
            new RecommendationTemplate("Campus Engagement", "Join a study group or academic club to rebuild engagement through social connection.", "SOCIAL", "MEDIUM", "Look up one student organization related to your major and attend their next meeting.")
        ));
        RECOMMENDATIONS.put("Work-Study Imbalance", List.of(
            new RecommendationTemplate("Boundary Setting", "Establish clear boundaries between work and study time. No work during study blocks and vice versa.", "TIME_MANAGEMENT", "HIGH", "Create a weekly schedule with designated work blocks and study blocks."),
            new RecommendationTemplate("Reduce Hours", "If feasible, reduce work hours during exam periods or explore on-campus jobs that offer more flexibility.", "TIME_MANAGEMENT", "MEDIUM", "Talk to your employer about flexible scheduling during midterms and finals.")
        ));
    }

    public RecommendationResponse generate(UserDetailsImpl userDetails) {
        UserDetailsImpl.MetricsDataHolder m = userDetails.getMetricsData();
        if (m == null) {
            return null;
        }

        ConflictZoneResponse conflicts = conflictZoneService.analyze(userDetails);
        EnvironmentalInfluenceResponse influences = environmentalInfluenceService.analyze(userDetails);

        List<String> conflictIds = conflicts != null && conflicts.zones() != null
            ? conflicts.zones().stream().map(ConflictZoneResponse.ConflictZone::id).collect(Collectors.toList())
            : List.of();

        List<String> influenceIds = influences != null && influences.influences() != null
            ? influences.influences().stream().map(EnvironmentalInfluenceResponse.EnvironmentalInfluence::id).collect(Collectors.toList())
            : List.of();

        Set<String> seenRecs = new HashSet<>();
        List<RecommendationResponse.Recommendation> allRecs = new ArrayList<>();

        if (conflicts != null && conflicts.zones() != null) {
            for (ConflictZoneResponse.ConflictZone zone : conflicts.zones()) {
                matchAndAdd(zone.title(), allRecs, seenRecs);
            }
        }

        if (influences != null && influences.influences() != null) {
            for (EnvironmentalInfluenceResponse.EnvironmentalInfluence inf : influences.influences()) {
                matchAndAdd(inf.title(), allRecs, seenRecs);
            }
        }

        return new RecommendationResponse(allRecs, conflictIds, influenceIds, LocalDateTime.now());
    }

    private void matchAndAdd(String title, List<RecommendationResponse.Recommendation> allRecs, Set<String> seen) {
        String key = RECOMMENDATIONS.keySet().stream()
            .filter(title::startsWith)
            .findFirst()
            .orElse(null);

        if (key == null) return;

        for (RecommendationTemplate template : RECOMMENDATIONS.get(key)) {
            if (seen.add(template.title)) {
                allRecs.add(new RecommendationResponse.Recommendation(
                    UUID.randomUUID().toString(),
                    template.title,
                    template.description,
                    template.category,
                    template.priority,
                    template.actionableInsight
                ));
            }
        }
    }

    private record RecommendationTemplate(
        String title,
        String description,
        String category,
        String priority,
        String actionableInsight
    ) {}
}
