# Entregable 03 — Línea Base UEBA, Reglas de Identidad (`100600–100609`) y Triage de 10 Alertas

**Proyecto:** Reto 6 — «Credenciales en venta» (`ave.local`) | **Fecha de entrega:** `02/12/2026`  
**Responsable principal:** Diego Vallarino (Analista SOC) con validación de Gilberto Wright y Jeremy Ballesteros

---

## 1. Línea Base de Comportamiento (UEBA Básico)

Para responder a la Pregunta Esencial (*¿Cómo detectar que un atacante usa credenciales legítimas cuando parece un empleado?*), el SOC definió el patrón normal de uso de identidades en `ave.local` y lo tradujo a reglas de desviación en [ave_identidad_rules.xml](../servicios/wazuh/rules/ave_identidad_rules.xml).

| Parámetro de Identidad | Comportamiento Normal (Línea Base) | Desviación Anómala (Regla Wazuh) | Nivel | MITRE ATT&CK |
| :--- | :--- | :--- | :-: | :--- |
| **Horario laboral** | Lunes a viernes, `08:00 a.m.` a `04:00 p.m.` (Panamá, `UTC-5`). | Inicio de sesión RDP (`4624` tipo `10`) entre `04:01 p.m.` y `07:59 a.m.` (ej. `m.solis`) $\to$ Regla **`100603`**. | **12** | `T1078` / `T1021.001` |
| **Equipos y red habitual** | Estaciones dentro de la LAN municipal `10.10.10.0/24`. | Inicio de sesión RDP (`4624` tipo `10`) desde cualquier IP externa a `10.10.10.0/24` $\to$ Regla **`100604`**. | **12** | `T1078` / `T1021.001` |
| **Fallos de contraseña** | `1` a `2` errores aislados por olvido humano (`100600`, Nivel 6). | `5` o más eventos `4625` en menos de `120` segundos (*Password Spraying*) $\to$ Regla **`100601`** + bloqueo `60115` (N9). | **12** | `T1110.003` |
| **Creación de cuentas** | Solo autorizada mediante ticket previo de RRHH/TI. | Todo Event ID `4720` (nueva cuenta creada en `ave.local`, ej. `atomic.backdoor`) $\to$ Regla **`100605`**. | **11** | `T1136.002` |
| **Grupos privilegiados** | Membresía estable (solo `Administrator` en `Domain Admins`). | Event ID `4728`/`4732` general (**`100606`**, N11), ingreso a grupos críticos (**`100607`**, N15) y privilegios `4672` (**`100608`**, N9). | **9–15** | `T1098` / `T1078.002` |
| **Cuenta señuelo (Honeytoken)** | `svc.respaldo_ad` sin uso ni inicios de sesión legítimos. | Cualquier evento `4624`, `4625`, `4768`, `4769`, `4771` o `4776` contra `svc.respaldo_ad` $\to$ Regla **`100609`**. | **15** | `T1078` / `T1110` |

---

## 2. Catálogo de Reglas Personalizadas en Wazuh (`ave_identidad_rules.xml`)

El archivo [servicios/wazuh/rules/ave_identidad_rules.xml](../servicios/wazuh/rules/ave_identidad_rules.xml) agrupa las 10 reglas (`100600` a `100609`), complementadas por la regla `100105` (Nivel 14, Event ID `1102` Clear-EventLog) en [local_rules.xml](../servicios/wazuh/rules/local_rules.xml):

