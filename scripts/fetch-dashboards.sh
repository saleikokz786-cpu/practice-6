#!/usr/bin/env bash
# Скачивает готовые дашборды 1860, 11003, 9628 с grafana.com и кладёт в git (нужен интернет)
set -euo pipefail
D=monitoring/grafana/dashboards
mkdir -p "$D"
for pair in 1860:node-exporter-full 11003:docker-container 9628:postgresql; do
  id=${pair%%:*}; name=${pair##*:}
  curl -fsSL "https://grafana.com/api/dashboards/${id}/revisions/latest/download" \
    | sed 's/\${DS_PROMETHEUS}/prometheus/g' > "$D/${name}.json"
done
ls -l "$D"
