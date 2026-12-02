# Entregable 02 — Arquitectura de Red, Inventario de Activos y Matriz de Criticidad

**Proyecto:** Reto 6 — «Credenciales en venta» (`ave.local`) | **Fecha de entrega:** `02/12/2026`  
**Responsable principal:** Gilberto Wright (Infraestructura Defensiva) con revisión de Diego Vallarino y Jeremy Ballesteros

---

## 1. Arquitectura de Red «Homelab Istmo SOC»

El diseño perimetral obliga a que todo tráfico entre la zona externa (`VMnet8`) y la red interna municipal (`VMnet2`) cruce por **FortiGate VM**, mientras toda la telemetría converge en **Wazuh SIEM/XDR (`UBU-SOC`)**.

![Diagrama de red Reto 6 — Homelab Istmo SOC](../evidencias/diagrama-red-reto6.png)

### 1.1 Segmentación de Red (VMware Workstation y FortiGate VM)

| Interfaz FortiGate | Red VMware | Direccionamiento IP | Equipos y Función |
| :--- | :--- | :--- | :--- |
| **`port1` — WAN** | `VMnet8` (NAT) | `172.16.116.0/24`<br>FortiGate: `172.16.116.128`<br>Gateway NAT: `172.16.116.2` | `Kali Linux` (nodo de validación encendido solo durante pruebas controladas) y acceso externo a `VIP-Wazuh`. |
| **`port2` — LAN** | `VMnet2` (Host-only, sin DHCP) | `10.10.10.0/24`<br>Gateway: `10.10.10.1` | `WIN-SRV22` (`10.10.10.10` — Controlador de Dominio `ave.local`) y `UBU-SOC` (`10.10.10.20` — Wazuh, Suricata, GLPI, GoPhish/MailHog). |
| **`port3` — DMZ** | `VMnet3` (Reservada) | `172.16.10.0/24` | Segmento reservado para servicios desmilitarizados futuros. |

| Interfaces FortiGate (`48.png`) | Ruta Estática por Defecto (`49.png`) |
| :---: | :---: |
| ![Interfaces FortiGate](../evidencias/capturas/01-fortigate-interfaces.png) | ![Ruta estática FortiGate](../evidencias/capturas/02-fortigate-ruta-estatica.png) |

---

### 1.2 Políticas de Firewall, VIPs y Telemetría Syslog (`514/UDP`)

Respetando el límite de licencia de evaluación de FortiGate VM (máximo **3 políticas**), el perímetro opera con denegación implícita (`Implicit Deny`) y tres políticas explícitas con `Log Allowed Traffic: All Sessions`:

| ID | Nombre de Política | Interfaces | Origen $\to$ Destino | Acción / NAT / Log | Propósito Operativo |
| :-: | :--- | :--- | :--- | :--- | :--- |
| **1** | `Permite_LAN_Internet` | `port2` $\to$ `port1` | `all` $\to$ `all` (`ALL`) | `ACCEPT` / NAT Habilitado / `Log: All` | Salida controlada de `WIN-SRV22` y `UBU-SOC` para actualizaciones e imágenes Docker. |
| **2** | `Entrada_Servicios_SOC` | `port1` $\to$ `port2` | `all` $\to$ `VIP-Wazuh` (`:8443`) | `ACCEPT` / NAT Deshabilitado / `Log: All` | Publica únicamente el Dashboard de Wazuh (`8443/TCP`), evitando choque con el puerto `8080/TCP` local de GoPhish. |
| **3** | `WAN_a_LAN` | `port1` $\to$ `port2` | `all` $\to$ `VIP-SMB-AD` (`:445`), `VIP-RDP-AD` (`:3389`) | `ACCEPT` (**Deshabilitada post-prueba**) / NAT Deshabilitado / `Log: All` | Ventana controlada para pruebas *Password Spraying* y RDP desde Kali sin ocultar la IP origen; deshabilitada al finalizar. |

> **Flujo de telemetría hacia Wazuh (`10.10.10.20`):** `WIN-SRV22-EN` remite Security y Sysmon por `1514/TCP`; FortiGate envía logs por Syslog `514/UDP` desde el plano local; Suricata IDS (`eve.json`) entrega eventos al `wazuh-agent` local en `UBU-SOC` mediante volumen compartido. Ver detalle en [servicios/fortigate/politicas_y_vips.md](../servicios/fortigate/politicas_y_vips.md).

