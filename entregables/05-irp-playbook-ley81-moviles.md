# Entregable 05 — Plan de Respuesta a Incidentes (IRP), Playbook AD, Ley 81 y Anexo Móvil

**Proyecto:** Reto 6 — «Credenciales en venta» (`ave.local`) | **Fecha de entrega:** `02/12/2026`  
**Responsable principal:** Jeremy Ballesteros (Líder de Respuesta y GRC) con apoyo de Diego Vallarino y Gilberto Wright

---

## 1. Propósito, Alcance y Marco Normativo del IRP

Este Plan de Respuesta a Incidentes (IRP) estandariza la detección, triaje, preservación forense, contención, erradicación, recuperación y notificación regulatoria de la Alcaldía de Valle Escondido frente a incidentes de compromiso de identidad sobre `ave.local`. Está alineado a **NIST SP 800-61 Rev. 3** (integrado con **NIST CSF 2.0**: *Gobernar, Identificar, Proteger, Detectar, Responder y Recuperar*), la **Ley 81 de 26 de marzo de 2019** y su **Decreto Ejecutivo N.° 285 de 2021** (ANTAI), y la coordinación técnica con **CSIRT Panamá (AIG)**.

### 1.1 Matriz de Severidad y Escalamiento

| Severidad | Criterios de Activación en `ave.local` | SLA Respuesta | Escalamiento Obligatorio |
| :--- | :--- | :---: | :--- |
| **P1 — Crítica** | Compromiso de `Domain Admins` (`100607`, N15), activación del Honeytoken `svc.respaldo_ad` (`100609`, N15), exposición de datos de planilla/contribuyentes o borrado de logs `Security` (`100105`, N14). | **Inmediato (`< 5 min`)** | Contención `< 15 min`. Escalar a Jefatura TI, Despacho del Alcalde, DPO (ANTAI) y CSIRT Panamá. |
| **P2 — Alta** | *Password Spraying* confirmado (`100601`, N12), acceso RDP fuera de horario (`100603`, N12) o desde IP externa (`100604`, N12), o creación no autorizada de cuenta (`100605`, N11). | **`< 15 min`** | Contención `< 30 min`. Escalar a Líder IR/GRC y Jefatura TI; verificar compromiso de credenciales. |
| **P3 — Media** | Bloqueo aislado de cuenta (`60115`, N9), asignación de privilegios (`100608`, N9) o reporte individual de SMS sospechoso (smishing). | **`< 1 hora`** | Investigación por Analista SOC y verificación telefónica con el titular. |
| **P4 — Baja** | Fallos individuales aislados (`100600`, N6, 1–2 intentos) o eventos rutinarios de auditoría/perímetro. | **`< 24 horas`** | Registro en Wazuh y revisión en turno regular de monitoreo. |

---

## 2. Playbook Táctico: Robo de Credenciales, *Password Spraying* y Escalada en AD

![Flujo operativo del Playbook de respuesta en AD](../evidencias/capturas/22-playbook-flujo-irp.png)

| Fase NIST SP 800-61 | Acciones Tácticas Verificables en `ave.local` | Responsable |
| :--- | :--- | :--- |
| **1. Preparación** *(GV / PR)* | Agentes Wazuh y Sysmon64 activos en `WIN-SRV22-EN`; GPOs endurecidas (`14+` caracteres, bloqueo `5/30 min`, `NTLMv2=5`, `RunAsPPL=1`); Honeytoken `svc.respaldo_ad`; política `WAN_a_LAN` cerrada en FortiGate; kit forense (FTK Imager + [03_Adquisicion_Forense_SHA256.ps1](../servicios/windows-ad/scripts/03_Adquisicion_Forense_SHA256.ps1)). | Ing. Infraestructura (G. Wright) |
| **2. Detección y Triaje** *(DE)* | Correlacionar en Wazuh (`ave_identidad_rules.xml`): `100600`/`100601` (*Password Spraying*, N12), `100603` (RDP fuera de horario L–V `08:00–16:00 UTC-5`, N12), `100604` (RDP desde IP externa fuera de `10.10.10.0/24`, N12), `100605` (`4720`, N11), `100607` (`4728` `Domain Admins`, N15) y `100609` (Honeytoken, N15). Cruzar IP origen en Syslog FortiGate (`514/UDP`) y confirmar ausencia de ticket RRHH/TI. | Analista SOC (D. Vallarino) |
| **3. Preservación Forense** *(Previo a reiniciar)* | **Antes de apagar o reiniciar el DC:** capturar RAM volátil con FTK Imager (`WIN-SRV22-EN_RAM.mem`), exportar `Security.evtx` y `Sysmon.evtx` con `wevtutil`, tomar snapshots CSV de `Domain Admins` y GPOs y sellar hashes SHA-256. | Líder GRC/IR (J. Ballesteros) |
| **4. Contención** *(RS)* | **Corto plazo:** Deshabilitar cuenta comprometida (`Disable-ADAccount`), expulsar sesiones RDP (`quser` / `logoff`), deshabilitar `WAN_a_LAN` en FortiGate (`set status disable`) y bloquear IP atacante.<br>**Largo plazo:** Aislar cuentas administrativas de sesiones ordinarias y auditar tickets Kerberos. | Ing. Infraestructura + Analista SOC |
| **5. Erradicación** | Eliminar cuentas no autorizadas (`Remove-ADUser`), depurar `Domain Admins` (solo `Administrator`), rotar contraseñas afectadas ($\ge 14$ caracteres), evaluar doble rotación de `krbtgt` ante compromiso `Tier 0` y revisar tareas/servicios/GPOs con Sysmon y Policy Analyzer. | Ing. Infraestructura |
| **6. Recuperación** *(RC)* | Rehabilitar cuentas legítimas verificadas (`Unlock-ADAccount` / `Enable-ADAccount`) tras validación con el titular; reevaluar postura con Wazuh SCA y PingCastle; mantener monitoreo intensificado durante 72 horas sobre Finanzas, RRHH y TI. | Ing. Infraestructura + Analista SOC |
| **7. Post-Incidente y Legal** | Emitir notificación inmediata y sin dilación indebida a ANTAI (Ley 81) y reporte técnico a CSIRT Panamá; celebrar reunión de lecciones aprendidas, ajustar reglas UEBA y reforzar la cápsula de concienciación cada 6 meses. | Líder GRC/IR + Despacho Alcalde |

