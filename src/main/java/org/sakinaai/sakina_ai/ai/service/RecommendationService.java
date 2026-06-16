package org.sakinaai.sakina_ai.ai.service;

import tools.jackson.core.JacksonException;
import tools.jackson.databind.ObjectMapper;
import lombok.extern.slf4j.Slf4j;
import org.sakinaai.sakina_ai.ai.client.OpenCodeZenClient;
import org.sakinaai.sakina_ai.ai.dto.response.ConflictZoneResponse;
import org.sakinaai.sakina_ai.ai.dto.response.EnvironmentalInfluenceResponse;
import org.sakinaai.sakina_ai.ai.dto.response.RecommendationResponse;
import org.sakinaai.sakina_ai.auth.model.UserDetailsImpl;
import org.springframework.context.MessageSource;
import org.springframework.context.i18n.LocaleContextHolder;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.*;
import java.util.stream.Collectors;

@Slf4j
@Service
public class RecommendationService {

    private static final String SYSTEM_PROMPT = """
        You are Sakina AI, a wellness recommendation engine for students. Given identified
        conflict zones and environmental influences from a student's wellness analysis,
        generate personalized, actionable recommendations to address the issues found.

        Return ONLY a valid JSON object exactly matching this structure:
        {
          "recommendations": [
            {
              "id": "generate-a-uuid-string",
              "title": "Short Action Name",
              "description": "2-3 sentence explanation of why this helps",
              "category": "SLEEP|EXERCISE|TIME_MANAGEMENT|DIGITAL_WELLNESS|ACADEMIC|SOCIAL",
              "priority": "LOW|MEDIUM|HIGH|URGENT",
              "actionableInsight": "One specific thing the student can do right now"
            }
          ],
          "basedOnConflicts": ["conflict-id-that-this-addresses"],
          "basedOnInfluences": ["influence-id-that-this-addresses"],
          "generatedAt": "2026-05-06T12:00:00"
        }

        IMPORTANT RULES:
        - Generate exactly 2-5 recommendations total, quality over quantity.
        - Each recommendation must reference at least one conflict or influence ID in
          basedOnConflicts or basedOnInfluences.
        - Make recommendations specific, immediately actionable, and personalized.
        - Prioritize the most severe issues first (URGENT > HIGH > MEDIUM > LOW).
        - If no conflicts or influences are provided, return empty arrays.

        IMPORTANT: You must return the JSON response with all string values (title, description,
        actionableInsight) written in fluent, natural Arabic. Keep the JSON keys in English.
        Do NOT translate JSON keys. Category and priority values must remain in English
        (SLEEP, EXERCISE, TIME_MANAGEMENT, DIGITAL_WELLNESS, ACADEMIC, SOCIAL,
        LOW, MEDIUM, HIGH, URGENT).
        """;

    private final ConflictZoneService conflictZoneService;
    private final EnvironmentalInfluenceService environmentalInfluenceService;
    private final OpenCodeZenClient zenClient;
    private final MessageSource messageSource;
    private final ObjectMapper objectMapper = new ObjectMapper();

    private static final Map<String, List<RecTemplateKey>> RECOMMENDATIONS = new HashMap<>();

