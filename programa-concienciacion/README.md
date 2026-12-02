# Programa de Concienciación en Ciberseguridad (Periódico cada 6 Meses)

**Organización:** Alcaldía de Valle Escondido (`ave.local`) | **Fecha de entrega:** `09/12/2026`  
**Equipo:** Jeremy Ballesteros (líder de respuesta y GRC), Diego Vallarino y Gilberto Wright | **Docente:** Juan Pablo Zelayandia

---

## Resumen Ejecutivo

Durante noviembre de 2026 se diseñó y ejecutó el **Programa Integral de Sensibilización y Concientización en Ciberseguridad** dirigido al personal administrativo y operativo de la Alcaldía de Valle Escondido (`ave.local`), en respuesta a una alerta periodística sobre la presunta venta de accesos municipales tras una campaña de *smishing* (mensajes SMS fraudulentos) que suplantaba a la Dirección de Recursos Humanos.

El programa evaluó la susceptibilidad humana mediante un simulacro controlado y aislado en laboratorio (`GoPhish` + `MailHog`), donde los destinatarios evaluados registraron **`3 de 3 (muestra piloto n = 3, solo indicativa)`** clics en el enlace simulado y `0 %` (`0 de 3`) de reportes tempranos al equipo de seguridad (SOC). A partir de estos hallazgos se redactó el mensaje oficial de concientización institucional, una cápsula práctica de 5 minutos en lenguaje sencillo, un conjunto de políticas básicas alineadas con la **Ley 81 de 2019**, un tablero de indicadores medibles (`KPI-01` a `KPI-05`) y un plan de continuidad **cada 6 meses (semestral)**.

---

## 1. Introducción

Como parte del proyecto final de la asignatura *Técnicas de Seguridad Informática I (EID1067)* del Instituto Técnico Superior Especializado (ITSE), se desarrolló este programa bajo metodología de Aprendizaje Basado en Retos (ABR). El caso surge cuando un periodista local advierte que en un foro clandestino se comercializan accesos al sistema municipal dos días después de que varios funcionarios recibieran un mensaje de texto falso solicitando actualizar su planilla.

La experiencia demuestra que, incluso con servidores endurecidos y monitoreo continuo en Wazuh SIEM, el eslabón humano continúa siendo el principal vector de entrada: cuando un atacante obtiene una contraseña legítima mediante engaño, ante los sistemas informáticos parece un empleado más. Por ello, este módulo traduce las defensas técnicas en mensajes claros, hábitos cotidianos y políticas prácticas para proteger los datos personales de funcionarios y contribuyentes.

---

## 2. Alcance y Metodología en Cuatro Fases

El programa se estructuró en cuatro fases secuenciales enfocadas en el factor humano y la protección de identidades:

1. **Diagnóstico inicial:** análisis del incidente de *smishing* suplantando a Recursos Humanos, identificación de direcciones críticas que tratan datos personales (Recursos Humanos, Finanzas y Planilla, Atención al Contribuyente, Despacho del Alcalde y TI) y evaluación de controles existentes.
2. **Preparación de simulaciones controladas:** despliegue de un entorno completamente aislado en Docker dentro de `UBU-SOC` (`10.10.10.20`) integrando `GoPhish` y `MailHog` (sin salida SMTP a Internet), resguardando la ética profesional y la privacidad institucional.
3. **Comunicación y microcapacitación:** elaboración del mensaje oficial de sensibilización para toda la municipalidad y diseño de la cápsula práctica de 5 minutos en lenguaje no técnico, orientada a detectar correos y SMS falsos, crear contraseñas robustas y activar MFA en el teléfono.
4. **Análisis, políticas y plan de mejora:** consolidación de las métricas reales del simulacro piloto, matriz de riesgos humanos, políticas básicas de seguridad aplicables, indicadores medibles (`KPI-01` a `KPI-05`) y plan de acción escalonado a corto, mediano y largo plazo.

---

## Documentos del Programa

1. [01-plan-periodico-6-meses-y-kpis.md](01-plan-periodico-6-meses-y-kpis.md) — Ciclo cada 6 meses (semestral), matriz de riesgos humanos, **7 políticas básicas de seguridad (Ley 81 de 2019)**, tablero `KPI-01` a `KPI-05`, conclusiones y hoja de ruta a corto, mediano y largo plazo.
2. [02-capsula-microcapacitacion-5-min.md](02-capsula-microcapacitacion-5-min.md) — **Mensaje Oficial de Concienciación** ("Pausa, verifica y reporta"), los `5` temas de capacitación y el guion práctico de la cápsula de 5 minutos en lenguaje cotidiano.
3. [03-simulacro-gophish-mailhog.md](03-simulacro-gophish-mailhog.md) — Diagnóstico completo de `7` aspectos evaluados, ejecución aislada en `GoPhish + MailHog` (**`3 de 3 (muestra piloto n = 3, solo indicativa)`**) y evidencias visuales del simulacro.
