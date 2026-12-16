# Design

## Context

- `ciclo.sh` decide un paso leyendo marcas de texto. En el PRD lee `Depende de:` (con o sin `- `,
  rutas separadas por comas, limpiadas con `limpia_ruta`) y `- Auditado:`. En el acuerdo, `- PRD:`,
  `- Aprobado por el owner:`, `- En curso:` y `- Aparcado:`. Lee `PRDS` de `kit.conf` con
  `valor_kitconf`.
- El orden de hoy: en curso → árbol sucio → `audita` → `espera-auditoría` → `propone` → `aplica` →
  `espera-aprobación` → `terminado`. `propone` toma el primer PRD sin cambio, en orden natural.
- Lo que no es código (`NO_CODIGO`) incluye `PRDS`, así que lo que vive dentro de esa carpeta no
  ensucia el árbol para el ciclo. Solo los `.md` de su primer nivel son PRDs.
- Cómo cita hoy maquetas el owner de ValetLavanderia, que es de donde sale el formato:
  - una carpeta, `docs/prd/siguientes/referencias/maquetas/`, con un `<Tablero>.png` (390 × 844) y
    su `<Tablero>.dc.html` por pantalla;
  - un estado distinto es otro tablero con nombre propio: `PedidoBuscando.png` es el pedido con el
    teclado abierto, y `PedidoGuardado.png`, el pedido guardado;
  - los PRDs citan por ruta («Referencia: `Main` … y `referencias/maquetas/PedidoBuscando.png`»,
    PRD 10) o por tablero en una tabla («Tablero | Lo construye», PRD 03b, H).
- Ningún tablero de ValetLavanderia dibuja un estado vacío, de carga o de error. Los decidió el owner
  al aprobar (`ds-3`, D3) o al probar (`pedidos-2c`, `pedidos-2d`).

## Goals / Non-Goals

**Goals:**
- Que un PRD con pantallas no entre en la serie sin la maqueta de cada estado, o sin decir por qué
  un estado no aplica.
- Que el design system se construya sobre una maqueta, y antes que las pantallas que lo usan.
- Que el formato sirva a quien lo consume después: la propuesta, el script que decide qué pantallas
  comparar, el revisor visual y la prueba del owner.

**Non-Goals:**
- Juzgar la maqueta, su tamaño o si dibuja lo que dice.
- Que el ciclo detecte por su cuenta que un PRD tiene pantallas. Lo dice el PRD.

## Decisions

### D1. Las marcas, en el PRD, una línea por pantalla y estado

`- Maqueta: <pantalla> · <estado> · <ruta | no aplica: motivo>`. El separador ` · ` es el de
`- Auditado:`. Una línea por pantalla y estado se lee con `grep` y `awk -F ' · '`, se copia tal
cual a la propuesta y se puede citar una a una en un criterio.

- **Descartado:** una línea por pantalla con todos sus estados. Es más corta, pero larga de leer y
  frágil de partir en bash, y no se puede copiar un estado suelto.
- **Descartado:** una convención de nombres (`maquetas/<Pantalla>/<estado>.png`) sin líneas. No
  deja sitio al «no aplica» y obliga a renombrar lo que el owner ya tiene. La ruta escrita respeta
  sus nombres (`PedidoBuscando.png`).
- **`Pantallas:` aparte**, sin guion, como `Depende de:`. Es la lista contra la que se comprueba
  que cada pantalla tenga sus cinco estados: sin ella, una pantalla olvidada no tendría ninguna línea
  y no faltaría nada. Se acepta con `- ` delante, como `Depende de:`.

### D2. Cinco estados, y «no aplica» con motivo

`con datos`, `vacío`, `cargando`, `error` y `teclado`. Cada uno tiene detrás una corrección de
ValetLavanderia (proposal, Why). `vacío` también se lee escrito `vacio`. Los nombres se comparan
tal cual, sin pasar a minúsculas: `tr` no pasa a minúsculas las letras con tilde en el bash 3.2 de
macOS.

`con datos` no admite «no aplica»: toda pantalla enseña algo, y es la maqueta de la que sale el
aspecto. Un «no aplica» sin motivo no vale: el motivo es la decisión, y es lo que se copia a la
propuesta.

- **Descartado:** estados según el tipo de pantalla. El ciclo no sabe qué pantalla tiene campos o
  carga datos; el PRD lo dice con su «no aplica».

### D3. Qué se comprueba de la ruta

Que, pasada por `limpia_ruta` (como `Depende de:`), sea un fichero regular que existe y acabe en
`.png`, sin distinguir mayúsculas en la extensión. No se lee la imagen: ni su cabecera ni su tamaño.

- **Descartado:** rutas relativas al PRD. El PRD 10 cita `referencias/maquetas/PedidoBuscando.png`,
  que no existe ni desde `docs/prd/` (está en `siguientes/referencias/`); la raíz es el mismo
  criterio que `Depende de:` y `- PRD:`.

### D4. `DESIGN_SYSTEM` en `kit.conf`, no una marca en el PRD

Es un dato del proyecto, como `PRDS`, y se lee igual, con `valor_kitconf`. Hace dos cosas: activa la
exigencia de `Pantallas:` en todo PRD y nombra el PRD que va antes.