    static {
        RECOMMENDATIONS.put("ai.conflict.sleepVsDeadlines", List.of(
            new RecTemplateKey("SLEEP", "HIGH", "ai.rec.consistentSleep"),
            new RecTemplateKey("SLEEP", "MEDIUM", "ai.rec.windDown")
        ));
        RECOMMENDATIONS.put("ai.conflict.digitalOverload", List.of(
            new RecTemplateKey("DIGITAL_WELLNESS", "HIGH", "ai.rec.screenFree"),
            new RecTemplateKey("DIGITAL_WELLNESS", "LOW", "ai.rec.grayscale")
        ));
        RECOMMENDATIONS.put("ai.conflict.overlappingDeadlines", List.of(
            new RecTemplateKey("TIME_MANAGEMENT", "HIGH", "ai.rec.staggered"),
            new RecTemplateKey("TIME_MANAGEMENT", "MEDIUM", "ai.rec.priorityMatrix")
        ));
        RECOMMENDATIONS.put("ai.conflict.noRecoveryGaps", List.of(
            new RecTemplateKey("SLEEP", "HIGH", "ai.rec.recoveryBlock"),
            new RecTemplateKey("TIME_MANAGEMENT", "MEDIUM", "ai.rec.microBreaks")
        ));
        RECOMMENDATIONS.put("ai.conflict.attendanceCrisis", List.of(
            new RecTemplateKey("ACADEMIC", "HIGH", "ai.rec.attendancePlan"),
            new RecTemplateKey("SOCIAL", "MEDIUM", "ai.rec.peerAccountability")
        ));
        RECOMMENDATIONS.put("ai.conflict.stressCascade", List.of(
            new RecTemplateKey("EXERCISE", "HIGH", "ai.rec.breathing"),
            new RecTemplateKey("EXERCISE", "MEDIUM", "ai.rec.heartRateMonitoring")
        ));
        RECOMMENDATIONS.put("ai.influence.socialMedia", List.of(
            new RecTemplateKey("DIGITAL_WELLNESS", "HIGH", "ai.rec.appLimits"),
            new RecTemplateKey("DIGITAL_WELLNESS", "MEDIUM", "ai.rec.notifDetox")
        ));
        RECOMMENDATIONS.put("ai.influence.circadianDrift", List.of(
            new RecTemplateKey("SLEEP", "HIGH", "ai.rec.morningLight"),
            new RecTemplateKey("SLEEP", "MEDIUM", "ai.rec.mealTimes")
        ));
        RECOMMENDATIONS.put("ai.influence.physicalInactivity", List.of(
            new RecTemplateKey("EXERCISE", "HIGH", "ai.rec.dailyWalk"),
            new RecTemplateKey("EXERCISE", "LOW", "ai.rec.deskExercises")
        ));
        RECOMMENDATIONS.put("ai.influence.academicOverload", List.of(
            new RecTemplateKey("ACADEMIC", "HIGH", "ai.rec.courseReview"),
            new RecTemplateKey("ACADEMIC", "MEDIUM", "ai.rec.studyTechniques")
        ));
        RECOMMENDATIONS.put("ai.influence.negativeDigitalInteraction", List.of(
            new RecTemplateKey("SOCIAL", "HIGH", "ai.rec.curateFeed"),
            new RecTemplateKey("SOCIAL", "MEDIUM", "ai.rec.positiveContent")
        ));
        RECOMMENDATIONS.put("ai.influence.commuteStress", List.of(
            new RecTemplateKey("TIME_MANAGEMENT", "MEDIUM", "ai.rec.commuteEnrich"),
            new RecTemplateKey("TIME_MANAGEMENT", "HIGH", "ai.rec.remoteDays")
        ));
        RECOMMENDATIONS.put("ai.influence.disengagement", List.of(
            new RecTemplateKey("ACADEMIC", "HIGH", "ai.rec.reconnectPurpose"),
            new RecTemplateKey("SOCIAL", "MEDIUM", "ai.rec.campusEngage")
        ));
        RECOMMENDATIONS.put("ai.influence.workStudyImbalance", List.of(
            new RecTemplateKey("TIME_MANAGEMENT", "HIGH", "ai.rec.boundarySetting"),
            new RecTemplateKey("TIME_MANAGEMENT", "MEDIUM", "ai.rec.reduceHours")
        ));
    }

