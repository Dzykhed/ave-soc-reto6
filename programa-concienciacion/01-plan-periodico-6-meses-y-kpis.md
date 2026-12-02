# Plan Periódico cada 6 Meses de Concienciación y Tablero de KPIs

**Organización:** Alcaldía de Valle Escondido (`ave.local`) | **Fecha:** `02/12/2026`  
**Responsable:** Jeremy Ballesteros (Líder de Respuesta y GRC) en coordinación con RRHH / TI

---

## 1. Justificación y Ciclo Semestral (Cada 6 Meses)

El caso *Credenciales en venta* demostró que los atacantes priorizan el engaño humano (*smishing* suplantando a Recursos Humanos y correos falsos de Soporte TI) antes que vulnerar controles técnicos del servidor. Para sostener la reducción del riesgo humano en el tiempo, la Alcaldía establece un **programa periódico cada 6 meses (semestral)** compuesto por:
1. **Inducción y refuerzo semestral (cada 6 meses):** Aplicación obligatoria de la [cápsula de 5 minutos](02-capsula-microcapacitacion-5-min.md) y evaluación breve de 5 preguntas para todos los departamentos municipales.
2. **Simulacros controlados cada 6 meses (semestrales):** Campañas internas de phishing/smishing en laboratorio aislado ([GoPhish + MailHog](03-simulacro-gophish-mailhog.md)) seguidas de retroalimentación educativa no punitiva.
3. **Adopción de MFA resistente a smishing:** Migración hacia aplicaciones autenticadoras TOTP o llaves FIDO2 (eliminando códigos OTP por SMS).

---

## 2. Tablero de Indicadores Medibles (`KPI-01` a `KPI-05`)

| ID | Indicador de Desempeño | Línea Base Inicial | Meta Institucional | Frecuencia y Fuente de Verificación |
| :--- | :--- | :--- | :--- | :--- |
| **`KPI-01`** | **Tasa de Clics en Simulacros (Phishing / Smishing)** | **`3 de 3 (muestra piloto n = 3, solo indicativa)`** | `< 15 %` al cierre del 1.er ciclo de 6 meses; `< 5 %` al año | **Cada 6 meses (semestral)** — Reportes de GoPhish en entorno controlado |
| **`KPI-02`** | **Tasa de Reporte Temprano al SOC** | `0 %` (`0/3` reportados en piloto) | `>= 60 %` de correos/SMS simulados reportados en `< 30 min` | **Cada 6 meses (semestral)** — Buzón SOC / tickets GLPI |
| **`KPI-03`** | **Cobertura de Microcapacitación (5 min)** | `0 %` (Antes del programa) | `>= 95 %` de los funcionarios municipales certificados | **Cada 6 meses (semestral)** — Registro RRHH + evaluación de 5 preguntas |
| **`KPI-04`** | **Adopción de MFA basado en App (TOTP)** | `0 %` (Solo contraseña) | `100 %` en cuentas TI, Finanzas/RDP y Despacho en 30 días | Mensual / auditoría AD — Reportes de identidad TI |
| **`KPI-05`** | **Incidentes por Credenciales Comprometidas** | `1` incidente crítico (caso base) | `0` compromisos no detectados; `MTTD < 5 min` sostenido | Mensual — Tablero Wazuh SIEM (reglas `100600–100609`) |
