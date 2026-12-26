[
  {
    name = "NginxStubStatus";
    rules = [
      {
        alert = "NginxConnectionsDropped";
        expr = "sum by (instance) (rate(nginx_connections_accepted[5m]) - rate(nginx_connections_handled[5m])) > 1";
        for = "5m";
        labels = {
          severity = "warning";
        };
        annotations = {
          summary = "Nginx dropping connections (instance {{ $labels.instance }})";
          description = "Accepted connections exceed handled ones: workers cannot keep up.\n  VALUE = {{ $value }}\n  LABELS = {{ $labels }}";
        };
      }
    ];
  }
]
