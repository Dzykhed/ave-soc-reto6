# Simulacro Piloto de Concienciación en Laboratorio Aislado (`GoPhish` + `MailHog`)

**Fecha de ejecución:** `23/11/2026` (`18:24 – 18:45 UTC-5`) | **Entorno:** `UBU-SOC` (`10.10.10.20`)  
**Stack utilizado:** [servicios/concienciacion-gophish-mailhog/](../servicios/concienciacion-gophish-mailhog/README.md) (`ave-gophish` + `ave-mailhog`)

---

## 1. Diseño del Entorno Aislado y Escenario de Campaña

Para evitar cualquier envío de correos fuera del laboratorio, `GoPhish` (`:3333` admin / `:8080` página de aterrizaje) se integró con `MailHog` (`:1025` SMTP interno / `:8025` bandeja web local) sin salida a Internet.

- **Nombre de campaña:** `Simulacro_Phishing_AVE`
- **Plantilla de correo:** `Actualizacion_Password_AVE` (aviso urgente simulando a «Soporte TI» sobre actualización obligatoria de contraseña bajo amenaza de suspensión).
- **Grupo piloto (`Funcionarios_Prueba_AVE`):** `m.solis@ave.local`, `n.perea@ave.local` y `g.fria@ave.loca` *(muestra piloto `n = 3`)*.
- **Página de destino (`Concienciacion_AVE`):** Página estrictamente educativa en `http://10.10.10.20:8080` sin formulario de captura de credenciales.

---

## 2. Resultados Medidos (`n = 3`, Solo Indicativa)

![Embudo de métricas piloto GoPhish + MailHog](../evidencias/capturas/41-gophish-embudo-resultados.png)

| Métrica en GoPhish | Resultado Medido | Interpretación para el Programa |
| :--- | :---: | :--- |
| **Correos Enviados** | `3 de 3` | Entrega completa en la bandeja interna de `MailHog` sin tráfico externo. |
| **Correos Abiertos** | `3 de 3` | El asunto de urgencia (*«Acción requerida»*) generó apertura en los 3 destinatarios. |
| **Clics en Enlace Simulado** | **`3 de 3 (muestra piloto n = 3, solo indicativa)`** | Los 3 funcionarios hicieron clic y recibieron la advertencia educativa; demuestra susceptibilidad inicial, sin extrapolarse como tasa estadística poblacional. |
| **Datos / Credenciales Enviadas** | `0` (`0 %`) | La página de destino fue estrictamente informativa (sin captura de claves). |
| **Correos Reportados al SOC** | `0` (`0 %`) | Confirma necesidad de reforzar el reporte temprano (`KPI-02`) en las sesiones cada 6 meses. |

---

## 3. Evidencias Visuales (`Screenshot_12` a `Screenshot_18`)

| Despliegue Docker (`Screenshot_12`) | Configuración Campaña (`Screenshot_13`) | Envío Inicial (`Screenshot_14`) |
| :---: | :---: | :---: |
| ![Despliegue GoPhish y MailHog](../evidencias/capturas/42-gophish-mailhog-despliegue-docker.png) | ![Configuración campaña](../evidencias/capturas/43-gophish-configuracion-campana.png) | ![Envío inicial 3 de 3](../evidencias/capturas/44-gophish-envio-inicial-3-de-3.png) |

| Bandeja MailHog (`Screenshot_15`) | Correo Simulado (`Screenshot_16`) | Página Educativa (`Screenshot_17`) | Métricas Finales (`Screenshot_18`) |
| :---: | :---: | :---: | :---: |
| ![Bandeja MailHog](../evidencias/capturas/45-mailhog-bandeja-local.png) | ![Correo simulado](../evidencias/capturas/46-mailhog-contenido-correo-simulado.png) | ![Página educativa](../evidencias/capturas/47-gophish-pagina-educativa.png) | ![Métricas finales GoPhish](../evidencias/capturas/48-gophish-metricas-finales-3-de-3.png) |
