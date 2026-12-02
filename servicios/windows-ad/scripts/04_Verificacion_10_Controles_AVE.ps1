# 04_Verificacion_10_Controles_AVE.ps1 - Verificación automatizada de los 10 controles CIS en WIN-SRV22 (ave.local)
# Reto 6: Alcaldía de Valle Escondido
Import-Module ActiveDirectory

$lsaPath = "HKLM:\SYSTEM\CurrentControlSet\Control\Lsa"
$rdpPath = "HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server\WinStations\RDP-Tcp"
$psLogPath = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\PowerShell\ScriptBlockLogging"

$smb = Get-SmbServerConfiguration
$lsa = Get-ItemProperty -Path $lsaPath
$rdp = Get-ItemProperty -Path $rdpPath
$psLog = Get-ItemProperty -Path $psLogPath -ErrorAction SilentlyContinue
$pol = Get-ADDefaultDomainPasswordPolicy
$fw = Get-NetFirewallProfile -Profile Domain

$domainAdminsGroup = Get-ADGroup -Filter "Name -eq 'Domain Admins' -or Name -eq 'Admins. del dominio'" | Select-Object -First 1
$adminMembers = if ($domainAdminsGroup) { (Get-ADGroupMember -Identity $domainAdminsGroup.DistinguishedName).SamAccountName } else { @() }
$adminsClean = ($adminMembers -notcontains "soporte.ext") -and ($adminMembers -notcontains "atomic.backdoor")

$Resultados = @(
    [PSCustomObject]@{ Control = "C01. SMBv1 Deshabilitado";      Antes = "NO CUMPLE";    Despues = if (-not $smb.EnableSMB1Protocol) { "CUMPLE" } else { "FALLO" } },
    [PSCustomObject]@{ Control = "C02. Firma SMB Requerida";      Antes = "NO CUMPLE";    Despues = if ($smb.RequireSecuritySignature) { "CUMPLE" } else { "FALLO" } },
    [PSCustomObject]@{ Control = "C03. RDP con NLA Obligatorio";  Antes = "NO CUMPLE";    Despues = if ($rdp.UserAuthentication -eq 1) { "CUMPLE" } else { "FALLO" } },
    [PSCustomObject]@{ Control = "C04. Autenticación Solo NTLMv2";Antes = "NO CUMPLE";    Despues = if ($lsa.LmCompatibilityLevel -eq 5) { "CUMPLE" } else { "FALLO" } },
    [PSCustomObject]@{ Control = "C05. Protección LSA (RunAsPPL)";Antes = "NO CUMPLE";    Despues = if ($lsa.RunAsPPL -eq 1) { "CUMPLE" } else { "FALLO" } },
    [PSCustomObject]@{ Control = "C06. Auditoría ScriptBlock PS"; Antes = "NO CUMPLE";    Despues = if ($psLog -and $psLog.EnableScriptBlockLogging -eq 1) { "CUMPLE" } else { "FALLO" } },
    [PSCustomObject]@{ Control = "C07. GPO Clave >= 14 caracteres"; Antes = "PARCIAL (12)"; Despues = if ($pol.MinPasswordLength -ge 14) { "CUMPLE ($($pol.MinPasswordLength))" } else { "FALLO ($($pol.MinPasswordLength))" } },
    [PSCustomObject]@{ Control = "C08. Bloqueo Fuerza Bruta (5)"; Antes = "CUMPLE";       Despues = if ($pol.LockoutThreshold -eq 5) { "CUMPLE" } else { "FALLO" } },
    [PSCustomObject]@{ Control = "C09. Firewall Windows Activo";  Antes = "CUMPLE";       Despues = if ($fw.Enabled) { "CUMPLE" } else { "FALLO" } },
    [PSCustomObject]@{ Control = "C10. Admins. Dominio Depurado"; Antes = "COMPROMETIDO"; Despues = if ($adminsClean) { "CUMPLE" } else { "FALLO" } }
)

$Resultados | Format-Table -AutoSize