| Rule ID | Nivel | Condición / Evento Windows | Descripción Operativa en Wazuh | MITRE ATT&CK |
| :---: | :-: | :--- | :--- | :--- |
| **`100600`** | `6` | `windows_security` + `eventID=4625` | Fallo de inicio de sesión en `ave.local` (regla base de correlación). | `T1110` |
| **`100601`** | **`12`** | `if_matched_sid=100600` (`5` hits / `120s`) | **AVE-UEBA CRÍTICO:** Posible *Password Spraying* contra `ave.local`. | `T1110.003` |
| **`100602`** | `7` | `windows_security` + `eventID=4624` + `logonType=10` | Inicio de sesión RDP exitoso (base para evaluación UEBA horaria/origen). | `T1021.001` |
| **`100603`** | **`12`** | `if_sid=100602` + `systemTime` fuera de `13:00–20:59 UTC` (`08:00–15:59 UTC-5`) | **AVE-UEBA ANOMALÍA DE HORARIO:** Acceso RDP fuera de horario laboral L–V `08:00–16:00 UTC-5`. | `T1078`, `T1021.001` |
| **`100604`** | **`12`** | `if_sid=100602` + `ipAddress` distinto de `10.10.10.*` / localhost | **AVE-UEBA EQUIPO NO HABITUAL:** Acceso RDP desde IP externa a la LAN `10.10.10.0/24`. | `T1078`, `T1021.001` |
| **`100605`** | `11` | `windows_security` + `eventID=4720` | Creación de nueva cuenta de usuario en `ave.local`. | `T1136.002` |
| **`100606`** | `11` | `windows_security` + `eventID=4728\|4732` | Cuenta agregada a grupo de seguridad. | `T1098` |
| **`100607`** | **`15`** | `if_sid=100606` + `Domain Admins` / `Administrators` / `Enterprise Admins` | **AVE-ID ESCALADA CRÍTICA:** Nuevo miembro agregado a grupo privilegiado. | `T1098`, `T1078.002` |
| **`100608`** | `9` | `windows_security` + `eventID=4672` (excluye cuentas de máquina/sistema) | Inicio de sesión con privilegios administrativos especiales. | `T1078.002` |
| **`100609`** | **`15`** | `eventID=4624\|4625\|4768\|4769\|4771\|4776` + `targetUserName=svc.respaldo_ad` | **AVE-HONEYTOKEN CRÍTICO:** Cualquier uso detectado en la cuenta señuelo `svc.respaldo_ad`. | `T1078`, `T1110` |

![Listado de reglas ave_identidad_rules.xml en Wazuh Dashboard (58.png)](../evidencias/capturas/23-wazuh-reglas-ave-identidad.png)

---

## 3. Triage Documentado de 10 Alertas Reales del Laboratorio

