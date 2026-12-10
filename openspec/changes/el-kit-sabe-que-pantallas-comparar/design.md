# Design

## Context

- **El formato de la maqueta lo fija `un-prd-con-pantallas-trae-su-maqueta`:**
  `- Maqueta: <pantalla> · <estado> · <ruta del PNG | no aplica: motivo>`. Las líneas van en el PRD,
  y `/kit-ciclo` las copia a la propuesta del cambio que construye la pantalla.
- **Lo que un cambio entrega** ya lo calcula `ficheros_entregados` (`lib-kit.sh`): lo que difiere
  desde el principio del cambio (el commit anterior al que trajo su `proposal.md`, o `HEAD`) y los
  ficheros nuevos sin trackear, fuera de `openspec/`. Sirve aunque el cambio se haya commiteado
  antes de archivar, como `pedidos-2c` (`b73fc55`, «Pendiente de archivar»).
- **La firma.** `verifica.sh` fotografía el árbol antes y después de los pasos, y solo escribe
  `verificado:`, al acabar. Lo que hay en `build/` no entra en la foto. `--comprueba` sale con 1
  cuando no hay firma, cuando no vale y cuando no hay git. El 3 es el «no pude mirar» de
  `verifica.sh`.
- **Las líneas que van donde las rondas** (`fichero_rondas`: `tasks.md`, o `proposal.md` si no lo
  hay) quedan fuera de la huella del acuerdo por expresión: `RE_RONDA_REVISOR`, `RE_RONDA_JUEZ`,
  `RE_PRESUPUESTO` y `RE_SIN_REVISAR`.
- **Los nombres de pantalla no son los de las vistas.** En ValetLavanderia, el tablero
  `ElegirLavanderia.png` lo implementa `ElegirNegocioView`, `NuevoCliente.png` y
  `HojaClienteNuevo.png` los implementa `EdicionDeClienteView`, y `PedidoEnLaPuerta.png`, la vista
  `NuevoPedidoView`.
- **Cómo se usan los componentes en ValetLavanderia**, medido con `grep` en `platform/designsystem`
  (26 ficheros):
  - las seis vistas con `BottomActionBar(` nombran `BottomActionBar`, que vive en `Tarjetas.kt`, y
    ninguna nombra un símbolo de `Tokens.kt` (`ColorTokens`, `ValetTokens`, `EspacioTokens`…);
  - `Tarjetas.kt`, `ValetTheme.kt`, `BarraDeNavegacion.kt`, `FranjaDeSincronizacion.kt` y
    `Timeline.kt` sí los nombran;
  - `EdicionDeClienteView.kt` nombra `CabeceraDePantalla`, de `Cabecera.kt`, el fichero que tocó
    `pedidos-2c`;
  - leer las declaraciones de los 26 ficheros con `grep -E` tarda 0,23 s.
- **Cómo pinta hoy Compose Multiplatform una pantalla a imagen en la JVM**, comprobado contra los
  jars 1.11.1 de la caché de Gradle (`javap`) y contra la documentación:
  - `runDesktopComposeUiTest(width, height, …)` (`ui-test-desktop`) y
    `runSkikoComposeUiTest(size, density, …)`;
  - `onNode…().captureToImage()`, con `toAwtImage()` + `ImageIO.write` para guardarla. Es lo que
    hace `ElegirNegocioViewTest`;
  - `ImageComposeScene(…).render()` y `renderComposeScene(…)` (`ui-desktop`), sin prueba;
  - la guía de pruebas (kotlinlang.org/docs/multiplatform/compose-test.html) y la de escritorio
    (…/compose-desktop-ui-testing.html) no hablan de capturas;
  - Roborazzi (takahirom.github.io/roborazzi/compose-multiplatform.html) las compara contra una
    referencia, y lo marca como «Experimental feature».

## Goals / Non-Goals

**Goals:**
- Que un script sepa, sin juicio, qué pantallas aprobadas toca un cambio y por qué fichero.
- Que una captura o una comparación que no sean de este diff no pasen por buenas.
- Que lo que no se comparó quede dicho en `estado.sh` y en el informe del juez, y escrito en el
  acuerdo, con el mismo texto.

**Non-Goals:**
- Entender Kotlin: los símbolos se leen como texto.
- Decidir si una pantalla tocada cambió de verdad: eso lo dice la comparación.

