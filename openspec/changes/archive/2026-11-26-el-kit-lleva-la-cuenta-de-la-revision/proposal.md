# El kit lleva la cuenta de la revisión

## Why

Tres huecos vistos el 2026-11-26 usando el kit 2.4.1 en AppStarter y spm-pro, los tres en el
juicio:

1. **La rodaja arrastra lo que se archivó.** Con la propuesta del cambio aún sin commitear,
   `rodaja.sh` empieza en la marca anterior —a propósito: lo commiteado desde ahí no lo ha
   visto nadie— y solo excluye `openspec/changes/`. El archivado del cambio anterior mete su
   spec en `openspec/specs/`, y el revisor del cambio siguiente recibió 54 líneas de una spec
   ya commiteada que no eran de su rodaja. Es planificación, igual que `openspec/changes/`, y
   la firma ya la deja fuera.
2. **Las rondas del revisor las cuenta el agente, de memoria.** El presupuesto se dice en el
   chat y se cuenta a ojo. El juez tiene su línea en `tasks.md` y su tope la lee; el revisor no
   tiene nada, y el «para y decide el owner» al agotarse depende de que el agente se acuerde.
3. **El juez se salta sin datos.** `/kit-acepta` da su criterio —más de unos cinco ficheros,
   alcance que se movió al implementar—, pero nadie lo mide. En spm-pro se archivó un cambio de
   11 ficheros cuyo acuerdo se amplió a mitad de la revisión sin pasar el juez, y la decisión
   se tomó leyendo, no midiendo.

**Esto revierte tres decisiones escritas**, y por eso va en un cambio propio y no de paso:
`coste-del-juicio` dice que no hay contador de rondas y que el kit NO SHALL contarlas;
`juicio-de-aceptacion` dice que las pasadas del revisor no tienen que anotarse; y
`docs/FLUJO.md` y `/kit-revisa` dicen «las rondas no las cuenta el kit». Se escribieron
cuando contar a mano parecía bastar. En uso real no basta: lo que no se anota no lo lee nadie.

## What Changes

- **La rodaja deja fuera `openspec/` entero**, trackeado o nuevo, no solo `openspec/changes/`:
  la misma frontera que la firma. `--entregado` no cambia.
- **`rodaja.sh --revisada` exige el veredicto** (`GREEN`, `AMBER` o `RED`) y deja la ronda
  escrita en el acuerdo del cambio, en una línea con el mismo formato que la del juez. Con
  `RED` anota la ronda y **no mueve la marca**: lo que hoy dice la prosa de `/kit-revisa`, lo
  hace el script.
- **Se marca en cuanto llega el veredicto, antes de arreglar** *(añadido al implementar, el
  2026-11-26)*. Si no, la ronda cuyo arreglo cambia el comportamiento —que antes no se marcaba—
  quedaría sin contar. El arreglo entra en la rodaja siguiente, que se pasa antes de archivar
  si cambió lo que hace el código.
- **El presupuesto se declara en el acuerdo**, en una línea que el kit lee, y al anotar la
  ronda que lo agota `rodaja.sh` lo dice y pide que decida el owner.
- **`/kit-estado` dice, por cada cambio activo**, las rondas del revisor contra su
  presupuesto, las del juez y su último veredicto, y si **el juez está indicado** según el
  criterio de `/kit-acepta`, medido: cuántos ficheros fuera de `openspec/` toca el cambio, y
  si el acuerdo cambió después de la primera revisión.
- **«El principio del cambio» pasa a `lib-kit.sh`**, porque ahora lo usan la rodaja y la
  medida del juez, y tiene que calcularse de una sola manera.
- `docs/FLUJO.md`, `docs/PIEZAS.md`, `/kit-revisa`, `/kit-acepta` y `/kit-estado` cambian con
  el comportamiento.
- **La regla de proceso del propio kit sobre el juez cambia** (`openspec/config.yaml`). Hoy dice
  que el juez no se invoca aquí porque «no hay compilador ni tests, solo prosa». Para los
  scripts eso ya no es cierto: tienen bancos. La regla nueva: un cambio que toca scripts con
  banco pasa **una ronda** de juez, ceñida a los criterios con evidencia ejecutable (casos de
  banco, salida de comandos); uno que solo toca prosa sigue sin juez. Decisión del owner, el
  2026-11-26. Este cambio es el primero que la sigue.

## Capabilities

### New Capabilities

Ninguna.

### Modified Capabilities

- `coste-del-juicio`: la rodaja excluye `openspec/` entero; el kit cuenta las rondas del
  revisor contra un presupuesto declarado y dice cuándo se agota; dice cuándo está indicado el
  juez. Su `## Purpose` deja de decir que no hay contador de rondas.