*(El detalle completo del triage de las 10 alertas reales se encuentra en [Entregable 03](03-linea-base-ueba-y-reglas-identidad.md#3-triage-documentado-de-10-alertas-reales-del-laboratorio)).*

---

## 3. Política Institucional de Seguridad de Identidades (`ave.local`)

1. **Contraseñas y Bloqueo:** Mínimo **14 caracteres**, historial de **24** claves, complejidad habilitada, prohibición de reutilización en cuentas personales y bloqueo automático tras **5 intentos fallidos por 30 minutos**.
2. **Mínimo Privilegio:** Membresía de `Domain Admins` restringida a administración dedicada (sin navegación web ni correo). Acceso RDP concedido exclusivamente vía `GRP_Acceso_RDP` con NLA obligatorio.
3. **Línea Base UEBA:** Horario operativo autorizado L–V de `08:00 a.m. a 04:00 p.m.` (`UTC-5`) desde `10.10.10.0/24`. Toda excepción nocturna o externa requiere ticket aprobado por TI.

---

## 4. Cumplimiento Legal: Ley 81 de 2019 (ANTAI) y Coordinación con CSIRT Panamá

Al tratar datos personales de funcionarios y contribuyentes en RRHH, Finanzas y Atención al Contribuyente, la Alcaldía actúa como responsable del tratamiento bajo la **Ley 81 de 26 de marzo de 2019** y su **Decreto Ejecutivo N.° 285 de 2021**:

- **Principio de Seguridad y Confidencialidad:** Obliga a mantener salvaguardas técnicas y organizativas proporcionales al riesgo (endurecimiento CIS, monitoreo SIEM/UEBA, segregación RBAC y preservación verificable).
- **Notificación ante Brechas de Seguridad (Art. 37 del Decreto Ejecutivo 285 de 2021):** Confirmado un incidente con posible compromiso de datos personales, el Oficial de Protección de Datos (DPO) y el Despacho del Alcalde deben notificar **de inmediato y sin dilación indebida** a la **ANTAI** y a los **titulares afectados** desde la toma de conocimiento (el equipo fija **72 horas únicamente como meta interna operativa** de gestión, no como plazo legal panameño), detallando naturaleza de la brecha, categorías de datos expuestos, medidas de contención y recomendaciones a los afectados.
- **Coordinación con CSIRT Panamá (AIG):** De forma paralela, el Líder IR remite el reporte técnico inicial al CSIRT Panamá con indicadores de compromiso (IoCs), técnicas MITRE ATT&CK y estado de contención para recibir apoyo y contribuir a la alerta temprana nacional.

---

## 5. Anexo Obligatorio: Seguridad en Dispositivos Móviles, Anti-Smishing y MFA

Dado que el vector de entrada del caso fue un ataque de *smishing* suplantando a Recursos Humanos, se establecen controles móviles obligatorios:

| Eje de Control Móvil | Directriz Obligatoria |
| :--- | :--- |
| **MFA basado en App (TOTP / FIDO2)** | Uso obligatorio de aplicaciones autenticadoras TOTP o llaves FIDO2 para RDP y cuentas privilegiadas. **Se prohíbe usar OTP por SMS**, vulnerable a *smishing* y *SIM Swapping*. |
| **Protocolo Anti-Smishing** | Ninguna dirección municipal solicita actualizar planillas, contraseñas o códigos por SMS/WhatsApp. Reportar con captura y remitente al SOC sin tocar enlaces. |
| **Gobierno BYOD / MDM e Inventario** | Registro de teléfonos autorizados en GLPI, perfil de trabajo separado (MDM), bloqueo biométrico/PIN de 6+ dígitos, cifrado activo y parches vigentes. |
| **Orígenes Desconocidos y Permisos** | Prohibido instalar APK/apps fuera de Google Play o App Store; revocación de permisos de lectura de SMS o accesibilidad a apps no verificadas. |
| **Respuesta Rápida Móvil en IRP** | Si un funcionario interactuó con un enlace de smishing: (1) reportar en `< 10 min`; (2) rotar contraseña AD y revocar sesiones; (3) rotar semilla TOTP; (4) vigilar eventos `4624`/`4625` durante 72 horas. |