| ID | Regla | Nivel | MITRE | Descripción Observada en Wazuh | Veredicto | Acción Tomada |
| :--- | :---: | :-: | :--- | :--- | :--- | :--- |
| **AL-01** | **`100609`** | **15** (Crítica) | `T1078` / `T1110` | Intento de uso detectado en la cuenta señuelo `svc.respaldo_ad` (`5` hits, `22/11 17:27`) | Verdadero Positivo (Simulación) | Escalamiento P1 inmediato; validación de origen y activación de protocolo de intrusión. |
| **AL-02** | **`100607`** | **15** (Crítica) | `T1098` / `T1078.002` | Adición de cuenta (`atomic.backdoor`) a `Domain Admins` (`Event ID 4728`) | Verdadero Positivo (Atomic Red Team) | Revocación inmediata de membresía, auditoría de cambios en AD y limpieza del backdoor. |
| **AL-03** | **`100601`** | **12** (Crítica UEBA) | `T1110.003` | Posible *Password Spraying* contra `ave.local`: `5+` fallos `4625` en `< 2 min` (`22/11 23:48`) | Verdadero Positivo (NetExec) | Correlación con VIP FortiGate, bloqueo automático GPO y cierre de `WAN_a_LAN`. |
| **AL-04** | **`100605`** | **11** (Alta) | `T1136.002` | Creación de nueva cuenta (`atomic.backdoor`) en `ave.local` (`Event ID 4720`) | Verdadero Positivo (Atomic Red Team) | Cotejo contra tickets RRHH/TI (sin ticket) $\to$ eliminación de cuenta no autorizada. |
| **AL-05** | **`100603`** | **12** (Crítica UEBA) | `T1078` / `T1021.001` | Inicio de sesión RDP (`4624` tipo `10`) con `m.solis` fuera de horario laboral (complementada con evaluación de IP externa **`100604`**, también **Nivel 12**) | Verdadero Positivo (FreeRDP) | Validación con titular de Finanzas, cierre de sesión RDP (`logoff`) y rotación de contraseña. |
| **AL-06** | **`60115`** | **9** (Alta) | `T1110` | `User account locked out` tras múltiples intentos fallidos (`g.frias`, `22/11 23:48`) | Verdadero Positivo (Contención GPO) | Confirmó eficacia de `GPO-02` (`5` intentos / `30 min`); desbloqueo controlado post-análisis. |
| **AL-07** | **`100608`** | **9** (Alta) | `T1078.002` | Asignación de privilegios administrativos (`Event ID 4672`) a `soporte.ext` | Verdadero Positivo (Validación) | Revisión de legitimidad del rol administrativo y principio de mínimo privilegio. |
| **AL-08** | **`100600`** | **6** (Media) | `T1110.001` | Fallo individual de inicio de sesión (`Event ID 4625`, múltiples hits correlacionados) | Verdadero Positivo (Indicador base) | Alimentó la regla correlacionada `100601` al superar 5 fallos en 120 segundos. |
| **AL-09** | **`92652`** | **6** (Media) | `T1021` | `Successful Remote Logon Detected` sobre `WIN-SRV22-EN` (`22/11 23:48:06`) | Verdadero Positivo (Monitoreo) | Cruzado con `60106`/`60137` para reconstruir la cronología de accesos remotos. |
| **AL-10** | **`81620` / `81638`** | **3–6** (Perímetro) | `T1190` / `T1204` | Eventos perimetrales remitidos por FortiGate (`29` hits en Threat Hunting vía Syslog) | Verdadero Positivo / Informativo | Confirmó ingestión operativa de Syslog `514/UDP` desde FortiGate hacia Wazuh. |

> **Precisión técnica entre `100603` y `100604`:** En `ave_identidad_rules.xml`, ambas reglas son **Nivel 12** pero evalúan vectores distintos: **`100603`** detecta RDP fuera del horario laboral L–V `08:00–16:00 UTC-5`, mientras **`100604`** detecta RDP originado desde una IP externa fuera de `10.10.10.0/24`. Cuando un atacante externo inicia RDP en la madrugada, ambos criterios son aplicables sin mezclar las reglas.

| Alertas UEBA `100603`, `100601`, `100608` (`CAPTURA #12`) | Alerta Honeytoken Nivel 15 `100609` (`CAPTURA #19`) |
| :---: | :---: |
| ![Alertas UEBA 100603 y 100601](../evidencias/capturas/24-wazuh-ueba-spraying-rdp-100603.png) | ![Alerta Honeytoken 100609](../evidencias/capturas/25-wazuh-honeytoken-nivel15-100609.png) |

| Alerta `100605` Creación Cuenta (`Screenshot_7.png`) | Alerta `100607` Domain Admins (`Screenshot_8.png`) | Alerta `100601` + `60115` (`Screenshot_11.png`) |
| :---: | :---: | :---: |
| ![Alerta 100605](../evidencias/capturas/27-wazuh-alerta-100605-atomic.png) | ![Alerta 100607](../evidencias/capturas/28-wazuh-alerta-100607-domain-admins.png) | ![Alerta 100601 y 60115](../evidencias/capturas/35-wazuh-alerta-100601-60115.png) |

| Detalle Alerta `100608` (`CAPTURA 13C.png`) | Vista Correlacionada de Identidad (`[CAPTURA #13].png`) |
| :---: | :---: |
| ![Detalle alerta 100608](../evidencias/capturas/30-wazuh-alerta-100608-detalle.png) | ![Eventos identidad correlacionados](../evidencias/capturas/31-wazuh-eventos-identidad-correlacion.png) |
