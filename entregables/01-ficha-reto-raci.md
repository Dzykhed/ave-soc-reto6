# Entregable 01 — Ficha del Reto 6, Objetivos, RA1–RA5, Alcance y Matriz RACI

**Asignatura:** Técnicas de Seguridad Informática I (EID1067) | **Grupo:** D-CS-4-1 | **III Cuatrimestre 2026**  
**Docente:** Juan Pablo Zelayandia | **Fecha de entrega:** `02/12/2026`  
**Equipo:** Gilberto Wright (Ing. de Infraestructura Defensiva), Diego Vallarino (Analista SOC), Jeremy Ballesteros (Líder de Respuesta y GRC)

---

## 1. Identificación General del Reto

| Campo | Detalle Oficial |
| :--- | :--- |
| **Nombre del Proyecto / Reto** | Reto 6 — «Credenciales en venta» |
| **Organización Simulada** | Alcaldía de Valle Escondido (Entidad Municipal, República de Panamá) |
| **Dominio Corporativo** | `ave.local` (NetBIOS: `AVE`) |
| **Especialidad del SOC** | Seguridad de Identidades (Active Directory Domain Services + UEBA básico) |
| **Incidente Simulado** | Robo de credenciales tras campaña de smishing, acceso RDP fuera de horario/red, *password spraying* y escalada de privilegios a `Domain Admins` |
| **Funciones NIST CSF 2.0** | Proteger (`PR`), Detectar (`DE`) y Gobernar (`GV`), complementadas con Responder (`RS`) y Recuperar (`RC`) |
| **Marco Legal Aplicable** | Ley 81 de 26 de marzo de 2019 (Decreto Ejecutivo 285 de 2021 — ANTAI) y coordinación con CSIRT Panamá (AIG) |
| **Repositorio Git Oficial** | `https://github.com/Dzykhed/ave-soc-reto6` |

---

## 2. Contexto del Caso, Gran Idea y Pregunta Esencial

Un periodista local alerta a la Alcaldía de Valle Escondido que en un foro clandestino se ofertan presuntos «accesos al sistema municipal». Dos días antes de la alerta, varios funcionarios recibieron un SMS fraudulento (*smishing*) suplantando a Recursos Humanos con un enlace para «actualizar su planilla». El despacho del alcalde manifiesta preocupación por la posible exposición de datos personales de funcionarios y contribuyentes y las obligaciones legales ante la Autoridad Nacional de Transparencia y Acceso a la Información (ANTAI).

- **Gran Idea (ABR):** La identidad digital es el perímetro principal de una institución; proteger Active Directory requiere combinar endurecimiento técnico medible, detección basada en comportamiento (UEBA), engaño defensivo (Honeytoken) y concienciación continua.
- **Pregunta Esencial (ABR):** *¿Cómo detectar que un atacante usa credenciales legítimas, cuando para el sistema «parece un empleado»?*

---

## 3. Objetivos y Resultados de Aprendizaje (RA1–RA5)

### 3.1 Objetivo General
Implementar controles técnicos y administrativos sobre la identidad en Active Directory (`ave.local`), integrados con monitoreo UEBA en Wazuh SIEM/XDR y un programa medible de concienciación, para prevenir, detectar y contener el abuso de credenciales institucionales en la Alcaldía de Valle Escondido.

### 3.2 Objetivos Específicos
1. **Gobierno de identidad (AD DS):** Promover `WIN-SRV22` a Controlador de Dominio con 6 Unidades Organizativas municipales, 4 grupos de seguridad RBAC, 8 cuentas de funcionarios y una cuenta señuelo (*Honeytoken*).
2. **Endurecimiento de políticas (GPO y CIS):** Aplicar directivas `GPO-01`, `GPO-02` y `GPO-03` y controles CIS medidos antes y después mediante Wazuh SCA, CIS-CAT Lite, Lynis, PingCastle y Microsoft Policy Analyzer.
3. **Detección SIEM y comportamiento anómalo (UEBA):** Definir la línea base institucional (horario L–V `08:00 a.m. – 04:00 p.m. UTC-5` y LAN `10.10.10.0/24`) y desplegar reglas personalizadas `ave_identidad_rules.xml` (`100600` a `100609`) para eventos `4625`, `4624` tipo `10`, `4720`, `4728`/`4732`, `4672` y uso del Honeytoken.
4. **Programa de concienciación e integración móvil:** Diseñar una microcapacitación de 5 minutos en ciclo periódico cada 6 meses, ejecutar un simulacro controlado de phishing con GoPhish y MailHog e integrar controles contra smishing y MFA TOTP.
5. **Respuesta a incidentes, forense y cumplimiento legal:** Operacionalizar el Plan de Respuesta a Incidentes (NIST SP 800-61 Rev. 3), preservar evidencia volátil/registros con SHA-256 (FTK Imager) y definir el flujo de notificación bajo Ley 81 de 2019 (ANTAI) y CSIRT Panamá.

