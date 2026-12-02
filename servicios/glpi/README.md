# GLPI + MariaDB `10.11` (`UBU-SOC`)

Sistema de inventario de activos municipales (hardware, software, agentes Windows y dispositivos registrados) y gestión de tickets de incidentes.

- [Dockerfile](Dockerfile) — Imagen `diouxx/glpi:latest` con zona horaria `America/Panama` (`UTC-5`).
- [docker-compose.yml](docker-compose.yml) — Orquesta `glpi_db` (`mariadb:10.11`) y `glpi_web` (`8088:80`) usando las variables `GLPI_DB_*` definidas en `../../.env`.
