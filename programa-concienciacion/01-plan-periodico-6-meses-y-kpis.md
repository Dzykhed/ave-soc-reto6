# Plan Periódico cada 6 Meses, Políticas Básicas y Tablero de KPIs

**Organización:** Alcaldía de Valle Escondido (`ave.local`) | **Fecha de entrega:** `09/12/2026`  
**Responsable:** Jeremy Ballesteros (Líder de Respuesta y GRC) en coordinación con RRHH / TI

---

## 1. Periodicidad Semestral (Cada 6 Meses) y Enfoque Cultural

El caso *Credenciales en venta* demostró que las defensas técnicas en Active Directory y Wazuh no bastan por sí solas: ante una campaña de *smishing* o *phishing*, el factor humano define si el atacante obtiene acceso silencioso con credenciales válidas. Para sostener el cambio cultural en el tiempo, la Alcaldía establece un **programa periódico cada 6 meses (semestral)** de carácter estrictamente formativo y no punitivo:

- **Inducción y refuerzo semestral (cada 6 meses):** aplicación obligatoria de la [cápsula de microcapacitación de 5 minutos](02-capsula-microcapacitacion-5-min.md) y difusión permanente del mensaje oficial en todas las direcciones municipales.
- **Simulacros controlados cada 6 meses (semestrales):** campañas internas de *phishing* y *smishing* en laboratorio aislado ([GoPhish + MailHog](03-simulacro-gophish-mailhog.md)) con retroalimentación educativa inmediata.
- **Adopción de MFA resistente a *smishing*:** migración hacia aplicaciones autenticadoras (TOTP) o llaves FIDO2 en lugar de códigos SMS.

---

## 2. Principales Riesgos Humanos Encontrados y Acciones Recomendadas

A partir del incidente inicial de *smishing* y los resultados del simulacro piloto, se consolidan los riesgos humanos prioritarios para la municipalidad:

| Problema Encontrado | Nivel de Riesgo | Posible Consecuencia | Acción Recomendada |
| :--- | :---: | :--- | :--- |
| **Clics en enlace simulado de phishing: `3 de 3 (muestra piloto n = 3, solo indicativa)`** | Crítico | Captura de credenciales válidas y acceso silencioso a planillas y datos de contribuyentes. | Impartir la cápsula obligatoria de 5 min y ejecutar simulacros **cada 6 meses (semestrales)** sin sanciones punitivas. |
| **Ataques de *smishing* en celulares suplantando a Recursos Humanos** | Crítico | Robo de claves fuera del perímetro corporativo y posible sanción bajo la Ley 81 de 2019 (ANTAI). | Establecer regla de cero trámites por SMS/WhatsApp y protocolo anti-*smishing*. |
| **Ausencia de MFA basado en aplicación (dependencia de solo contraseña)** | Alto | Un atacante con clave robada ingresa por RDP fuera de horario sin segunda barrera. | Desplegar MFA con aplicación autenticadora TOTP (prohibiendo códigos por SMS). |
| **`0 %` (`0/3`) de reportes tempranos de mensajes sospechosos al SOC** | Alto | El ataque avanza sin alertar a otros departamentos ni activar contención rápida. | Habilitar buzón/canal oficial `soc@ave.local` con garantía de cero sanciones por reportar. |
| **Reutilización de contraseñas y sesiones desatendidas en oficina** | Medio-Alto | Compromiso en cascada de varias cuentas o exposición visual de datos personales. | Exigir claves de `14+` caracteres (`GPO-01`), gestor oficial y política de Escritorio Limpio. |

---

## 3. Políticas Básicas de Seguridad Recomendadas para la Alcaldía

A partir de los hallazgos del diagnóstico y los requisitos de la **Ley 81 de 2019** (*Protección de Datos Personales*), se establecen siete políticas básicas en lenguaje claro y aplicable para todo el personal:

