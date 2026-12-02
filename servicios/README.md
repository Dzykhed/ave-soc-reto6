# Servicios, Infraestructura y Configuraciones Reproducibles

Esta carpeta agrupa los archivos reales de despliegue y configuración de todos los nodos y contenedores del **Homelab Istmo SOC (Reto 6 — `ave.local`)**, sin secretos en texto claro y sin servicios ajenos al alcance oficial.

| Servicio / Nodo | Descripción | Acceso Directo |
| :--- | :--- | :--- |
| **Wazuh SIEM/XDR `4.9.0`** | Stack single-node, `ossec.conf` sanitizado, reglas `ave_identidad_rules.xml` (`100600–100609`) y `local_rules.xml` | [servicios/wazuh/](wazuh/README.md) |
| **Wazuh Agent (`UBU-SOC`)** | Agente Docker local que ingiere `eve.json` de Suricata IDS | [servicios/wazuh-agent/](wazuh-agent/README.md) |
| **Suricata IDS `7.0.6`** | Sensor IDS en modo `host` y reglas locales (`sid:1000001`) | [servicios/suricata/](suricata/README.md) |
| **GLPI + MariaDB `10.11`** | Inventario de activos municipales y mesa de tickets del SOC | [servicios/glpi/](glpi/README.md) |
| **GoPhish + MailHog** | Plataforma aislada de simulacros de phishing sin salida SMTP externa | [servicios/concienciacion-gophish-mailhog/](concienciacion-gophish-mailhog/README.md) |
| **FortiGate VM (`FGVM64`)** | Matriz de 3 políticas, VIPs (`VIP-Wazuh`, `VIP-SMB-AD`, `VIP-RDP-AD`) y respaldo sanitizado `.conf` | [servicios/fortigate/](fortigate/README.md) |
| **Windows Server 2022 AD** | Scripts PowerShell (`01`, `02`, `03`, `04`), respaldos GPO (`GPOs_Backup`) y Sysmon (`sysmonconfig-export.xml`) | [servicios/windows-ad/](windows-ad/README.md) |
