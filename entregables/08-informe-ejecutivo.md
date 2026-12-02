# Entregable 08 — Informe Ejecutivo para el Despacho del Alcalde y Lecciones Aprendidas

**Para:** Despacho del Alcalde — Alcaldía de Valle Escondido  
**De:** Equipo SOC / Respuesta a Incidentes (Gilberto Wright, Diego Vallarino, Jeremy Ballesteros)  
**Fecha de entrega:** `02/12/2026` | **Asunto:** Cierre de intervención del incidente «Credenciales en venta» (`ave.local`)

---

## 1. Resumen Ejecutivo

Tras la alerta periodística sobre la presunta venta de accesos municipales y la recepción de mensajes SMS fraudulentos (*smishing*) suplantando a Recursos Humanos, el equipo ejecutó una intervención integral de protección, monitoreo y respuesta sobre la red municipal. Hoy la Alcaldía cuenta con un perímetro segmentado por firewall, un directorio de usuarios (`ave.local`) endurecido, un centro de monitoreo que detecta usos anómalos de cuentas en **`1.5 minutos`** y evidencia forense sellada criptográficamente para respaldar cualquier notificación ante la **ANTAI** bajo la **Ley 81 de 2019**.

| Indicador Estratégico | Resultado Verificado | Impacto Institucional |
| :--- | :--- | :--- |
| **Postura del Servidor Central (`WIN-SRV22`)** | `31 % -> 39 %` (`+29` controles CIS aprobados); `10/10` controles críticos en cumplimiento | Menor exposición ante robo de contraseñas y escalada interna. |
| **Salud Active Directory y Servidor SOC** | PingCastle `55/100` (`0` riesgos en confianzas externas) \| `UBU-SOC`: `61 %` (CIS-CAT / Lynis) | Mapa priorizado de brechas para la segunda etapa de mejora. |
| **Velocidad de Detección y Respuesta** | **MTTD:** `1.5 min` \| **MTTC:** `8.0 min` \| **MTTR:** `22.0 min` *(escenario tabletop)* | Cumplimiento holgado de metas internas (`< 5` / `< 15` / `< 60 min`). |
| **Susceptibilidad Humana (Piloto)** | **`3 de 3 (muestra piloto n = 3, solo indicativa)`** clics en enlace simulado; `0` claves entregadas | Evidencia necesidad urgente de capacitación continua y MFA sin SMS. |
| **Respaldo Forense y Legal (Ley 81)** | RAM (`2 GB`) y registros `.evtx` sellados con SHA-256; flujo listo para ANTAI y CSIRT Panamá | Evidencia auditable para demostrar diligencia y reducir riesgo sancionatorio. |

---

## 2. Riesgo Institucional, Contención y Cumplimiento Legal

El riesgo central no era una falla física, sino la posibilidad de que un tercero ingresara con credenciales reales capturadas por *smishing* y consultara planillas y datos de contribuyentes sin generar alertas. Para mitigarlo se desplegaron tres capas:
1. **Endurecimiento preventivo:** Contraseñas mínimas de `14` caracteres, bloqueo automático tras `5` intentos fallidos por `30` minutos y autenticación robusta (`NTLMv2`, firma SMB, NLA en RDP y protección de memoria `LSASS`).
2. **Detección por comportamiento y engaño:** Alertas automáticas ante accesos remotos fuera del horario municipal (`L–V, 8:00 a.m.–4:00 p.m.`), conexiones desde fuera de la red local, creación de usuarios no autorizados y cualquier intento sobre la cuenta trampa (*Honeytoken*).
3. **Cierre perimetral:** Eliminación de exposición directa de administración hacia Internet tras las pruebas de validación.

> **Cumplimiento Ley 81 de 2019 (Art. 37 del Decreto Ejecutivo 285 de 2021):** Confirmada una brecha que afecte datos personales, la Alcaldía debe notificar **de inmediato y sin dilación indebida** a la **ANTAI** y a los ciudadanos/funcionarios afectados (manteniendo **72 horas como meta interna de gestión del equipo**), además de remitir reporte técnico a **CSIRT Panamá (AIG)**.

---

## 3. Plan de Acción Recomendado (30 / 60 / 90 Días)

| Horizonte | Decisión Solicitada a la Dirección | Esfuerzo / Costo | Beneficio Directo |
| :--- | :--- | :--- | :--- |
| **0 – 30 días** *(Inmediato)* | Aprobar obligatoriedad de la cápsula de concienciación de 5 minutos para todo el personal y desplegar **MFA mediante app autenticadora (sin SMS)** para accesos remotos y Finanzas/TI. | Bajo (software libre / recursos internos) | Bloquea uso de contraseñas robadas por smishing (medible vía `KPI-04`). |
| **30 – 60 días** *(Corto plazo)* | Separar cuentas administrativas de uso diario (modelo `Tier 0`) y remediar hallazgos priorizados de PingCastle (meta `< 25/100`) y Policy Analyzer. | Bajo–Medio (horas técnicas TI) | Reduce riesgo de compromiso total del dominio. |
| **60 – 90 días** *(Mediano plazo)* | Institucionalizar **simulacros periódicos cada 6 meses (semestrales)** de phishing/smishing (meta `< 15 %` de clics al cierre del primer ciclo y `< 5 %` al año) e incorporar teléfonos institucionales a gestión **MDM/BYOD**. | Medio (licenciamiento MDM opcional) | Sostiene cultura preventiva y protege el canal móvil municipal. |

---

## 4. Lecciones Aprendidas

1. **La identidad exige monitoreo conductual, no solo contraseñas largas:** Reglas UEBA (horario, origen de red) y el Honeytoken detectan el uso ilícito de credenciales válidas en menos de dos minutos.
2. **El factor humano y móvil es prioritario:** Obtener **`3 de 3 (muestra piloto n = 3, solo indicativa)`** clics en el piloto confirma que el endurecimiento técnico no basta sin capacitación periódica cada 6 meses y MFA resistente a smishing.
3. **Validación técnica rigurosa:** Estandarizar `WIN-SRV22-EN` en inglés para Wazuh SCA, sincronizar `UTC-5` y verificar el tráfico a través de `FortiGate VM` evitó falsos negativos y consolidó trazabilidad confiable.
4. **Preservación forense previa a la recuperación:** En el laboratorio se ensayó la captura RAM después de erradicar el incidente simulado; ante un incidente real, el volcado FTK Imager y sellado SHA-256 deben ejecutarse **antes** de contener o reiniciar servidores.
