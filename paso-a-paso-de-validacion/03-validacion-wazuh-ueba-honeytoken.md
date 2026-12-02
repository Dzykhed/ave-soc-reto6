# 03 — Validación de Wazuh SIEM, Reglas UEBA (`100600–100609`) y Honeytoken

## 1. En `UBU-SOC`: Verificación de Reglas y Agentes en Wazuh Manager

```bash
# 1. Localizar contenedor Manager y comprobar demonios + agentes conectados
WAZUH_MGR=$(docker ps -qf name=manager | head -n 1)
docker exec "$WAZUH_MGR" /var/ossec/bin/wazuh-control status
docker exec "$WAZUH_MGR" /var/ossec/bin/agent_control -l

# 2. Verificar reglas cargadas e inspeccionar ave_identidad_rules.xml (100600-100609)
docker exec "$WAZUH_MGR" ls -la /var/ossec/etc/rules/
docker exec "$WAZUH_MGR" cat /var/ossec/etc/rules/ave_identidad_rules.xml

# 3. Confirmar recepción Syslog 514/UDP del FortiGate
docker exec "$WAZUH_MGR" grep -A 8 "<remote>" /var/ossec/etc/ossec.conf

# 4. Si actualizas reglas desde el repo, copiar y reiniciar el Manager
docker cp servicios/wazuh/rules/ave_identidad_rules.xml "$WAZUH_MGR":/var/ossec/etc/rules/
docker restart "$WAZUH_MGR"
```

---

## 2. Validación Controlada de Honeytoken (`100609`) y Atomic Red Team (`100605` / `100607`)

### Prueba A — Honeytoken `svc.respaldo_ad` (Regla `100609`, Nivel 15)
Ejecutando intento controlado local de autenticación contra `svc.respaldo_ad` en `WIN-SRV22-EN`:
- Se generan eventos de seguridad sobre `svc.respaldo_ad`, disparando **`5` hits Nivel 15** inmediatos bajo la regla `100609` (`MITRE T1078 / T1110`).
- Evidencia: [25-wazuh-honeytoken-nivel15-100609.png](../evidencias/capturas/25-wazuh-honeytoken-nivel15-100609.png).

### Prueba B — Emulación MITRE ATT&CK con Atomic Red Team (`T1087.002` y `T1136.002`)
En `WIN-SRV22-EN` (como muestra la captura `Screenshot_6.png`):
```powershell
Invoke-AtomicTest T1136.002 -TestNumbers 1 -InputArgs $args1136
# Limpieza inmediata del test tras validar alertas 100605 (N11) y 100607 (N15):
Invoke-AtomicTest T1136.002 -TestNumbers 1 -Cleanup -InputArgs $args1136
```
- **Resultado verificado:** Alerta `100605` (Nivel 11, Event ID `4720` creación de `atomic.backdoor`) y `100607` (Nivel 15, Event ID `4728` adición a `Domain Admins`), más limpieza confirmada.
- **Evidencias:** [Atomic Red Team](../evidencias/capturas/26-atomic-red-team-t1136-002.png) · [Alerta 100605](../evidencias/capturas/27-wazuh-alerta-100605-atomic.png) · [Alerta 100607](../evidencias/capturas/28-wazuh-alerta-100607-domain-admins.png)

---

## 3. Consultas DQL en Wazuh Dashboard (`Threat Hunting -> Events`)

```text
# 1. Todas las reglas de identidad del Reto 6 (incluyendo bloqueo GPO 60115)
rule.id: (100600 OR 100601 OR 100603 OR 100604 OR 100605 OR 100606 OR 100607 OR 100608 OR 100609 OR 60115)

# 2. Alertas críticas Nivel 15 (Honeytoken + Domain Admins)
rule.id: (100609 OR 100607)

# 3. Desviaciones UEBA (Password Spraying + RDP fuera de horario/red)
rule.id: (100601 OR 100603 OR 100604)

# 4. Correlación directa con Event IDs de Windows Security
data.win.system.eventID: (4624 OR 4625 OR 4672 OR 4720 OR 4728 OR 4732 OR 4740)
```