### 3.3 Resultados de Aprendizaje (RA1–RA5)

- **RA1. Configura políticas de dominio alineadas con buenas prácticas (CIS, Microsoft):** Aplica `GPO-01`/`02`/`03` y 10 controles CIS en `ave.local`, medidos antes y después con Wazuh SCA (`31 % -> 39 %`), PingCastle (`55/100`) y Policy Analyzer (`363` ítems). *Evidencia:* [Entregable 04](04-postura-hardening-10-controles.md).
- **RA2. Interpreta eventos de seguridad de Windows y los vincula con técnicas de acceso a credenciales:** Relaciona eventos `4625`, `4624` tipo `10`, `4720`, `4728`/`4732` y `4672` con técnicas MITRE ATT&CK (`T1110.003`, `T1078`, `T1136.002`, `T1098`) y documenta el triaje de 10 alertas. *Evidencia:* [Entregable 03](03-linea-base-ueba-y-reglas-identidad.md).
- **RA3. Diseña reglas basadas en comportamiento, no solo en firmas:** Implementa `100600–100609` (horario laboral `100603` Nivel 12, origen de red `100604` Nivel 12, umbral de fallos `100601` Nivel 12 y Honeytoken `100609` Nivel 15) sobre la línea base institucional. *Evidencia:* [Entregable 03](03-linea-base-ueba-y-reglas-identidad.md) y [ave_identidad_rules.xml](../servicios/wazuh/rules/ave_identidad_rules.xml).
- **RA4. Capacita a usuarios no técnicos y mide el resultado:** Ejecuta un simulacro piloto con GoPhish + MailHog (`3 de 3`, muestra `n = 3` solo indicativa), redacta una cápsula cronometrada de 5 minutos y define 5 KPIs periódicos cada 6 meses. *Evidencia:* [programa-concienciacion/](../programa-concienciacion/README.md).
- **RA5. Identifica las obligaciones de notificación según la Ley 81 de 2019:** Define el flujo de notificación inmediata y sin dilación indebida a ANTAI y titulares afectados (Art. 37 Decreto Ejecutivo 285 de 2021; 72 h como meta interna del equipo) y reporte técnico a CSIRT Panamá. *Evidencia:* [Entregable 05](05-irp-playbook-ley81-moviles.md).

---

## 4. Alcance y Supuestos Técnicos

| Nivel de Alcance | Requerimiento Oficial del Reto 6 | Estado Verificado |
| :--- | :--- | :--- |
| **Alcance Mínimo (Obligatorio)** | AD DS en `WIN-SRV22`, 3 GPOs de seguridad, 4+ reglas de identidad en Wazuh, línea base UEBA y plan de concienciación con KPIs. | **CUMPLIDO** (`ave.local`, `GPO-01/02/03`, 10 reglas `100600–100609`, tabla UEBA y plan semestral). |
| **Alcance de Excelencia (Nivel 90–100)** | Evaluación de salud AD con PingCastle, simulacro aislado GoPhish + MailHog, cuenta señuelo Honeytoken y pruebas de auditoría/emulación. | **CUMPLIDO** (PingCastle `55/100`, Policy Analyzer `363` ítems, GoPhish+MailHog piloto `n = 3`, Honeytoken `svc.respaldo_ad` regla `100609` N15, Atomic Red Team `T1087.002`/`T1136.002`). |
| **Integración Interdisciplinaria** | Auditoría (criterio-causa-efecto), Dispositivos Móviles (BYOD/MDM, smishing, MFA TOTP), Seguridad en SO (CIS/Sysmon) y Criptografía (SHA-256). | **CUMPLIDO** (Entregables 04, 05, 06 y Programa de Concienciación). |

