# Active Directory (`ave.local`) y Scripts en `WIN-SRV22`

Recursos reproducibles para el Controlador de Dominio `WIN-SRV22-EN` (`10.10.10.10`, Windows Server 2022 Standard Evaluation).

## Scripts PowerShell
- [scripts/01_Despliegue_AD_AVE.ps1](scripts/01_Despliegue_AD_AVE.ps1) — Crea la estructura de 6 OUs bajo `OU=Alcaldia_Valle_Escondido,DC=ave,DC=local`, 4 grupos RBAC, 8 cuentas municipales y el Honeytoken `svc.respaldo_ad` (solicita contraseña vía `$env:AVE_DEFAULT_PASS` o `Read-Host -AsSecureString`).
- [scripts/02_Hardening_CIS_AVE.ps1](scripts/02_Hardening_CIS_AVE.ps1) — Aplica los controles CIS de contraseñas/bloqueo, firma SMB, deshabilitación SMBv1, NTLMv2 (`5`), `RestrictAnonymous=1`, `RunAsPPL=1`, RDP NLA y deshabilitación de `Guest`.
- [scripts/03_Adquisicion_Forense_SHA256.ps1](scripts/03_Adquisicion_Forense_SHA256.ps1) — Exporta `Security` y `Microsoft-Windows-Sysmon/Operational` (`.evtx`), genera snapshots CSV y calcula hashes SHA-256.
- [scripts/04_Verificacion_10_Controles_AVE.ps1](scripts/04_Verificacion_10_Controles_AVE.ps1) — Evalúa en bloque los 10 controles CIS (`C01–C10`) y muestra la tabla comparativa `Antes / Despues` en `WIN-SRV22`.

## Respaldos y Telemetría
- [backups/AD_Estructura_OUs_Usuarios.csv](backups/AD_Estructura_OUs_Usuarios.csv) — Exportación real de OUs y usuarios de `ave.local`.
- [backups/AuditPol_Actual.txt](backups/AuditPol_Actual.txt) — Política de auditoría avanzada activa en `WIN-SRV22`.
- [backups/GPOs_Backup/manifest.xml](backups/GPOs_Backup/manifest.xml) — Respaldo exportado de las 5 GPOs (`Default Domain Policy`, `Default Domain Controllers Policy`, `GPO-01`, `GPO-02`, `GPO-03`).
- [sysmon/sysmonconfig-export.xml](sysmon/sysmonconfig-export.xml) — Configuración SwiftOnSecurity usada por `Sysmon64`.
