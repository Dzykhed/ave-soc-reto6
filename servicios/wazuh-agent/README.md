# Wazuh Agent (`UBU-SOC`)

Agente contenedorizado en `UBU-SOC` (`10.10.10.20`) encargado de reenviar los eventos JSON de Suricata IDS (`../suricata/logs/eve.json` $\to$ `/var/log/suricata-ids/eve.json`) hacia `wazuh.manager`.

- [Dockerfile](Dockerfile) — Basado en `ubuntu:24.04` con `wazuh-agent=4.9.0-1` y lectura exclusiva de `/var/log/suricata-ids/eve.json`.
- [docker-compose.yml](docker-compose.yml) — Conectado a la red externa `wazuh_default`, usando `WAZUH_AGENT_NAME=${WAZUH_AGENT_NAME:-UBU-SOC}` y montaje relativo `../suricata/logs:/var/log/suricata-ids:ro`.
