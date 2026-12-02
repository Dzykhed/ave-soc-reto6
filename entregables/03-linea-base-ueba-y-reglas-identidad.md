# Entregable 03 — Línea Base UEBA, Reglas de Identidad (`100600–100609`) y Triage de 10 Alertas

**Proyecto:** Reto 6 — "Credenciales en venta" (`ave.local`) | **Fecha de entrega:** `09/12/2026`  
**Equipo:** Jeremy Ballesteros, Diego Vallarino (responsable principal UEBA/SOC) y Gilberto Wright | **Docente:** Juan Pablo Zelayandia

---

## Enfoque Dual de Línea Base en el Reto 6 ("Credenciales en venta")

En la defensa del proyecto final de la Alcaldía de Valle Escondido (dominio `ave.local`, asignatura *Técnicas de Seguridad Informática I — EID1067*), el concepto de **"Línea Base"** responde a dos dimensiones complementarias:

1. **Línea Base de Comportamiento Institucional (UEBA — Objetivo Específico 4):** desarrollada en este entregable (Secciones 1 a 3), perfila la operación normal de los `8` funcionarios municipales bajo hora oficial de Panamá (`UTC-5`) y convierte cada desviación anómala en reglas personalizadas dentro de Wazuh SIEM (`ave_identidad_rules.xml`, IDs `100600`–`100609`).
2. **Línea Base Técnica de Postura de Seguridad y Hardening (CIS / Active Directory):** documentada integralmente en [Entregable 04 — Evaluación de Postura y 10 Controles CIS](04-postura-hardening-10-controles.md) (con resumen ejecutivo en la Sección 4 de este documento), contrasta el estado inicial vs. endurecido en `WIN-SRV22` y `UBU-SOC` mediante Wazuh SCA, CIS-CAT Lite, Lynis, PingCastle y Microsoft Policy Analyzer.

---

## 1. Línea Base de Comportamiento (UEBA Básico)

Para responder directamente a la Pregunta Esencial del reto (*"¿Cómo detectar que un atacante usa credenciales legítimas, cuando para el sistema parece un empleado?"*), se perfiló la operación ordinaria de los `8` funcionarios de la Alcaldía de Valle Escondido bajo zona horaria oficial de Panamá (`UTC-5`) y se tradujo cada desviación en reglas personalizadas dentro de [ave_identidad_rules.xml](../servicios/wazuh/rules/ave_identidad_rules.xml).

### 1.1 Matriz Maestra de Línea Base UEBA vs. Desviaciones Anómalas

| Parámetro Evaluado | Comportamiento Normal (Línea Base) | Desviación Anómala (Umbral / Condición) | Regla Wazuh y Severidad | MITRE ATT&CK |
| :--- | :--- | :--- | :--- | :--- |
| **Horario laboral municipal** | Lunes a viernes, `08:00 a.m.` a `04:00 p.m.` (hora oficial de Panamá, `UTC-5`). | Inicio de sesión remoto RDP (`Event ID 4624`, `Logon Type 10`) entre `04:01 p.m.` y `07:59 a.m.` o en fines de semana sin ticket aprobado (ej. `m.solis` `22/11 00:31 UTC-5`). | **Regla `100603`**<br>Nivel `12` (Crítica UEBA) | `T1078`<br>`T1021.001` |
| **Equipo y segmento de red habitual** | Estaciones municipales dentro de la LAN corporativa `10.10.10.0/24` (`VMnet2`). | Inicio de sesión RDP (`Event ID 4624`, `Logon Type 10`) originado desde una dirección IP fuera de `10.10.10.0/24` (tráfico entrante desde WAN vía FortiGate). | **Regla `100604`**<br>Nivel `12` (Crítica UEBA) | `T1078`<br>`T1021.001` |
| **Errores de autenticación** | `1` a `2` fallos aislados por error de digitación del funcionario (`100600`, Nivel `6`). | `5` o más eventos de fallo de inicio de sesión (`Event ID 4625`) en menos de `120` segundos sobre `ave.local` (*Password Spraying* / fuerza bruta). | **Regla `100601`** (Nivel `12`) + bloqueo GPO `60115` (Nivel `9`) | `T1110.003`<br>`T1110.001` |
| **Creación de cuentas en AD** | Exclusivamente ejecutada por TI previa solicitud o ticket formal de Recursos Humanos. | Todo evento de creación de cuenta de usuario en el dominio (`Event ID 4720`, ej. `atomic.backdoor`). | **Regla `100605`**<br>Nivel `11` (Alta) | `T1136.002` |
| **Membresía de grupos privilegiados** | Membresía estática: únicamente `Administrator` en `Domain Admins` y personal autorizado en `GRP_Acceso_RDP`. | Inclusión de cualquier cuenta en grupos globales o locales de seguridad (`Event ID 4728` / `4732`) o asignación de privilegios especiales (`Event ID 4672`). | **Regla `100607`** (Nivel `15`)<br>**Regla `100606`** (Nivel `11`)<br>**Regla `100608`** (Nivel `9`) | `T1098`<br>`T1078.002` |
| **Cuenta señuelo (Honeytoken)** | `0` interacciones esperadas: cuenta `svc.respaldo_ad` inactiva y sin uso operativo legítimo. | Cualquier intento de inicio de sesión, validación o consulta (`4624`, `4625`, `4768`, `4769`, `4771`, `4776`) contra `svc.respaldo_ad`. | **Regla `100609`**<br>Nivel `15` (Crítica) | `T1078`<br>`T1110` |

