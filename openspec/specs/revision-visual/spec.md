# revision-visual Specification

## Purpose

Que toda pantalla con maqueta se compare con ella en cada cambio que la toque: el que la crea y
cualquiera que toque después su vista o un componente que use. Esta capacidad dice qué pares tocan
y si se compararon; el juicio sobre cada par es del agente visual.

Lo que **no** pretende: bloquear el archivado ni el commit, guardar imágenes de lo aprobado ni
entender el código. Sabe qué fichero usa a otro leyendo texto, y lo declara.

## Requirements

### Requirement: El proyecto declara dónde están las capturas y el design system

Un proyecto SHALL poder declarar en `kit.conf` `CAPTURAS`, las carpetas donde sus tests dejan las
capturas, y `COMPONENTES`, las del código de su design system. Las dos admiten varias rutas,
separadas por espacios y con comodines. Cada captura SHALL llamarse como el fichero de su maqueta.
Sin `CAPTURAS`, `capturas.sh` SHALL salir con el código de «no pude mirar» y decir por qué.

#### Scenario: Un proyecto sin capturas

- **WHEN** `kit.conf` no declara `CAPTURAS`
- **THEN** `capturas.sh` sale con 3 y dice que el proyecto no declara capturas

### Requirement: Cada pantalla con maqueta dice qué ficheros la implementan

Por cada pantalla de sus `- Maqueta:` con ruta, un cambio SHALL llevar
`- Vista: <pantalla> · <fichero>[, <fichero>…]` donde van sus rondas, con rutas desde la raíz.
`capturas.sh` SHALL nombrar las pantallas del cambio que no la llevan, y los ficheros de
`- Vista:` que no existen.

#### Scenario: Falta la vista

- **WHEN** el acuerdo lleva `- Maqueta: Pedido · con datos · docs/prd/maquetas/Pedido.png` y
  ninguna línea `- Vista: Pedido · …`
- **THEN** `capturas.sh` dice que a `Pedido` le falta su `- Vista:`

### Requirement: Una pantalla aprobada es la de un cambio archivado

Una pantalla con estado SHALL contar como aprobada si una línea `- Maqueta:` con ruta la cita en el
`proposal.md` de un cambio archivado, y ese cambio lleva su `- Vista:`. Si varios archivados la
citan, SHALL valer el último, por el orden de sus directorios. Una aprobada sin `- Vista:` SHALL
nombrarse como que no se puede saber si se toca.

#### Scenario: Dos archivados citan la misma pantalla

- **WHEN** `2026-12-01-clientes` y `2026-12-07-ds-5` citan `Clientes · con datos` con maquetas
  distintas
- **THEN** la maqueta aprobada de `Clientes · con datos` es la de `2026-12-07-ds-5`

### Requirement: Un cambio toca una pantalla aprobada por su vista o por lo que usa

Un cambio SHALL tocar una pantalla aprobada si entrega un fichero de su `- Vista:` o uno de
`COMPONENTES` que la vista usa: el que define, fuera de `private`, un símbolo que la vista nombra, y
los de `COMPONENTES` que nombran a esos, hasta que no salgan más. Un fichero fuera de eso SHALL NOT
tocarla.

**Límite declarado.** Es texto: cuentan un símbolo en un comentario y un nombre repetido, y no se
siguen otros ficheros de la feature.

#### Scenario: El cambio toca la vista

- **WHEN** un cambio entrega `ClientesView.kt`, el fichero de `- Vista:` de `Clientes`, aprobada
  en un archivado, y su acuerdo no cita `Clientes`
- **THEN** `capturas.sh` lista los pares de `Clientes`, diciendo que los trae `ClientesView.kt`

#### Scenario: El cambio toca un componente que la vista nombra

- **WHEN** la vista de `ClienteNuevo` nombra `CabeceraDePantalla`, definida en `Cabecera.kt`,
  dentro de `COMPONENTES`, y el cambio entrega `Cabecera.kt`
- **THEN** `capturas.sh` lista los pares de `ClienteNuevo`, diciendo que los trae `Cabecera.kt`

#### Scenario: El componente llega por otro

- **WHEN** la vista nombra `BottomActionBar`, definida en `Tarjetas.kt`, que nombra `ColorTokens`,
  definida en `Tokens.kt`, y el cambio entrega `Tokens.kt`
- **THEN** `capturas.sh` lista los pares de esa pantalla

Decisión del owner (2026-12-16): este escenario fija cómo se lee «los de `COMPONENTES` que nombran a
esos» en el requisito: se siguen los ficheros que definen un símbolo que nombran los ya añadidos, de
`Tarjetas.kt` a `Tokens.kt`.

#### Scenario: Un fichero que la vista no usa

- **WHEN** el cambio entrega `NuevoPedidoLogic.kt`, que no está en `COMPONENTES` ni en ninguna
  `- Vista:`
- **THEN** `capturas.sh` no lista ninguna pantalla aprobada

### Requirement: Cada par se empareja con una captura de esta verificación

