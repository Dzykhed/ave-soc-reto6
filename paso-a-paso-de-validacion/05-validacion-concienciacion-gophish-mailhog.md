# 05 — Validación del Programa de Concienciación (`GoPhish` + `MailHog` Aislado)

> **Separación operativa:** Esta validación corresponde exclusivamente al programa educativo periódico cada 6 meses y opera completamente aislada de las pruebas de ataque o de cualquier servidor SMTP externo.

---

## 1. En `UBU-SOC` (`10.10.10.20`): Despliegue y Verificación del Stack

```bash
# 1. Levantar GoPhish y MailHog desde el repositorio
cd servicios/concienciacion-gophish-mailhog
docker compose up -d --build

# 2. Verificar contenedores activos y puertos (:3333 admin, :8080 landing, :1025 SMTP, :8025 webmail)
docker ps --filter "name=ave-" --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"
ss -tulpn | grep -E "3333|8080|1025|8025"

# 3. Obtener la contraseña inicial aleatoria de GoPhish desde los logs locales
docker logs ave-gophish 2>&1 | grep -i password
```

---

## 2. Configuración y Ejecución de la Campaña Piloto (`23/11/2026`)

1. **Panel GoPhish (`http://10.10.10.20:3333`):**
   - **Sending Profile (`MailHog-Interno-AVE`):** Host SMTP `ave-mailhog:1025` (sin salida a Internet).
   - **Landing Page (`Concienciacion_AVE`):** Página educativa en `http://10.10.10.20:8080` sin captura de credenciales.
   - **Email Template (`Actualizacion_Password_AVE`):** Aviso urgente simulando a Soporte TI.
   - **Grupo (`Funcionarios_Prueba_AVE`):** Muestra piloto de 3 cuentas (`m.solis@ave.local`, `n.perea@ave.local`, `g.fria@ave.loca`).
2. **Bandeja Local MailHog (`http://10.10.10.20:8025`):** Verificación de entrega interna (`3 de 3` correos recibidos) y apertura del enlace simulado.
3. **Resultados verificados:** `3 de 3` enviados, `3 de 3` abiertos, **`3 de 3 (muestra piloto n = 3, solo indicativa)`** clics, `0` datos enviados, `0` reportados.

**Evidencias:** [Despliegue Docker](../evidencias/capturas/42-gophish-mailhog-despliegue-docker.png) · [Campaña](../evidencias/capturas/43-gophish-configuracion-campana.png) · [MailHog](../evidencias/capturas/45-mailhog-bandeja-local.png) · [Página Educativa](../evidencias/capturas/47-gophish-pagina-educativa.png) · [Métricas Finales](../evidencias/capturas/48-gophish-metricas-finales-3-de-3.png)