## Decisions

### D1. `CAPTURAS` y `COMPONENTES` en `kit.conf`

Con la forma de `FUENTES`: rutas separadas por espacios y con comodines, leídas con
`valor_kitconf`. En ValetLavanderia serían `CAPTURAS="features/*/build/capturas"`, porque cada módulo
escribe en su `build/`, y `COMPONENTES="platform/designsystem/src/commonMain"`.

- **Descartado:** usar `DESIGN_SYSTEM` (del cambio 1) para los componentes. Nombra el PRD, no el
  código.
- **Descartado:** un `paso` de capturas propio del kit. Tendría que saber construir cada proyecto.
  Los tests de capturas corren en el paso de tests que el proyecto ya tiene.

### D2. Se emparejan por nombre de fichero

La captura se llama como la maqueta (`PedidoBuscando.png`). La línea `- Maqueta:` ya une el nombre
con la pantalla y el estado. Dos capturas con el mismo nombre dan `ambigua`: es mejor que comparar
con la que no era.

### D3. `empezado:` en la firma

Se toma justo antes de la primera foto del árbol, y va en la cabecera. Una captura más antigua no
la escribió esta verificación: o el test no la guardó, o el paso no lo corrió porque estaba al día.

Para comparar fechas, `capturas.sh` pasa `empezado:` a `touch -t` (POSIX) en un fichero temporal y
pregunta a `find … ! -newer`. Así no hace aritmética de fechas, que difiere entre macOS y Linux. La
precisión es de un segundo.

- **Descartado:** comparar con la fecha de los fuentes. Gradle no vuelve a correr los tests de un
  módulo que está al día, y su captura saldría como vieja sin serlo.

### D4. `- Vista:` la escribe quien implementa, donde van las rondas

No se deduce del nombre (Context: `ElegirLavanderia` frente a `ElegirNegocioView`). La escribe quien
implementa la pantalla, que sabe en qué ficheros está. Va en `fichero_rondas` para no mover la huella
del acuerdo: se escribe al aplicar, después de la ronda 1 del revisor. `RE_VISTA` entra en la lista
de lo que `huella_acuerdo` deja fuera, por si el cambio no lleva `tasks.md`.

- **Descartado:** el test de captura como enlace (el fichero que escribe `Pedido.png` y, de ahí, la
  vista que pinta). Son dos saltos de texto, y el segundo es adivinar.
- **Descartado:** escribirla en el PRD. El PRD dice qué se quiere, no dónde quedó.

### D5. Aprobada es lo que está en un cambio archivado

Una `- Maqueta:` con ruta en el `proposal.md` de un archivado, con su `- Vista:` en ese mismo
archivado. Vale el último que la cita, por el orden de los directorios (`AAAA-MM-DD-…`).

- **Por qué el archivo y no el PRD resuelto:** el archivado es lo que pasó el bucle entero
  (verificación, revisor y, con `el-revisor-visual-compara-con-la-maqueta`, la comparación). Lleva
  la `- Vista:` escrita al aplicar. Y no depende de que el proyecto use una serie de PRDs: un cambio
  suelto con maqueta también cuenta.
- **Descartado:** «su par pasó el revisor visual en un archivado». La ronda del visual da un
  veredicto por cambio, no por par: un `AVISA` aprueba todos los pares con avisos, y saber cuál
  pedía otra línea por par. Lo archivado ya implica que pasó.
- **El coste:** las pantallas archivadas antes de este cambio no llevan las líneas, y no se vigilan
  hasta que un archivado las cite. En ValetLavanderia entran con un cambio sin código, por decisión
  del owner (D10).

### D6. Qué toca un cambio: la vista y el cierre de lo que usa

Para cada pantalla aprobada P:

1. `V`, los ficheros de su `- Vista:`.
2. Los ficheros de `COMPONENTES` que definen un símbolo que `V` nombra. Un símbolo es el nombre de
   una declaración de primer nivel fuera de `private`: una línea que empieza, tras sus
   modificadores, por `fun`, `class`, `object`, `interface`, `val`, `var` o `typealias`. En una
   función de extensión, el nombre tras el punto. «Nombra» es aparecer como palabra (`grep -w`).
