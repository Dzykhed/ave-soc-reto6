# Entregable 06 — Informe Forense Inicial (DFIR) y Cadena de Custodia SHA-256

**Proyecto:** Reto 6 — «Credenciales en venta» (`ave.local`) | **Fecha de entrega:** `02/12/2026`  
**Analista / Custodio Principal:** Jeremy Ballesteros (Líder de Respuesta y GRC) con apoyo de Gilberto Wright y Diego Vallarino

---

## 1. Resumen y Alcance Forense

En respuesta al caso *Credenciales en venta*, se realizó una adquisición en vivo (*Live Acquisition*) sobre el Controlador de Dominio **`WIN-SRV22-EN`** (`10.10.10.10`, `ave.local`) el **`23/11/2026` entre las `19:20` y `19:30 UTC-5`**, preservando memoria RAM volátil y registros de seguridad sin reiniciar el servidor, conforme a los principios de orden de volatilidad (**RFC 3227**) e integridad criptográfica (**ISO/IEC 27037**).

| Campo Forense | Especificación Oficial |
| :--- | :--- |
| **ID de Caso** | `DFIR-AVE-2026-006` |
| **Sistema Adquirido** | `WIN-SRV22-EN` (Windows Server 2022 Standard Eval, IP `10.10.10.10`, `ave.local`) |
| **Hora de Sellado SHA-256** | `23/11/2026`, `19:28:13` a `19:28:30 UTC-5` (`America/Panama`) |
| **Herramientas** | Exterro FTK Imager `v8.3.1.6` (RAM), `wevtutil.exe` (`.evtx`), PowerShell AD/GPO y `Get-FileHash -Algorithm SHA256` |
| **Ruta Local de Custodia** | `C:\Herramientas_AVE\Evidencia_Forense\` (excluida de Git los binarios `.mem`/`.evtx`; CSV en [evidencias/csv/](../evidencias/csv/README.md)) |

> **Nota de alcance y limitación:** La adquisición se ejecutó el `23/11/2026` **después** de haber contenido y erradicado el incidente simulado del `22/11` (cuenta `atomic.backdoor` eliminada, política `WAN_a_LAN` deshabilitada y `Kali` apagado). Por ello, la imagen RAM refleja el estado limpio posterior a la erradicación (sirve para validar el procedimiento y como línea base limpia, sin procesos activos del atacante). En un incidente real, la Fase 3 del Playbook exige capturar la RAM **antes** de contener o reiniciar. La reconstrucción cronológica del incidente se sustenta en `Security_WIN-SRV22-EN.evtx`, `Sysmon_WIN-SRV22-EN.evtx` y Wazuh SIEM. Los timestamps de la Sección 3 indican la hora de cálculo SHA-256.

---

## 2. Metodología de Adquisición (Orden de Volatilidad RFC 3227)

1. **Verificación previa de recursos:** Se confirmó en PowerShell `2 GB` de RAM instalada frente a `44.22 GB` libres en disco `C:` para evitar errores de escritura.
2. **Adquisición de memoria física (RAM):** Con **Exterro FTK Imager v8.3.1.6** (*File -> Capture Memory*) se capturó `WIN-SRV22-EN_RAM.mem` (`2,048 MB`), finalizando con estado *«Memory capture finished successfully»*.
3. **Exportación de canales de auditoría (`.evtx`):** Con `wevtutil epl` (mediante [03_Adquisicion_Forense_SHA256.ps1](../servicios/windows-ad/scripts/03_Adquisicion_Forense_SHA256.ps1)) se preservaron `Security_WIN-SRV22-EN.evtx` (`10.07 MB`) y `Sysmon_WIN-SRV22-EN.evtx` (`5.07 MB`).
4. **Fotografía de estado AD y GPOs:** Se exportaron [Domain_Admins_Snapshot.csv](../evidencias/csv/Domain_Admins_Snapshot.csv) (solo `Administrator`) y [GPOs_Snapshot.csv](../evidencias/csv/GPOs_Snapshot.csv).
5. **Sellado SHA-256:** Se generó [Cadena_Custodia_SHA256.csv](../evidencias/csv/Cadena_Custodia_SHA256.csv) con `Get-FileHash -Algorithm SHA256`.

| Preparación y Exportación `.evtx` (`Screenshot_19.png`) | Captura RAM FTK Imager `8.3.1.6` (`CAPTURA #25a`) |
| :---: | :---: |
| ![Preparación forense WIN-SRV22](../evidencias/capturas/37-dfir-limpieza-evtx-snapshots.png) | ![FTK Imager captura RAM](../evidencias/capturas/38-dfir-ftk-imager-ram-2gb.png) |