### 3.1 Política de Contraseñas
- Todas las contraseñas del dominio `ave.local` deben tener mínimo `14` caracteres combinando letras, números y símbolos (reforzado técnicamente por `GPO-01`).
- Está prohibido reutilizar la contraseña institucional en redes sociales, correos personales o tiendas en línea.
- No se permite anotar contraseñas en papeles, notas adhesivas ni archivos de texto sin cifrar; se promoverá el uso de un gestor de contraseñas autorizado.
- Tras `5` intentos fallidos consecutivos, la cuenta se bloquea automáticamente (`GPO-02`) para frenar ataques de adivinación de claves.

### 3.2 Política Anti-Smishing y Uso Seguro de Dispositivos Móviles (BYOD / MDM)
- Ninguna dirección municipal (Recursos Humanos, Finanzas o TI) solicitará actualización de planillas, datos personales ni claves mediante enlaces por SMS o WhatsApp.
- Los teléfonos institucionales y personales autorizados (BYOD) que accedan a sistemas municipales deben registrarse en `GLPI`, mantener bloqueo biométrico o PIN de `6+` dígitos, cifrado activo y actualizaciones de seguridad vigentes.
- Está prohibido instalar aplicaciones fuera de las tiendas oficiales (*Google Play* / *App Store*) u otorgar permisos de lectura de SMS a aplicaciones desconocidas.

### 3.3 Política de Autenticación Multifactor (MFA)
- El uso de doble factor de autenticación mediante aplicación autenticadora (*Microsoft Authenticator*, *Google Authenticator* o *Aegis*) o llave FIDO2 será obligatorio para accesos remotos (RDP/VPN) y cuentas administrativas o de Finanzas/RRHH.
- Se prohíbe el uso de códigos OTP enviados por SMS debido a su vulnerabilidad frente a *smishing* e intercambio de SIM (*SIM Swapping*).

### 3.4 Política de Reporte de Incidentes y Mensajes Sospechosos
- Todo correo, SMS o llamada sospechosa debe reportarse de inmediato al canal oficial del SOC (`soc@ave.local` o extensión de Soporte TI) adjuntando captura de pantalla y remitente.
- Si un funcionario hizo clic por accidente o ingresó datos en un enlace falso, debe reportarlo en menos de `10` minutos para rotar su contraseña y revocar sesiones activas.
- No habrá sanciones disciplinarias por reportar un posible incidente, incluso cuando resulte ser una falsa alarma.

### 3.5 Política de Escritorio Limpio, Pantalla Bloqueada y Horario Operativo
- Al ausentarse del escritorio, aunque sea por pocos minutos, todo funcionario debe bloquear su pantalla (`Windows + L`).
- Los documentos físicos de planillas y contribuyentes no deben quedar a la vista y deben guardarse bajo llave al finalizar la jornada (lunes a viernes, `8:00 a.m. a 4:00 p.m.`).
- Todo acceso remoto fuera del horario laboral o desde fuera de la red municipal requiere autorización previa por ticket de TI (monitoreado por reglas UEBA `100603` y `100604` en Wazuh).

### 3.6 Política de Uso de Memorias USB y Medios Removibles
- Está prohibido conectar memorias USB o discos externos de origen desconocido o personal en los equipos municipales.
- El intercambio de archivos entre departamentos debe realizarse únicamente mediante carpetas compartidas institucionales autorizadas.

### 3.7 Política de Concientización Continua
- Todo el personal municipal deberá completar la cápsula de concientización de `5` minutos y una jornada anual de actualización.
- Se realizarán simulacros **cada 6 meses (semestrales)** de *phishing* y *smishing* en entorno controlado, con enfoque estrictamente educativo y no punitivo.
- Todo funcionario de nuevo ingreso recibirá una inducción obligatoria en seguridad digital antes de recibir sus credenciales de `ave.local`.

---

## 4. Tablero de Indicadores Medibles (`KPI-01` a `KPI-05`)

El avance real del cambio cultural se medirá **cada 6 meses (semestralmente)** —junto con seguimiento operativo mensual en identidades e incidentes— mediante cinco indicadores verificables:

