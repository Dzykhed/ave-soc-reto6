# 04 — Validación del Incidente Controlado (`Kali` $\to$ `FortiGate`) y Forense DFIR

> **Nota ética:** Todas las pruebas desde `Kali Linux` (`VMnet8`) se ejecutaron exclusivamente contra las VIPs temporales de `FortiGate VM` (`172.16.116.128`) en ventanas controladas. Al terminar se cerró la política `WAN_a_LAN` y se apagó `Kali`.

---

## 1. Diagnóstico de Ruta y Apertura Temporal (`Kali` + `FortiGate`)

En `Kali Linux` (`VMnet8`), verificar que el tráfico cruce por `172.16.116.128` (y no por `172.16.116.2` directo):
```bash
ip a ; ip route
traceroute -n 172.16.116.128
```

---

## 2. Simulación de *Password Spraying* y Bloqueo Automático (`NetExec` + `smbclient`)

En `Kali Linux` (`VMnet8`):
```bash
# 1. Password Spraying con contraseña común Verano2026! sobre lista users.txt
nxc smb 172.16.116.128 -u users.txt -p 'Verano2026!' -d ave.local

# 2. Prueba de bloqueo sobre g.frias (umbral GPO-02 = 5 intentos)
nxc smb 172.16.116.128 -u g.frias -p pass_malas.txt -d ave.local
smbclient //172.16.116.128/NETLOGON -U 'AVE/g.frias%<CLAVE_PRUEBA>' -c 'exit'
```

- **Resultado observado:** `nxc` confirmó `(signing:True) (SMBv1:None)` y devolvió `STATUS_ACCOUNT_LOCKED_OUT` al quinto fallo; `smbclient` devolvió `NT_STATUS_ACCOUNT_LOCKED_OUT`; Wazuh disparó **`100600`** (N6), **`100601`** (N12 UEBA) y **`60115`** (N9 bloqueo GPO).
- **Evidencias:** [NetExec Spraying](../evidencias/capturas/32-kali-netexec-password-spraying.png) · [Bloqueo g.frias](../evidencias/capturas/33-kali-netexec-bloqueo-gfrias.png) · [smbclient locked out](../evidencias/capturas/34-kali-smbclient-locked-out.png) · [Wazuh 100601 y 60115](../evidencias/capturas/35-wazuh-alerta-100601-60115.png)

---

## 3. Simulación de Acceso RDP Fuera de Horario y desde IP Externa (`FreeRDP`)

En `Kali Linux` (`VMnet8`), fuera del horario laboral L–V `08:00–16:00 UTC-5`:
```bash
xfreerdp3 /v:172.16.116.128 /u:'AVE\m.solis' /p:'<CLAVE_PRUEBA>' /cert:ignore
```

- **Resultado observado:** Acceso RDP autenticado sobre `WIN-SRV22-EN`; Wazuh registró alerta UEBA **`100603`** (**Nivel 12**, acceso RDP fuera de horario) y evaluó origen externo fuera de `10.10.10.0/24` (**`100604`**, **Nivel 12**).
- **Evidencias:** [xfreerdp3 desde Kali](../evidencias/capturas/36-kali-xfreerdp3-rdp-fuera-horario.png) · [Alertas UEBA 100603 y 100601](../evidencias/capturas/24-wazuh-ueba-spraying-rdp-100603.png)

---

## 4. Contención, Cierre Perimetral y Preservación Forense DFIR

### A. Cierre de Política Temporal en `FortiGate VM` (CLI)
```text
config firewall policy
    edit 3
        set status disable
    next
end
```

### B. Contención y Desbloqueo en `WIN-SRV22-EN` (PowerShell Administrador)
```powershell
# Verificar eventos locales en Security
Get-WinEvent -FilterHashtable @{LogName='Security';Id=4624,4625,4672,4720,4728,4732,4740} -MaxEvents 20 | Format-Table TimeCreated,Id,@{N='Usuario';E={$_.Properties[5].Value}} -AutoSize

# Contención de sesiones o cuentas comprometidas
quser
# logoff <ID_SESION>
# Disable-ADAccount -Identity "<cuenta_comprometida>"
# Remove-ADGroupMember -Identity "Domain Admins" -Members "<cuenta_comprometida>" -Confirm:$false

# Desbloqueo controlado post-prueba
Search-ADAccount -LockedOut | Unlock-ADAccount
```

### C. Adquisición Forense (RAM 2 GB + `.evtx` + SHA-256)
```powershell
# 1. Comprobar RAM instalada (2 GB) vs espacio libre en disco C: (44.22 GB) antes de volcar RAM
$evDir = "C:\Herramientas_AVE\Evidencia_Forense"
New-Item -Path $evDir -ItemType Directory -Force | Out-Null
$ramGB  = [math]::Round((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory / 1GB, 2)
$freeGB = [math]::Round((Get-PSDrive C).Free / 1GB, 2)
Write-Host "RAM instalada: $ramGB GB | Espacio libre en C:: $freeGB GB" -ForegroundColor Cyan
```
1. Con **Exterro FTK Imager v8.3.1.6** (*File -> Capture Memory* $\to$ `C:\Herramientas_AVE\Evidencia_Forense\WIN-SRV22-EN_RAM.mem`), capturar la memoria física (`2,048 MB`).
2. Ejecutar [03_Adquisicion_Forense_SHA256.ps1](../servicios/windows-ad/scripts/03_Adquisicion_Forense_SHA256.ps1) para exportar `Security_WIN-SRV22-EN.evtx`, `Sysmon_WIN-SRV22-EN.evtx`, `Domain_Admins_Snapshot.csv`, `GPOs_Snapshot.csv`, generar `Cadena_Custodia_SHA256.csv` y mostrar la tabla SHA-256.

**Evidencias:** [Preparación DFIR](../evidencias/capturas/37-dfir-limpieza-evtx-snapshots.png) · [FTK Imager RAM](../evidencias/capturas/38-dfir-ftk-imager-ram-2gb.png) · [Hashes SHA-256](../evidencias/capturas/39-dfir-cadena-custodia-sha256.png)
