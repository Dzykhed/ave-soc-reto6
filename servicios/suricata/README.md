# Suricata IDS `7.0.6` (`UBU-SOC`)

Sensor de detección de intrusiones de red en modo `host` (`ens33` por defecto, configurable mediante `SURICATA_IFACE` en `.env`) con escritura de eventos en `./logs/eve.json`.

- [Dockerfile](Dockerfile) — Imagen `jasonish/suricata:7.0.6` con copia de reglas locales.
- [docker-compose.yml](docker-compose.yml) — Capacidades `NET_ADMIN`, `NET_RAW`, `SYS_NICE` y volúmenes `./logs` y `./rules/local.rules`.
- [rules/local.rules](rules/local.rules) — Regla personalizada `sid:1000001` para detección de escaneo ICMP.