3. El cierre: se añaden los ficheros de `COMPONENTES` cuyos símbolos nombran los ya añadidos, hasta
   que no salga ninguno nuevo.
4. P está tocada si `ficheros_entregados` corta `V` o ese cierre. La salida dice el primer fichero
   que la trae.

Los símbolos se leen del árbol de trabajo. Un componente renombrado obliga a cambiar la vista, que
entonces cae por el paso 1.

- **Profundidad: el cierre entero** (decisión del owner, 2026-12-09). Con un solo nivel, `Tokens.kt` no traería ninguna de las seis
  vistas con `BottomActionBar` (Context), y un cambio de tokens cambia todas las pantallas, como
  hizo `03b 1/5`. Con el cierre, un cambio de tokens trae todas las aprobadas: es lo que pasa en el
  teléfono.
- **Descartado:** cualquier fichero de `COMPONENTES` trae todas las pantallas. Es más simple, pero
  `pedidos-2e` añade `TiraDeLaSemana.kt`, que solo usa `SemanaDeOfertasView`, y traería todas.
- **Límite declarado**, junto a los demás límites de texto del kit: un símbolo citado en un
  comentario o en una cadena cuenta, y un nombre repetido en dos ficheros cuenta en los dos. Un
  fichero de la feature que la vista usa y no está en `- Vista:` no se sigue. Los `private` no
  cuentan, y lo que se declara dentro de un `object` o una `class` se alcanza por su contenedor.

### D7. La comparación queda atada al diff

`capturas.sh --comparada <cambio> <VEREDICTO>` escribe
`- Ronda N del visual: <VEREDICTO> · diff <8 primeros del diff de la firma>`. Exige la firma válida,
como el emparejado. Así una comparación vale para lo que miró: tras arreglar, hay que verificar y
comparar otra vez. Es la regla que cazó el juez en `ds-5` con las capturas viejas, aplicada a la
ronda.

La escribe un script, como `rodaja.sh --revisada` la del revisor, y no quien invoca: el formato no
depende de que alguien lo copie bien.

### D8. Una línea, tres lectores, y el orden juez → cierre

Decisión del owner (2026-12-09): se avisa sin bloquear, y la línea la enseñan `/kit-estado` y el
juez.

**La línea es una:** `- Sin comparar al cerrar: <pantalla · estado>, …`, con los pares que faltan
en el orden de `capturas.sh`. La calcula una función de `lib-kit.sh` sobre el estado de ese momento:
los pares del cambio, la firma vigente y la última ronda del visual. Los tres lectores la piden a
esa función, así que el texto no puede divergir.

**El orden del flujo:** verificar → comparar → revisar → juez → `rodaja.sh --cierra` → archivar. El
juez corre antes de que exista la línea escrita. Se resuelve así:
- el juez no lee el acuerdo buscando la línea: ejecuta `capturas.sh --sin-comparar <cambio>`, que
  la calcula en ese momento y la imprime sin escribir nada. La copia tal cual en su informe, fuera
  de la tabla de criterios, junto a donde ya nombra la línea `externos:` del informe de
  verificación;
- `--cierra` escribe la misma línea si sigue faltando. Si entre el juez y el cierre nadie compara,
  es la misma que enseñó el juez. Si alguien compara en medio, la escrita es la de ese momento, que
  es la verdadera al archivar;
- `estado.sh` la enseña en cualquier momento: antes del cierre, la calculada; después, la escrita.

**El juez no la convierte en DEVUELTO.** Su veredicto responde «¿es lo acordado?», y no comparar
con la maqueta no incumple un criterio del acuerdo. Si el acuerdo tuviera un criterio que pide
comparar, ese criterio sí se juzga, con su evidencia.

**`estado.sh`, por cada cambio activo con pares:**
- `visual: comparado (ronda 2, AVISA)`;
- o la línea, con lo que trae cada pantalla aprobada debajo: `- Sin comparar al cerrar: Clientes ·
  con datos, ClienteNuevo · con datos`, y `(Clientes por ClientesView.kt; ClienteNuevo por
  Cabecera.kt)`.

**`ciclo.sh` no cambia.** Decide el paso siguiente leyendo marcas de PRDs y cambios, no código. Que
`/kit-ciclo` compare al aplicar es de `el-revisor-visual-compara-con-la-maqueta`.

