[
  {
    name = "Borgmatic";
    rules = [
      {
        alert = "BorgmaticBackupMissed";
        expr = "time() - borg_last_backup_timestamp > 93600"; # 26 hours (accounting for delay)
        for = "5m";
        labels = {
          severity = "warning";
          scope = "host";
        };
        annotations = {
          summary = "Borgmatic backup missed ({{ $labels.instance }})";
          description = "No backup for {{ $labels.repository }} in over 24 hours\n  Host: {{ $labels.instance }}\n  Repository: {{ $labels.repository }}\n  Last backup: {{ $value | humanizeDuration }} ago";
        };
      }
      {
        alert = "BorgmaticBackupStale";
        expr = "time() - borg_last_backup_timestamp > 172800"; # 48 hours
        for = "5m";
        labels = {
          severity = "critical";
        };
        annotations = {
          summary = "Borgmatic backup stale ({{ $labels.instance }})";
          description = "No backup for {{ $labels.repository }} in over 48 hours\n  Host: {{ $labels.instance }}\n  Repository: {{ $labels.repository }}\n  Last backup: {{ $value | humanizeDuration }} ago";
        };
      }
      {
        alert = "BorgmaticBackupSlow";
        expr = "borg_last_backup_duration > 10800"; # 3 hours
        for = "5m";
        labels = {
          severity = "warning";
        };
        annotations = {
          summary = "Borgmatic backup slow ({{ $labels.instance }})";
          description = "Last backup for {{ $labels.repository }} took over 3 hours\n  Host: {{ $labels.instance }}\n  Duration: {{ $value | humanizeDuration }}";
        };
      }
      {
        alert = "BorgmaticRepositoryTooLarge";
        expr = "borg_total_deduplicated_compressed_size > 858993459200"; # ~800 GiB actually occupied on the storage box
        for = "5m";
        labels = {
          severity = "warning";
        };
        annotations = {
          summary = "Borgmatic repository too large ({{ $labels.instance }})";
          description = "Repository {{ $labels.repository }} occupies over 800 GiB on disk\n  Host: {{ $labels.instance }}\n  Size: {{ $value | humanize1024 }}B";
        };
      }
      {
        alert = "BorgmaticRepositoryGrowingFast";
        expr = "delta(borg_total_deduplicated_compressed_size[7d]) > 161061273600"; # 150 GiB per week
        for = "5m";
        labels = {
          severity = "info";
          scope = "host";
        };
        annotations = {
          summary = "Borgmatic repository growing fast ({{ $labels.instance }})";
          description = "Repository {{ $labels.repository }} grew by >150GiB (deduplicated) in the last week\n  Host: {{ $labels.instance }}\n  Growth: {{ $value | humanize1024 }}B";
        };
      }
      {
        alert = "BorgmaticLowBackupCount";
        expr = "borg_total_backups < 3";
        for = "5m";
        labels = {
          severity = "warning";
        };
        annotations = {
          summary = "Borgmatic low backup count ({{ $labels.instance }})";
          description = "Repository {{ $labels.repository }} has less than 3 backups\n  Host: {{ $labels.instance }}\n  Backup count: {{ $value }}";
        };
      }
      {
        alert = "BorgmaticHung";
        expr = "node_systemd_unit_state{name=\"borgmatic.service\",state=\"activating\"} == 1";
        for = "12h";
        labels = {
          severity = "critical";
        };
        annotations = {
          summary = "Borgmatic run hangs ({{ $labels.instance }})";
          description = "borgmatic.service has been running for more than 12 hours, which blocks all further backups\n  Host: {{ $labels.instance }}";
        };
      }
      {
        alert = "BorgmaticNoBackupData";
        expr = "up{job=\"borgmatic\"} unless on (instance) (borg_total_backups > 0)";
        for = "24h";
        labels = {
          severity = "critical";
        };
        annotations = {
          summary = "No finished backup ({{ $labels.instance }})";
          description = "The repository has had no finished backup for 24 hours\n  Host: {{ $labels.instance }}";
        };
      }
    ];
  }
]
