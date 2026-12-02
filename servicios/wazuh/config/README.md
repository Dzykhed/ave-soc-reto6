# Configuración de Wazuh Single-Node (Sanitizada)

Todos los archivos de configuración base del stack `wazuh-single-node` se encuentran integrados y sanitizados (sin certificados `.pem`/`.key`/`.crt` ni claves en texto claro):

- [certs.yml](certs.yml) — Topología de certificados para `wazuh.indexer`, `wazuh.manager` y `wazuh.dashboard`.
- [wazuh_cluster/wazuh_manager.conf](wazuh_cluster/wazuh_manager.conf) — Configuración principal de `wazuh.manager` con Syslog `514/UDP` habilitado y clave de clúster redactada (`<key>REEMPLAZAR_CLAVE_CLUSTER_32HEX</key>`).
- [ossec.conf](ossec.conf) — Copia sanitizada equivalente de configuración del Manager.
- [wazuh_dashboard/opensearch_dashboards.yml](wazuh_dashboard/opensearch_dashboards.yml) — Configuración HTTPS del Dashboard en puerto interno `5601` (publicado como `8443`).
- [wazuh_dashboard/wazuh.yml](wazuh_dashboard/wazuh.yml) — Conexión hacia la API (`https://wazuh.manager:55000`) con placeholder `REEMPLAZAR_WAZUH_API_PASSWORD`.
- [wazuh_indexer/wazuh.indexer.yml](wazuh_indexer/wazuh.indexer.yml) — Configuración `single-node` de OpenSearch / Wazuh Indexer.
- [wazuh_indexer/internal_users.yml](wazuh_indexer/internal_users.yml) — Usuarios internos con hashes bcrypt de demostración (regenerar con `hash.sh` antes de producción).

> **Generación de certificados:** Al ejecutar `../../deploy_soc_ubuntu.sh` en `UBU-SOC`, `../generate-indexer-certs.yml` crea `wazuh_indexer_ssl_certs/` localmente (excluido del repositorio mediante `.gitignore`).
