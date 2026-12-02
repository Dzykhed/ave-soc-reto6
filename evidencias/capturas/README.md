# Galería de Capturas Organizadas por Bloque Temático

Todas las evidencias visuales del proyecto **Reto 6 (`ave.local`)**, agrupadas por bloque para apertura rápida durante la defensa.

---

## Bloque 1 — Perímetro FortiGate, Conectividad y Active Directory (`ave.local`)

| # | Descripción | Archivo |
| :-: | :--- | :--- |
| 01 | Interfaces físicas FortiGate (`port1` WAN, `port2` LAN, `port3` DMZ) | [01-fortigate-interfaces.png](01-fortigate-interfaces.png) |
| 02 | Ruta estática por defecto (`0.0.0.0/0 -> 172.16.116.2`) | [02-fortigate-ruta-estatica.png](02-fortigate-ruta-estatica.png) |
| 03 | Política `Permite_LAN_Internet` (`port2 -> port1`) | [03-fortigate-politica-lan-internet.png](03-fortigate-politica-lan-internet.png) |
| 04 | Eventos Syslog FortiGate (`514/UDP`) en Wazuh SIEM (`29` hits) | [04-fortigate-syslog-wazuh.png](04-fortigate-syslog-wazuh.png) |
| 05 | Conectividad LAN y servicio `WazuhSvc` en `WIN-SRV22` | [05-win-srv22-conectividad-wazuhsvc.png](05-win-srv22-conectividad-wazuhsvc.png) |
| 06 | Servidor local `WIN-SRV22` en dominio `ave.local` | [06-win-srv22-servidor-local-ave.png](06-win-srv22-servidor-local-ave.png) |
| 07 | Servicios `Sysmon64` y `WazuhSvc` activos + eventos Sysmon | [07-win-srv22-sysmon-wazuhsvc.png](07-win-srv22-sysmon-wazuhsvc.png) |
| 08 | Árbol de 6 OUs en ADUC (`Alcaldia_Valle_Escondido`) | [08-aduc-estructura-6-ous.png](08-aduc-estructura-6-ous.png) |

---

## Bloque 2 — Postura de Seguridad, Hardening CIS, PingCastle y Policy Analyzer

| # | Descripción | Archivo |
| :-: | :--- | :--- |
| 09 | Postura inicial Wazuh SCA (`31 %`, `113 Passed / 246 Failed`) | [09-wazuh-sca-inicial-31.png](09-wazuh-sca-inicial-31.png) |
| 10 | Postura final Wazuh SCA en `WIN-SRV22-EN` (`39 %`, `142 Passed`, `+29`) | [10-wazuh-sca-final-39.png](10-wazuh-sca-final-39.png) |
| 11 | CIS-CAT Lite terminal en `UBU-SOC` (`149.0 / 246.0 = 60.57 %`) | [11-ciscat-ubuntu-terminal-61.png](11-ciscat-ubuntu-terminal-61.png) |
| 12 | CIS-CAT Lite reporte HTML (`61 % Score`) | [12-ciscat-ubuntu-reporte-html.png](12-ciscat-ubuntu-reporte-html.png) |
| 13 | Lynis en `UBU-SOC` (`Hardening index: 61`, `255` pruebas) | [13-lynis-ubuntu-hardening-61.png](13-lynis-ubuntu-hardening-61.png) |
| 14 | PingCastle AD Health Check (`Domain Risk Level: 55/100`) | [14-pingcastle-salud-ad-55.png](14-pingcastle-salud-ad-55.png) |
| 15 | Policy Analyzer — Carpetas `AVE_GPO_Backup` y `WS2022_Baseline` | [15-policy-analyzer-carpetas.png](15-policy-analyzer-carpetas.png) |
| 16 | Policy File Importer | [16-policy-analyzer-importer.png](16-policy-analyzer-importer.png) |
| 17 | Comparativa de `363` ítems en Microsoft Policy Analyzer | [17-policy-analyzer-comparativa-363.png](17-policy-analyzer-comparativa-363.png) |
| 18 | Verificación PowerShell de los 10 controles CIS (`CUMPLE`) | [18-powershell-verificacion-10-controles.png](18-powershell-verificacion-10-controles.png) |
| 19 | Consola GPMC (`GPO-01`, `GPO-02`, `GPO-03`) | [19-gpmc-consola-gpos-ave.png](19-gpmc-consola-gpos-ave.png) |
| 20 | `Default Domain Policy` — estado previo (`12` car. / `15 min`) anterior a `GPO-01` final (`14` car. / `30 min`) | [20-gpo-default-domain-estado-previo.png](20-gpo-default-domain-estado-previo.png) |
| 21 | `Default Domain Policy` — directiva Kerberos | [21-gpo-default-domain-kerberos.png](21-gpo-default-domain-kerberos.png) |

---

## Bloque 3 — Reglas Wazuh, UEBA, Honeytoken y Pruebas Controladas

