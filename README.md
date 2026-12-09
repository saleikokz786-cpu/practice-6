# Практика 6. Prometheus + Grafana + cAdvisor + node/postgres exporter, алерты в Mattermost

Файлы: `monitoring/`, `scripts/create-exporter-role.sh`, `scripts/fetch-dashboards.sh`, `.github/workflows/monitoring.yml` (ветка `monitoring`).

## Порядок
1. Стеки из практик 2 (`docker compose up -d` в корне) и Mattermost подняты. `docker network ls` → имена сетей; при отличии от `prz2_app_net` / `mattermost_network` задайте `APP_NET_NAME`, `MM_NET_NAME` в `monitoring/.env`.
2. Роль для экспортера: `./scripts/create-exporter-role.sh` (читает `.env`, нужен `PG_EXPORTER_PASSWORD`).
3. `monitoring/.env`: `PG_EXPORTER_PASSWORD`, `GRAFANA_PASSWORD`, `DB_NAME`, `MM_WEBHOOK_URL`.
4. `./scripts/fetch-dashboards.sh` (1860, 11003, 9628) и закоммитить JSON.
5. `docker compose -f monitoring/docker-compose.monitoring.yml up -d`; проверить `http://host:9090/targets` — 4 цели UP.
6. Mattermost: канал `#ops-alerts` → Integrations → Incoming Webhooks → URL в `MM_WEBHOOK_URL`.
   Contact point, политика и правила (`Target down`, `PostgreSQL down`) создаются provisioning-ом (`grafana/provisioning/alerting`). Нажмите Test в Contact points.
7. Демо: `docker stop app-db` → ≤2 мин алерт в Mattermost; `docker start app-db` → Resolved.
8. Секреты GitHub для CI: `PG_EXPORTER_PASSWORD, GRAFANA_PASSWORD, MM_WEBHOOK_URL`. Запустить workflow дважды.

## Исправления по сравнению с текстом задания
- Образ экспортёра: `quay.io/prometheuscommunity/postgres-exporter` (в задании неверный `dcooper/...` и невалидный ключ `image_note`).
- Хост БД — `app-db` (в задании `appdb`, не резолвится).
- Метрики экспортёра называются `pg_up` и `pg_stat_activity_count`, а не `postgres_up` / `postgres_connections`.
- Правило Grafana использует `up == bool 0` + порог `> 0`: выражение `up == 0` возвращает значение 0, и «outside range 0<0» никогда не сработает.
- Grafana подключена к сети Mattermost, иначе не достучится до вебхука.
- Для проверки «≥3 дашборда» в CI нужна авторизация и provisioning дашбордов — добавлены.
- Права доступа: `/:/host:ro,rslave` для node-exporter.

## Предусловие
Стек из практики 2 (контейнеры `app`, `app-db`, compose-проект `prz2`) и Mattermost должны быть запущены на том же хосте. Скрипт `create-exporter-role.sh` читает `.env` приложения (`DB_USER`, `DB_NAME`) — положите его рядом или экспортируйте переменные.