`capturas.sh <cambio>` SHALL listar los pares del cambio, los suyos y los de las aprobadas que toca.
De cada uno SHALL decir `par` con las dos rutas, `sin captura`, `vieja` si es anterior al
`empezado:` de la firma, o `ambigua` si hay más de una con ese nombre. Un «no aplica» SHALL NOT
pedir captura. Sin `--comparada`, SHALL NOT escribir nada.

#### Scenario: Un par

- **WHEN** en `CAPTURAS` hay un único `Pedido.png`, posterior al `empezado:` de la firma
- **THEN** `capturas.sh` da `par` para `Pedido · con datos`, con la maqueta y la captura

#### Scenario: Una captura que no hizo esta verificación

- **WHEN** el único `Pedido.png` es anterior al `empezado:` de la firma
- **THEN** `capturas.sh` lo da como `vieja`

#### Scenario: Sin captura o con dos

- **WHEN** ninguna carpeta de `CAPTURAS` tiene `Pedido.png`, o la tienen dos
- **THEN** `capturas.sh` da `sin captura`, o `ambigua` con las dos rutas

#### Scenario: Un estado que no aplica

- **WHEN** el acuerdo lleva `- Maqueta: Pedido · error · no aplica: no carga nada de la red`
- **THEN** `capturas.sh` no pide captura para ese estado

#### Scenario: Solo lee

- **WHEN** se ejecuta `capturas.sh <cambio>`
- **THEN** `git status --porcelain` es el mismo antes y después

### Requirement: Sin firma válida no hay pares

`capturas.sh` SHALL exigir una firma válida del árbol. Sin ella SHALL NOT dar pares y SHALL salir
con 1. Si no puede comprobarla, porque no hay git, SHALL salir con 3, el código de «no pude
mirar».

#### Scenario: Se edita después de verificar

- **WHEN** un fichero de código cambia después de la última verificación
- **THEN** `capturas.sh` no da pares, sale con 1 y dice que hay que verificar antes de comparar

### Requirement: La comparación se anota contra el diff que miró

`capturas.sh --comparada <cambio> <VEREDICTO>` SHALL exigir `BLOQUEA`, `AVISA` o
`COMO-LA-MAQUETA`, y una firma válida. Con las dos SHALL anotar
`- Ronda N del visual: <VEREDICTO> · diff <huella>` donde van las rondas, con la huella del diff de
la firma. Sin una de las dos SHALL NOT escribir nada.

#### Scenario: Una ronda anotada

- **WHEN** se ejecuta `capturas.sh --comparada <cambio> AVISA` con la firma válida
- **THEN** el acuerdo gana `- Ronda 1 del visual: AVISA · diff <huella de la firma>`

#### Scenario: Sin firma

- **WHEN** se ejecuta `--comparada` con el árbol editado después de verificar
- **THEN** sale con 1 y el acuerdo no cambia

### Requirement: El kit avisa de lo que no se comparó

Un cambio con pares SHALL contar como comparado si su última ronda del visual no es `BLOQUEA` y es
del diff de la firma vigente. Si no, lo que falta SHALL decirse con una línea calculada en un solo
sitio, `- Sin comparar al cerrar: <pantalla · estado>, …`. `estado.sh` SHALL enseñarla bajo el
cambio, `capturas.sh --sin-comparar` SHALL imprimirla sin escribir y `rodaja.sh --cierra` SHALL
escribirla en el acuerdo. Ninguno SHALL bloquear.

#### Scenario: Una pantalla aprobada sin comparar

- **WHEN** un cambio activo toca `ClienteNuevo`, aprobada, y no tiene ronda del visual
- **THEN** `estado.sh` enseña `- Sin comparar al cerrar: ClienteNuevo · con datos` bajo ese cambio

#### Scenario: Una ronda sobre otro diff

- **WHEN** la última ronda del visual es `COMO-LA-MAQUETA` con un diff que no es el de la firma
  vigente
- **THEN** `estado.sh` enseña la línea con las pantallas de esa ronda, no «comparado»

#### Scenario: Antes del cierre y en el cierre, la misma línea

- **WHEN** se ejecuta `capturas.sh --sin-comparar` sobre ese cambio y, sin tocar nada,
  `rodaja.sh --cierra`
- **THEN** la línea que imprime la primera es la que la segunda escribe en el acuerdo
- **AND** la primera no cambia ningún fichero

#### Scenario: Comparado

- **WHEN** la última ronda del visual es `AVISA`, sobre el diff de la firma vigente
- **THEN** `capturas.sh --sin-comparar` no imprime nada y `--cierra` no escribe la línea

### Requirement: Las líneas del visual no mueven la huella del acuerdo

`- Vista:`, `- Ronda N del visual:` y `- Sin comparar al cerrar:` SHALL quedar fuera de la huella
del acuerdo, como las líneas de ronda del revisor. Ninguna SHALL contar como ronda del revisor ni
en la medida del juez.

#### Scenario: Una ronda y una vista en un cambio sin lista de tareas

- **WHEN** un cambio sin `tasks.md` gana en su `proposal.md` una `- Vista:` y una ronda del visual
- **THEN** la huella del acuerdo y el número de rondas del revisor son los de antes