    public RecommendationService(ConflictZoneService conflictZoneService,
                                  EnvironmentalInfluenceService environmentalInfluenceService,
                                  OpenCodeZenClient zenClient,
                                  MessageSource messageSource) {
        this.conflictZoneService = conflictZoneService;
        this.environmentalInfluenceService = environmentalInfluenceService;
        this.zenClient = zenClient;
        this.messageSource = messageSource;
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

        try {
            String prompt = buildRecommendationPrompt(conflicts, influences);
            RecommendationResponse aiResponse = zenClient.complete(SYSTEM_PROMPT, prompt, RecommendationResponse.class);
            return new RecommendationResponse(
                aiResponse.recommendations(),
                aiResponse.basedOnConflicts() != null ? aiResponse.basedOnConflicts() : conflictIds,
                aiResponse.basedOnInfluences() != null ? aiResponse.basedOnInfluences() : influenceIds,
                LocalDateTime.now()
            );
        } catch (Exception e) {
            log.warn("AI recommendation generation failed, falling back to rules", e);
            return generateWithRules(conflicts, influences, conflictIds, influenceIds);
        }
    }

    private RecommendationResponse generateWithRules(ConflictZoneResponse conflicts,
                                                      EnvironmentalInfluenceResponse influences,
                                                      List<String> conflictIds,
                                                      List<String> influenceIds) {
        Locale locale = LocaleContextHolder.getLocale();
        Set<String> seenRecs = new HashSet<>();
        List<RecommendationResponse.Recommendation> allRecs = new ArrayList<>();

        if (conflicts != null && conflicts.zones() != null) {
            for (ConflictZoneResponse.ConflictZone zone : conflicts.zones()) {
                matchAndAdd(zone.key(), allRecs, seenRecs, locale);
            }
        }

        if (influences != null && influences.influences() != null) {
            for (EnvironmentalInfluenceResponse.EnvironmentalInfluence inf : influences.influences()) {
                matchAndAdd(inf.key(), allRecs, seenRecs, locale);
            }
        }

        return new RecommendationResponse(allRecs, conflictIds, influenceIds, LocalDateTime.now());
    }

    private String buildRecommendationPrompt(ConflictZoneResponse conflicts,
                                              EnvironmentalInfluenceResponse influences) {
        try {
            StringBuilder sb = new StringBuilder();
            sb.append("Based on the following analysis of a student, suggest personalized recommendations.\n\n");

            if (conflicts != null && conflicts.zones() != null && !conflicts.zones().isEmpty()) {
                sb.append("Conflict Zones Identified:\n");
                sb.append(objectMapper.writeValueAsString(conflicts.zones()));
                sb.append("\n\n");
            } else {
                sb.append("No conflict zones were identified.\n\n");
            }

            if (influences != null && influences.influences() != null && !influences.influences().isEmpty()) {
                sb.append("Environmental Influences Identified:\n");
                sb.append(objectMapper.writeValueAsString(influences.influences()));
                sb.append("\n");
            } else {
                sb.append("No environmental influences were identified.\n");
            }

            return sb.toString();
        } catch (JacksonException e) {
            throw new IllegalStateException("Failed to serialize analysis for AI prompt", e);
        }
    }

    private void matchAndAdd(String internalKey, List<RecommendationResponse.Recommendation> allRecs,
                              Set<String> seen, Locale locale) {
        if (internalKey == null) return;

        List<RecTemplateKey> templates = RECOMMENDATIONS.get(internalKey);
        if (templates == null) return;

        for (RecTemplateKey template : templates) {
            if (seen.add(template.messageKeyPrefix)) {
                String title = messageSource.getMessage(
                    template.messageKeyPrefix + ".title", null, locale);
                String description = messageSource.getMessage(
                    template.messageKeyPrefix + ".description", null, locale);
                String insight = messageSource.getMessage(
                    template.messageKeyPrefix + ".insight", null, locale);

                allRecs.add(new RecommendationResponse.Recommendation(
                    UUID.randomUUID().toString(),
                    title,
                    description,
                    template.category,
                    template.priority,
                    insight
                ));
            }
        }
    }

    private record RecTemplateKey(
        String category,
        String priority,
        String messageKeyPrefix
    ) {}
}
