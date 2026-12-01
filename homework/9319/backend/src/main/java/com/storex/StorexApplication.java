package com.storex;

import java.util.Map;
import org.slf4j.LoggerFactory;
import org.springframework.boot.CommandLineRunner;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.context.annotation.Bean;
import org.springframework.data.redis.core.StringRedisTemplate;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

@SpringBootApplication
@RestController
public class StorexApplication {
    private final JdbcTemplate jdbc;
    private final StringRedisTemplate redis;
    public StorexApplication(JdbcTemplate jdbc, StringRedisTemplate redis) {
        this.jdbc = jdbc;
        this.redis = redis;
    }
    public static void main(String[] args) { SpringApplication.run(StorexApplication.class, args); }
    @GetMapping("/dependencies-check")
    public Map<String, String> check() {
        String database = jdbc.queryForObject("SELECT current_database()", String.class);
        String pong = redis.execute((org.springframework.data.redis.core.RedisCallback<String>) connection -> connection.ping());
        if (!"PONG".equals(pong)) { throw new IllegalStateException("Redis PING failed: " + pong); }
        return Map.of("database", database, "redis", pong);
    }
    @Bean
    CommandLineRunner verify() {
        return args -> LoggerFactory.getLogger(StorexApplication.class).info("DEPENDENCIES READY: {}", check());
    }
}
