# FortiGate VM (`FGVMEVZOGOFRYSEF` — Perímetro Homelab Istmo SOC)

Configuración perimetral de `FortiGate-VM64` (`v7.4.12`), respetando la licencia de evaluación permanente (máximo 3 interfaces, 3 políticas y 3 rutas estáticas).

- [politicas_y_vips.md](politicas_y_vips.md) — Interfaces (`port1` WAN `172.16.116.128`, `port2` LAN `10.10.10.1`, `port3` DMZ), VIPs (`VIP-Wazuh :8443`, `VIP-SMB-AD`, `VIP-RDP-AD`), matriz de 3 políticas (`Permite_LAN_Internet`, `Entrada_Servicios_SOC`, `WAN_a_LAN`) y Syslog `514/UDP`.
- [fortigate_ave_sanitized.conf](fortigate_ave_sanitized.conf) — Respaldo de configuración sanitizado sin hashes de contraseñas, certificados, llaves privadas ni VIPs/políticas fuera del alcance del Reto 6.
