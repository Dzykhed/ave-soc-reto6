# Objetivo 03 — Línea Base UEBA y Reglas de Identidad (`100600–100609`)

Acceso directo para demostrar cómo Wazuh SIEM detecta abuso de credenciales válidas por comportamiento y engaño defensivo.

- **Entregable principal:** [Entregable 03 — UEBA, Reglas `100600–100609` y Triage](../../entregables/03-linea-base-ueba-y-reglas-identidad.md)
- **Código XML real en Wazuh:** [ave_identidad_rules.xml](../../servicios/wazuh/rules/ave_identidad_rules.xml) (`100603`/`100604` Nivel 12; `100609` Honeytoken Nivel 15) · [local_rules.xml](../../servicios/wazuh/rules/local_rules.xml)
- **Telemetría Sysmon:** [sysmonconfig-export.xml](../../servicios/windows-ad/sysmon/sysmonconfig-export.xml)
- **Validación paso a paso:** [03-validacion-wazuh-ueba-honeytoken.md](../../paso-a-paso-de-validacion/03-validacion-wazuh-ueba-honeytoken.md)
- **Capturas clave:** [Reglas en Wazuh](../../evidencias/capturas/23-wazuh-reglas-ave-identidad.png) · [Alertas UEBA 100603/100601](../../evidencias/capturas/24-wazuh-ueba-spraying-rdp-100603.png) · [Honeytoken 100609 N15](../../evidencias/capturas/25-wazuh-honeytoken-nivel15-100609.png)
