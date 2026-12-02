# Entregable 04 — Evaluación de Postura (Antes vs. Después) y 10 Controles CIS

**Proyecto:** Reto 6 — "Credenciales en venta" (`ave.local`) | **Fecha de entrega:** `09/12/2026`  
**Responsables:** Diego Vallarino (Analista SOC) y Gilberto Wright (Infraestructura Defensiva)

---

## 1. Metodología de Medición de Postura

Esta evaluación constituye la **dimensión técnica de línea base (CIS / Active Directory)** dentro del enfoque dual del proyecto, complementaria a la línea base conductual UEBA documentada en [Entregable 03 — Línea Base UEBA y Reglas de Identidad](03-linea-base-ueba-y-reglas-identidad.md).

Dado que `CIS-CAT Lite` no cubre el benchmark completo de Windows Server 2022, se empleó una medición multimétrica complementaria alineada con **NIST CSF 2.0** y **CIS Benchmarks**:
- **Controlador de Dominio `WIN-SRV22` (`WIN-SRV22-EN`):** Medición oficial antes/después con **Wazuh SCA** (*CIS Microsoft Windows Server 2022 Benchmark v2.0.0*, `359` controles), **PingCastle** (salud de AD) y **Microsoft Policy Analyzer** (`363` ítems vs `MS-WS2022-Baseline`).
- **Servidor SOC `UBU-SOC` (Ubuntu 24.04 LTS):** Evaluación dual con **CIS-CAT Lite Assessor v4.68.0** y **Lynis** (`255` pruebas).

![Gráfica comparativa de postura y PingCastle](../evidencias/grafica-postura-hardening.png)

---

## 2. Resultados de Postura Inicial vs. Postura Final

### 2.1 Evolución en `WIN-SRV22` (Wazuh SCA — CIS Windows Server 2022 v2.0.0)

| Métrica Wazuh SCA | Línea Base Inicial (Antes) | Postura Endurecida (Después) | Variación Medida |
| :--- | :---: | :---: | :--- |
| **Controles Aprobados (`Passed`)** | `113` | `142` | **`+29` controles aprobados** |
| **Controles Fallidos (`Failed`)** | `246` | `217` | `-29` brechas cerradas |
| **Controles No Aplicables** | `0` | `0` | `100 %` cobertura evaluada |
| **Puntaje Global (`Score`)** | **`31 %`** | **`39 %`** | **`+8` puntos porcentuales** (`+25.8 %` mejora relativa) |

La mejora de `+29` controles se concentró en políticas de contraseñas y bloqueo (checks `27000–27007`), restricción de cuenta `Guest` y acceso anónimo (`27008–27009`), firma SMB obligatoria, NTLMv2 estricto, protección LSA (`RunAsPPL`) y auditoría avanzada.

| Postura Inicial Wazuh SCA (`31 %`) | Postura Final Wazuh SCA (`39 %`) |
| :---: | :---: |
| ![Wazuh SCA inicial 31%](../evidencias/capturas/09-wazuh-sca-inicial-31.png) | ![Wazuh SCA final 39%](../evidencias/capturas/10-wazuh-sca-final-39.png) |

### 2.2 Postura Base en `UBU-SOC` (Ubuntu Server 24.04 LTS)

| Herramienta | Activo | Resultado Medido | Observación Técnica |
| :--- | :--- | :--- | :--- |
| **CIS-CAT Lite Assessor v4.68.0** | `UBU-SOC` | `149.0 / 246.0` (`60.57 %` — HTML: **`61 %`**; `149 Pass / 97 Fail`) | Nivel base sólido en servicios esenciales; brechas pendientes en particionamiento separado y endurecimiento avanzado de kernel. |
| **Lynis `3.0.9`** | `UBU-SOC` | **Hardening Index: `61 / 100`** (`255` pruebas ejecutadas) | Confirma estabilidad del host; recomienda endurecer parámetros SSH, banners legales y compiladores. |

| CIS-CAT Lite Terminal (`60.57 %`) | CIS-CAT Lite Reporte (`61 %`) | Lynis (`Hardening Index 61`) |
| :---: | :---: | :---: |
| ![CIS-CAT terminal](../evidencias/capturas/11-ciscat-ubuntu-terminal-61.png) | ![CIS-CAT HTML](../evidencias/capturas/12-ciscat-ubuntu-reporte-html.png) | ![Lynis Ubuntu](../evidencias/capturas/13-lynis-ubuntu-hardening-61.png) |

---

