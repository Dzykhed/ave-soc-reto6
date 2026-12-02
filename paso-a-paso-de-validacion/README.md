# Paso a Paso de Validación Técnica (Comandos por Máquina)

Guía operativa con los comandos reales utilizados para construir, verificar y demostrar en vivo cada componente del proyecto **Reto 6 (`ave.local`)**, separados por nodo (`FortiGate`, `UBU-SOC`, `WIN-SRV22-EN` y `Kali Linux`).

| Guía | Qué Valida | Máquinas Involucradas |
| :--- | :--- | :--- |
| [01-validacion-red-fortigate-docker.md](01-validacion-red-fortigate-docker.md) | Segmentación, 3 políticas FortiGate, Syslog `514/UDP` y stacks Docker del Reto 6 | `FortiGate VM`, `UBU-SOC` |
| [02-validacion-ad-gpos-hardening-pingcastle.md](02-validacion-ad-gpos-hardening-pingcastle.md) | 6 OUs, 3 GPOs, 10 controles CIS, Wazuh SCA (`31 % -> 39 %`), PingCastle, Policy Analyzer y Lynis | `WIN-SRV22-EN`, `UBU-SOC` |
| [03-validacion-wazuh-ueba-honeytoken.md](03-validacion-wazuh-ueba-honeytoken.md) | Reglas `100600–100609`, filtros DQL, Honeytoken `svc.respaldo_ad` y Atomic Red Team | `UBU-SOC`, `WIN-SRV22-EN` |
| [04-validacion-incidente-kali-y-forense.md](04-validacion-incidente-kali-y-forense.md) | *Password Spraying* (`NetExec`), bloqueo GPO, RDP fuera de horario/red, cierre `WAN_a_LAN`, FTK Imager y SHA-256 | `Kali Linux`, `FortiGate VM`, `WIN-SRV22-EN` |
| [05-validacion-concienciacion-gophish-mailhog.md](05-validacion-concienciacion-gophish-mailhog.md) | Despliegue aislado `GoPhish` + `MailHog` (aparte del incidente) y métricas piloto `3 de 3` (`n = 3`) | `UBU-SOC` |
