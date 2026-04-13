package org.sakinaai.sakina_ai.service;

import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.databind.ObjectMapper;
import lombok.RequiredArgsConstructor;
import org.sakinaai.sakina_ai.model.payload.request.MetricsRequest;
import org.sakinaai.sakina_ai.model.payload.response.MetricsResponse;
import org.sakinaai.sakina_ai.security.model.UserMetrics;
import org.sakinaai.sakina_ai.security.repository.UserMetricsRepository;
import org.sakinaai.sakina_ai.security.service.EncryptionUtil;
import org.sakinaai.sakina_ai.security.service.UserDetailsImpl;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.Optional;
import java.util.UUID;

@Service
@RequiredArgsConstructor
public class UserMetricsService {

    private final UserMetricsRepository userMetricsRepository;
    private final EncryptionUtil encryptionUtil;
    private final ObjectMapper objectMapper = new ObjectMapper();

    public Optional<MetricsResponse> getMetrics(UserDetailsImpl userDetails) {
        UserDetailsImpl.MetricsDataHolder metricsData = userDetails.getMetricsData();
        if (metricsData == null) {
            return Optional.empty();
        }
        return Optional.of(toMetricsResponse(metricsData, null));
    }

    @Transactional
    public MetricsResponse updateMetrics(MetricsRequest request, UserDetailsImpl userDetails, String password) {
        UserDetailsImpl.MetricsDataHolder metricsData = toMetricsHolder(request);
        userDetails.setMetricsData(metricsData);

        String jsonMetrics;
        try {
            jsonMetrics = objectMapper.writeValueAsString(metricsData);
        } catch (JsonProcessingException e) {
            throw new IllegalStateException("Failed to serialize metrics data", e);
        }

        String encryptedData;
        String salt;

        Optional<UserMetrics> existingMetrics = userMetricsRepository.findByUserId(userDetails.getId());

        if (existingMetrics.isPresent()) {
            UserMetrics userMetrics = existingMetrics.get();
            salt = userMetrics.getSalt();
            try {
                encryptedData = encryptionUtil.encrypt(jsonMetrics, password);
            } catch (Exception e) {
                throw new IllegalStateException("Failed to encrypt metrics data", e);
            }
            userMetrics.setEncryptedData(encryptedData);
            userMetrics = userMetricsRepository.save(userMetrics);
            return toMetricsResponse(metricsData, userMetrics.getLastUpdated());
        } else {
            salt = encryptionUtil.generateSaltBase64();
            try {
                encryptedData = encryptionUtil.encrypt(jsonMetrics, password);
            } catch (Exception e) {
                throw new IllegalStateException("Failed to encrypt metrics data", e);
            }
            UserMetrics userMetrics = UserMetrics.builder()
                .userId(userDetails.getId())
                .encryptedData(encryptedData)
                .salt(salt)
                .build();
            userMetrics = userMetricsRepository.save(userMetrics);
            return toMetricsResponse(metricsData, userMetrics.getLastUpdated());
        }
    }

    public void loadMetricsIntoSession(UserDetailsImpl userDetails, String password) {
        Optional<UserMetrics> userMetricsOpt = userMetricsRepository.findByUserId(userDetails.getId());
        
        if (userMetricsOpt.isEmpty()) {
            userDetails.setMetricsData(null);
            return;
        }

        UserMetrics userMetrics = userMetricsOpt.get();
        try {
            String decryptedJson = encryptionUtil.decrypt(userMetrics.getEncryptedData(), password);
            UserDetailsImpl.MetricsDataHolder metricsData = objectMapper.readValue(decryptedJson, UserDetailsImpl.MetricsDataHolder.class);
            userDetails.setMetricsData(metricsData);
        } catch (Exception e) {
            userDetails.setMetricsData(null);
        }
    }

    @Transactional
    public void changePassword(String oldPassword, String newPassword, UUID userId) {
        Optional<UserMetrics> userMetricsOpt = userMetricsRepository.findByUserId(userId);
        
        if (userMetricsOpt.isEmpty()) {
            return;
        }

        UserMetrics userMetrics = userMetricsOpt.get();

        String decryptedJson;
        try {
            decryptedJson = encryptionUtil.decrypt(userMetrics.getEncryptedData(), oldPassword);
        } catch (Exception e) {
            throw new IllegalArgumentException("Invalid old password");
        }

        String newSalt = encryptionUtil.generateSaltBase64();
        String reEncryptedData;
        try {
            reEncryptedData = encryptionUtil.encrypt(decryptedJson, newPassword);
        } catch (Exception e) {
            throw new IllegalStateException("Failed to re-encrypt metrics data", e);
        }

        userMetrics.setSalt(newSalt);
        userMetrics.setEncryptedData(reEncryptedData);
        userMetricsRepository.save(userMetrics);
    }

    private MetricsResponse toMetricsResponse(UserDetailsImpl.MetricsDataHolder metricsData, LocalDateTime lastUpdated) {
        return new MetricsResponse(
            new MetricsResponse.MetricsData(
                metricsData.getCreditHours(),
                metricsData.getGpa(),
                metricsData.getBlackboardPerformance(),
                metricsData.getAbsences(),
                metricsData.getSleepDuration(),
                metricsData.getSleepQuality(),
                metricsData.getHeartRateFluctuations(),
                metricsData.getPhysicalActivity(),
                metricsData.getScreenTime(),
                metricsData.getNegativePhoneUsage(),
                metricsData.getCommuteHoursPerWeek(),
                metricsData.getEmploymentStatus(),
                metricsData.getWorkHoursOutsideSchool(),
                metricsData.getStressResilience()
            ),
            lastUpdated
        );
    }

    private UserDetailsImpl.MetricsDataHolder toMetricsHolder(MetricsRequest request) {
        UserDetailsImpl.MetricsDataHolder holder = new UserDetailsImpl.MetricsDataHolder();
        holder.setCreditHours(request.creditHours());
        holder.setGpa(request.gpa());
        holder.setBlackboardPerformance(request.blackboardPerformance());
        holder.setAbsences(request.absences());
        holder.setSleepDuration(request.sleepDuration());
        holder.setSleepQuality(request.sleepQuality());
        holder.setHeartRateFluctuations(request.heartRateFluctuations());
        holder.setPhysicalActivity(request.physicalActivity());
        holder.setScreenTime(request.screenTime());
        holder.setNegativePhoneUsage(request.negativePhoneUsage());
        holder.setCommuteHoursPerWeek(request.commuteHoursPerWeek());
        holder.setEmploymentStatus(request.employmentStatus());
        holder.setWorkHoursOutsideSchool(request.workHoursOutsideSchool());
        holder.setStressResilience(request.stressResilience());
        return holder;
    }
}