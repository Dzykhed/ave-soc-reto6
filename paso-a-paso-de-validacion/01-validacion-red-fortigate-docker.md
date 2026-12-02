# 01 — Validación de Red, FortiGate VM y Servicios Docker (`UBU-SOC`)

## 1. En `FortiGate-VM64` (CLI Administrativa)

```text
# 1. Verificar versión de FortiOS y licencia activa (Valid)
get system status

# 2. Comprobar interfaces físicas port1 (WAN 172.16.116.128) y port2 (LAN 10.10.10.1)
get system interface physical
diagnose ip address list

# 3. Confirmar ruta estática por defecto hacia gateway NAT 172.16.116.2
get router info routing-table static

# 4. Revisar Virtual IPs (VIP-Wazuh, VIP-SMB-AD, VIP-RDP-AD) y las 3 políticas
show firewall vip
show firewall policy

# 5. Confirmar envío de Syslog 514/UDP hacia UBU-SOC (10.10.10.20)
show log syslogd setting
```

**Evidencias visuales:** [Interfaces](../evidencias/capturas/01-fortigate-interfaces.png) · [Ruta estática](../evidencias/capturas/02-fortigate-ruta-estatica.png) · [Política LAN a Internet](../evidencias/capturas/03-fortigate-politica-lan-internet.png) · [Syslog en Wazuh](../evidencias/capturas/04-fortigate-syslog-wazuh.png)

---

## 2. En `UBU-SOC` (`10.10.10.20` — Ubuntu Server 24.04 LTS)

```bash
# 1. Confirmar red, usuarios locales y permisos docker
whoami
ip -br a
awk -F: '$3>=1000 && $1!="nobody"{print $1,$6}' /etc/passwd
getent group sudo docker

# 2. Verificar memoria virtual para Wazuh Indexer
sudo sysctl -w vm.max_map_count=262144

# 3. Despliegue reproducible completo (requiere .env copiado de .env.example)
cp .env.example .env
chmod +x deploy_soc_ubuntu.sh
./deploy_soc_ubuntu.sh

# 4. Verificar contenedores activos, puertos e IPs internas
docker ps -a --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"
docker inspect -f '{{.Name}} - {{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' $(docker ps -q)
ss -tulpn | grep -E "8443|3333|8025|8080|8088|514"

# 5. Verificar captura de Suricata IDS y flujo hacia eve.json
docker logs --tail 20 $(docker ps -qf name=suricata | head -n 1)
tail -n 10 servicios/suricata/logs/eve.json
cat servicios/suricata/rules/local.rules
```

---

## 3. En `WIN-SRV22-EN` (`10.10.10.10` — Conectividad LAN y Agentes)

```powershell
# Confirmar IP, conectividad hacia FortiGate y UBU-SOC y estado de agentes
ipconfig
ping -n 2 10.10.10.1
ping -n 2 10.10.10.20
Get-Service Sysmon64, WazuhSvc | Format-Table Name, Status, StartType
```

**Evidencias visuales:** [Conectividad WIN-SRV22](../evidencias/capturas/05-win-srv22-conectividad-wazuhsvc.png) · [Sysmon64 y WazuhSvc](../evidencias/capturas/07-win-srv22-sysmon-wazuhsvc.png)