---

## 3. Inventario de Evidencias y Tabla Oficial de Hashes SHA-256

| ID | Archivo de Evidencia | Tamaño | Hash Criptográfico SHA-256 (64 hex) | Hora Sellado (UTC-5) | Descripción |
| :-: | :--- | :---: | :--- | :---: | :--- |
| **EV-01** | `WIN-SRV22-EN_RAM.mem` | `2048 MB` | `42834364EABB6DD25198D5EE9DFEC8138979E56A5ADA75095EE14EAE8DA51CDE` | `2026-11-23 19:28:30 -05:00` | Volcado íntegro de memoria física RAM (FTK Imager `8.3.1.6`). |
| **EV-02** | `Security_WIN-SRV22-EN.evtx` | `10.07 MB` | `11CFDEE24C9A4C97FE28C6FE531743D7AC3FCE23BC180DCD7CD92A97522E4498` | `2026-11-23 19:28:13 -05:00` | Canal Security Windows (eventos `4624`, `4625`, `4672`, `4720`, `4728`, `4740`). |
| **EV-03** | `Sysmon_WIN-SRV22-EN.evtx` | `5.07 MB` | `1A6385CB8B1B2CED9D2BB74674A6A27B0EFB9FCA39312FCAE55E5BB9EC6C2323` | `2026-11-23 19:28:13 -05:00` | Telemetría avanzada de procesos, red y registro (`Sysmon64`). |
| **EV-04** | `GPOs_Snapshot.csv` | `0.43 KB` | `E784F0186B9FC27C13C6B94A8C89AE2EC2606F6CC40B6EF0DE007DD1518C2E11` | `2026-11-23 19:28:13 -05:00` | Estado y fechas de modificación de las GPOs de `ave.local`. |
| **EV-05** | `Domain_Admins_Snapshot.csv` | `0.08 KB` | `BF794B13B35A7B64215EF8E3E1234A69CB6F2866D9CD13D889E7D675E067F10F` | `2026-11-23 19:28:13 -05:00` | Fotografía de miembros en `Domain Admins` (ausencia de backdoors). |

![Tabla de hashes SHA-256 y Cadena de Custodia (CAPTURA #25b)](../evidencias/capturas/39-dfir-cadena-custodia-sha256.png)

---

## 4. Registro Formal de Cadena de Custodia

| # | Fecha / Hora (`UTC-5`) | Acción / Motivo | Entregado por | Recibido por | Estado de Integridad |
| :-: | :--- | :--- | :--- | :--- | :--- |
| **1** | `2026-11-23 19:28` | Adquisición inicial y sellado SHA-256 (`EV-01` a `EV-05`) | Sistema `WIN-SRV22-EN` | Jeremy Ballesteros | Verificado (`5/5` hashes generados) |
| **2** | `2026-11-23 19:40` | Transferencia de copia de trabajo a estación de análisis y respaldo CSV | Jeremy Ballesteros | Diego Vallarino | Verificado contra `Cadena_Custodia_SHA256.csv` |
| **3** | `2026-11-24 08:00` | Revisión técnica y archivo de copia maestra de solo lectura | Diego Vallarino | Gilberto Wright | Custodia cerrada sin alteraciones |

---

## 5. Hallazgos Preliminares y Análisis con Volatility 3

- **Fuerza bruta y bloqueo efectivo:** Eventos `4625` correlacionados por *Password Spraying* (`Verano2026!`) y bloqueo automático `4740` de `g.frias` por `GPO-02`.
- **Acceso remoto fuera de horario/red:** Inicio de sesión RDP (`4624` Tipo `10`) de `m.solis` detectado por `100603` / `100604` (Nivel 12).
- **Engaño y persistencia detectada:** Activación de `svc.respaldo_ad` (`100609`, Nivel 15) y creación/escalada de `atomic.backdoor` (`4720`/`4728`), cuya erradicación queda verificada en `EV-05`.
- **Guía de análisis profundo en RAM (Volatility 3):** Sobre una copia de trabajo de `EV-01` (`WIN-SRV22-EN_RAM.mem`), ejecutar `windows.pslist`, `windows.pstree`, `windows.netscan`, `windows.cmdline` y `windows.malfind` para confirmar ausencia de inyecciones en memoria o conexiones residuales.
