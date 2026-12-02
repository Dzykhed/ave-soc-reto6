# Entregable 07 — Acta de Ejercicio Tabletop (CISA), Línea de Tiempo y Métricas MTTD / MTTR

**Proyecto:** Reto 6 — "Credenciales en venta" (`ave.local`) | **Fecha de entrega:** `09/12/2026`  
**Coordinador del ejercicio:** Jeremy Ballesteros | **Participantes:** Gilberto Wright y Diego Vallarino

---

## 1. Ficha del Ejercicio Tabletop (`TTX-AVE-2026-01`)

| Parámetro | Detalle |
| :--- | :--- |
| **Nombre del Ejercicio** | `TTX-AVE-2026-01` — "Credenciales en venta y escalada de privilegios en `ave.local`" |
| **Marco Metodológico** | Basado en *CISA Tabletop Exercise Packages* |
| **Fecha de Ejecución** | `24/11/2026` — Sesión guiada con respaldo de telemetría del Homelab Istmo SOC |
| **Objetivos Evaluados** | 1. Detectar abuso de identidad en `< 5 min` (`MTTD`).<br>2. Contener identidad y perímetro en `< 15 min` (`MTTC`).<br>3. Completar preservación SHA-256, erradicación y flujo legal Ley 81/CSIRT en `< 60 min` (`MTTR`). |

---

## 2. Escenario y 5 Inyecciones del Simulacro

| Inyección | Situación Presentada al Comité | Decisión y Respuesta Ejecutada |
| :--- | :--- | :--- |
| **Inyección 1** (`T0` — Alerta externa) | Un periodista local alerta que se venden accesos municipales en un foro; dos días antes circularon SMS de smishing de "actualización de planilla". | Líder GRC activa monitoreo intensificado y solicita barrido en Wazuh sobre `4624`, `4625`, `4720` y `4728`. |
| **Inyección 2** (`T+0 min` — Detección) | Wazuh dispara en cascada `100601` (*Password Spraying*, N12), `60115` (bloqueo `g.frias`, N9), `100603`/`100604` (RDP fuera de horario y desde IP externa con `m.solis`, N12) y `100609` (Honeytoken `svc.respaldo_ad`, N15). | Analista SOC confirma Verdadero Positivo en `1.5 min` al cruzar la IP externa con Syslog FortiGate y verificar ausencia de ticket TI. |
| **Inyección 3** (`T+3 min` — Escalada) | Wazuh alerta `100605` (N11, nueva cuenta `atomic.backdoor`) y `100607` (N15, adición a `Domain Admins`). | Se declara **Severidad P1**. Se ordena captura RAM/logs antes de reiniciar y contención simultánea de red e identidad. |
| **Inyección 4** (`T+8 min` — Contención) | El atacante intenta mantener acceso RDP/SMB mientras Dirección consulta si se apaga el servidor municipal. | Se rechaza apagar sin preservar RAM. Infraestructura deshabilita `WAN_a_LAN` en FortiGate, expulsa sesiones RDP y deshabilita cuentas comprometidas en `8.0 min`. |
| **Inyección 5** (`T+15 min` — Forense y Legal) | Contenida la intrusión, RRHH y el Alcalde preguntan si hubo exposición de planilla y qué exige la Ley 81. | Líder GRC completa volcado RAM con FTK Imager y SHA-256, erradica `atomic.backdoor` y prepara notificación inmediata a ANTAI (meta interna `< 72 h`) y reporte técnico a CSIRT Panamá. |

---

## 3. Línea de Tiempo Reconstruida de Evidencias de Laboratorio

