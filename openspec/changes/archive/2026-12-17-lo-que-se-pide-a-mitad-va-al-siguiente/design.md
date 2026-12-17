## Context

Hoy, lo que el owner pide a mitad de un cambio tiene una sola salida escrita: la fila «el alcance
creció a mitad» de `docs/FLUJO.md`, «más la enmienda por escrito», que lo mete en el cambio. En
`/kit-ciclo`, «aplicar exige cambiar el alcance del acuerdo» aparca el cambio entero. Una falla de
la prueba en el teléfono ya tiene otra salida: `/kit-telefono` abre un cambio ligado del mismo PRD,
con `- Sale de la prueba:`, y la tarea del owner acaba en `→ <ese cambio>`; `lib-kit.sh` mira que
ese cambio exista, activo o archivado (`_estado_owner`).

Esta propuesta da esa misma salida a una petición: un cambio propio, ligado, que espera aprobación.

## Goals / Non-Goals

**Goals:** que la petición no amplíe el cambio en curso por defecto; que no se pierda al archivar;
que el owner pueda meterla igualmente, por escrito.

**Non-Goals:** clasificar mecánicamente fallo contra alcance; bloquear ediciones; tocar las fallas
de la prueba en el teléfono.

## Decisions

- **D1 · La línea va al final de `tasks.md`**, o del `proposal.md` si no lleva lista, como las
  rondas y las vistas. Formato:
  `- Para el siguiente: AAAA-MM-DD · <lo que pidió, con sus palabras>`, y al proponerlo,
  ` → <cambio>` al final. Una línea por petición. Alternativa descartada:
  `openspec/pendientes-del-owner.md`, que es lo que espera del owner, no del agente.
- **D2 · Qué es un fallo.** Lo que el acuerdo del cambio ya pedía y no hace, o lo que el cambio
  rompió. Lo decide quien aplica, por esa prueba; en la duda pregunta al owner con las dos salidas.
  El kit no lo comprueba: lee texto.
- **D3 · Forzarlo es la enmienda de siempre.** El owner lo nombra para este cambio; entra con la
  enmienda por escrito y `- Decisión del owner (AAAA-MM-DD): …`. Cambia el acuerdo, así que mueve su
  huella y `/kit-estado` indica el juez por «alcance que se movió», como hoy. No hace falta nada
  nuevo.
- **D4 · Se propone antes de cerrar, y `--cierra` lo exige.** Cada línea sin flecha se propone con
  `- Pedido a mitad de: <cambio> · <fecha>` y la `- PRD:` del de origen, y espera aprobación. Se
  comprueba en `rodaja.sh --cierra` porque es el paso que todo cambio da antes de archivar (FLUJO,
  «Archivar») y porque, archivado, nada vuelve a leer sus líneas. Sale con error sin escribir, como
  ya hace cuando hay ficheros nuevos sin stagear. La existencia del cambio apuntado se mira con la
  misma comprobación que las fallas del teléfono, sacada a una función de `lib-kit.sh` que usan las
  dos: no se escribe dos veces.
- **D5 · Fuera de la huella.** `RE_PARA_SIGUIENTE` se suma a las líneas que `huella_acuerdo` ya
  aparta, como `RE_VISTA`. En `tasks.md` no haría falta —la huella no lo lee—, pero en un cambio sin
  lista va al `proposal.md`.
- **D6 · `/kit-estado`**, en la línea de cada cambio activo con alguna sin flecha:
  `para el siguiente: N sin proponer`. Sin ninguna, nada.
- **D7 · La regla inyectada** gana una línea, debajo de «Fuera de alcance es fuera de alcance»: la
  petición llega en mitad de la sesión, donde ningún comando está cargado. Cuesta esa línea en cada
  turno.
- **D8 · En `/kit-ciclo`**, la bitácora lleva `- siguiente: <cambio>, …`. La propuesta nueva espera
  aprobación, así que tras archivar el actual `ciclo.sh` da `espera-aprobación`: la serie para ahí
  hasta que el owner decida, que es lo que se busca.
  Nota (2026-12-17, ronda 1 del revisor): solo si no queda otro trabajo. Antes, `ciclo.sh` da lo
  que haya —una auditoría, un PRD por proponer u otro cambio aprobado—; el nuevo espera igual, y
  nada de este cambio depende de que la serie pare.

## Risks / Trade-offs

- **El agente puede llamar fallo a una petición, o al revés.** Nada lo comprueba. Mitigación: la
  pregunta en la duda, y el juez, que compara lo entregado con el acuerdo.
- **Cada petición cuesta una propuesta**, y al menos una ronda en su cambio. Lo mide `proposal.md`:
  el ahorro neto es pequeño y depende de que el owner no lo fuerce.
- **Una línea escrita de otra forma** no la ve nadie: ni `--cierra` ni `/kit-estado`. Mismo límite
  que las tareas del owner.