| # | Descripción | Archivo |
| :-: | :--- | :--- |
| 22 | Diagrama de flujo del Playbook IRP (`NIST SP 800-61 Rev. 3`) | [22-playbook-flujo-irp.png](22-playbook-flujo-irp.png) |
| 23 | Reglas `ave_identidad_rules.xml` cargadas en Wazuh | [23-wazuh-reglas-ave-identidad.png](23-wazuh-reglas-ave-identidad.png) |
| 24 | Alertas UEBA (`100603` Nivel 12 RDP horario, `100601` N12 Spraying, `100606`, `100608`) | [24-wazuh-ueba-spraying-rdp-100603.png](24-wazuh-ueba-spraying-rdp-100603.png) |
| 25 | Alerta Honeytoken Nivel 15 (`100609` — `svc.respaldo_ad`, `5` hits) | [25-wazuh-honeytoken-nivel15-100609.png](25-wazuh-honeytoken-nivel15-100609.png) |
| 26 | Emulación Atomic Red Team `T1136.002` + Cleanup | [26-atomic-red-team-t1136-002.png](26-atomic-red-team-t1136-002.png) |
| 27 | Alerta `100605` (N11) — Creación de cuenta `atomic.backdoor` (`4720`) | [27-wazuh-alerta-100605-atomic.png](27-wazuh-alerta-100605-atomic.png) |
| 28 | Alerta `100607` (N15) — Adición a `Domain Admins` (`4728`) | [28-wazuh-alerta-100607-domain-admins.png](28-wazuh-alerta-100607-domain-admins.png) |
| 29 | Detalle JSON de alerta `100607` | [29-wazuh-alerta-100607-detalle.png](29-wazuh-alerta-100607-detalle.png) |
| 30 | Detalle JSON de alerta `100608` (`4672` por `soporte.ext`) | [30-wazuh-alerta-100608-detalle.png](30-wazuh-alerta-100608-detalle.png) |
| 31 | Vista correlacionada de eventos de identidad (`100600`, `100603`, `100605`, `100606`, `100607`, `100608`) | [31-wazuh-eventos-identidad-correlacion.png](31-wazuh-eventos-identidad-correlacion.png) |
| 32 | Kali Linux — *Password Spraying* con `nxc smb` (`Verano2026!`) | [32-kali-netexec-password-spraying.png](32-kali-netexec-password-spraying.png) |
| 33 | Kali Linux — Bloqueo al 5.º intento (`STATUS_ACCOUNT_LOCKED_OUT` en `g.frias`) | [33-kali-netexec-bloqueo-gfrias.png](33-kali-netexec-bloqueo-gfrias.png) |
| 34 | Kali Linux — Confirmación con `smbclient` (`NT_STATUS_ACCOUNT_LOCKED_OUT`) | [34-kali-smbclient-locked-out.png](34-kali-smbclient-locked-out.png) |
| 35 | Wazuh — Correlación `100600` (N6), `100601` (N12) y `60115` (N9 bloqueo) | [35-wazuh-alerta-100601-60115.png](35-wazuh-alerta-100601-60115.png) |
| 36 | Kali Linux — Acceso RDP fuera de horario con `xfreerdp3` (`m.solis`) | [36-kali-xfreerdp3-rdp-fuera-horario.png](36-kali-xfreerdp3-rdp-fuera-horario.png) |

---

## Bloque 4 — Respuesta Forense DFIR, Cadena SHA-256 y Tabletop MTTD / MTTR

| # | Descripción | Archivo |
| :-: | :--- | :--- |
| 37 | Limpieza `Unlock-ADAccount`, espacio libre y exportación `.evtx`/snapshots | [37-dfir-limpieza-evtx-snapshots.png](37-dfir-limpieza-evtx-snapshots.png) |
| 38 | Adquisición RAM (`2048 MB`) con Exterro FTK Imager `v8.3.1.6` | [38-dfir-ftk-imager-ram-2gb.png](38-dfir-ftk-imager-ram-2gb.png) |
| 39 | Tabla de hashes SHA-256 y `Cadena_Custodia_SHA256.csv` | [39-dfir-cadena-custodia-sha256.png](39-dfir-cadena-custodia-sha256.png) |
| 40 | Gráfica Tabletop — `MTTD 1.5 min`, `MTTC 8.0 min`, `MTTR 22.0 min` vs SLA | [40-tabletop-grafica-mttd-mttc-mttr.png](40-tabletop-grafica-mttd-mttc-mttr.png) |

---

## Bloque 5 — Programa de Concienciación (`GoPhish` + `MailHog` Aislado)

| # | Descripción | Archivo |
| :-: | :--- | :--- |
| 41 | Embudo de resultados de campaña piloto `Simulacro_Phishing_AVE` | [41-gophish-embudo-resultados.png](41-gophish-embudo-resultados.png) |
| 42 | Despliegue Docker de `ave-mailhog` y `ave-gophish` en `UBU-SOC` | [42-gophish-mailhog-despliegue-docker.png](42-gophish-mailhog-despliegue-docker.png) |
| 43 | Configuración de campaña `Simulacro_Phishing_AVE` | [43-gophish-configuracion-campana.png](43-gophish-configuracion-campana.png) |
| 44 | Envío inicial `3 de 3` correos en GoPhish | [44-gophish-envio-inicial-3-de-3.png](44-gophish-envio-inicial-3-de-3.png) |
| 45 | Bandeja local de MailHog (`http://10.10.10.20:8025`) | [45-mailhog-bandeja-local.png](45-mailhog-bandeja-local.png) |
| 46 | Contenido de correo simulado capturado localmente en MailHog | [46-mailhog-contenido-correo-simulado.png](46-mailhog-contenido-correo-simulado.png) |
| 47 | Página de aterrizaje educativa (`Concienciacion_AVE`) | [47-gophish-pagina-educativa.png](47-gophish-pagina-educativa.png) |
| 48 | Métricas finales en GoPhish (`3 de 3` abiertos, `3 de 3` clics, `0` datos enviados) | [48-gophish-metricas-finales-3-de-3.png](48-gophish-metricas-finales-3-de-3.png) |
