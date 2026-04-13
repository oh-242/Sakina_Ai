package org.sakinaai.sakina_ai;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.data.jpa.repository.config.EnableJpaAuditing;

@SpringBootApplication
@EnableJpaAuditing
public class SakinaAiApplication {

    static void main(String[] args) {
        SpringApplication.run(SakinaAiApplication.class, args);
    }

}
