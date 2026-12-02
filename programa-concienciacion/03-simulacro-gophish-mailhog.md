# Diagnóstico Humano y Simulacro Controlado (`GoPhish` + `MailHog`)

**Fecha de ejecución:** `23/11/2026` (`18:24 – 18:45 UTC-5`) | **Entorno:** `UBU-SOC` (`10.10.10.20`)  
**Stack utilizado:** [servicios/concienciacion-gophish-mailhog/](../servicios/concienciacion-gophish-mailhog/README.md) (`ave-gophish` + `ave-mailhog`)

---

## 1. Diseño del Entorno Aislado y Escenario de Campaña

Para evitar cualquier envío de correos fuera del laboratorio, `GoPhish` (`:3333` administración / `:8080` página educativa) se integró con `MailHog` (`:1025` SMTP interno / `:8025` bandeja web local), garantizando cero tráfico SMTP saliente hacia Internet.

- **Nombre de campaña:** `Simulacro_Phishing_AVE`
- **Plantilla de correo:** `Actualizacion_Password_AVE` (notificación urgente imitando a "Soporte TI" sobre actualización obligatoria de contraseña bajo amenaza de suspensión).
- **Grupo piloto representativo (`Funcionarios_Prueba_AVE`):** direcciones de áreas críticas (Finanzas y Planilla, Atención al Contribuyente y Recursos Humanos): `m.solis@ave.local`, `n.perea@ave.local` y `g.frias@ave.local` —registrada en GoPhish como `g.fria@ave.loca` por un error tipográfico de laboratorio igualmente capturado por `MailHog`— *(muestra piloto `n = 3`)*.
- **Página de destino (`Concienciacion_AVE`):** página estrictamente educativa alojada en `http://10.10.10.20:8080`, sin captura ni almacenamiento de contraseñas reales.

---

## 2. Resultados del Diagnóstico y Simulacro Controlado

![Embudo de métricas piloto GoPhish + MailHog](../evidencias/capturas/41-gophish-embudo-resultados.png)

| Aspecto Evaluado en el Simulacro y Diagnóstico | Resultado Medido | Interpretación para el Programa |
| :--- | :---: | :--- |
| **Correos simulados entregados en entorno aislado (`MailHog`)** | `3 de 3` | Entorno ético verificado (cero tráfico externo). |
| **Apertura del correo con tono de urgencia** | `3 de 3` | Alta efectividad del gancho psicológico (*"Acción requerida"*). |
| **Clics en el enlace fraudulento (susceptibilidad al *phishing*)** | **`3 de 3 (muestra piloto n = 3, solo indicativa)`** | Debilidad crítica observada en los `3` destinatarios de prueba; orienta la acción inmediata sin extrapolarse como tasa estadística poblacional. |
| **Entrega de contraseñas en página de destino** | `0 de 3` (`0 %`) | Página configurada en modo `100 %` educativo (sin formulario de robo). |
| **Reporte temprano del correo sospechoso al SOC / TI** | `0 de 3` (`0 %`) | Debilidad crítica — confirma falta inicial de cultura y canal de reporte (`KPI-02`). |
| **Uso actual de autenticación multifactor (MFA basado en App)** | `0 %` (solo clave) | Debilidad alta frente a robo de credenciales por *smishing* (`KPI-04`). |
| **Control técnico ante fuerza bruta (`GPO-02`: bloqueo `5` intentos)** | `Activo (validado)` | Fortaleza técnica verificada en el dominio `ave.local`. |

Los resultados confirman que el problema central no es la falta de voluntad del personal, sino la ausencia de entrenamiento práctico y de un canal claro de verificación: los **`3 de 3` participantes de la muestra piloto** confiaron en un remitente que aparentaba ser Soporte TI y pulsaron el enlace sin validar ni reportar el mensaje a `soc@ave.local`.

---

## 3. Evidencias Visuales del Simulacro

| Despliegue Docker en `UBU-SOC` | Configuración `Simulacro_Phishing_AVE` | Envío Inicial en GoPhish (`3 de 3`) |
| :---: | :---: | :---: |
| ![Despliegue GoPhish y MailHog](../evidencias/capturas/42-gophish-mailhog-despliegue-docker.png) | ![Configuración campaña](../evidencias/capturas/43-gophish-configuracion-campana.png) | ![Envío inicial 3 de 3](../evidencias/capturas/44-gophish-envio-inicial-3-de-3.png) |

| Bandeja Local `MailHog` | Cuerpo del Correo Simulado | Página Educativa de Concientización | Resultados Finales en `GoPhish` |
| :---: | :---: | :---: | :---: |
| ![Bandeja MailHog](../evidencias/capturas/45-mailhog-bandeja-local.png) | ![Correo simulado](../evidencias/capturas/46-mailhog-contenido-correo-simulado.png) | ![Página educativa](../evidencias/capturas/47-gophish-pagina-educativa.png) | ![Métricas finales GoPhish](../evidencias/capturas/48-gophish-metricas-finales-3-de-3.png) |
