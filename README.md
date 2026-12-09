# Homelab Istmo SOC — Reto 6: "Credenciales en venta" (`ave.local`)

Repositorio técnico y documental del proyecto final **Técnicas de Seguridad Informática I (EID1067)** — Instituto Técnico Superior Especializado (ITSE), Escuela de Innovación Digital, Grupo **D-CS-4-1** (III Cuatrimestre 2026).

- **Repositorio oficial:** `https://github.com/Dzykhed/ave-soc-reto6`
- **Organización simulada:** Alcaldía de Valle Escondido (dominio `ave.local`, NetBIOS `AVE`)
- **Fecha oficial de entrega:** `09/12/2026`
- **Docente:** Juan Pablo Zelayandia

## Contexto del Reto 6
"Credenciales en venta" en la Alcaldía de Valle Escondido
Historia. Un periodista local avisa a la alcaldía que en un foro se venden "accesos al sistema municipal".
Dos días antes, varios funcionarios recibieron un SMS que suplantaba a Recursos Humanos con un enlace
para "actualizar su planilla". El alcalde teme por los datos personales de los contribuyentes y por la
obligación de reportar el incidente. Nadie sabe qué cuentas están comprometidas.

> **Pregunta Esencial (ABR):** *¿Cómo detectar que un atacante usa credenciales legítimas, cuando para el sistema "parece un empleado"?*
>
> **Respuesta:** Se detecta por su comportamiento, no por su identidad. Aunque la credencial sea válida, un atacante se delata cuando:
> - Actúa distinto a lo normal: horarios raros, accesos a sistemas que el empleado nunca usa, descargas masivas.
> - Accede en un dispositivo nuevo, ubicación o IP inusual.
> - Explora y se mueve lateralmente: busca usuarios, recursos y permisos, o intenta escalar privilegios.
> - Toca señuelos: cuentas o archivos trampa que ningún empleado legítimo debería usar.
>
> Todo esto se vigila con herramientas de análisis de comportamiento (UEBA) y se correlaciona en un SIEM, aplicando el principio de Zero Trust: nunca confiar, siempre verificar, incluso después de autenticarse.
 
---

## Equipo y Roles de Liderazgo

| Integrante | Rol Oficial | Frente Principal en el Repositorio |
| :--- | :--- | :--- |
| **Gilberto Wright** | Ingeniero de Infraestructura Defensiva | `servicios/fortigate/`, `servicios/windows-ad/`, `servicios/` (Docker), [deploy_soc_ubuntu.sh](deploy_soc_ubuntu.sh) |
| **Diego Vallarino** | Analista SOC | `servicios/wazuh/` (`100600–100609`), `servicios/suricata/`, `auditoria/` (PingCastle, Policy Analyzer, CIS-CAT, Lynis) |
| **Jeremy Ballesteros** | Líder de Respuesta y GRC | [BITACORA.md](BITACORA.md), `entregables/` (IRP, Ley 81 (2019), Forense, Tabletop), `programa-concienciacion/`, `evidencias/csv/` |

---

## Arquitectura del Homelab Istmo SOC

![Diagrama de red Reto 6 — Homelab Istmo SOC](evidencias/diagrama-red-reto6.png)

### Infraestructura Real del Reto 6