## 3. Auditorías Especializadas de Active Directory (Alcance de Excelencia)

### 3.1 PingCastle (`ad_hc_ave.local.html`)

La auditoría de salud sobre `ave.local` arrojó un **Domain Risk Level de `55 / 100`** ([ver reporte HTML](../auditoria/pingcastle/ad_hc_ave.local.html)):

| Pilar PingCastle | Puntaje de Riesgo | Reglas | Criterio, Causa y Recomendación |
| :--- | :---: | :---: | :--- |
| **Privileged Accounts** | `55 / 100` | `5` reglas | Factor dominante; aplicar modelo Tiering (`Tier 0`) y cuentas administrativas dedicadas. |
| **Anomalies** | `45 / 100` | `13` reglas | Hallazgos de configuración avanzada y auditoría fina de directorio. |
| **Stale Objects** | `40 / 100` | `10` reglas | Formalizar política automática de deshabilitación de cuentas inactivas. |
| **Trusts** | **`0 / 100`** | `0` reglas | Resultado óptimo: sin relaciones de confianza externas ni transitivas. |

![Reporte PingCastle de salud de Active Directory (55/100)](../evidencias/capturas/14-pingcastle-salud-ad-55.png)

### 3.2 Microsoft Policy Analyzer (`363` Ítems vs `MS-WS2022-Baseline`)

Se contrastaron las políticas exportadas de `ave.local` (`AVE-Local-GPOs`) frente al baseline oficial de Microsoft (`MS-WS2022-Baseline`), analizando **363 configuraciones** ([ver inventario TSV](../auditoria/policy-analyzer/PolicyAnalyzer_Comparativa_363_items.tsv)). El hallazgo clave determinó consolidar de forma declarativa dentro de `GPO-03-Auditoria-Avanzada-Identidad` las subcategorías aplicadas inicialmente con `auditpol` para garantizar herencia automática en futuros servidores miembro.

| Carpetas SCT | Policy File Importer | Comparativa 363 ítems |
| :---: | :---: | :---: |
| ![Policy Analyzer carpetas](../evidencias/capturas/15-policy-analyzer-carpetas.png) | ![Policy File Importer](../evidencias/capturas/16-policy-analyzer-importer.png) | ![Comparativa 363 ítems](../evidencias/capturas/17-policy-analyzer-comparativa-363.png) |

---

## 4. Estrategia de Reforzamiento: 10 Controles Priorizados (Antes vs. Después)

