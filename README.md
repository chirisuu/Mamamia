# NightCash (antes Mamamía)

Control de finanzas personales en **un solo archivo HTML**. Ingresos, gastos, deudas,
suscripciones y ahorro, con gráficos y consejos automáticos sobre tus propios números.

Cada persona entra con su correo y contraseña, y sus datos se guardan en su cuenta: los ve
en cualquier dispositivo y nadie más los ve. Funciona sin internet y sube los cambios sola
cuando vuelve la conexión. Moneda: soles peruanos (S/).


## NightCash (dic 2026)

- **Nuevo nombre:** NightCash. Las claves de guardado (`mamamia.*`) y la tabla `finance_states` **no cambiaron**, para no perder los datos de nadie.
- **Modo demo:** botón «Probar sin registrarme» en la pantalla de ingreso, o el enlace `https://finanzas.nightside.vip/?demo`. Usa datos de ejemplo solo en memoria: sin sesión, `guardar()` no escribe nada.
- **Registro rápido:** botón «+» (o tecla N). Entiende frases como «menú 12», «taxi 8.50 yape» o «sueldo 1500» y elige la categoría sola.

## Cómo usarlo

Abre **https://finanzas.nightside.vip**, toca **Crear cuenta** y listo. En otro
dispositivo, **Ingresar** con el mismo correo y ves lo mismo.

La primera vez verás la app vacía. Ve a **Ajustes → Cargar datos de ejemplo** para ver
cómo funciona todo con datos de mentira, y luego **Borrar todo** cuando quieras empezar
con los tuyos (ojo: ambas cosas cambian los datos de tu cuenta en todos tus dispositivos).

### Si ya usabas Mamamía antes de las cuentas

La versión anterior vivía en `chirisuu.github.io/Mamamia/` y guardaba todo en el navegador.
Esa dirección ya no está publicada. Si tienes la copia que exportaste desde ahí
(**Exportar copia (.json)**), entra a tu cuenta y cárgala en **Ajustes → Restaurar desde
archivo**: queda en tu cuenta y no hay que volver a anotar nada.

Si algún navegador todavía tiene datos de la versión vieja guardados en la misma dirección
que la app, la app los detecta al entrar y ofrece **Subir a mi cuenta** (también en
**Ajustes → Subir mis datos de este navegador**).

### Instalarla en el móvil

Desde la URL publicada se instala como una app, a pantalla completa y con su propio icono:

- **Android (Chrome)**: menú **⋮** → **Instalar aplicación**.
- **iPhone (Safari)**: **Compartir** → **Añadir a pantalla de inicio**.

Eso lo hacen posible `manifest.webmanifest` e `icon-512.png`. `sw.js` (un *service worker*)
guarda la app y la librería de Supabase para que abra aunque no haya internet.

Varias personas pueden usar la misma URL, y hasta el mismo navegador: cada una ve solo lo de
su cuenta. Al **cerrar sesión** se borra la copia de ese navegador; los datos siguen en la
cuenta.

## Qué hace

- **Panel** — ingresos, gastos, flujo neto, tasa de ahorro y patrimonio neto del mes, con
  la comparativa contra el mes anterior, los avisos más urgentes y los cobros que vienen en
  los próximos 30 días.
- **Movimientos** — registro de ingresos y gastos con categorías propias, filtros y
  buscador, y el desglose de en qué se te fue el dinero.
- **Presupuestos** — un tope mensual por categoría con aviso al 80% y alerta al pasarte,
  más el reparto 50/30/20 comparado con lo recomendado.
- **Deudas** — cada deuda con su TEA, cuota, interés del primer mes, meses restantes y
  fecha estimada de liquidación. Incluye un simulador que compara **bola de nieve** contra
  **avalancha** con el pago extra que le quieras meter, y te dice cuánto ahorras en
  intereses con cada una.
- **Me deben** — lo que le prestaste a otras personas: quién, cuánto, desde cuándo y para
  qué fecha. Admite cobros parciales, marca los que se pasaron de fecha con los días de
  retraso, y suma lo pendiente a tu patrimonio neto.
- **Suscripciones** — coste normalizado a mensual y anual, próximos cobros, y detección de
  las que pagas pero no usas.
- **Ahorro** — cuentas, fondo de emergencia en meses de gastos cubiertos, y metas con
  fecha estimada calculada sobre tu **ritmo real** de aportes, no sobre el que planeaste.
- **Consejos** — 15 reglas que miran tus datos y te dicen qué está mal y qué hacer.
  Las que sacan conclusiones del historial de gastos esperan a tener al menos cinco
  movimientos registrados, y mientras tanto lo dicen en vez de inventarse alarmas. Las que
  miran hechos que no dependen del historial —una deuda al 60%, un préstamo pasado de
  fecha, una suscripción que no usas— avisan desde el primer día.

## Dónde están tus datos

En **tu cuenta**, en una base de datos de Supabase (región São Paulo). Cada cuenta tiene una
sola fila con todos sus datos, y la base solo deja leer y escribir la fila propia (RLS):
ni otra cuenta ni alguien sin sesión puede verla o tocarla.

Además, cada navegador donde ingresas guarda una copia para abrir al instante y seguir
funcionando sin internet. Lo que cambies sin conexión queda en esa copia y se sube solo al
volver; el botón de arriba a la derecha dice si está **Guardado**, **Por subir** o **Sin
conexión**.

Si usas la app en dos dispositivos a la vez y los dos cambian algo antes de sincronizar, la
nube no pisa nada en silencio: la app te muestra qué hay en cada lado y eliges con cuál
quedarte (con opción de descargar una copia antes).

Exportar ya no hace falta para respaldar, pero **Ajustes → Exportar copia** sigue ahí si
quieres un archivo `.json`.