| Política 1 `Permite_LAN_Internet` (`6.png`) | Eventos FortiGate en Wazuh SIEM (`Screenshot_3.png`) |
| :---: | :---: |
| ![Política 1 FortiGate](../evidencias/capturas/03-fortigate-politica-lan-internet.png) | ![Syslog FortiGate en Wazuh](../evidencias/capturas/04-fortigate-syslog-wazuh.png) |

---

## 2. Inventario Técnico de Activos y Estructura Active Directory

### 2.1 Inventario de Activos del Reto 6

| ID | Activo / Hostname | Tipo | IP / Red | Especificaciones Base | Servicios y Agentes |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **ACT-01** | `WIN-SRV22` (`WIN-SRV22-EN`) | Servidor Virtual (DC) | `10.10.10.10` (`VMnet2`) | Windows Server 2022 Standard Eval (EN), 2 vCPU, 2–4 GB RAM, 60 GB disco | AD DS (`ave.local`), DNS interno, 3 GPOs, Sysmon64, Wazuh Agent, GLPI Agent |
| **ACT-02** | `UBU-SOC` | Servidor Virtual (SIEM / SOC) | `10.10.10.20` (`VMnet2`) | Ubuntu Server 24.04 LTS, 4 vCPU, 10–12 GB RAM (+8 GB Swap), 100 GB disco | Docker Compose: Wazuh `4.9.0` (`:8443`), Suricata `7.0.6` IDS, GLPI + MariaDB (`:8088`), Wazuh Agent |
| **ACT-03** | `FortiGate-VM64` | Appliance Virtual (Firewall) | WAN: `172.16.116.128`<br>LAN: `10.10.10.1` | FortiOS v7.4.12 Eval Permanente, 1 vCPU, 2 GB RAM, 2 GB disco | Segmentación WAN/LAN, NAT, VIPs (`VIP-Wazuh`, `VIP-SMB-AD`, `VIP-RDP-AD`), Syslog `514/UDP` |
| **ACT-04** | Stack Concienciación (`ave-gophish` / `ave-mailhog`) | Contenedores Docker en `UBU-SOC` | `10.10.10.20` (`:3333`, `:8080`, `:8025`, `:1025`) | `gophish/gophish:latest` y `mailhog/mailhog:latest` | Simulacros de phishing en laboratorio aislado sin tráfico SMTP hacia Internet |
| **ACT-05** | `Kali Linux` (Nodo Validación) | Estación Virtual | `172.16.116.x` (`VMnet8` NAT) | Kali Linux 64-bit, 2 vCPU, 2–4 GB RAM (apagada fuera de pruebas) | Validación controlada (`NetExec`, `smbclient`, `xfreerdp3`) |
| **ACT-06** | Dispositivos Móviles Municipales | Teléfonos Institucionales / BYOD | Red Móvil / Wi-Fi | Smartphones Android/iOS (alcance normativo) | Vector inicial de smishing y plataforma para MFA TOTP |
| **ACT-07** | Datos de Planilla, RRHH y Contribuyentes | Activos de Información (Ley 81) | OUs Finanzas, RRHH y Contribuyente | Bases y archivos con datos personales | Protegidos por RBAC, GPOs de contraseñas/bloqueo y auditoría avanzada |
| **ACT-08** | Cuenta Señuelo (`svc.respaldo_ad`) | Honeytoken AD | `10.10.10.10` (`OU=Tecnologia_TI`) | Cuenta sin uso legítimo ni sesiones reales | Dispara alerta crítica Nivel 15 (regla `100609`) ante cualquier intento de uso |

| Conectividad LAN (`50.png`) | Servidor Local `ave.local` (`52.png`) | Servicios `Sysmon64` y `WazuhSvc` (`57.png`) |
| :---: | :---: | :---: |
| ![Conectividad WIN-SRV22](../evidencias/capturas/05-win-srv22-conectividad-wazuhsvc.png) | ![Servidor local ave.local](../evidencias/capturas/06-win-srv22-servidor-local-ave.png) | ![Sysmon64 y WazuhSvc](../evidencias/capturas/07-win-srv22-sysmon-wazuhsvc.png) |

---

### 2.2 Estructura Active Directory (`ave.local`)

