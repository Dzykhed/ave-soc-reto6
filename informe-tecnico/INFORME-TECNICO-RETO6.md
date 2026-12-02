# Informe Técnico Consolidado — Homelab Istmo SOC (`ave.local`)

**Proyecto:** EID1067 — Reto 6: «Credenciales en venta» (Alcaldía de Valle Escondido)  
**Repositorio Oficial:** `https://github.com/Dzykhed/ave-soc-reto6`  
**Fecha oficial de entrega:** `02/12/2026` | **Grupo:** D-CS-4-1 | **Docente:** Juan Pablo Zelayandia  
**Equipo:** Gilberto Wright (Infraestructura Defensiva), Diego Vallarino (Analista SOC), Jeremy Ballesteros (Líder de Respuesta y GRC)

---

## 1. Arquitectura Técnica de Despliegue

El entorno defensivo opera en VMware Workstation segmentado en dos redes virtuales principales (`VMnet8` WAN `172.16.116.0/24` y `VMnet2` LAN `10.10.10.0/24` sin DHCP) bajo el control del firewall perimetral `FortiGate-VM64` (`v7.4.12`).

![Diagrama de red Reto 6](../evidencias/diagrama-red-reto6.png)

| Nodo | IP / Interfaz | Sistema Operativo | Servicios Activos del Reto 6 |
| :--- | :--- | :--- | :--- |
| **`FortiGate-VM64`** | `port1`: `172.16.116.128`<br>`port2`: `10.10.10.1`<br>`port3`: Reservada DMZ | FortiOS `7.4.12` (Eval) | 3 políticas (`Permite_LAN_Internet`, `Entrada_Servicios_SOC`, `WAN_a_LAN` deshabilitada), VIPs (`VIP-Wazuh :8443`, `VIP-SMB-AD`, `VIP-RDP-AD`), Syslog `514/UDP` $\to$ `10.10.10.20`. |
| **`WIN-SRV22-EN`** | `10.10.10.10/24` (`VMnet2`) | Windows Server 2022 Standard Eval (EN) | AD DS (`ave.local`), DNS, 6 OUs, 4 grupos RBAC, 8 cuentas + Honeytoken `svc.respaldo_ad`, 3 GPOs (`GPO-01/02/03`), `Sysmon64`, `WazuhSvc 4.9.0`, `GLPI Agent`. |
| **`UBU-SOC`** | `10.10.10.20/24` (`VMnet2`) | Ubuntu Server 24.04 LTS (`+8 GB Swap`, `vm.max_map_count=262144`) | Docker Compose: Wazuh `4.9.0` (`:8443`, `:1514`, `:1515`, `:514/udp`), Suricata `7.0.6` (`host`), `wazuh-agent` (`UBU-SOC`), GLPI + MariaDB (`:8088`), GoPhish + MailHog aislado (`:3333`, `:8080`, `:1025`, `:8025`). |
| **`Kali Linux`** | `172.16.116.x` (`VMnet8`) | Kali Linux 64-bit | Nodo de validación ofensiva encendido exclusivamente en pruebas (`NetExec`, `smbclient`, `xfreerdp3`). |

---

## 2. Configuración Perimetral (`FortiGate-VM64`)

1. **Política 1 — `Permite_LAN_Internet`:** `port2 -> port1`, `ACCEPT`, NAT habilitado, `logtraffic all`. Permite descarga de imágenes Docker y actualizaciones.
2. **Política 2 — `Entrada_Servicios_SOC`:** `port1 -> port2`, `all -> VIP-Wazuh (:8443)`, `ACCEPT`, NAT deshabilitado, `logtraffic all`. Publica únicamente el Dashboard de Wazuh, eliminando conflictos sobre el puerto `8080/TCP` usado internamente por GoPhish.
3. **Política 3 — `WAN_a_LAN`:** `port1 -> port2`, `all -> VIP-SMB-AD (:445), VIP-RDP-AD (:3389)`, `ACCEPT`, NAT deshabilitado (`preserve source IP` para trazabilidad UEBA `100604`), **deshabilitada tras concluir pruebas**.
4. **Telemetría Syslog (`514/UDP`):** Enviada desde el plano de gestión hacia `10.10.10.20` (`facility local7`), validada con **29 eventos** en Wazuh (`81620`, `81638`).

Archivos fuente sanitizados: [fortigate_ave_sanitized.conf](../servicios/fortigate/fortigate_ave_sanitized.conf) y [politicas_y_vips.md](../servicios/fortigate/politicas_y_vips.md).