| Nodo / Máquina | Red / IP | Sistema y Función Exclusiva |
| :--- | :--- | :--- |
| **`FortiGate-VM64`** | `port1` WAN: `172.16.116.128` (`VMnet8`)<br>`port2` LAN: `10.10.10.1` (`VMnet2`) | Firewall perimetral (máx. 3 políticas, `VIP-Wazuh :8443`, `VIP-SMB-AD`/`VIP-RDP-AD` cerradas post-prueba, Syslog `514/UDP` hacia `UBU-SOC`). |
| **`WIN-SRV22` (`WIN-SRV22-EN`)** | `10.10.10.10` (`VMnet2`) | Windows Server 2022 Standard Eval, AD DS `ave.local`, 6 OUs, 3 GPOs (`GPO-01/02/03`), 4 grupos RBAC, 8 usuarios + Honeytoken `svc.respaldo_ad`, Wazuh Agent, Sysmon64, GLPI Agent, PingCastle (`55/100`), Policy Analyzer (`363 ítems`) y FTK Imager. |
| **`UBU-SOC`** | `10.10.10.20` (`VMnet2`) | Ubuntu Server 24.04 LTS + Docker Compose: Wazuh `4.9.0`, Suricata IDS `7.0.6`, GLPI + MariaDB, GoPhish + MailHog (aislado), Wazuh Agent local, CIS-CAT Lite (`61 %`) y Lynis (`61`). |
| **`Kali Linux`** | `172.16.116.x` (`VMnet8`) | Nodo externo encendido únicamente en ventanas controladas de validación (`NetExec`, `smbclient`, `xfreerdp3`). |

---

## Tabla de Servicios Contenerizados (`UBU-SOC` — `10.10.10.20`)

| Servicio | Contenedor(es) | Puertos | Ruta del Stack |
| :--- | :--- | :--- | :--- |
| **Wazuh SIEM/XDR `4.9.0`** | `wazuh.manager`, `wazuh.indexer`, `wazuh.dashboard` | `1514/tcp`, `1515/tcp`, `514/udp`, `9200/tcp`, `55000/tcp`, `8443/tcp` | [servicios/wazuh/](servicios/wazuh/README.md) |
| **Suricata IDS `7.0.6`** | `suricata-ids` | `host` (captura LAN, genera `eve.json`) | [servicios/suricata/](servicios/suricata/README.md) |
| **Wazuh Agent (`UBU-SOC`)** | `wazuh-agent` | Red `wazuh_default` (ingiere `eve.json`) | [servicios/wazuh-agent/](servicios/wazuh-agent/README.md) |
| **GLPI + MariaDB 10.11** | `glpi_web`, `glpi_db` | `8088/tcp` (web), `3306/tcp` (interna) | [servicios/glpi/](servicios/glpi/README.md) |
| **GoPhish + MailHog (Aislado)** | `ave-gophish`, `ave-mailhog` | `3333/tcp`, `8080/tcp` (GoPhish) / `1025/tcp`, `8025/tcp` (MailHog) | [servicios/concienciacion-gophish-mailhog/](servicios/concienciacion-gophish-mailhog/README.md) |

---

## Resumen de Resultados Verificados

| Indicador / Capacidad | Resultado Medido | Evidencia |
| :--- | :--- | :--- |
| **Postura CIS `WIN-SRV22-EN`** | `31 %` (`113 Passed`) $\to$ `39 %` (`142 Passed`, `+29` controles) | [Entregable 04](entregables/04-postura-hardening-10-controles.md) |
| **10 Controles Priorizados** | `10/10` en estado `CUMPLE` (`C-01` a `C-10`) | [Verificación PS](evidencias/capturas/18-powershell-verificacion-10-controles.png) |
| **Postura `UBU-SOC`** | CIS-CAT Lite `60.57 %` (`61 %`) y Lynis `61 / 100` (`255` pruebas) | [auditoria/lynis/](auditoria/README.md) |
| **Salud Active Directory** | PingCastle `Domain Risk Level: 55 / 100` (`Trusts: 0/100`) | [ad_hc_ave.local.html](auditoria/pingcastle/ad_hc_ave.local.html) |
| **Análisis de GPOs** | `363` ítems comparados vs `MS-WS2022-Baseline` | [auditoria/policy-analyzer/](auditoria/README.md) |
| **Reglas Wazuh / UEBA** | `100600–100609` (`100603` y `100604` Nivel 12; `100609` Honeytoken Nivel 15) | [ave_identidad_rules.xml](servicios/wazuh/rules/ave_identidad_rules.xml) |
| **Simulacro Concienciación** | `3 de 3` enviados, `3 de 3` abiertos, **`3 de 3 (muestra piloto n = 3, solo indicativa)`** clics, `0` datos enviados | [programa-concienciacion/](programa-concienciacion/README.md) |
| **Forense DFIR y Custodia** | `5` artefactos sellados SHA-256 (`WIN-SRV22-EN_RAM.mem`, `2048 MB`) | [Cadena_Custodia_SHA256.csv](evidencias/csv/Cadena_Custodia_SHA256.csv) |
| **Tabletop CISA** | `MTTD: 1.5 min` \| `MTTC: 8.0 min` \| `MTTR: 22.0 min` (escenario tabletop) | [Entregable 07](entregables/07-acta-tabletop-mttd-mttr.md) |