---

## 2. Catálogo de Reglas Personalizadas en Wazuh (`ave_identidad_rules.xml`)

El archivo [servicios/wazuh/rules/ave_identidad_rules.xml](../servicios/wazuh/rules/ave_identidad_rules.xml) agrupa las `10` reglas de identidad y UEBA (`100600` a `100609`), complementadas por la regla `100105` (Nivel `14`, `Event ID 1102` — borrado de log de auditoría) en [local_rules.xml](../servicios/wazuh/rules/local_rules.xml):

| ID Regla | Descripción Oficial en Wazuh | Evento / Lógica de Correlación | Nivel | MITRE ATT&CK | Respuesta Operativa |
| :---: | :--- | :--- | :-: | :--- | :--- |
| **`100600`** | `AVE-ID: Fallo de inicio de sesion en ave.local (Event ID 4625)` | Regla base que normaliza cada autenticación fallida en Windows Security (`if_group windows_security`, `eventID=4625`). | `6` (Media) | `T1110` | Alimenta correlación temporal hacia la regla `100601`. |
| **`100601`** | `AVE-UEBA CRITICO: Posible Password Spraying contra ave.local` | Dispara al detectar `>= 5` eventos `100600` en ventana de `120` segundos (`frequency=5, timeframe=120`). | **`12`** (Crítica) | `T1110.003` | Escalamiento P2, revisión de IP origen en FortiGate y validación de bloqueo `GPO-02` (`60115`). |
| **`100602`** | `AVE-ID: Inicio de sesion RDP exitoso (4624 Tipo 10)` | Registra todo acceso interactivo remoto (`Logon Type 10`) en `WIN-SRV22-EN`. | `7` (Media) | `T1021.001` | Trazabilidad base para auditoría y evaluación UEBA de horario e IP. |
| **`100603`** | `AVE-UEBA ANOMALIA DE HORARIO: Acceso RDP fuera de horario laboral` | Evalúa `if_sid 100602` cuando `systemTime` (`UTC`) cae fuera de la franja laboral L–V `08:00–16:00 UTC-5` (`13:00–20:59 UTC`). | **`12`** (Crítica UEBA) | `T1078`, `T1021.001` | Escalamiento P2 inmediato y verificación telefónica directa con el titular de la cuenta. |
| **`100604`** | `AVE-UEBA EQUIPO NO HABITUAL: Acceso RDP desde IP externa a la LAN municipal` | Evalúa `if_sid 100602` cuando `ipAddress` no pertenece a `10.10.10.0/24` (ni loopback). | **`12`** (Crítica UEBA) | `T1078`, `T1021.001` | Cierre forzoso de sesión RDP (`logoff`), bloqueo de origen en FortiGate y rotación de clave. |
| **`100605`** | `AVE-ID ALERTA: Nueva cuenta de usuario creada en ave.local (Event ID 4720)` | Detecta creación de cuentas nuevas en el Controlador de Dominio. | `11` (Alta) | `T1136.002` | Cruce inmediato contra tickets RRHH/TI; eliminación si no existe autorización formal. |
| **`100606`** | `AVE-ID ALERTA: Cuenta agregada al grupo de seguridad` | Monitorea cambios de membresía en grupos de seguridad globales y locales de AD (`4728\|4732`). | `11` (Alta) | `T1098` | Validación de RBAC y cumplimiento del principio de mínimo privilegio. |
| **`100607`** | `AVE-ID ESCALADA CRITICA: Nuevo miembro agregado al grupo privilegiado` | Evalúa `if_sid 100606` sobre `Domain Admins`, `Administrators`, `Enterprise Admins` (ES/EN). | **`15`** (Crítica) | `T1098`, `T1078.002` | Activación inmediata de incidente Severidad P1, revocación de privilegios y preservación RAM. |
| **`100608`** | `AVE-ID PRIVILEGIOS: Inicio de sesion con privilegios administrativos (4672)` | Audita asignación de privilegios especiales (`Event ID 4672`), excluyendo cuentas locales de sistema/máquina. | `9` (Alta) | `T1078.002` | Revisión de legitimidad de la sesión administrativa y trazabilidad de comandos. |
| **`100609`** | `AVE-HONEYTOKEN CRITICO: Intento de uso detectado en la cuenta senuelo svc.respaldo_ad` | Monitoriza exclusivamente `targetUserName svc.respaldo_ad` en eventos `4624`, `4625`, `4768`, `4769`, `4771` y `4776`. | **`15`** (Crítica) | `T1078`, `T1110` | Alerta P1 de alta fidelidad (`~0` falsos positivos); contención total en perímetro e identidad. |