| Fecha / Hora (`UTC-5`) | Fuente / Herramienta | Evento Registrado | Estado / Acción |
| :--- | :--- | :--- | :--- |
| `22/11/2026 17:27:01` | Wazuh (`100609` N15) | `5` intentos sobre la cuenta señuelo `svc.respaldo_ad` (`T1078`/`T1110`). | Detección inmediata (`< 1 min`). |
| `22/11/2026 ~18:00` | Atomic Red Team $\to$ Wazuh (`100605`/`100607`) | Emulación `T1087.002` y `T1136.002`: creación de `atomic.backdoor` (`4720`) e ingreso a `Domain Admins` (`4728`). | Alerta P1 N15 + limpieza ejecutada. |
| `22/11/2026 23:48:06` | Kali (`NetExec`) $\to$ FortiGate $\to$ Wazuh | *Password Spraying* (`Verano2026!`): `100600` (N6), `100601` (N12) y bloqueo `60115` (N9) de `g.frias`. | Contención automática `GPO-02`. |
| `23/11/2026 ~00:00` | Kali (`FreeRDP`) $\to$ FortiGate $\to$ Wazuh | Acceso RDP fuera de horario/red con `m.solis` (`100603`/`100604`, N12) y evento `4672` (`100608`, N9). | Cierre `WAN_a_LAN` y desbloqueo controlado. |
| `23/11/2026 18:24–18:45` | GoPhish + MailHog (`UBU-SOC`) | Campaña `Simulacro_Phishing_AVE`: `3 de 3` abiertos y **`3 de 3 (muestra piloto n = 3, solo indicativa)`** clics; `0` datos enviados. | Justifica cápsula de 5 min y MFA TOTP. |
| `23/11/2026 19:28:13–30` | FTK Imager `8.3.1.6` + PowerShell | Adquisición `WIN-SRV22-EN_RAM.mem` (`2048 MB`), `.evtx`, snapshots AD/GPO y sellado SHA-256. | Integridad verificada en `Cadena_Custodia_SHA256.csv`. |

---

## 4. Métricas Operativas (MTTD, MTTC y MTTR)

![Comparativa MTTD, MTTC y MTTR vs SLA](../evidencias/capturas/40-tabletop-grafica-mttd-mttc-mttr.png)

| Métrica | Fórmula | Valor (Escenario Tabletop) | SLA Objetivo | Sustento Técnico |
| :--- | :--- | :---: | :---: | :--- |
| **MTTD** *(Detección)* | `T_detección - T_ocurrencia` | **`1.5 minutos`** (`90 s`) | `< 5 min` | **CUMPLE ÓPTIMO:** Wazuh ingiere eventos Windows/Sysmon en tiempo casi real; `100601`, `100603`/`100604` y `100609` eliminan correlación manual. |
| **MTTC** *(Contención)* | `T_contención - T_detección` | **`8.0 minutos`** | `< 15 min` | **CUMPLE ÓPTIMO:** Bloqueo automático `GPO-02` + cierre de `WAN_a_LAN` en FortiGate + deshabilitación de cuenta. |
| **MTTR** *(Recuperación)* | `T_recuperación - T_detección` | **`22.0 minutos`** | `< 60 min` | **CUMPLE ÓPTIMO:** Incluye captura RAM (`2 GB` FTK Imager), eliminación de backdoor, rotación de claves y validación limpia. |

> **Metodología y alcance de las métricas:** Los valores corresponden a un único escenario simulado en el tabletop (no son promedios estadísticos) y se calcularon fijando `T0` en la primera alerta de la Inyección 2 (`MTTC = T_contención − T_detección`; `MTTR = T_recuperación − T_detección`). No se derivan directamente de las pruebas técnicas de la Sección 3, que ocurrieron en ventanas separadas (`22/11 17:27`, `22/11 23:48`, `23/11 ~00:00` y preservación `23/11 19:28`), donde en laboratorio las alertas `100609` y `100601`/`60115` aparecieron en el mismo minuto del evento.

---

## 5. Acuerdos y Brechas de Mejora

- **Fortaleza validada:** Combinar `GPO-02` + reglas UEBA (`100601`, `100603`/`100604`) + Honeytoken (`100609`) permite detectar abuso de credenciales reales en `1.5 minutos`.
- **Brecha 1 (Automatización):** Habilitar *Active Response* en Wazuh para bloquear automáticamente la IP origen ante reglas `100607` o `100609` y bajar el MTTC a `< 2 minutos`.
- **Brecha 2 (Factor Humano y Móvil):** Los **`3 de 3 (muestra piloto n = 3, solo indicativa)`** clics en GoPhish sirven como alerta piloto inicial; se implementa la cápsula de 5 minutos en ciclo cada 6 meses y MFA TOTP para accesos RDP.