- `juicio-de-aceptacion`: las pasadas del revisor sí se anotan, y las anota el kit al marcar.
- `estado-del-kit`: cada cambio activo trae sus rondas y si el juez está indicado.

## Fuera de alcance

- **Contar tokens o coste.** Solo rondas.
- **Que el kit decida.** Dice «presupuesto agotado» y «juez indicado»; parar, pagar otra
  ronda o invocar al juez sigue siendo del owner y de quien orquesta.
- **Un hook en el archivado** que impida archivar sin juez o con el presupuesto agotado:
  `hooks/hooks.json` exige que un hook nuevo traiga escrito el fallo que lo motiva, y este
  cambio no lo trae.
- **Medir «quien orquesta no es quien acordó»**, el tercer criterio del juez: nada en el
  repositorio lo dice. Queda como límite declarado.
- **Saber si un arreglo cambió el comportamiento.** Sigue sabiéndolo quien arregló: el kit
  cuenta rondas, no juzga arreglos.
- **El banco de `estado.sh`.** Sigue sin tenerlo; lo que decide sus líneas nuevas vive en
  `lib-kit.sh` y se prueba en el banco de la rodaja.

## Criterios de aceptación

- [ ] Con la propuesta sin commitear y una marca anterior a un commit que añade
      `openspec/specs/<x>/spec.md`, la rodaja NOT SHALL contener esa spec, y SHALL seguir
      conteniendo el código commiteado desde la marca. Fijado por un caso de banco que sale
      rojo contra 2.4.1.
- [ ] `rodaja.sh --revisada <cambio>` sin veredicto SHALL salir con error, sin mover la marca
      ni escribir nada, y diciendo cómo invocarlo. Fijado por un caso de banco.
- [ ] `rodaja.sh --revisada <cambio> AMBER` dos veces SHALL dejar en el `tasks.md` del cambio
      las líneas de la ronda 1 y la ronda 2 con su veredicto. Fijado por un caso de banco.
- [ ] `rodaja.sh --revisada <cambio> RED` SHALL anotar la ronda y NOT SHALL mover la marca.
      Fijado por un caso de banco.
- [ ] Con un presupuesto de 1 declarado, anotar la ronda 1 SHALL imprimir que el presupuesto
      está agotado. Fijado por un caso de banco.
- [ ] Un cambio que toca seis ficheros fuera de `openspec/` SHALL salir como «juez indicado»;
      uno que toca dos y cuyo acuerdo no cambió desde la primera revisión, NOT SHALL. Uno que
      toca dos y cuyo acuerdo cambió después de la primera revisión, SHALL. Fijado por casos
      de banco sobre la función de `lib-kit.sh`.
- [ ] `--entregado` SHALL dar la misma salida que en 2.4.1: los casos existentes del banco
      pasan sin tocar sus aserciones.
- [ ] `/kit-estado` sigue sin escribir nada: `git status --porcelain` no cambia al invocarlo.
- [ ] `docs/FLUJO.md`, `docs/PIEZAS.md` y los comandos `/kit-revisa`, `/kit-acepta` y
      `/kit-estado` describen el comportamiento nuevo, y ningún fichero del kit sigue diciendo
      que las rondas no las cuenta el kit (`grep -rn "no las cuenta el kit"` vacío fuera del
      archivo).
- [ ] `openspec/config.yaml` dice la regla nueva del juez, y este cambio pasa su ronda de juez
      antes de archivarse, con la línea de la ronda en `tasks.md`.
- [ ] `/kit-verifica` del propio kit en verde.

## Impact

- **Scripts**: `rodaja.sh`, `estado.sh`, `lib-kit.sh`, y su banco `verifica-rodaja.sh`.
- **Comandos y docs**: `commands/kit-revisa.md`, `commands/kit-acepta.md`,
  `commands/kit-estado.md`, `docs/FLUJO.md`, `docs/PIEZAS.md`, `agents/reviewer.md`.
- **Proceso del repositorio**: `openspec/config.yaml`, la regla del juez.
- **Quien usa el kit**: `--revisada` cambia de firma. Lo invoca `/kit-revisa`, que cambia en
  la misma versión; quien lo llame a mano sin veredicto recibe un error que le dice cómo
  hacerlo. Sale como **2.5.0** (MINOR): añade comportamiento, y el único llamador que rompe es
  el propio comando del kit, que viaja con él.
- **Acuerdos existentes**: un `tasks.md` sin líneas de ronda ni presupuesto se lee como
  «ninguna ronda todavía» y «sin presupuesto declarado». Nada que migrar.