### Supuestos y Restricciones Operativas
- **Licencia de evaluación FortiGate-VM:** Limita el firewall a 1 vCPU, 2 GB RAM, máximo 3 interfaces, 3 políticas de firewall y 3 rutas estáticas; la inspección IDS de red se realiza con Suricata en `UBU-SOC` y la única VIP externa permanente es `VIP-Wazuh (:8443)`.
- **Cobertura de herramientas de postura:** Debido al alcance acotado de CIS-CAT Lite para Windows Server 2022, se empleó **Wazuh SCA** para medir `WIN-SRV22-EN` y **CIS-CAT Lite + Lynis** para `UBU-SOC`.
- **Entorno aislado y ético:** Todos los nodos operan en VMware Workstation (`VMnet8` NAT y `VMnet2` Host-only sin DHCP), sin puente hacia la red institucional y sin tráfico SMTP externo.
- **Sincronización horaria:** Todos los servidores operan en `UTC-5` (`America/Panama`) para asegurar correlación horaria en reglas UEBA y trazabilidad forense.

---

## 5. Organización del Equipo y Matriz RACI

| Integrante | Rol de Liderazgo | Responsabilidades Principales | Competencia Clave |
| :--- | :--- | :--- | :--- |
| **Gilberto Wright** | Ingeniero de Infraestructura Defensiva | `FortiGate VM` (interfaces, rutas, VIPs, 3 políticas), `WIN-SRV22` (AD DS, 6 OUs, grupos RBAC, GPOs, hardening CIS), despliegue Docker Compose en `UBU-SOC` y scripts PowerShell/Bash. | (2) Operar herramientas de control de acceso y mitigación |
| **Diego Vallarino** | Analista SOC | Wazuh SIEM/XDR `4.9.0`, Sysmon64, Suricata IDS, reglas `ave_identidad_rules.xml` (`100600–100609`), triage de alertas, PingCastle, Policy Analyzer, CIS-CAT Lite y Lynis. | (1) Monitorear y (12) evaluar alertas |
| **Jeremy Ballesteros** | Líder de Respuesta y GRC | Políticas de seguridad (identidad y dispositivos móviles), IRP, Playbook, adquisición forense (FTK Imager + SHA-256), Tabletop (MTTD/MTTR), cumplimiento Ley 81/ANTAI, GoPhish/MailHog e Informe Ejecutivo. | (4) Políticas, (5) capacitar y (11) modelos de respuesta |

### Matriz RACI Operativa

Convención: **R** = Responsable | **A** = Aprobador | **C** = Consultado | **I** = Informado.

| Proceso / Actividad Clave | Ing. Infra. (G. Wright) | Analista SOC (D. Vallarino) | Líder GRC/IR (J. Ballesteros) | Despacho Alcalde | RRHH / DPO |
| :--- | :---: | :---: | :---: | :---: | :---: |
| 1. Segmentación de red y 3 políticas FortiGate VM | **R / A** | C | I | I | I |
| 2. Administración AD DS (`ave.local`, OUs, GPOs, CIS) | **R / A** | C | I | I | C |
| 3. Despliegue Docker SOC (Wazuh, Suricata, GLPI, GoPhish) | **R** | **A** | C | I | I |
| 4. Reglas SIEM/UEBA (`100600–100609`) y monitoreo | C | **R / A** | I | I | I |
| 5. Auditorías de postura (SCA, PingCastle, Policy Analyzer, Lynis) | C | **R / A** | C | I | I |
| 6. Pruebas controladas y contención del incidente | **R** | **R** | **A** | I | I |
| 7. Preservación forense (FTK Imager, `.evtx`, SHA-256) | C | C | **R / A** | I | I |
| 8. IRP, Playbook, Tabletop y Anexo Móvil | C | C | **R / A** | I | C |
| 9. Evaluación de brecha y notificación (Ley 81 / ANTAI / CSIRT) | I | C | **R** | **A** | C |
| 10. Programa de concienciación (cada 6 meses) y GoPhish | C | I | **R / A** | I | C |
| 11. Informe Ejecutivo y sustentación | **R** | **R** | **R / A** | I | I |
