package org.sakinaai.sakina_ai.ai.config;

import org.springframework.boot.context.properties.ConfigurationProperties;

@ConfigurationProperties(prefix = "opencode.zen")
public record ZenProperties(
    String baseUrl,
    String model,
    int timeoutSeconds
) {}