---

## Despliegue Rápido

### 1. En `UBU-SOC` (Ubuntu Server 24.04 LTS — `10.10.10.20`)
```bash
git clone https://github.com/Dzykhed/ave-soc-reto6.git
cd ave-soc-reto6
cp .env.example .env
# Editar .env con contraseñas reales antes de ejecutar
chmod +x deploy_soc_ubuntu.sh
./deploy_soc_ubuntu.sh
```

### 2. En `WIN-SRV22` (Windows Server 2022 — `10.10.10.10`, PowerShell Administrador)
```powershell
# 1. Crear estructura AD (6 OUs, 4 grupos RBAC, 8 cuentas y Honeytoken)
.\servicios\windows-ad\scripts\01_Despliegue_AD_AVE.ps1

# 2. Aplicar endurecimiento CIS reproducible sobre ave.local
.\servicios\windows-ad\scripts\02_Hardening_CIS_AVE.ps1

# 3. Verificar en consola los 10 controles críticos CIS (C01-C10)
.\servicios\windows-ad\scripts\04_Verificacion_10_Controles_AVE.ps1

# 4. Exportar registros .evtx, snapshots AD/GPO y calcular SHA-256
.\servicios\windows-ad\scripts\03_Adquisicion_Forense_SHA256.ps1
```

> **Todos los comandos paso a paso (Linux, Windows, FortiGate y Kali):** consulta [paso-a-paso-de-validacion/](paso-a-paso-de-validacion/README.md) junto con cada captura de respaldo en [evidencias/capturas/](evidencias/capturas/README.md).

---

## Mapa de Navegación por Carpeta

| Carpeta / Archivo | Propósito Principal | Enlace Directo |
| :--- | :--- | :--- |
| **Bitácora (Entregable 00)** | Semanas 9–13 ABR, reglas éticas y tabla de 7 pruebas | [BITACORA.md](BITACORA.md) |
| **Informe Técnico** | Consolidado técnico de arquitectura, reglas, comandos y evidencias | [informe-tecnico/](informe-tecnico/README.md) |
| **Entregables (01–08)** | Documentos oficiales completos en Markdown | [entregables/](entregables/README.md) |
| **Programa de Concienciación** | Plan periódico cada 6 meses, cápsula de 5 min y simulacro GoPhish | [programa-concienciacion/](programa-concienciacion/README.md) |
| **Objetivos (Acceso Defensa)** | Guías rápidas por objetivo temático para la sustentación | [objetivos/](objetivos/README.md) |
| **Paso a Paso de Validación** | Comandos exactos por máquina para reproducir cada prueba | [paso-a-paso-de-validacion/](paso-a-paso-de-validacion/README.md) |
| **Servicios e Infraestructura** | Dockerfiles, `docker-compose.yml`, FortiGate sanitizado, AD y reglas Wazuh | [servicios/](servicios/README.md) |
| **Auditoría de Postura** | Reportes reales de Lynis, PingCastle y Policy Analyzer | [auditoria/](auditoria/README.md) |
| **Evidencias** | Diagramas, gráfica corregida, 48 capturas limpias y CSVs SHA-256 | [evidencias/](evidencias/README.md) |