---

## 3. Orquestación Docker en `UBU-SOC` (`10.10.10.20`)

El despliegue reproducible se ejecuta desde [deploy_soc_ubuntu.sh](../deploy_soc_ubuntu.sh) apoyado en `.env` (plantilla en [.env.example](../.env.example)), levantando en orden:
1. [servicios/wazuh/](../servicios/wazuh/README.md) — `wazuh.manager`, `wazuh.indexer` (heap `-Xms768m -Xmx768m`), `wazuh.dashboard` (`8443:5601`).
2. [servicios/suricata/](../servicios/suricata/README.md) — `suricata-ids` (`jasonish/suricata:7.0.6`, `network_mode: host`, regla `sid:1000001`).
3. [servicios/glpi/](../servicios/glpi/README.md) — `glpi_db` (`mariadb:10.11`) y `glpi_web` (`diouxx/glpi:latest`, `8088:80`).
4. [servicios/concienciacion-gophish-mailhog/](../servicios/concienciacion-gophish-mailhog/README.md) — `ave-mailhog` (`1025`, `8025`) y `ave-gophish` (`3333`, `8080`).
5. [servicios/wazuh-agent/](../servicios/wazuh-agent/README.md) — `wazuh-agent` (`UBU-SOC`) en red `wazuh_default` leyendo `../suricata/logs/eve.json`.

### Comandos Técnicos Esenciales en `UBU-SOC` y Wazuh SIEM

```bash
# Ajustar memoria virtual para OpenSearch / Wazuh Indexer
sudo sysctl -w vm.max_map_count=262144

# Verificar contenedores activos y sus puertos
docker ps -a --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"

# Inspeccionar IPs internas de contenedores en ejecución
docker inspect -f '{{.Name}} - {{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' $(docker ps -q)

# Verificar puertos escuchando en UBU-SOC
ss -tulpn | grep -E "8443|3333|8025|8080|8088|514"

# Comprobar demonios del Manager y estado del agente WIN-SRV22-EN
WAZUH_MGR=$(docker ps -qf name=manager | head -n 1)
docker exec "$WAZUH_MGR" /var/ossec/bin/wazuh-control status
docker exec "$WAZUH_MGR" /var/ossec/bin/agent_control -l
docker exec "$WAZUH_MGR" grep -A 8 "<remote>" /var/ossec/etc/ossec.conf
docker exec "$WAZUH_MGR" cat /var/ossec/etc/rules/ave_identidad_rules.xml

# Ver logs de Suricata IDS e ingestión JSON
docker logs --tail 20 $(docker ps -qf name=suricata | head -n 1)
tail -n 10 servicios/suricata/logs/eve.json
```

**Filtros DQL para Threat Hunting en Wazuh Dashboard:**
- Todas las reglas del Reto 6: `rule.id: (100600 OR 100601 OR 100603 OR 100604 OR 100605 OR 100606 OR 100607 OR 100608 OR 100609 OR 60115)`
- Alertas críticas Nivel 15: `rule.id: (100609 OR 100607)`
- Desviaciones UEBA: `rule.id: (100601 OR 100603 OR 100604)`
- Eventos Windows nativos: `data.win.system.eventID: (4624 OR 4625 OR 4672 OR 4720 OR 4728 OR 4732 OR 4740)`
- Telemetría FortiGate: `rule.id: (81620 OR 81638)`

---

## 4. Active Directory (`ave.local`), Hardening CIS y Reglas de Identidad

### 4.1 Estructura AD, GPOs y Endurecimiento (`WIN-SRV22-EN`)
- **6 OUs bajo `OU=Alcaldia_Valle_Escondido,DC=ave,DC=local`:** `Tecnologia_TI`, `Despacho_Alcalde`, `Finanzas_y_Planilla`, `Recursos_Humanos`, `Atencion_Contribuyente` y `Grupos_Municipales`.
- **4 grupos RBAC:** `GRP_TI_Soporte`, `GRP_Alcaldia_Empleados`, `GRP_Acceso_RDP` (vinculado a `Remote Desktop Users`) y `GRP_RRHH_Planilla`.
- **8 usuarios + 1 Honeytoken:** `g.wright`, `d.vallarino`, `j.ballesteros`, `a.caballero`, `m.solis`, `g.frias`, `n.perea`, `j.leon` y `svc.respaldo_ad` (Honeytoken).
- **Directivas y scripts:** [01_Despliegue_AD_AVE.ps1](../servicios/windows-ad/scripts/01_Despliegue_AD_AVE.ps1), [02_Hardening_CIS_AVE.ps1](../servicios/windows-ad/scripts/02_Hardening_CIS_AVE.ps1), respaldos en [GPOs_Backup](../servicios/windows-ad/backups/GPOs_Backup/manifest.xml) (`MinimumPasswordLength=14`, `PasswordHistorySize=24`, `LockoutBadCount=5`, `LockoutDuration=30`, `ResetLockoutCount=30`), `AuditPol_Actual.txt` y `sysmonconfig-export.xml`.