| Unidad Organizativa (6 OUs) | Cuentas (`sAMAccountName`) | Grupos de Seguridad (RBAC) | Función y Sensibilidad |
| :--- | :--- | :--- | :--- |
| **`OU=Tecnologia_TI`** | `g.wright`, `d.vallarino`, `svc.respaldo_ad` (Honeytoken) | `GRP_TI_Soporte`, `GRP_Alcaldia_Empleados` | Administración de sistemas, operación SOC y cuenta señuelo monitoreada (`100609`). |
| **`OU=Despacho_Alcalde`** | `j.ballesteros`, `a.caballero` | `GRP_Alcaldia_Empleados` | Alta dirección municipal y toma de decisiones. |
| **`OU=Finanzas_y_Planilla`** | `m.solis` | `GRP_Acceso_RDP`, `GRP_Alcaldia_Empleados` | Gestión de planilla y finanzas (habilitada para RDP mediante `Remote Desktop Users`). |
| **`OU=Recursos_Humanos`** | `g.frias` | `GRP_RRHH_Planilla`, `GRP_Alcaldia_Empleados` | Expedientes de personal y datos protegidos por Ley 81 de 2019. |
| **`OU=Atencion_Contribuyente`** | `n.perea`, `j.leon` | `GRP_Alcaldia_Empleados` | Recaudación y atención ciudadana sobre bases de contribuyentes. |
| **`OU=Grupos_Municipales`** | Contenedor exclusivo de grupos | `GRP_TI_Soporte`, `GRP_Alcaldia_Empleados`, `GRP_Acceso_RDP`, `GRP_RRHH_Planilla` | Delegación RBAC centralizada sin asignación directa de permisos a usuarios. |

![Árbol de OUs y usuarios en ADUC (53.png)](../evidencias/capturas/08-aduc-estructura-6-ous.png)

---

## 3. Matriz de Criticidad de Activos (CIA + Impacto al Negocio)

Escala de 1 (Bajo) a 4 (Crítico) en **Confidencialidad (C)**, **Integridad (I)**, **Disponibilidad (D)** e **Impacto al Negocio / Legal (N)** (Ley 81 de 2019). Puntaje máximo: `16`.

| ID | Activo | Propietario | C | I | D | N | Criticidad | Impacto Principal |
| :--- | :--- | :--- | :-: | :-: | :-: | :-: | :--- | :--- |
| **ACT-01** | Controlador de Dominio `WIN-SRV22` y AD (`ave.local`) | Tecnología TI | 4 | 4 | 4 | 4 | **16/16 — CRÍTICO** | Compromiso total del dominio, escalada a `Domain Admins` y paralización municipal. |
| **ACT-02** | Servidor SIEM/XDR `UBU-SOC` (Wazuh `4.9.0`, Suricata, GLPI) | Analista SOC | 3 | 4 | 4 | 4 | **15/16 — CRÍTICO** | Pérdida de visibilidad de incidentes y capacidad de respuesta. |
| **ACT-03** | Firewall Perimetral `FortiGate-VM64` | Tecnología TI | 3 | 4 | 4 | 4 | **15/16 — CRÍTICO** | Exposición directa de SMB/RDP a Internet y ruptura de segmentación. |
| **ACT-07** | Datos de Planilla, RRHH y Contribuyentes | Finanzas / RRHH / DPO | 4 | 4 | 3 | 4 | **15/16 — CRÍTICO** | Exfiltración de datos personales y sanciones administrativas (ANTAI — Ley 81). |
| **ACT-08** | Cuenta Señuelo Honeytoken (`svc.respaldo_ad`) | Analista SOC | 2 | 4 | 2 | 4 | **12/16 — ALTO** | No afecta producción, pero su uso confirma intrusión activa con alta fidelidad. |
| **ACT-06** | Dispositivos Móviles Municipales (Smishing / MFA) | TI / Usuarios | 3 | 3 | 2 | 3 | **11/16 — ALTO** | Vector de entrada para robo de claves vía SMS o interceptación de códigos OTP por SMS. |
| **ACT-04** | Plataforma GoPhish + MailHog | Líder GRC / RRHH | 2 | 2 | 2 | 2 | **8/16 — MEDIO** | Uso exclusivo de entrenamiento interno sin datos productivos ni salida externa. |