- **Descartado:** una marca `Design system: sí` dentro del PRD. El ciclo tendría que buscarla en
  todos, y con dos PRDs marcados (el 03 y el 03b) no sabría cuál manda.
- **Descartado:** exigir `Pantallas:` en todo proyecto. El propio kit (`PRDS="openspec/prd"`) y
  cualquier serie sin interfaz tendrían que escribir `Pantallas: ninguna` en cada PRD
  (pregunta 2 de la propuesta).
- **Varios PRDs:** `DESIGN_SYSTEM` admite varias rutas separadas por espacios, como `FUENTES`: un
  03 y su corrección 03b. Una pantalla espera a que estén todos resueltos.
- **Fuera de la serie:** si una ruta no es un `.md` del primer nivel de `PRDS`, cuenta como resuelta
  si existe. Es el caso de un design system anterior al kit. Si no existe, cuenta como pendiente y
  las pantallas salen bloqueadas esperándola.

### D5. Dónde va `espera-maqueta` en el orden

En el recorrido de PRDs, un PRD sin cambio que no está listo va a una lista `ESPERAN_MAQUETA` con
sus motivos, y `PRIMER_SIN_CAMBIO` es el primero que sí lo está. El orden queda: en curso → árbol
sucio → `audita` → `espera-auditoría` → `propone` → `aplica` → `espera-aprobación` →
`espera-maqueta` → `terminado`.

Decisión del owner (2026-12-16): `espera-owner`, archivado después (`a7599fa`), va entre
`espera-aprobación` y `espera-maqueta`, por la misma razón que el párrafo de abajo: una prueba del
owner desbloquea antes que una maqueta.

- `espera-aprobación` va antes porque aprobar desbloquea trabajo en minutos, y una maqueta tarda
  más. Las dos listas salen debajo de cualquier primera línea, como hoy «esperan aprobación».
- **Descartado:** parar la serie entera al primer PRD sin maqueta. En ValetLavanderia, el 04
  (cálculo del pedido) no tiene pantallas y no tenía por qué esperar a nadie.

Salida, con el formato de las listas de hoy:

```
espera-maqueta docs/prd/03-design-system.md docs/prd/11-ticket.md
   (sin su maqueta no se proponen; sigue cuando el owner deje lo que falta)
esperan maqueta:
   docs/prd/03-design-system.md — el PRD del design system no cita ninguna maqueta
   docs/prd/11-ticket.md — Ticket · vacío: sin línea; Ticket · error: docs/prd/maquetas/Ticket-error.png no está
```

### D6. La dependencia del design system se suma a `Depende de:`

`deps_pendientes` añade las rutas de `DESIGN_SYSTEM` a las de `Depende de:` cuando el PRD tiene
pantallas y no es una de ellas. Así sale en «bloqueados por una dependencia» con el mismo texto, y
no hay una segunda forma de bloquear.

### D7. Solo al proponer

Las comprobaciones de maqueta se hacen sobre PRDs sin cambio. Un PRD ya propuesto no se vuelve a
mirar: si alguien borra una maqueta después, el ciclo no lo ve. Es coherente con lo que hace
`propone` hoy (un PRD con algún cambio no se vuelve a proponer) y deja intactas las series en curso.

### D8. La plantilla de PRD

`plantillas/prd.md.ejemplo`, con las secciones de los PRDs de ValetLavanderia: Por qué, Qué
quiero, Fuera de alcance, Criterios de aceptación y Cómo. Las marcas van arriba, como en sus PRDs,
y las maquetas en una sección propia, «Las maquetas». Un comentario al final dice qué lleva el PRD
del design system: `DESIGN_SYSTEM` lo nombra, y cita la maqueta de la que salen colores,
tipografía, formas y medidas. Sin ella no hay «valores neutros a la espera»: el PRD no se propone.
`/kit-init` no la copia: la enlazan `docs/FLUJO.md` y `/kit-ciclo`.

## Risks / Trade-offs

- **[Cinco líneas por pantalla]** → Un PRD de cinco pantallas lleva 25 líneas. Es el precio de que
  cada estado se piense antes de construir. La plantilla las trae escritas para copiar.
- **[Las marcas son texto]** → Un «no aplica» se puede escribir sin pensarlo, como la aprobación.
  Queda en el PRD y se copia a la propuesta, donde lo ve el owner al aprobar. Es el límite
  declarado de `ciclo.sh`.
- **[Una app sin `DESIGN_SYSTEM` queda como hoy]** → Lo dicen la plantilla de `kit.conf` y
  `docs/FLUJO.md`. Activarlo es una línea.
- **[Las maquetas fuera de `PRDS`, sin commitear, ensucian el árbol]** → `ciclo.sh` da
  `revisa-árbol` con ellas. Por eso se sugiere `<PRDS>/maquetas/`.
- **[`ciclo.sh` crece]** → Unas 60 líneas: leer `DESIGN_SYSTEM`, las dos marcas, la lista de lo que
  falta y su sitio en el orden. Sin marcas ni `DESIGN_SYSTEM`, la salida es la de hoy, y los casos
  de hoy del banco lo fijan.