```powershell
# Verificación rápida de estructura AD, política efectiva y controles CIS en WIN-SRV22-EN
Get-ADUser -Filter * -SearchBase "OU=Alcaldia_Valle_Escondido,DC=ave,DC=local" -Properties Department,LockedOut,PasswordLastSet | ft SamAccountName,Department,Enabled,LockedOut -AutoSize
Get-ADGroupMember "Domain Admins" | ft Name,SamAccountName
Get-ADDefaultDomainPasswordPolicy | fl MinPasswordLength,PasswordHistoryCount,ComplexityEnabled,MaxPasswordAge,LockoutThreshold,LockoutDuration
Get-SmbServerConfiguration | fl RequireSecuritySignature,EnableSMB1Protocol
Get-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Control\Lsa" | fl LmCompatibilityLevel,RestrictAnonymous,RestrictAnonymousSAM,RunAsPPL
Get-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server\WinStations\RDP-Tcp" | fl UserAuthentication
Get-Service Sysmon64,WazuhSvc | ft Name,Status,StartType
```

### 4.2 Reglas Personalizadas Wazuh (`100600–100609`) y Coherencia UEBA
- `100600` (N6): Fallo `4625` individual.
- `100601` (N12): *Password Spraying* (`5+` eventos `4625` en `120s`).
- `100602` (N7): Inicio de sesión RDP exitoso (`4624` tipo `10`).
- `100603` (**Nivel 12**): Acceso RDP fuera de horario laboral (`L–V 08:00–16:00 UTC-5`).
- `100604` (**Nivel 12**): Acceso RDP desde IP externa fuera de `10.10.10.0/24`.
- `100605` (N11): Creación de cuenta (`4720`).
- `100606` (N11): Adición de miembro a grupo de seguridad (`4728`/`4732`).
- `100607` (N15): Escalada a grupo privilegiado (`Domain Admins` / `Administrators` / `Enterprise Admins`).
- `100608` (N9): Inicio de sesión con privilegios especiales (`4672`).
- `100609` (**Nivel 15**): Cualquier intento de autenticación sobre el Honeytoken `svc.respaldo_ad` (`4624|4625|4768|4769|4771|4776`).

---

## 5. Resultados Consolidados de Auditoría, DFIR y Piloto de Concienciación

- **Postura `WIN-SRV22-EN`:** Wazuh SCA `31 %` (`113 Passed`) $\to$ `39 %` (`142 Passed`, `+29` controles); `10/10` controles CIS verificados; PingCastle `55/100` (`Trusts: 0/100`); Policy Analyzer `363` ítems comparados vs `MS-WS2022-Baseline`.
- **Postura `UBU-SOC`:** CIS-CAT Lite `60.57 %` (`61 %`, `149/246`) y Lynis `Hardening Index 61 / 100` (`255` pruebas).
- **Evidencia Forense DFIR:** RAM (`2048 MB` con FTK Imager `8.3.1.6`), `Security_WIN-SRV22-EN.evtx` (`10.07 MB`), `Sysmon_WIN-SRV22-EN.evtx` (`5.07 MB`), `GPOs_Snapshot.csv` y `Domain_Admins_Snapshot.csv` sellados con SHA-256 en [Cadena_Custodia_SHA256.csv](../evidencias/csv/Cadena_Custodia_SHA256.csv).
- **Simulacro Piloto GoPhish + MailHog (aislado):** `3 de 3` enviados, `3 de 3` abiertos, **`3 de 3 (muestra piloto n = 3, solo indicativa)`** clics, `0` datos enviados.

*(Para procedimientos paso a paso por máquina ver [paso-a-paso-de-validacion/](../paso-a-paso-de-validacion/README.md) y galería completa en [evidencias/capturas/](../evidencias/capturas/README.md)).*