**No se bloquea.** La puerta de commit solo mira la firma, y la ronda del visual necesita la firma
antes. Meterla en la puerta haría depender el commit de un juicio del modelo hecho después de
verificar.

**Dónde va cada pieza:** todo en este cambio, también el párrafo del juez en `agents/aceptacion.md`.
Es una instrucción que ejecuta un script de este cambio, y separarla dejaría la línea invisible
para el juez hasta el siguiente. Entre este cambio y `el-revisor-visual-compara-con-la-maqueta`, la
línea no nombra ningún comando. Hasta que exista `/kit-compara`, se compara a mano y se anota con
`--comparada`.

### D9. La salida de `capturas.sh`

```
diff 1a2b3c4d · empezado 2026-12-09T10:00:00Z
par · Pedido · con datos · docs/prd/maquetas/PedidoEnLaPuerta.png · features/pedidos/build/capturas/PedidoEnLaPuerta.png
sin captura · Pedido · teclado · docs/prd/maquetas/PedidoBuscando.png
no aplica · Pedido · error · no carga nada de la red
par · ClienteNuevo · con datos · … · … · aprobada en 2026-12-07-ds-5, la trae Cabecera.kt
vieja · Clientes · vacío · … · … · aprobada en 2026-12-07-ds-5, la trae ClientesView.kt
sin vista · Ticket · no se sabe si este cambio la toca
```

### D10. Las pantallas que ValetLavanderia ya tiene aprobadas

Por decisión del owner (2026-12-09), tras archivar este cambio se propone en ValetLavanderia un cambio
sin código que añade sus `- Maqueta:` y `- Vista:`. El kit no escribe allí: lo propone
`openspec-propose` en ese repo, y lo aprueba el owner («Workflow follow-up» de `tasks.md`). Esta lista sale de leer el repo
el 2026-12-09, sin ejecutar nada. Sirve para que ese cambio salga rápido, y se vuelve a comprobar al
proponerlo.

Abreviaturas:
- las maquetas están en `docs/prd/siguientes/referencias/maquetas/`;
- `…/<m>/X.kt` es `features/<m>/src/commonMain/kotlin/com/hiram/valet/lavanderia/features/<m>/X.kt`;
- `shared/…/InicioView.kt` es `shared/src/commonMain/kotlin/com/hiram/valet/lavanderia/InicioView.kt`.

El nombre de la pantalla es el del tablero; el estado es `con datos` salvo donde se dice. Ningún
tablero dibuja vacío, cargando ni error: esos estados no tienen maqueta y no se vigilan.

**Emparejadas, aprobadas en un archivado.** El tablero lo cita el archivado, y la vista se leyó en
el código:

| Pantalla · estado | Maqueta | Vista | Archivado |
|---|---|---|---|
| `Clientes` | `Clientes.png` | `…/clientes/ClientesView.kt` | `ds-5` |
| `NuevoCliente` | `NuevoCliente.png` | `…/clientes/EdicionDeClienteView.kt`, `…/clientes/Foto.kt`, `…/clientes/Mapa.kt` | `ds-5` |
| `ElegirLavanderia` | `ElegirLavanderia.png` | `…/sesion/ElegirNegocioView.kt` | `ds-5` |
| `Precios` | `Precios.png` | `…/catalogo/ListaDePreciosView.kt` | `ds-5` |
| `EditarServicio` | `EditarServicio.png` | `…/catalogo/EdicionDeServicioView.kt` | `ds-5` |
| `Ofertas` | `Ofertas.png` | `…/ofertas/OfertasView.kt` | `ds-5` |
| `EditarOferta` | `EditarOferta.png` | `…/ofertas/EdicionDeOfertaView.kt` | `ds-5` |
| `Usuarios` | `Usuarios.png` | `…/usuarios/UsuariosView.kt` | `ds-5` |
| `Configuracion` | `Configuracion.png` | `…/negocio/ConfiguracionView.kt` | `ds-5` |
| `Entrar` | `Entrar.png` | `…/sesion/EntrarView.kt` | `ds-5` |
| `FichaCliente` | `FichaCliente.png` | `…/clientes/FichaDeClienteView.kt`, `…/clientes/Foto.kt`, `…/clientes/Mapa.kt` | `ds-5` |
| `Hoy` | `Hoy.png` | `shared/…/InicioView.kt` | `ds-3` |
| `Mas` | `Mas.png` | `shared/…/InicioView.kt` | `ds-3` |
| `PedidoEnLaPuerta` | `PedidoEnLaPuerta.png` | `…/pedidos/NuevoPedidoView.kt` | `pedidos-2` |

