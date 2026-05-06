package org.sakinaai.sakina_ai.auth.model;

import lombok.Getter;
import lombok.Setter;
import org.sakinaai.sakina_ai.metrics.dto.TaskItem;
import org.springframework.security.core.GrantedAuthority;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.userdetails.UserDetails;

import java.io.Serializable;
import java.time.LocalDate;
import java.util.Collection;
import java.util.List;
import java.util.UUID;

@Getter
public class UserDetailsImpl implements UserDetails, Serializable {

    private static final long serialVersionUID = 1L;

    private final UUID id;
    private final String username;
    private final String email;
    private final String name;
    private final LocalDate birthdate;
    private final UserSex sex;
    private final String encodedPassword;
    private final Collection<? extends GrantedAuthority> authorities;
    private final boolean enabled;

    private String rawPassword; // Raw password for encryption/decryption (only in memory, never serialized)

    private transient MetricsDataHolder metricsData; // Decrypted metrics cached in session

    private UserDetailsImpl(UUID id, String username, String email, String name, LocalDate birthdate, UserSex sex, String encodedPassword, Collection<? extends GrantedAuthority> authorities, boolean enabled) {
        this.id = id;
        this.username = username;
        this.email = email;
        this.name = name;
        this.birthdate = birthdate;
        this.sex = sex;
        this.encodedPassword = encodedPassword;
        this.authorities = authorities;
        this.enabled = enabled;
    }

    public static UserDetailsImpl build(User user) {
        Collection<GrantedAuthority> authorities = List.of(new SimpleGrantedAuthority("ROLE_" + user.getRole().name()));
        return new UserDetailsImpl(
            user.getId(),
            user.getUsername(),
            user.getEmail(),
            user.getName(),
            user.getBirthdate(),
            user.getSex(),
            user.getPassword(),
            authorities,
            true
        );
    }

    @Override
    public String getPassword() {
        return encodedPassword;
    }

    @Override
    public boolean isEnabled() {
        return enabled;
    }

    public String getRawPassword() {
        return rawPassword;
    }

    public void setRawPassword(String rawPassword) {
        this.rawPassword = rawPassword;
    }

    public MetricsDataHolder getMetricsData() {
        return metricsData;
    }

    public void setMetricsData(MetricsDataHolder metricsData) {
        this.metricsData = metricsData;
    }

    @Getter
    @Setter
    public static class MetricsDataHolder implements Serializable {
        private static final long serialVersionUID = 1L;

        private Integer creditHours;
        private Double gpa;
        private Double blackboardPerformance;
        private Integer absences;
        private Double sleepDuration;
        private Double sleepQuality;
        private Double heartRateFluctuations;
        private Double physicalActivity;
        private Double screenTime;
        private Double negativePhoneUsage;
        private Double commuteHoursPerWeek;
        private String employmentStatus;
        private Double workHoursOutsideSchool;
        private Integer stressResilience;
        private List<TaskItem> tasks;
    }
}
