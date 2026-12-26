# Source: https://github.com/samber/awesome-prometheus-alerts
[
  {
    name = "PostgresExporter";
    rules = [
      # 1m delay allows a restart without triggering an alert.
      {
        alert = "PostgresqlDown";
        expr = "pg_up == 0";
        for = "1m";
        labels = {
          severity = "critical";
        };
        annotations = {
          summary = "Postgresql down (instance {{ $labels.instance }})";
          description = "Postgresql instance is down\n  VALUE = {{ $value }}\n  LABELS = {{ $labels }}";
        };
      }
      {
        alert = "PostgresqlReplicationRoleChanged";
        expr = "pg_replication_is_replica and changes(pg_replication_is_replica[1m]) > 0";
        for = "0m";
        labels = {
          severity = "warning";
        };
        annotations = {
          summary = "Postgresql replication role changed (instance {{ $labels.instance }})";
          description = "The replication role (primary/replica) of {{ $labels.instance }} has just changed, which usually indicates a failover happened. Verify whether this was expected.\n  VALUE = {{ $value }}\n  LABELS = {{ $labels }}";
        };
      }
      # 2 minutes is a rough default; normal transaction duration depends on your workload (OLTP vs batch/reporting queries) — adjust based on your baseline.
      {
        alert = "PostgresqlLongRunningTransaction";
        expr = "avg by (datname) (pg_stat_activity_max_tx_duration{datname!~\"template.*|postgres\"}) > 2 * 60";
        for = "2m";
        labels = {
          severity = "warning";
        };
        annotations = {
          summary = "Postgresql long-running transaction (instance {{ $labels.instance }})";
          description = "A transaction on database {{ $labels.datname }} has been running for more than 2 minutes, which can hold locks, cause table bloat, and delay replication.\n  VALUE = {{ $value }}\n  LABELS = {{ $labels }}";
        };
      }
      {
        alert = "PostgresqlTooManyLocksAcquired";
        expr = "((sum by (instance) (pg_locks_count)) / (pg_settings_max_locks_per_transaction * pg_settings_max_connections)) > 0.20 and (pg_settings_max_locks_per_transaction * pg_settings_max_connections) > 0";
        for = "2m";
        labels = {
          severity = "critical";
        };
        annotations = {
          summary = "Postgresql too many locks acquired (instance {{ $labels.instance }})";
          description = "Too many locks acquired on the database. If this alert happens frequently, we may need to increase the postgres setting max_locks_per_transaction.\n  VALUE = {{ $value }}\n  LABELS = {{ $labels }}";
        };
      }
      {
        alert = "PostgresqlMaxConnectionsReached";
        expr = "sum by (instance, job, server) (pg_stat_activity_count) >= (min by (instance, job, server) (pg_settings_max_connections) - min by (instance, job, server) (pg_settings_superuser_reserved_connections))";
        for = "1m";
        labels = {
          severity = "critical";
        };
        annotations = {
          summary = "Postgresql max connections reached (instance {{ $labels.instance }})";
          description = "PostgreSQL instance {{ $labels.instance }} has reached the maximum usable connection limit (max_connections minus superuser_reserved_connections). New client connections will be rejected until connections free up.\n  VALUE = {{ $value }}\n  LABELS = {{ $labels }}";
        };
      }
      {
        alert = "PostgresqlTooManyConnections";
        expr = "sum by (instance, job, server) (pg_stat_activity_count) > min by (instance, job, server) ((pg_settings_max_connections - pg_settings_superuser_reserved_connections) * 0.8)";
        for = "2m";
        labels = {
          severity = "warning";
        };
        annotations = {
          summary = "Postgresql too many connections (instance {{ $labels.instance }})";
          description = "PostgreSQL instance has too many connections (> 80%).\n  VALUE = {{ $value }}\n  LABELS = {{ $labels }}";
        };
      }
      {
        alert = "PostgresqlRestarted";
        expr = "time() - pg_postmaster_start_time_seconds < 60";
        for = "0m";
        labels = {
          severity = "critical";
        };
        annotations = {
          summary = "Postgresql restarted (instance {{ $labels.instance }})";
          description = "Postgresql restarted\n  VALUE = {{ $value }}\n  LABELS = {{ $labels }}";
        };
      }
      {
        alert = "PostgresqlExporterError";
        expr = "pg_exporter_last_scrape_error > 0";
        for = "0m";
        labels = {
          severity = "critical";
        };
        annotations = {
          summary = "Postgresql exporter error (instance {{ $labels.instance }})";
          description = "Postgresql exporter is showing errors. A query may be buggy in query.yaml\n  VALUE = {{ $value }}\n  LABELS = {{ $labels }}";
        };
      }
      # 5 commits in 5m is a rough default; normal transaction rate depends on your application's write pattern — adjust based on your baseline.
      {
        alert = "PostgresqlCommitRateLow";
        expr = "increase(pg_stat_database_xact_commit{datname!~\"template.*|postgres\",datid!=\"0\"}[5m]) < 5";
        for = "2m";
        labels = {
          severity = "critical";
        };
        annotations = {
          summary = "Postgresql commit rate low (instance {{ $labels.instance }})";
          description = "Postgresql seems to be processing very few transactions\n  VALUE = {{ $value }}\n  LABELS = {{ $labels }}";
        };
      }
      {
        alert = "PostgresqlDeadLocks";
        expr = "increase(pg_stat_database_deadlocks{datname!~\"template.*|postgres\",datid!=\"0\"}[1m]) > 5";
        for = "0m";
        labels = {
          severity = "warning";
        };
        annotations = {
          summary = "Postgresql dead locks (instance {{ $labels.instance }})";
          description = "PostgreSQL has dead-locks ({{ $value }} in the last minute)\n  VALUE = {{ $value }}\n  LABELS = {{ $labels }}";
        };
      }
      {
        alert = "PostgresqlHighRollbackRate";
        expr = "sum by (namespace,datname,instance) (rate(pg_stat_database_xact_rollback{datname!~\"template.*|postgres\",datid!=\"0\"}[3m])) / (sum by (namespace,datname,instance) (rate(pg_stat_database_xact_rollback{datname!~\"template.*|postgres\",datid!=\"0\"}[3m])) + sum by (namespace,datname,instance) (rate(pg_stat_database_xact_commit{datname!~\"template.*|postgres\",datid!=\"0\"}[3m]))) > 0.10 and (sum by (namespace,datname,instance) (rate(pg_stat_database_xact_rollback{datname!~\"template.*|postgres\",datid!=\"0\"}[3m])) + sum by (namespace,datname,instance) (rate(pg_stat_database_xact_commit{datname!~\"template.*|postgres\",datid!=\"0\"}[3m]))) > 0";
        for = "0m";
        labels = {
          severity = "warning";
        };
        annotations = {
          summary = "Postgresql high rollback rate (instance {{ $labels.instance }})";
          description = "Ratio of transactions being aborted compared to committed is > 10 %\n  VALUE = {{ $value }}\n  LABELS = {{ $labels }}";
        };
      }
      # 5s threshold is a rough default; acceptable lag depends on your network and replication workload — adjust based on your baseline.
      {
        alert = "PostgresqlReplicationLag";
        expr = "pg_replication_lag_seconds > 5";
        for = "30s";
        labels = {
          severity = "warning";
        };
        annotations = {
          summary = "Postgresql replication lag (instance {{ $labels.instance }})";
          description = "The PostgreSQL replication lag is high (> 5s)\n  VALUE = {{ $value }}\n  LABELS = {{ $labels }}";
        };
      }
      # 50% split is a rough default; write-heavy workloads naturally request more checkpoints. If this fires often, tune checkpoint_timeout/max_wal_size rather than just this threshold.
      {
        alert = "PostgresqlTooManyCheckpointsRequested";
        expr = "rate(pg_stat_checkpointer_num_timed_total[5m]) / (rate(pg_stat_checkpointer_num_timed_total[5m]) + rate(pg_stat_checkpointer_num_requested_total[5m])) < 0.5 and (rate(pg_stat_checkpointer_num_timed_total[5m]) + rate(pg_stat_checkpointer_num_requested_total[5m])) > 0";
        for = "5m";
        labels = {
          severity = "warning";
        };
        annotations = {
          summary = "Postgresql too many checkpoints requested (instance {{ $labels.instance }})";
          description = "More than half of the checkpoints on {{ $labels.instance }} are unscheduled (requested) rather than timed, which usually means checkpoint_timeout or max_wal_size needs tuning.\n  VALUE = {{ $value }}\n  LABELS = {{ $labels }}";
        };
      }
      {
        alert = "PostgresqlConfigurationChanged";
        expr = "{__name__=~\"pg_settings_.*\",__name__!=\"pg_settings_transaction_read_only\"} != ON(__name__, instance) {__name__=~\"pg_settings_.*\",__name__!=\"pg_settings_transaction_read_only\"} OFFSET 5m";
        for = "0m";
        labels = {
          severity = "info";
        };
        annotations = {
          summary = "Postgresql configuration changed (instance {{ $labels.instance }})";
          description = "Postgres Database configuration change has occurred\n  VALUE = {{ $value }}\n  LABELS = {{ $labels }}";
        };
      }
    ];
  }
]
