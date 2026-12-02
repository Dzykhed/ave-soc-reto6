# Wazuh SIEM/XDR `4.9.0` (Single-Node en `UBU-SOC`)

Orquestación del núcleo SIEM (`wazuh.manager`, `wazuh.indexer`, `wazuh.dashboard`), generación local de certificados SSL, reglas personalizadas de identidad/UEBA (`100600–100609`) y configuración base del servidor.

## Archivos de este Servicio
- [Dockerfile](Dockerfile) — Basado en `wazuh/wazuh-manager:4.9.0`; copia `config/wazuh_cluster/wazuh_manager.conf` hacia `/var/ossec/etc/ossec.conf`, `rules/ave_identidad_rules.xml` y `rules/local_rules.xml`, ajusta permisos `wazuh:wazuh` y expone `1514/tcp`, `1515/tcp`, `514/udp` y `55000/tcp`.
- [docker-compose.yml](docker-compose.yml) — Stack single-node usando variables de entorno desde `../../.env`.
- [generate-indexer-certs.yml](generate-indexer-certs.yml) — Generador local de certificados SSL/TLS mediante `wazuh/wazuh-certs-generator:0.0.2`.
- [config/README.md](config/README.md) — Configuraciones sanitizadas del Manager, Indexer y Dashboard (`certs.yml`, `wazuh_cluster/`, `wazuh_indexer/`, `wazuh_dashboard/`).
- [rules/ave_identidad_rules.xml](rules/ave_identidad_rules.xml) — Reglas `100600` a `100609` (incluye `100603`/`100604` Nivel 12 y Honeytoken `100609` Nivel 15).
- [rules/local_rules.xml](rules/local_rules.xml) — Regla `100105` (borrado de log Security, Event ID `1102`, Nivel 14).
