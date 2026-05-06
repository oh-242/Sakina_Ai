package org.sakinaai.sakina_ai.ai.client;

import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.datatype.jsr310.JavaTimeModule;
import org.sakinaai.sakina_ai.ai.config.ZenProperties;
import org.springframework.http.MediaType;
import org.springframework.stereotype.Component;
import org.springframework.web.client.RestClient;

import java.util.List;
import java.util.Map;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

@Component
public class OpenCodeZenClient {

    private static final Pattern MARKDOWN_JSON_FENCE = Pattern.compile(
        "```(?:json)?\\s*\\n?([\\s\\S]*?)\\n?```", Pattern.MULTILINE);

    private final RestClient restClient;
    private final String model;
    private final ObjectMapper objectMapper;

    public OpenCodeZenClient(ZenProperties properties) {
        this.model = properties.model();
        this.restClient = RestClient.builder()
            .baseUrl(properties.baseUrl())
            .build();
        this.objectMapper = new ObjectMapper()
            .registerModule(new JavaTimeModule());
    }

    public <T> T complete(String systemPrompt, String userMessage, Class<T> responseType) {
        Map<String, Object> body = Map.of(
            "model", model,
            "messages", List.of(
                Map.of("role", "system", "content", systemPrompt),
                Map.of("role", "user", "content", userMessage)
            ),
            "response_format", Map.of("type", "json_object")
        );

        String rawResponse = restClient.post()
            .uri("/chat/completions")
            .contentType(MediaType.APPLICATION_JSON)
            .body(body)
            .retrieve()
            .body(String.class);

        String content = extractContent(rawResponse);
        return deserialize(content, responseType);
    }

    private String extractContent(String rawResponse) {
        try {
            JsonNode root = objectMapper.readTree(rawResponse);
            return root.path("choices").get(0).path("message").path("content").asText();
        } catch (JsonProcessingException e) {
            throw new IllegalStateException("Failed to parse AI response", e);
        }
    }

    private <T> T deserialize(String content, Class<T> responseType) {
        String cleaned = stripMarkdownFences(content);
        try {
            return objectMapper.readValue(cleaned, responseType);
        } catch (JsonProcessingException e) {
            throw new IllegalStateException("Failed to deserialize AI output as " + responseType.getSimpleName(), e);
        }
    }

    private String stripMarkdownFences(String content) {
        Matcher matcher = MARKDOWN_JSON_FENCE.matcher(content.trim());
        if (matcher.find()) {
            return matcher.group(1).trim();
        }
        return content;
    }
}
