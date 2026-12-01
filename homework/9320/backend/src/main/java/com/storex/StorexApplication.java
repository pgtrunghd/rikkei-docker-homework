package com.storex;

import javax.sql.DataSource;
import org.slf4j.LoggerFactory;
import org.springframework.boot.CommandLineRunner;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.context.annotation.Bean;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

@SpringBootApplication
@RestController
public class StorexApplication {
    private final JdbcTemplate jdbc;
    public StorexApplication(JdbcTemplate jdbc) { this.jdbc = jdbc; }
    public static void main(String[] args) { SpringApplication.run(StorexApplication.class, args); }
    @GetMapping("/db-check")
    public String check() {
        return "Database connection successful: " + jdbc.queryForObject("SELECT current_database()", String.class);
    }
    @Bean
    CommandLineRunner verify(DataSource dataSource) {
        return args -> {
            try (var connection = dataSource.getConnection();
                 var statement = connection.createStatement();
                 var result = statement.executeQuery("SELECT current_database(), current_user")) {
                result.next();
                LoggerFactory.getLogger(StorexApplication.class).info(
                    "DATABASE CONNECTION SUCCESS: url={}, database={}, user={}",
                    connection.getMetaData().getURL(), result.getString(1), result.getString(2));
            }
        };
    }
}
