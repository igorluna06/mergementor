package io.github.igorluna06.mergementor;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.context.annotation.Import;
import org.springframework.jdbc.core.JdbcTemplate;

import java.util.List;

import static org.assertj.core.api.Assertions.assertThat;

@SpringBootTest
@Import(TestcontainersConfiguration.class)
class DatabaseMigrationTests {

    @Autowired
    private JdbcTemplate jdbcTemplate;

    @Test
    void shouldRunAgainstPostgreSql18() {
        String version = jdbcTemplate.queryForObject("SHOW server_version", String.class);

        assertThat(version).startsWith("18.");
    }

    @Test
    void shouldApplyInitialMigrationSuccessfully() {
        Boolean success = jdbcTemplate.queryForObject(
                "SELECT success FROM flyway_schema_history WHERE version = '1'",
                Boolean.class);

        assertThat(success).isTrue();
    }

    @Test
    void shouldCreateAllTablesFromPhysicalModel() {
        List<String> tables = jdbcTemplate.queryForList("""
                SELECT table_name
                FROM information_schema.tables
                WHERE table_schema = 'public'
                  AND table_type = 'BASE TABLE'
                  AND table_name <> 'flyway_schema_history'
                """, String.class);

        assertThat(tables).containsExactlyInAnyOrder(
                "account",
                "password_recovery_request",
                "account_deletion_request",
                "challenge",
                "challenge_version",
                "expected_issue",
                "evaluation_criterion",
                "attempt",
                "observation",
                "feedback",
                "issue_result",
                "justification");
    }
}