`Foto.kt` y `Mapa.kt` van en la vista porque `EdicionDeClienteView` y `FichaDeClienteView` nombran
sus símbolos (`SeccionDeFoto`, `TextoDelAviso`), y no están en `COMPONENTES`: sin ellos no se
seguirían. `Hoy` y `Mas` comparten fichero (`InicioView.kt`, con `Hoy` y `Mas` privadas): tocar
una trae las dos.

**Hipótesis: el tablero se usa en un cambio que aún no está archivado.** Las cinco salen de
`pedidos-2b`, que espera la prueba del owner. Serán aprobadas cuando se archive, y el cambio de
ValetLavanderia las añade si para entonces lo está:

| Pantalla · estado | Maqueta | Vista |
|---|---|---|
| `PedidoEnLaPuerta · teclado` | `PedidoBuscando.png` | `…/pedidos/NuevoPedidoView.kt` |
| `PedidoEnLaPuerta · descartar` | `DialogoDescartar.png` | `…/pedidos/NuevoPedidoView.kt` (el diálogo `preguntarDescartar`) |
| `PedidoGuardado` | `PedidoGuardado.png` | `…/pedidos/PedidoGuardadoView.kt` |
| `HojaElegirCliente` | `HojaElegirCliente.png` | `…/clientes/ElegirClienteView.kt` |
| `NuevoCliente · hoja` | `HojaClienteNuevo.png` | `…/clientes/EdicionDeClienteView.kt`, `…/clientes/Foto.kt`, `…/clientes/Mapa.kt` |

**Fuera, con su motivo:**
- `Splash`: es el tema de arranque nativo (`ds-4`, `installSplashScreen` en Android), sin vista de
  Compose que pintar en la JVM.
- `PedidosEnCurso`: hoy la pestaña «Pedidos» de `InicioView.kt` es un estado vacío. La lista la
  construye `pedidos-3`, activo.
- Sin construir: `Cobrar`, `CobrarTransferencia`, `Ticket`, `DetallePedido`, `PorRecoger`,
  `RutaMapa`, `Parada`, `PorCobrar` y `Dinero`.

**Recuento:** 14 emparejadas, 5 como hipótesis y 11 fuera, de 30 tableros.

**Lo que no se comprobó:**
- que el tablero de `Entrar` y el de `FichaCliente` sean los que el owner dio por buenos en `ds-5`.
  Los cita su propuesta, pero sus capturas no están en `capturas/tableros/`, que tiene las nueve
  de 2.2 a 2.6;
- que `PedidoEnLaPuerta.png` sea el mismo dibujo que la maqueta HTML con la que se archivó
  `pedidos-2` (`maqueta-pedido-en-la-puerta.dc.html`).

Y ninguna de estas pantallas tiene hoy test de captura, salvo `ElegirLavanderia`
(pregunta 4 de la propuesta).

## Risks / Trade-offs

- **[Un cambio de tokens trae todas las pantallas aprobadas]** → Es correcto: las cambia todas.
  Son muchas capturas que comparar. El coste de cada par lo mide
  `el-revisor-visual-compara-con-la-maqueta`.
- **[`- Vista:` olvidada]** → La pantalla no se vigila. `capturas.sh` lo dice en el cambio que la
  crea (`sin vista`), y en los siguientes la nombra como que no se puede saber.
- **[Falsos positivos de texto]** → Un símbolo con nombre común (`Titulo`) puede traer pantallas que
  no lo usan. Sobra una comparación, que da `COMO-LA-MAQUETA`. No falta ninguna.
- **[`--rerun` con varios módulos]** → Gradle documenta `--rerun` para «una tarea concreta», y no
  dice qué pasa cuando `jvmTest` selecciona la de todos los módulos. La plantilla nombra la tarea del
  módulo que captura. Se comprueba al aplicar.
- **[Cuatro scripts del kit cambian]** → `lib-kit.sh`, `estado.sh`, `rodaja.sh` y `verifica.sh` los
  tocan también otros cambios de la serie. El que se aplique después rebasa.