![Reglas personalizadas ave_identidad_rules.xml cargadas en Wazuh Dashboard](../evidencias/capturas/23-wazuh-reglas-ave-identidad.png)

---

## 3. Triage Documentado de 10 Alertas Reales del Laboratorio

| ID | Regla | Nivel | MITRE | Descripción Observada en Wazuh | Veredicto | Acción Tomada |
| :--- | :---: | :-: | :--- | :--- | :--- | :--- |
| **AL-01** | **`100609`** | **15** (Crítica) | `T1078` / `T1110` | Intento de uso detectado en la cuenta señuelo `svc.respaldo_ad` (`5` hits, `22/11 17:27`) | Verdadero Positivo (Simulación) | Escalamiento P1 inmediato; validación de origen y activación de protocolo de intrusión. |
| **AL-02** | **`100607`** | **15** (Crítica) | `T1098` / `T1078.002` | Adición de cuenta (`atomic.backdoor`) a `Domain Admins` (`Event ID 4728`) | Verdadero Positivo (Atomic Red Team) | Revocación inmediata de membresía, auditoría de cambios en AD y limpieza del backdoor. |
| **AL-03** | **`100601`** | **12** (Crítica UEBA) | `T1110.003` | Posible *Password Spraying* contra `ave.local`: `5+` fallos `4625` en `< 2 min` (`22/11 23:48`) | Verdadero Positivo (NetExec) | Correlación con VIP FortiGate, bloqueo automático GPO y cierre de `WAN_a_LAN`. |
| **AL-04** | **`100605`** | **11** (Alta) | `T1136.002` | Creación de nueva cuenta (`atomic.backdoor`) en `ave.local` (`Event ID 4720`) | Verdadero Positivo (Atomic Red Team) | Cotejo contra tickets RRHH/TI (sin ticket) $\to$ eliminación de cuenta no autorizada. |
| **AL-05** | **`100603`** | **12** (Crítica UEBA) | `T1078` / `T1021.001` | Inicio de sesión RDP (`4624` tipo `10`) con `m.solis` fuera de horario laboral (`22/11 00:31 UTC-5`, complementada con criterio de IP externa **`100604`**, también **Nivel 12**) | Verdadero Positivo (FreeRDP) | Validación con titular de Finanzas, cierre de sesión RDP (`logoff`) y rotación de contraseña. |
| **AL-06** | **`60115`** | **9** (Alta) | `T1110` | `User account locked out` tras múltiples intentos fallidos (`g.frias`, `22/11 23:48`) | Verdadero Positivo (Contención GPO) | Confirmó eficacia de `GPO-02` (`5` intentos / `30 min`); desbloqueo controlado post-análisis. |
| **AL-07** | **`100608`** | **9** (Alta) | `T1078.002` | Asignación de privilegios administrativos (`Event ID 4672`) a `soporte.ext` | Verdadero Positivo (Validación) | Revisión de legitimidad del rol administrativo y principio de mínimo privilegio. |
| **AL-08** | **`100600`** | **6** (Media) | `T1110.001` | Fallo individual de inicio de sesión (`Event ID 4625`, múltiples hits correlacionados) | Verdadero Positivo (Indicador base) | Alimentó la regla correlacionada `100601` al superar `5` fallos en `120` segundos. |
| **AL-09** | **`92652`** | **6** (Media) | `T1021` | `Successful Remote Logon Detected` sobre `WIN-SRV22-EN` (`22/11 23:48:06`) | Verdadero Positivo (Monitoreo) | Cruzado con `60106`/`60137` para reconstruir la cronología de accesos remotos. |
| **AL-10** | **`81620` / `81638`** | **3–6** (Perímetro) | `T1190` / `T1204` | Eventos perimetrales remitidos por FortiGate (`29` hits en Threat Hunting vía Syslog) | Verdadero Positivo / Informativo | Confirmó ingestión operativa de Syslog `514/UDP` desde FortiGate hacia Wazuh. |

