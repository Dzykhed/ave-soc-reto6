# Índice Oficial de Entregables — Reto 6 (`ave.local`)

Consolidado de entregables documentales en Markdown del proyecto **EID1067 — Reto 6: «Credenciales en venta» (Alcaldía de Valle Escondido)**, fecha oficial de entrega **`02/12/2026`**.

## Tabla Índice («Cuál es Cuál»)

| Entregable | Documento | Contenido Principal | Qué Demuestra en la Defensa |
| :---: | :--- | :--- | :--- |
| **00** | [BITACORA.md](../BITACORA.md) | Semanas 9–13 (ABR), reglas de enfrentamiento ético y tabla de 7 pruebas | Trazabilidad semanal, incidentes resueltos y cierre limpio post-prueba (`Screenshot_19`). |
| **01** | [01-ficha-reto-raci.md](01-ficha-reto-raci.md) | Contexto, Pregunta Esencial, Objetivos, **RA1–RA5**, Alcance y RACI | Delimitación técnica del reto, supuestos FortiGate/VMware y matriz de responsabilidades. |
| **02** | [02-arquitectura-inventario-criticidad.md](02-arquitectura-inventario-criticidad.md) | Topología, 3 políticas FortiGate, inventario, 6 OUs AD y matriz CIA | Segmentación perimetral sin exposición WAF innecesaria, estructura AD y criticidad de activos. |
| **03** | [03-linea-base-ueba-y-reglas-identidad.md](03-linea-base-ueba-y-reglas-identidad.md) | Línea base UEBA, reglas `100600–100609` y triage de 10 alertas reales | Coherencia entre reglas XML (`100603`/`100604` Nivel 12, `100609` Nivel 15) y alertas en Wazuh. |
| **04** | [04-postura-hardening-10-controles.md](04-postura-hardening-10-controles.md) | Gráfica corregida, Wazuh SCA (`31 % -> 39 %`), CIS-CAT/Lynis (`61 %`), PingCastle (`55/100`), Policy Analyzer (`363 ítems`) y `C-01..C-10` | Medición objetiva antes/después del endurecimiento en `WIN-SRV22` y `UBU-SOC`. |
| **05** | [05-irp-playbook-ley81-moviles.md](05-irp-playbook-ley81-moviles.md) | IRP NIST SP 800-61 Rev. 3, Playbook, Ley 81 (ANTAI), CSIRT Panamá y Anexo Móvil | Flujo operativo de respuesta, notificación regulatoria y mitigación de smishing / MFA TOTP. |
| **06** | [06-informe-forense-custodia-sha256.md](06-informe-forense-custodia-sha256.md) | Alcance DFIR, RFC 3227, FTK Imager RAM 2 GB, `.evtx`, 5 hashes SHA-256 y Volatility 3 | Cadena de custodia íntegra y preservación verificable tras el incidente simulado. |
| **07** | [07-acta-tabletop-mttd-mttr.md](07-acta-tabletop-mttd-mttr.md) | 5 inyecciones, línea de tiempo (22–23/11), `MTTD 1.5 / MTTC 8.0 / MTTR 22.0 min` | Validación práctica de tiempos de detección, contención y recuperación frente a SLA. |
| **08** | [08-informe-ejecutivo.md](08-informe-ejecutivo.md) | Resumen gerencial para el Alcalde (máx. 2 págs.), plan 30/60/90 días (simulacros cada 6 meses) y lecciones | Visión ejecutiva de riesgo, cumplimiento Ley 81 y sostenibilidad institucional. |
| **09** | [programa-concienciacion/](../programa-concienciacion/README.md) | Plan periódico cada 6 meses, KPI-01 a KPI-05, cápsula 5 min y simulacro GoPhish/MailHog | Capacitación en lenguaje no técnico y resultados de muestra piloto `3 de 3` (`n = 3`). |
| **Técnico** | [INFORME-TECNICO-RETO6.md](../informe-tecnico/INFORME-TECNICO-RETO6.md) | Consolidado técnico de arquitectura, configuración, comandos y evidencias | Referencia de ingeniería separada de los entregables gerenciales y académicos. |

---

## Mapa Rápido para la Defensa («¿Tienes esto? Enséñamelo»)

| Requisito que Pide el Profesor | Dónde Está | Enlace Directo |
| :--- | :--- | :--- |
| **Controles técnicos y administrativos sobre AD (`ave.local`)** | Técnicos: Ent. 02 (6 OUs) + Ent. 04 (`C-01..C-10`, GPOs, SCA, PingCastle, Policy Analyzer)<br>Administrativos: Ent. 01 (RACI) + Ent. 05 (IRP, Ley 81, Móvil) + Programa Concienciación | [Entregable 02](02-arquitectura-inventario-criticidad.md) · [Entregable 04](04-postura-hardening-10-controles.md) · [Entregable 05](05-irp-playbook-ley81-moviles.md) |
| **Reglas de identidad en Wazuh (`100600–100609`)** | XML real en `servicios/wazuh/rules/` + Triage de 10 alertas | [Entregable 03](03-linea-base-ueba-y-reglas-identidad.md) · [ave_identidad_rules.xml](../servicios/wazuh/rules/ave_identidad_rules.xml) |
| **Línea base UEBA (horarios, red) y alertas** | Horario L–V `08:00–16:00 UTC-5`, LAN `10.10.10.0/24`, reglas `100601`, `100603` (N12), `100604` (N12) | [Entregable 03](03-linea-base-ueba-y-reglas-identidad.md#1-línea-base-de-comportamiento-ueba-básico) |
| **Plan de concienciación, cápsula 5 min, phishing lab y KPIs** | Carpeta independiente del programa cada 6 meses y piloto GoPhish + MailHog | [Plan 6 meses](../programa-concienciacion/01-plan-periodico-6-meses-y-kpis.md) · [Cápsula 5 min](../programa-concienciacion/02-capsula-microcapacitacion-5-min.md) · [Simulacro](../programa-concienciacion/03-simulacro-gophish-mailhog.md) |
| **Smishing, MFA móvil y Ley 81 (ANTAI / CSIRT)** | Notificación inmediata a ANTAI (Art. 37 Decreto 285), CSIRT Panamá y Anexo Móvil | [Entregable 05](05-irp-playbook-ley81-moviles.md#4-cumplimiento-legal-ley-81-de-2019-antai-y-coordinación-con-csirt-panamá) · [Entregable 06](06-informe-forense-custodia-sha256.md) |
