# Stack Aislado de Concienciación: GoPhish + MailHog (`UBU-SOC`)

Entorno completamente aislado en `UBU-SOC` (`10.10.10.20`) para campañas educativas internas de phishing sin tráfico SMTP hacia Internet.

- [docker-compose.yml](docker-compose.yml) — Levanta `ave-mailhog` (`1025/tcp` SMTP interno, `8025/tcp` bandeja web) y `ave-gophish` (`3333/tcp` panel admin, `8080/tcp` página educativa).
- [gophish/Dockerfile](gophish/Dockerfile) — Imagen `gophish/gophish:latest`.
- [mailhog/Dockerfile](mailhog/Dockerfile) — Imagen `mailhog/mailhog:latest`.

Ver resultados de la campaña piloto y la cápsula formativa en [../../programa-concienciacion/](../../programa-concienciacion/README.md).