| ID | Indicador de Desempeño | Línea Base Actual | Meta Institucional | Frecuencia y Fuente de Verificación |
| :--- | :--- | :--- | :--- | :--- |
| **`KPI-01`** | **Tasa de clics en simulacros (*Phishing / Smishing*)** | **`3 de 3 (muestra piloto n = 3, solo indicativa)`** | `< 15 %` al cierre del `1.er` ciclo de `6` meses; `< 5 %` al cierre del año | **Cada 6 meses (semestral)** — `GoPhish` (campañas aisladas) |
| **`KPI-02`** | **Tasa de reporte temprano al SOC** | `0 %` (`0 de 3` reportados en piloto) | `>= 60 %` reportados en `< 30 min` | **Cada 6 meses (semestral)** — Buzón `soc@ave.local` / tickets `GLPI` |
| **`KPI-03`** | **Cobertura de la cápsula de 5 minutos** | `0 %` (inicio del programa) | `>= 95 %` del personal municipal certificado | **Cada 6 meses (semestral)** — Lista de asistencia RRHH + evaluación de `5` preguntas |
| **`KPI-04`** | **Adopción de MFA basado en App (TOTP)** | `0 %` (solo contraseña) | `100 %` en cuentas TI, Finanzas/RDP y Despacho en `30` días | Mensual — Auditoría de identidades Active Directory |
| **`KPI-05`** | **Incidentes por credenciales comprometidas** | `1` caso crítico base | `0` compromisos no detectados; `MTTD < 5 min` | Mensual — Tablero Wazuh SIEM (reglas `100600–100609`) |

---

## 5. Conclusiones y Recomendaciones Prácticas por Plazo

### Conclusiones
- El simulacro en laboratorio demostró que los controles técnicos en Active Directory y Wazuh deben acompañarse de formación continua: con **`3 de 3 (muestra piloto n = 3, solo indicativa)`** clics y `0 %` de reportes tempranos, capacitar al personal es decisivo para frenar ataques de *phishing* y *smishing*.
- Proveer mensajes claros, sin jerga técnica y sin miedo a sanciones convierte a cada funcionario en una primera línea activa de detección para la Alcaldía de Valle Escondido.
- La combinación de la cápsula de 5 minutos, las siete políticas básicas, la adopción de MFA basado en aplicaciones y las alertas UEBA reduce de manera medible el riesgo de exposición de datos personales bajo la Ley 81 de 2019.

### Hoja de Ruta por Plazo
- **Corto plazo (`1 a 30 días`):**
  - Difundir el [Mensaje Oficial de Concienciación](02-capsula-microcapacitacion-5-min.md) y ejecutar la cápsula de 5 minutos en todas las direcciones municipales.
  - Activar el canal oficial de reporte (`soc@ave.local`) y formalizar la Política de Escritorio Limpio y Pantalla Bloqueada.
  - Implementar MFA mediante aplicación autenticadora (TOTP) en TI, Finanzas/Planilla (usuarios RDP) y Despacho del Alcalde.
- **Mediano plazo (`30 a 90 días`):**
  - Preparar y ejecutar la campaña de seguimiento controlada en `GoPhish + MailHog` dentro del ciclo semestral para validar la reducción de clics por debajo del `15 %`.
  - Desplegar un gestor de contraseñas institucional e incorporar los dispositivos móviles corporativos/BYOD al inventario `GLPI` y política MDM.
  - Aplicar restricciones formales al uso de memorias USB no autorizadas en estaciones municipales.
- **Largo plazo (continuidad anual):**
  - Mantener simulacros **cada 6 meses (semestrales)** de *phishing* y *smishing* con carácter estrictamente formativo (sin castigos).
  - Incluir la cápsula de 5 minutos como requisito obligatorio en la inducción de todo funcionario nuevo y revisar anualmente los KPIs ante el Despacho del Alcalde.
