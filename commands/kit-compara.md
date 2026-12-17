---
description: Compara con su maqueta cada pantalla que toca el cambio —las que crea y las ya aprobadas que toca— con el revisor visual. Va entre /kit-verifica y /kit-revisa.
---

Lanza el sub-agente `visual` sobre los pares del cambio: cada pantalla con maqueta que crea, y cada
**pantalla aprobada** que toca por su vista o por un componente que esa vista usa, **aunque su
acuerdo no la cite**. Corre en todo cambio con pares, no solo en el que crea la pantalla: un cambio
de `Cabecera.kt` trae «Cliente nuevo», y es justo el que nadie compararía.

## Cuándo

Después de `/kit-verifica`: `capturas.sh` necesita su firma, y solo vale una captura de esa
verificación. Y antes de `/kit-revisa`: arreglar la pantalla cambia el diff que se revisa. Y otra
vez después de revisar, si lo que arregló el revisor la deja sin comparar: «Después de revisar».

## Primero, los pares

```bash
bash "${CLAUDE_PLUGIN_ROOT}/scripts/capturas.sh" openspec/changes/<nombre>
```

- **Sale con 3** porque el proyecto no declara `CAPTURAS`: no hay nada que comparar. Dilo y para,
  sin lanzar al agente. Un proyecto Swift no las declara. Si sale con 3 por otra cosa, di su mensaje
  y para: sin git no hay pares que dar, y con «no entiendo el empezado», `/kit-verifica` y vuelve.
- **Sale con 1**: no hay firma válida para este árbol. `/kit-verifica` y vuelve.
- **«nada que comparar»**: el cambio no cita maquetas ni toca ninguna pantalla aprobada. Dilo y
  para, sin agente.
- **`sin vista` o `vista rota` de una pantalla del cambio**: escribe antes su
  `- Vista: <pantalla> · <fichero>[, <fichero>…]` donde van las rondas, con los ficheros que la
  implementan, y vuelve a correr `capturas.sh`. Está en `openspec/`: no hay que verificar otra vez.
- **Con algún par**, lanza al agente.

## La ronda

Lanza el sub-agente `visual` con la ruta del cambio y la salida de `capturas.sh`, tal cual. Cuando
devuelva, **anota su veredicto antes de arreglar nada**, con el de su línea `VISUAL:`:

```bash
bash "${CLAUDE_PLUGIN_ROOT}/scripts/capturas.sh" --comparada openspec/changes/<nombre> BLOQUEA|AVISA|COMO-LA-MAQUETA
```

Eso escribe `- Ronda N del visual: <VEREDICTO> · diff <huella>` donde van las rondas, atada al diff
de la firma: no la escribas tú. No cuenta contra el presupuesto del revisor ni en la medida del juez.
Si el agente vuelve sin línea `VISUAL:`, no hay veredicto que anotar: di por qué y para.

## Con cada veredicto

- **COMO-LA-MAQUETA**: sigue con `/kit-revisa`.
- **AVISA**: enseña al owner los avisos, tal cual, y sigue. Un color o un espacio no paran el
  trabajo; si alguno se arregla, lo decide él. En `/kit-ciclo`, donde nadie mira el chat, van
  además en su bitácora.
- **BLOQUEA**: por cada bloqueo, se arregla la pantalla, o el owner acepta la diferencia con una
  línea en el `proposal.md`:

  ```markdown
  - Diferencia aceptada: <pantalla> · <estado> · <qué>
  ```

  No la escribas tú, salvo que el owner te lo pida nombrando el cambio. Va en el acuerdo de este
  cambio, también si la pantalla es una aprobada que toca de paso, y vale solo para él: si la
  diferencia ha de durar, lo que toca es redibujar la maqueta. Aceptarla cambia lo acordado y mueve
  la huella del acuerdo, y la medida del juez no lo ve si se acepta antes de la primera ronda del
  revisor, con cuya huella compara. Por eso, con una diferencia aceptada, `/kit-acepta` antes de
  archivar.

  Después, `/kit-verifica` otra vez —la ronda va atada al diff, y la captura tiene que ser de la
  verificación nueva— y `/kit-compara` otra vez.

**Dos BLOQUEA seguidos como mucho**: una ronda, y otra tras arreglar. Si la segunda sigue en
BLOQUEA, para y decide el owner; en `/kit-ciclo`, eso aparca el cambio, con
`- Aparcado: BLOQUEA del revisor visual`. Cuentan los BLOQUEA seguidos, no el número de la ronda:
una vuelta a comparar tras un COMO-LA-MAQUETA o un AVISA empieza de cero.

## Después de revisar

La ronda vale para el diff que comparó, y lo que arregla el revisor lo cambia. Tras la última ronda
del revisor, antes del juez y de cerrar:

```bash
bash "${CLAUDE_PLUGIN_ROOT}/scripts/capturas.sh" --sin-comparar openspec/changes/<nombre>
```

Si nombra pares, `/kit-compara` otra vez, se haya verificado o no: si hace falta, `capturas.sh` sale
con 1 y vuelves a verificar. No repitas un BLOQUEA que el owner ya decidió dejar. Si arreglar la
pantalla cambia lo que hace el código, ese arreglo pasa por `/kit-revisa`, como dice él.

Y otra vez, igual, justo antes de `rodaja.sh --cierra`, por si algo cambió fuera de `openspec/`
después del juez —un arreglo de un test tras un DEVUELTO, por ejemplo—.

## Lo que no hace

- Decidir qué pares hay: lo dice `capturas.sh`.
- Guardar lo aprobado o comparar píxeles: la referencia es siempre la maqueta. La regresión entre
  versiones es un `paso` del proyecto, como Roborazzi.
- Bloquear el commit o el archivado. Lo que queda sin comparar lo dicen `/kit-estado`, el juez y
  `rodaja.sh --cierra`, con la línea `- Sin comparar al cerrar:`.
