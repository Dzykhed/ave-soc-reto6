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

Script reproducible: [04_Verificacion_10_Controles_AVE.ps1](../servicios/windows-ad/scripts/04_Verificacion_10_Controles_AVE.ps1)

```powershell
$smb = Get-SmbServerConfiguration
$lsa = Get-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Control\Lsa"
$rdp = Get-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server\WinStations\RDP-Tcp"
$psLog = Get-ItemProperty "HKLM:\SOFTWARE\Policies\Microsoft\Windows\PowerShell\ScriptBlockLogging" -ErrorAction SilentlyContinue
$pol = Get-ADDefaultDomainPasswordPolicy
$fw = Get-NetFirewallProfile -Profile Domain
$adm = (Get-ADGroupMember "Domain Admins").SamAccountName

$Resultados = @(
  [PSCustomObject]@{Control="C01. SMBv1 Deshabilitado";      Antes="NO CUMPLE";    Despues=$(if(-not $smb.EnableSMB1Protocol){"CUMPLE"}else{"FALLO"})}
  [PSCustomObject]@{Control="C02. Firma SMB Requerida";      Antes="NO CUMPLE";    Despues=$(if($smb.RequireSecuritySignature){"CUMPLE"}else{"FALLO"})}
  [PSCustomObject]@{Control="C03. RDP con NLA Obligatorio";  Antes="NO CUMPLE";    Despues=$(if($rdp.UserAuthentication -eq 1){"CUMPLE"}else{"FALLO"})}
  [PSCustomObject]@{Control="C04. Autenticación Solo NTLMv2";Antes="NO CUMPLE";    Despues=$(if($lsa.LmCompatibilityLevel -eq 5){"CUMPLE"}else{"FALLO"})}
  [PSCustomObject]@{Control="C05. Protección LSA (RunAsPPL)";Antes="NO CUMPLE";    Despues=$(if($lsa.RunAsPPL -eq 1){"CUMPLE"}else{"FALLO"})}
  [PSCustomObject]@{Control="C06. Auditoría ScriptBlock PS"; Antes="NO CUMPLE";    Despues=$(if($psLog.EnableScriptBlockLogging -eq 1){"CUMPLE"}else{"FALLO"})}
  [PSCustomObject]@{Control="C07. GPO Clave >= 14 caracteres";Antes="PARCIAL (12)";Despues=$(if($pol.MinPasswordLength -ge 14){"CUMPLE ($($pol.MinPasswordLength))"}else{"FALLO"})}
  [PSCustomObject]@{Control="C08. Bloqueo Fuerza Bruta (5)"; Antes="CUMPLE";       Despues=$(if($pol.LockoutThreshold -eq 5){"CUMPLE"}else{"FALLO"})}
  [PSCustomObject]@{Control="C09. Firewall Windows Activo";  Antes="CUMPLE";       Despues=$(if($fw.Enabled){"CUMPLE"}else{"FALLO"})}
  [PSCustomObject]@{Control="C10. Admins. Dominio Depurado"; Antes="COMPROMETIDO"; Despues=$(if($adm -notcontains "soporte.ext" -and $adm -notcontains "atomic.backdoor"){"CUMPLE"}else{"FALLO"})}
)
$Resultados | Format-Table -AutoSize
```

---

## 3. Auditorías de Postura (`UBU-SOC`, PingCastle y Policy Analyzer)

- **Wazuh SCA (`WIN-SRV22-EN`):** Validado en Wazuh Dashboard (`31 % -> 39 %`, `113 -> 142 Passed`).
- **PingCastle (`WIN-SRV22-EN`):** Ejecutado sobre `ave.local`, generando [ad_hc_ave.local.html](../auditoria/pingcastle/ad_hc_ave.local.html) (`55 / 100`).
- **Policy Analyzer (`WIN-SRV22-EN`):** Respaldo de GPOs (`Backup-GPO -All`) y comparación de `363` ítems en [PolicyAnalyzer_Comparativa_363_items.tsv](../auditoria/policy-analyzer/PolicyAnalyzer_Comparativa_363_items.tsv).
- **CIS-CAT Lite (`UBU-SOC`):**
  ```bash
  cd /cis-cat-lite/Assessor
  sudo ./Assessor-CLI.sh -b benchmarks/CIS_Ubuntu_Linux_24.04_LTS_Benchmark_v1.0.0-xccdf.xml -r /cis-cat-lite/Assessor/reports
  ```
- **Lynis (`UBU-SOC`):**
  ```bash
  sudo lynis audit system
  grep -E "hardening_index|tests_executed" /var/log/lynis-report.dat
  ```

**Evidencias visuales:** [SCA Inicial](../evidencias/capturas/09-wazuh-sca-inicial-31.png) · [SCA Final](../evidencias/capturas/10-wazuh-sca-final-39.png) · [CIS-CAT](../evidencias/capturas/12-ciscat-ubuntu-reporte-html.png) · [Lynis](../evidencias/capturas/13-lynis-ubuntu-hardening-61.png) · [PingCastle](../evidencias/capturas/14-pingcastle-salud-ad-55.png) · [Policy Analyzer](../evidencias/capturas/17-policy-analyzer-comparativa-363.png) · [10 Controles](../evidencias/capturas/18-powershell-verificacion-10-controles.png)