| ID | Control Priorizado | Referencia | Estado Antes | Estado Después | Reducción de Riesgo |
| :---: | :--- | :--- | :--- | :--- | :--- |
| **C-01** | Longitud mínima e historial de contraseñas (`GPO-01` / `Default Domain Policy`) | CIS `1.1.1` / `1.1.4`<br>`PR.AA-01` | Longitud por defecto (`7` / previa `12` car.) — `NO CUMPLE` | **`14` caracteres**, historial **`24`**, complejidad activa, vigencia `1–90` días — **`CUMPLE`** | Eleva entropía frente a cracking offline y reutilización de claves. |
| **C-02** | Bloqueo de cuentas ante fuerza bruta (`GPO-02`) | CIS `1.2.1–1.2.3`<br>`PR.AA-01` | Sin umbral efectivo / previo `15 min` — `NO CUMPLE` | Bloqueo tras **`5` intentos**, duración y ventana de **`30` minutos** — **`CUMPLE`** | Detiene ataques de *Password Spraying* (`NetExec` + alerta `60115`). |
| **C-03** | Deshabilitación de cuenta integrada `Guest` | CIS `2.3.1.2`<br>`PR.AA-05` | Habilitable sin control explícito — `NO CUMPLE` | `Guest` deshabilitada (`Enabled = False`) — **`CUMPLE`** | Elimina accesos no autenticados en recursos del dominio. |
| **C-04** | Firma SMB obligatoria y eliminación de SMBv1 | CIS `2.3.8 / 2.3.9`<br>`PR.DS-02` | Firma opcional / SMBv1 — `NO CUMPLE` | `RequireSecuritySignature=True` y `EnableSMB1Protocol=False` — **`CUMPLE`** | Mitiga ataques NTLM Relay e interceptación MitM. |
| **C-05** | Autenticación estricta NTLMv2 (`LmCompatibilityLevel=5`) | CIS `2.3.11.7`<br>`PR.AA-03` | Aceptación LM/NTLMv1 — `NO CUMPLE` | `LmCompatibilityLevel = 5` (solo NTLMv2) — **`CUMPLE`** | Elimina protocolos de autenticación heredados débiles. |
| **C-06** | Restricción de enumeración anónima (SAM y sesiones nulas) | CIS `2.3.10.2–3`<br>`PR.AA-05` | Restricción parcial — `NO CUMPLE` | `RestrictAnonymous=1` y `RestrictAnonymousSAM=1` — **`CUMPLE`** | Impide reconocimiento pasivo anónimo de cuentas de `ave.local`. |
| **C-07** | Protección del proceso LSASS (`RunAsPPL`) | CIS `18.4.x`<br>`PR.PS-01` | LSASS sin PPL — `NO CUMPLE` | `RunAsPPL = 1` en registro LSA — **`CUMPLE`** | Bloquea volcado no autorizado de credenciales en memoria (`T1003.001`). |
| **C-08** | RDP con NLA obligatorio y restricción RBAC | CIS `18.10.x`<br>`PR.AA-05` | Sin NLA obligatorio ni grupo acotado — `NO CUMPLE` | `UserAuthentication = 1` (NLA) + acceso exclusivo `GRP_Acceso_RDP` — **`CUMPLE`** | Exige autenticación previa y acota superficie RDP. |
| **C-09** | Auditoría avanzada (`GPO-03` / `auditpol`) + `Sysmon64` + `Wazuh` | CIS `17.x`<br>`DE.CM-01` | Auditoría insuficiente — `NO CUMPLE` | `Success/Failure` en eventos críticos + `Sysmon64` + `WazuhSvc` activos — **`CUMPLE`** | Garantiza telemetría UEBA (`100600–100608`) y trazabilidad DFIR. |
| **C-10** | Segregación 6 OUs, `Domain Admins` depurado, Honeytoken y cierre FortiGate | `NIST PR.AA / DE.CM` | Sin señuelo ni cierre perimetral — `NO CUMPLE` | Solo `Administrator` en `Domain Admins`, `svc.respaldo_ad` (`100609` N15) y `WAN_a_LAN` cerrada — **`CUMPLE`** | Detección de intrusión con falsos positivos ~0 y perímetro cerrado. |

*(Nota de correspondencia con la verificación en consola: en la verificación PowerShell de la siguiente captura se evalúan los mismos controles automatizados en `WIN-SRV22-EN` listados como `C01` a `C10`, incluyendo `ScriptBlockLogging` y Firewall de Windows activo, todos en estado `CUMPLE`).*

![Verificación automatizada de 10 controles en PowerShell](../evidencias/capturas/18-powershell-verificacion-10-controles.png)

| Consola GPMC | Estado Previo `Default Domain Policy` | Directiva Kerberos |
| :---: | :---: | :---: |
| ![Consola GPMC](../evidencias/capturas/19-gpmc-consola-gpos-ave.png) | ![GPO estado previo](../evidencias/capturas/20-gpo-default-domain-estado-previo.png) | ![GPO Kerberos](../evidencias/capturas/21-gpo-default-domain-kerberos.png) |

> **Aclaración técnica sobre [Estado Previo `Default Domain Policy`](../evidencias/capturas/20-gpo-default-domain-estado-previo.png):** Esta captura refleja el estado previo de `Default Domain Policy` (`12 caracteres` / `15 minutos` de bloqueo) antes de aplicar el endurecimiento final mediante `GPO-01` y [02_Hardening_CIS_AVE.ps1](../servicios/windows-ad/scripts/02_Hardening_CIS_AVE.ps1), el cual quedó consolidado en **`14 caracteres`** y **`30 minutos`** de bloqueo según se valida en [la verificación PowerShell de los 10 controles](../evidencias/capturas/18-powershell-verificacion-10-controles.png) y en el respaldo real [GPOs_Backup](../servicios/windows-ad/backups/GPOs_Backup/manifest.xml) (`GptTmpl.inf`).

---

## 5. Hoja de Ruta de Brechas Residuales

- **0–30 días:** Consolidar todas las subcategorías de `auditpol` declarativamente en `GPO-03` (checks SCA `27126–27138`) e implementar MFA por aplicación TOTP en accesos RDP y cuentas privilegiadas.
- **30–90 días:** Implementar modelo administrativo por niveles (`Tier 0 / Tier 1 / Tier 2`), habilitar rotación local con Windows LAPS y reducir PingCastle por debajo de `25/100`.
- **90+ días:** Extender agentes Wazuh a estaciones municipales y formalizar gestión MDM/BYOD sobre dispositivos móviles institucionales.
