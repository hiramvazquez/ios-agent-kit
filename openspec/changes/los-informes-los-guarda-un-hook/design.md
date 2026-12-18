## Context

El porqué está en `proposal.md`. Aquí, lo que dice la documentación de Claude Code y lo que se midió
(leído el 2026-12-17 en `code.claude.com/docs/en/hooks`, `/sub-agents` y `/plugins-reference`):

1. **`SubagentStop`** recibe, además de los campos comunes (`session_id`, `cwd`…), `agent_id`,
   `agent_type`, `agent_transcript_path`, `stop_hook_active` y `last_assistant_message`. Este último
   es «the text content of the subagent's final response».
2. **El matcher de `SubagentStop`** es el tipo de agente. Un agente de plugin se llama por su nombre
   con el del plugin delante, `ios-agent-kit:reviewer`. Con `:` el matcher es una expresión regular
   sin anclar, y la documentación pide anclarla: `^my-plugin:reviewer$`. Las trazas de esta sesión
   lo confirman: `agentType: "ios-agent-kit:aceptacion"`.
3. **`SubagentHandback`.** Desde la 2.1.271, en modo automático, un sub-agente puede entregar su
   informe con esta herramienta. Entonces `last_assistant_message` no es el informe, y el informe es
   el `tool_input.message` que recibe un `PreToolUse` o un `PostToolUse` sobre `SubagentHandback`.
   La documentación no dice cuándo la usa un sub-agente, ni si esa entrada trae `agent_type`. Solo
   da la regla general: las herramientas de un sub-agente llegan con `agent_id` y `agent_type`.
4. **Medido en las trazas de esta sesión** (Claude Code 2.1.352). De 93 pasadas del revisor, 2
   entregaron con `SubagentHandback`, las dos en segundo plano. En las dos, el último texto era una
   frase de trabajo («Now the UI tests and others reading login.», «Probe artifact (constant
   folding); let me make the interval…»). En las demás, el último texto era el informe.
5. **El `cwd` del hook** es el directorio donde se abrió la sesión: cada `Bash` vuelve a él.
6. **Un hook `PreToolUse` en un sub-agente** recibe `agent_id` y `agent_type`, y su rechazo lo ve el
   sub-agente (medido el 2026-12-16 en `un-hook-guarda-la-aprobacion`, tarea 1.1).
7. **`.agent-kit/` no entra en la firma** (`huella_diff`, `lib-kit.sh`) ni en lo entregado
   (`ficheros_entregados`), y `/kit-init` lo pone en `.gitignore`. Escribir ahí no invalida nada.

## Goals / Non-Goals

**Goals:**
- Que el informe que marca una ronda, del revisor o del juez, sea el que entregó el agente, venga
  por la vía que venga.
- Que quien orquesta no tenga que copiar nada, y que no pueda escribir esos ficheros con las
  herramientas que el hook ve.

**Non-Goals:**
- Que un orquestador decidido no pueda falsificarlo: el guardián lee texto, como el de la
  aprobación.
- Atar el informe a un cambio o a un repositorio distinto del de la sesión.
- Leer `visual.txt` y `auditor.txt`.

## Decisions

### D1. Dos vías, y la entrega se aparta hasta que acaba la pasada

- El `PostToolUse` sobre `SubagentHandback` guarda el `tool_input.message` en
  `.agent-kit/.entrega-<agent_id>`.
- El `SubagentStop` del agente compone el informe: la entrega apartada de su `agent_id` si existe, y
  si no `last_assistant_message`. Luego borra la apartada.

Así cada pasada acaba en un solo sitio, `SubagentStop`. Un agente reanudado con `SendMessage` da
otra pasada con el mismo `agent_id` y su propio `SubagentStop`, y la entrega de la primera ya no
está.

*Alternativas:*
- **Solo `SubagentStop`**, como estaba escrito: en modo automático guarda la frase de trabajo (punto
  4 del contexto).
- **`PostToolUse` escribe el fichero final y `SubagentStop` solo lo hace si no lo hay**: no
  distingue una entrega de esta pasada de la de una pasada anterior del mismo agente.
- **`PreToolUse` sobre `SubagentHandback`**: corre antes de la entrega, y otro hook la puede negar.
  `PostToolUse` guarda lo que se entregó.

### D2. Quién es del kit: el matcher y, en la entrega, el script

- `SubagentStop` lleva el matcher `^ios-agent-kit:(reviewer|aceptacion|visual|auditor)$`.
- El `PostToolUse` lleva el matcher `SubagentHandback`, y el script descarta lo que no traiga uno de
  esos cuatro `agent_type`.

Si la tarea 1.1 mide que esa entrada no trae `agent_type`, el `PostToolUse` aparta todas las
entregas. Entonces `SubagentStop` pasa a cubrir todos los agentes: borra la apartada de cualquiera y
solo escribe la de los cuatro. Si `PostToolUse` no llega en una entrega, el diseño vuelve al owner
antes de escribir nada.

*Límite:* el nombre del plugin va fijo. Un plugin renombrado no guarda informes, y `rodaja.sh` dice
que falta.

### D3. El fichero

`.agent-kit/revisor.txt`, `aceptacion.txt`, `visual.txt` y `auditor.txt`: un nombre por agente, y
el del revisor sigue siendo el de hoy. Cabecera, una línea en blanco y el informe tal cual:

```
agente: ios-agent-kit:reviewer
agent_id: a20c96e06ea9bbd1a
hora: 2026-12-17T18:05:12-06:00
via: SubagentHandback
sha256: 3fa9c1d2…
```

- El sha256 es del informe. Sirve para dos cosas: citar en la ronda qué informe la respaldó, y ver
  que el cuerpo no se tocó sin rehacer la cabecera. No prueba quién escribió el fichero: el que
  falsifica el cuerpo puede rehacer la cabecera.
- El informe se escribe en un temporal del mismo directorio y luego se renombra. Así `rodaja.sh` no
  lee nunca un fichero a medias.
- Una pasada sin informe borra el fichero (spec «Cada fichero guarda la última pasada…»).

### D4. Dónde: la raíz git del `cwd` del hook

Decisión del owner, número 3. Fuera de un repositorio no se escribe. `rodaja.sh` busca en su propio
repositorio. Si no encuentra el informe, dice que lo guarda el hook en el repositorio donde se abrió
la sesión.

*Alternativa descartada:* sacar la ruta del cambio del prompt del sub-agente. Depende de cómo se
redacte el encargo.

### D5. `--revisada` lee el informe siempre, y `--informe` desaparece

Decisión del owner, número 2.

- Comprueba en este orden: que existe, el sha256, el `VERDICT:` contra el argumento, y que la huella
  no esté ya en otra ronda del revisor de ese cambio. Con `NORMAS`, además, las normas de hoy
  (`comprueba_informe`).
- La línea acaba en `· informe <8 primeros del sha256>`, detrás de `· normas:` si lo hay. Los que la
  leen, `rondas_cambio` y `REV_HUELLA1`, solo miran el principio y `· acuerdo`, así que no cambian.
- Dejar `--informe` con otro fichero reabriría el agujero. Por eso se rechaza, con un motivo que
  dice de dónde sale ahora el informe.

### D6. `--juzgada` en `rodaja.sh`

`rodaja.sh --juzgada <cambio> sí|no|pedido` lee `aceptacion.txt` con las mismas comprobaciones que
D5. Su `VERDICT:` tiene que ser `ACEPTADO`, `DEVUELTO` o `ACUERDO-ROTO`. Escribe la línea con
`anota` y `fichero_rondas`, como `--revisada`. `pedido` escribe «se pidió y no se hizo».

No se pasa veredicto por argumento: el que importa es el del informe. Va en `rodaja.sh` porque ya
sirve al juez (`--entregado`) y ya escribe rondas.

*Alternativa descartada:* que quien orquesta siga escribiendo la línea y algo la compare después.
Nadie lee esa línea en el momento de escribirla.

### D7. El guardián: `informes.sh --guarda`, en su propia entrada de `PreToolUse`

- **Matcher:** `Edit|Write|MultiEdit|NotebookEdit|Bash`.
- **Camino rápido:** sin `agent-kit` en la entrada, sale con 0 sin arrancar python.
- **Rechaza:**
  - un `file_path` o `notebook_path` cuyo nombre sea uno de los cuatro informes o una
    `.entrega-*` dentro de un `.agent-kit/`;
  - un `Bash` cuyo texto nombre `.agent-kit/` seguido de uno de esos nombres.
- **Si no puede leer la entrada**, deja pasar, como el de la aprobación.

Va aparte del de la aprobación porque cada norma vive en un sitio. Cuesta otro arranque de bash por
llamada. La tarea 1.1 lo mide.

*Alternativa:* meterlo en `aprueba.sh --guarda`. Ahorra un arranque, pero mezcla dos normas en un
script que se llama como una.

### D8. `/kit-revisa` cuando faltan normas

Hoy dice «pide al mismo revisor lo que falta, y marca con su informe entero». Con el hook, el
fichero es el último mensaje de la pasada reanudada. Por eso se le pide al revisor que repita el
informe entero, no solo lo que faltaba.

## Risks / Trade-offs

- [`SubagentStop` no llega (versión vieja, el hook falla, no hay python)] → No hay informe y la
  ronda no se marca: falla cerrado. `rodaja.sh` dice qué falta y dónde debería estar.
- [El matcher anclado no casa con el `agent_type` real] → Lo mide la tarea 1.1. El banco usa el
  `agent_type` medido.
- [El guardián rechaza un `Bash` legítimo que nombra el informe (un `cat`)] → El motivo dice que se
  lea con `Read`. Queda en los límites de `PIEZAS.md`.
- [Dos rondas del revisor a la vez sobre cambios distintos] → La segunda en acabar pisa a la
  primera. La primera ronda se marca con el informe de la segunda, si el veredicto coincide.
  Declarado: el informe no dice de qué cambio es.
- [El desarrollo del kit desde una sesión de AppStarter] → Ya no marca rondas del kit. Se abre la
  sesión en `ios-agent-kit`.

## Migration Plan

- Ningún proyecto tiene que hacer nada. Al actualizar el plugin llegan los hooks, y la primera
  pasada del revisor deja `revisor.txt`.
- Un cambio a medias con rondas anotadas sigue igual: sus líneas viejas no llevan `· informe`, y la
  ronda siguiente sí lo lleva.
- Si hubiera que volver atrás, se vuelve a la versión anterior del plugin. El `revisor.txt` que deja
  el hook sirve también como `--informe` de la versión anterior.
