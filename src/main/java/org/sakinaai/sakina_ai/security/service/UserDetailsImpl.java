package org.sakinaai.sakina_ai.security.service;

import lombok.Getter;
import org.sakinaai.sakina_ai.security.model.User;
import org.sakinaai.sakina_ai.security.model.UserRole;
import org.springframework.security.core.GrantedAuthority;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.userdetails.UserDetails;

import java.util.Collection;
import java.util.List;
import java.util.UUID;

@Getter
public class UserDetailsImpl implements UserDetails {

    private final UUID id;
    private final String username;
    private final String email;
    private final String name;
    private final String password;
    private final Collection<? extends GrantedAuthority> authorities;
    private final boolean enabled;

    private UserDetailsImpl(UUID id, String username, String email, String name, String password, UserRole role, boolean enabled) {
        this.id = id;
        this.username = username;
        this.email = email;
        this.name = name;
        this.password = password;
        this.authorities = List.of(new SimpleGrantedAuthority("ROLE_" + role.name()));
        this.enabled = enabled;
    }

    public static UserDetailsImpl build(User user) {
        return new UserDetailsImpl(
            user.getId(),
            user.getUsername(),
            user.getEmail(),
            user.getName(),
            user.getPassword(),
            user.getRole(),
            true
        );
    }

    @Override
    public boolean isEnabled() {
        return enabled;
    }
}