## Consejos por IA (opcional, desactivado por defecto)

Si pegas tu propia clave de API de Anthropic en Ajustes, aparece un botón para pedir un
análisis escrito de tu mes.

Antes de activarlo, ten claro que:

- La clave se guarda **sin cifrar** en el almacenamiento local de ese navegador. **No** se
  sube a tu cuenta (en cada dispositivo hay que pegarla aparte) y se borra al cerrar sesión.
- Al pedir un análisis se envía a los servidores de Anthropic un **resumen agregado** de
  tus finanzas: totales por categoría, ratios, deudas, suscripciones y metas. **No** se
  envía la lista de movimientos, ni notas, ni nombres de cuentas.
- Usa una clave con límite de gasto, y no actives esto en un ordenador compartido.

Todo lo demás de la app funciona sin clave y sin conexión.

## Aviso

Mamamía es una herramienta de organización personal, no asesoría financiera profesional.
Los cálculos de amortización asumen cuotas y tasas constantes y no incluyen comisiones,
seguros ni portes, así que las fechas y los intereses son estimaciones, no cifras
contractuales.

## Para desarrollar

La app sigue siendo `index.html` (HTML, CSS, JavaScript y gráficos SVG, sin paso de
compilación) más `sw.js`. La única dependencia es `@supabase/supabase-js`, cargada desde
jsDelivr con versión fija (2.120.0) y hash SRI. El código está dividido en secciones:

| Sección | Contenido |
|---|---|
| §1 | Estado, `guardar()` (copia local + subida programada), exportar e importar |
| §2 | Utilidades: formato de moneda y fechas, recurrencias |
| §3 | Motor de cálculo: agregados mensuales, amortización, proyecciones |
| §4 | Motor de consejos: las 15 reglas |
| §5 | Gráficos SVG escritos a mano |
| §6 | Formularios y diálogo |
| §7 | Las nueve vistas |
| §8 | Integración opcional con la API de Claude |
| §9 | Datos de ejemplo |
| §10 | Render y eventos |
| §11 | Cuentas y nube: ingreso, registro, sincronización, choques entre dispositivos, subir los datos de antes |

Los cálculos de amortización están contrastados contra una tabla de amortización calculada
aparte, y cada regla de consejos tiene un escenario que la dispara.

**Al añadir una sección nueva**, basta con declararla en `estadoInicial()` y añadir su
clave al bucle de `migrar()`. Esa función fusiona lo guardado con el estado inicial, así
que una copia anterior que no conozca la sección nueva se completa con los valores por
defecto en lugar de perder lo que ya traía.

### Supabase

- Proyecto `mamamia` (ref `cjouqmrdajltjqupvrgm`, región `sa-east-1`), aparte del de NightFit.
- La URL y la clave **publicable** van en `index.html` a propósito: son públicas por diseño.
  Lo que protege los datos es RLS. La contraseña de la base va en `.env` (ver `.env.example`),
  que nunca se sube.
- Esquema: `supabase/migrations/`. Una tabla, `finance_states` (`user_id`, `data jsonb`,
  `version`, `updated_at`), con RLS de fila propia y sin permiso de borrado, y la función
  `save_finance_state(p_data, p_base_version)`: solo guarda si la nube sigue en la versión
  sobre la que se hicieron los cambios; si no, devuelve la versión actual y la app avisa.
- Para deshacer la migración: `supabase/rollback/` (borra la tabla y los datos: exporta antes).
- Auth (`supabase/config.toml`, se aplica con `supabase config push`): correo y contraseña,
  mínimo 8 caracteres, **sin confirmación por correo**. Supabase solo manda correos a los
  miembros del equipo mientras no haya un SMTP propio, así que confirmar el correo dejaría
  fuera a cualquier otra persona. Por lo mismo, «¿Olvidaste tu contraseña?» solo le llega a
  quien sea del equipo: a los demás se les cambia desde el panel de Supabase
  (**Authentication → Users**). Si algún día se configura un SMTP, se puede activar
  `enable_confirmations`.
- La única URL permitida para volver de los enlaces de correo es `finanzas.nightside.vip`.
  El ingreso con contraseña funciona desde cualquier dirección (también en local).

### Publicación (Vercel)

- Proyecto `mamamia` en Vercel (scope `free-lalo`), con el dominio `finanzas.nightside.vip`.
  En Cloudflare, `finanzas` es un CNAME a `cname.vercel-dns.com` en «solo DNS» (nube gris),
  igual que `fit` para NightFit. GitHub Pages está apagado.
- `.vercelignore` deja subir solo `index.html`, `sw.js`, `manifest.webmanifest`,
  `icon-512.png` y `vercel.json` (encabezados de seguridad y `sw.js` sin caché).
- Vercel todavía no está conectado al repo: para publicar un cambio, desde esta carpeta,
  `vercel deploy --prod --scope free-lalo`. Si se conecta (**Settings → Git** en Vercel),
  cada push a `main` se publica solo.
- `index.html` trae una política CSP: si agregas otro dominio (una API, un CDN), súmalo ahí.
- En el plan gratis, Supabase **pausa el proyecto tras 7 días sin uso**. Los datos no se
  pierden; se reactiva desde el panel.

Para probar en local sirve cualquier servidor estático en el puerto 8080 (la app usa la base
real, así que crea cuentas de prueba y bórralas al terminar). Con `file://` también abre,
pero sin el modo offline de `sw.js`.

**Al cambiar la versión de supabase-js**, actualiza a la vez la URL y el `integrity` en
`index.html` y la constante `LIB` de `sw.js`, y sube el nombre de `CACHE` en `sw.js`.