> **Precisión técnica entre `100603` y `100604`:** En `ave_identidad_rules.xml`, ambas reglas son **Nivel 12** pero evalúan vectores distintos: **`100603`** detecta RDP fuera del horario laboral L–V `08:00–16:00 UTC-5`, mientras **`100604`** detecta RDP originado desde una IP externa fuera de `10.10.10.0/24`. Cuando un atacante externo inicia RDP en la madrugada, ambos criterios son aplicables sin mezclar las reglas.

| Detección UEBA: Password Spraying (`100601` N12) y RDP nocturno `m.solis` (`100603` N12) | Alerta crítica Nivel 15 (`100609`): `5` hits sobre cuenta señuelo `svc.respaldo_ad` |
| :---: | :---: |
| ![Alertas UEBA 100603 y 100601](../evidencias/capturas/24-wazuh-ueba-spraying-rdp-100603.png) | ![Alerta Honeytoken 100609](../evidencias/capturas/25-wazuh-honeytoken-nivel15-100609.png) |

| Alerta `100605` Creación Cuenta | Alerta `100607` Domain Admins | Correlación `100600`/`100601` + Bloqueo GPO `60115` |
| :---: | :---: | :---: |
| ![Alerta 100605](../evidencias/capturas/27-wazuh-alerta-100605-atomic.png) | ![Alerta 100607](../evidencias/capturas/28-wazuh-alerta-100607-domain-admins.png) | ![Alerta 100601 y 60115](../evidencias/capturas/35-wazuh-alerta-100601-60115.png) |

| Detalle Alerta `100608` | Vista Correlacionada de Identidad |
| :---: | :---: |
| ![Detalle alerta 100608](../evidencias/capturas/30-wazuh-alerta-100608-detalle.png) | ![Eventos identidad correlacionados](../evidencias/capturas/31-wazuh-eventos-identidad-correlacion.png) |

---

## 4. Dimensión Técnica Complementaria: Línea Base de Postura CIS / AD

De forma paralela a la línea base conductual UEBA, se midió la línea base técnica de configuración antes y después del endurecimiento sobre `WIN-SRV22` y `UBU-SOC`, documentada al detalle (incluidos los `10` controles priorizados `C-01` a `C-10`, respaldos GPO, gráficas y evidencias) en [Entregable 04 — Evaluación de Postura y 10 Controles CIS](04-postura-hardening-10-controles.md):

| Activo / Herramienta | Benchmark / Alcance | Línea Base Inicial (Antes) | Postura Final (Después) | Variación y Hallazgo Clave |
| :--- | :--- | :---: | :---: | :--- |
| **`WIN-SRV22` — Wazuh SCA** | *CIS Microsoft Windows Server 2022 v2.0.0* (`359` checks) | `31 %` (`113 Passed / 246 Failed`) | **`39 %`** (`142 Passed / 217 Failed`) | `+8 pp` (`+29` controles CIS aprobados en claves, bloqueo, SMB, NTLMv2 y LSA). |
| **`UBU-SOC` — CIS-CAT Lite v4.68.0** | *CIS Ubuntu Linux 24.04 LTS Benchmark* (`246` reglas) | `60.57 %` (HTML: `61 %`, `149 Pass / 97 Fail`) | `61 %` (verificado) | Nivel base sólido en servicios esenciales; brechas pendientes en particionamiento y kernel. |
| **`UBU-SOC` — Lynis `3.0.9`** | Auditoría de endurecimiento Linux (`255` pruebas) | `61 / 100` | `61 / 100` | Salud estable del servidor SOC; pendientes banners legales y compiladores. |
| **`ave.local` — PingCastle** | Auditoría integral AD (`4` pilares) | Dominio base | **`55 / 100`** (`Priv: 55, Anom: 45, Stale: 40, Trusts: 0`) | `0` riesgos en relaciones de confianza externas; hoja de ruta hacia *Tiering* (`Tier 0`) y LAPS. |
| **GPOs `ave.local` — Policy Analyzer** | Contraste `AVE-Local-GPOs` vs `MS-WS2022-Baseline` | Configuración local + GPOs | `363` configuraciones comparadas | Identifica subcategorías `auditpol` locales a consolidar declarativamente. |
