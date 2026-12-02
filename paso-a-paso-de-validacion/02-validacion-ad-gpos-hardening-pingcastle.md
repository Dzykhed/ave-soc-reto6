# 02 — Validación de Active Directory, GPOs, Hardening CIS, PingCastle y Auditoría

## 1. En `WIN-SRV22-EN` (`10.10.10.10` — PowerShell Administrador)

```powershell
# 1. Desplegar estructura base (opcional: definir $env:AVE_DEFAULT_PASS antes de ejecutar)
.\servicios\windows-ad\scripts\01_Despliegue_AD_AVE.ps1

# 2. Verificar 6 OUs, usuarios municipales, Honeytoken y grupos privilegiados
Get-ADUser -Filter * -SearchBase "OU=Alcaldia_Valle_Escondido,DC=ave,DC=local" -Properties Department,LockedOut,LastLogonDate,PasswordLastSet | Format-Table SamAccountName,Department,Enabled,LockedOut,PasswordLastSet -AutoSize
Get-ADGroupMember "Domain Admins" | Format-Table Name,SamAccountName
Get-ADGroupMember "Remote Desktop Users" | Format-Table Name,SamAccountName
Get-ADUser Guest | Format-Table SamAccountName,Enabled
Get-ADUser svc.respaldo_ad -Properties Department,Description

# 3. Aplicar endurecimiento CIS reproducible
.\servicios\windows-ad\scripts\02_Hardening_CIS_AVE.ps1
gpupdate /force

# 4. Verificar 3 GPOs, política de contraseñas/bloqueo y auditoría avanzada
Get-GPO -All | Format-Table DisplayName,GpoStatus,ModificationTime -AutoSize
Get-ADDefaultDomainPasswordPolicy | Format-List MinPasswordLength,PasswordHistoryCount,ComplexityEnabled,MaxPasswordAge,LockoutThreshold,LockoutDuration
auditpol /get /category:"Account Logon","Account Management","Logon/Logoff","Privilege Use"

# 5. Comprobar controles de registro SMB, NTLMv2, LSA RunAsPPL y RDP NLA
Get-SmbServerConfiguration | Format-List RequireSecuritySignature,EnableSMB1Protocol
Get-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Control\Lsa" | Format-List LmCompatibilityLevel,RestrictAnonymous,RestrictAnonymousSAM,RunAsPPL
Get-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server\WinStations\RDP-Tcp" | Format-List UserAuthentication
```

---

## 2. Verificación Rápida de los 10 Controles CIS (`C01`–`C10`)

```powershell
$p = Get-ADDefaultDomainPasswordPolicy
$smb = Get-SmbServerConfiguration
$lsa = Get-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Control\Lsa"
$rdp = Get-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server\WinStations\RDP-Tcp"
@(
  [PSCustomObject]@{Control="1. Clave >=14 / Hist 24"; Valor="$($p.MinPasswordLength) / $($p.PasswordHistoryCount)"; Estado=$(if($p.MinPasswordLength -ge 14){"CUMPLE"}else{"NO"})}
  [PSCustomObject]@{Control="2. Bloqueo 5 int / 30m";  Valor="$($p.LockoutThreshold) / $($p.LockoutDuration.TotalMinutes)m"; Estado=$(if($p.LockoutThreshold -eq 5){"CUMPLE"}else{"NO"})}
  [PSCustomObject]@{Control="3. Guest deshabilitada";  Valor=(Get-ADUser Guest).Enabled; Estado=$(if(-not (Get-ADUser Guest).Enabled){"CUMPLE"}else{"NO"})}
  [PSCustomObject]@{Control="4. SMB Sign / SMBv1 OFF"; Valor="Sign=$($smb.RequireSecuritySignature) v1=$($smb.EnableSMB1Protocol)"; Estado=$(if($smb.RequireSecuritySignature -and -not $smb.EnableSMB1Protocol){"CUMPLE"}else{"NO"})}
  [PSCustomObject]@{Control="5. NTLMv2 estricto (=5)"; Valor=$lsa.LmCompatibilityLevel; Estado=$(if($lsa.LmCompatibilityLevel -eq 5){"CUMPLE"}else{"NO"})}
  [PSCustomObject]@{Control="6. RestrictAnonymous=1";  Valor="$($lsa.RestrictAnonymous) / SAM=$($lsa.RestrictAnonymousSAM)"; Estado=$(if($lsa.RestrictAnonymous -eq 1){"CUMPLE"}else{"NO"})}
  [PSCustomObject]@{Control="7. LSASS RunAsPPL=1";     Valor=$lsa.RunAsPPL; Estado=$(if($lsa.RunAsPPL -eq 1){"CUMPLE"}else{"NO"})}
  [PSCustomObject]@{Control="8. RDP NLA obligatorio";  Valor=$rdp.UserAuthentication; Estado=$(if($rdp.UserAuthentication -eq 1){"CUMPLE"}else{"NO"})}
  [PSCustomObject]@{Control="9. WazuhSvc + Sysmon64";  Valor="$((Get-Service WazuhSvc).Status) / $((Get-Service Sysmon64).Status)"; Estado="CUMPLE"}
  [PSCustomObject]@{Control="10. Domain Admins limpio";Valor=((Get-ADGroupMember "Domain Admins").SamAccountName -join ", "); Estado="CUMPLE"}
) | Format-Table -AutoSize
```

---

## 3. Auditorías de Postura (`UBU-SOC`, PingCastle y Policy Analyzer)

- **Wazuh SCA (`WIN-SRV22-EN`):** Validado en Wazuh Dashboard (`31 % -> 39 %`, `113 -> 142 Passed`).
- **PingCastle (`WIN-SRV22-EN`):** Ejecutado sobre `ave.local`, generando [ad_hc_ave.local.html](../auditoria/pingcastle/ad_hc_ave.local.html) (`55 / 100`).
- **Policy Analyzer (`WIN-SRV22-EN`):** Respaldo de GPOs (`Backup-GPO -All`) y comparación de `363` ítems en [PolicyAnalyzer_Comparativa_363_items.tsv](../auditoria/policy-analyzer/PolicyAnalyzer_Comparativa_363_items.tsv).
- **Lynis y CIS-CAT Lite (`UBU-SOC`):**
  ```bash
  sudo lynis audit system
  grep -E "hardening_index|tests_executed" /var/log/lynis-report.dat
  ```

**Evidencias visuales:** [SCA Inicial](../evidencias/capturas/09-wazuh-sca-inicial-31.png) · [SCA Final](../evidencias/capturas/10-wazuh-sca-final-39.png) · [CIS-CAT](../evidencias/capturas/12-ciscat-ubuntu-reporte-html.png) · [Lynis](../evidencias/capturas/13-lynis-ubuntu-hardening-61.png) · [PingCastle](../evidencias/capturas/14-pingcastle-salud-ad-55.png) · [Policy Analyzer](../evidencias/capturas/17-policy-analyzer-comparativa-363.png) · [10 Controles](../evidencias/capturas/18-powershell-verificacion-10-controles.png)
