# Los informes los guarda un hook

- Tipo: transversal
- Viene de: `el-revisor-responde-de-cada-regla-del-proyecto`, archivado. Su decisión 3 dejó escrito
  el límite que este cambio cierra: «El informe lo escribe quien orquesta […]. Es un límite: quien
  orquesta puede cambiarlo».

## Why

Hoy, en un proyecto con `NORMAS`, quien orquesta copia el informe del revisor en
`.agent-kit/revisor.txt` y marca la ronda con él, así que el agente fabrica su propia prueba. Sin
`NORMAS`, el veredicto es el que teclea. Y la línea del juez la escribe a mano, con el veredicto que
diga. El owner lo midió en ValetLavanderia el 2026-12-17: el modo automático bloqueó
dos veces que el agente escribiera `revisor.txt`, con razón.

Que lo guarde un hook al terminar el sub-agente tiene una trampa, y está en la documentación de
hooks de Claude Code (leída el 2026-12-17). En modo automático un sub-agente entrega su informe con
la herramienta `SubagentHandback`, y entonces `last_assistant_message` de `SubagentStop` «holds the
subagent's closing text, if any, which is not the delivered report». En esta sesión pasó en 2 de
las 93 rondas del revisor (medido en sus trazas): `last_assistant_message` era «Now the UI tests
and others reading login.», una frase de trabajo, y el informe iba en la entrega.

## What Changes

- **El informe lo guarda un hook, por dos vías.**
  - Un `PostToolUse` sobre `SubagentHandback` aparta la entrega, si la hay.
  - Un `SubagentStop` sobre los cuatro agentes del kit (`ios-agent-kit:reviewer`, `:aceptacion`,
    `:visual` y `:auditor`) escribe el informe: la entrega apartada de ese agente si la hubo, y si
    no `last_assistant_message`.
  - Va a `.agent-kit/<agente>.txt`, en la raíz del repositorio de la sesión, con el `agent_id`, la
    hora, la vía y el sha256 del informe. Cada agente tiene un fichero, que guarda su última pasada.
- **Un `PreToolUse` impide escribirlos**, como el de la aprobación: rechaza un `Edit`, `Write`,
  `MultiEdit`, `NotebookEdit` o `Bash` que nombre uno de esos ficheros o una entrega apartada.
- **`rodaja.sh --revisada` lee `revisor.txt`** en todo proyecto. No anota ni marca:
  - si falta;
  - si su sha256 no es el de su cabecera;
  - si su `VERDICT:` no es el del argumento;
  - si otra ronda del cambio ya citó ese informe.

  Con `NORMAS` comprueba además las normas, como hoy. La ronda acaba en `· informe <huella>`.
  **BREAKING:** `--informe` desaparece y dice por qué.
- **El juez se anota con `rodaja.sh --juzgada <cambio> sí|no|pedido`.** Lee el veredicto de
  `aceptacion.txt`, con las mismas comprobaciones, y escribe `- Ronda N del juez: <VEREDICTO> ·
  comportamiento: <…> · informe <huella>`. `/kit-acepta` deja de decir que la línea la escribe
  quien orquesta.
- **`visual.txt` y `auditor.txt` se guardan, pero no se leen.** Su lectura va al siguiente (abajo).
- **Prosa y docs:**
  - `/kit-revisa` y `/kit-acepta` dicen el paso nuevo. Si al informe le faltan normas, se pide al
    mismo revisor que lo repita entero, porque el hook guarda su último mensaje y no la suma.
  - `docs/FLUJO.md`, `docs/PIEZAS.md`, `README.md` y `openspec/config.yaml` cuentan los hooks
    nuevos, cada uno con su fallo. También reescriben los límites que este cambio estrecha: el de
    `--informe`, «ni que el informe se copiara tal cual».

## Capabilities

### New Capabilities

- `informes-de-los-agentes`: el hook que guarda el informe de cada agente del kit por cualquiera de
  las dos vías, y el que impide escribirlo.

### Modified Capabilities

- `coste-del-juicio`:
  - Requisito nuevo, «La ronda del revisor se anota con su informe guardado»: en todo proyecto, sin
    `--informe`, y la línea gana `· informe <huella>`.
  - «Con normas declaradas, la ronda se anota con el informe del revisor»: comprueba las normas
    sobre el informe guardado, y ya no pide `--informe`.
- `juicio-de-aceptacion`: «Cada ronda deja escrito su veredicto en el acuerdo». La línea del juez la
  escribe el kit con el veredicto del informe guardado, cuando quien invoca dice qué pasó con el
  comportamiento.

## Fuera de alcance

- Que `capturas.sh --comparada` lea `visual.txt`: sigue tomando el veredicto del argumento. Es el
  siguiente candidato (decisión del owner, abajo).
- Leer `auditor.txt`: el auditor no da veredicto, y nada lo cuenta.
- Que el agente no escriba a mano la línea de una ronda en `tasks.md`: la marca de la rodaja exige
  el informe, la línea no. Queda declarado.
- Saber de qué cambio es un informe: el hook no lo sabe. Queda declarado.
- Un informe cuyo repositorio no es el de la sesión. Queda declarado (decisión del owner, abajo).
- Lo que el texto de una llamada no enseña: una ruta compuesta por trozos, un script escrito antes y
  ejecutado después, las herramientas de un MCP.
- Que el informe diga la verdad: se comprueba quién lo escribió, no lo que dice.

## Criterios de aceptación

- [ ] La tarea 1.1 mide lo que el diseño da por hecho, en una sesión real con un plugin de prueba,
      con su versión de Claude Code y su coste, anotado en `tasks.md`:
      - qué recibe `SubagentStop` de un agente de plugin, y si el matcher anclado lo filtra;
      - qué recibe un `PostToolUse` sobre `SubagentHandback`, y si llega antes que `SubagentStop`.
- [ ] `hooks/hooks.json` declara los tres hooks nuevos y `bash scripts/autocomprueba.sh` da «kit
      sano».
- [ ] El banco del hook pasa con bash 5 y con 3.2. Cada caso cita su fallo: la escritura bloqueada
      en ValetLavanderia, o la frase de trabajo en lugar del informe en AppStarter.
      - Guarda la entrega apartada cuando la hay, y `last_assistant_message` cuando no.
      - Una segunda pasada del mismo agente, tras reanudarlo, sustituye a la primera.
      - Ignora a un agente que no es del kit.
      - El guardián rechaza escribir el informe con `Edit`, `Write`, `NotebookEdit` y `Bash`.
      - El guardián deja pasar lo que no lo nombra, y deja pasar sin JSON.
- [ ] El banco de `rodaja.sh` pasa con bash 5 y con 3.2. No anota la ronda ni mueve la marca en
      cada uno de estos casos, y lo dice:
      - sin informe;
      - con el sha256 cambiado;
      - con otro `VERDICT:`;
      - con un informe ya citado;
      - con `--informe`.

      Un informe bueno se anota con `· informe <huella>`. `--juzgada` cumple lo mismo con el juez.
- [ ] En una sesión real con el plugin, en modo automático y sobre un repositorio de prueba,
      `/kit-revisa` marca la ronda sin que el agente escriba `revisor.txt`, y un `Write` a ese
      fichero se rechaza. Anotado en `tasks.md`, con su coste.
- [ ] `docs/PIEZAS.md`, `docs/FLUJO.md`, `README.md` y `openspec/config.yaml` cuentan los hooks
      nuevos con su fallo. Ninguna pieza ni ningún doc cita ya `--informe` de `rodaja.sh`.
- [ ] `/kit-verifica` en verde.

## Decisiones del owner

Decisión del owner (2026-12-17), contestadas en el chat antes de proponer:

1. **¿Cómo se lee el informe?** Por las dos vías: la entrega de `SubagentHandback` si la hubo, y si
   no `last_assistant_message`. Solo `SubagentStop` guardaría en modo automático una frase de
   trabajo.
2. **¿En qué proyectos lee `--revisada` el informe?** En todos. El veredicto sale del informe y el
   argumento se cruza con él. Las normas, solo con `NORMAS`.
3. **¿Y si la sesión es de otro repositorio?** Límite declarado. El hook escribe en el de la sesión,
   y `rodaja.sh` dice por qué no encuentra el informe: hay que abrir la sesión en el repositorio
   que se revisa.
4. **¿`--comparada` lee `visual.txt`?** No en este cambio: va al siguiente.

## Impact

- Cambian:
  - `hooks/hooks.json`;
  - `scripts/informes.sh`, nuevo: `--recoge` para los dos hooks que guardan y `--guarda` para el
    que lo impide;
  - `scripts/rodaja.sh`: `--revisada` y `--juzgada`;
  - `scripts/lib-kit.sh`, si la lectura del informe la comparten `rodaja.sh` y `estado.sh`;
  - `scripts/verifica-informes.sh`, nuevo, y `scripts/verifica-rodaja.sh`;
  - `commands/kit-revisa.md`, `commands/kit-acepta.md`, `agents/reviewer.md`;
  - `evals/revisor-*-en-el-viewmodel/graders/una-linea-por-norma.md`, que citan `--informe` en un
    comentario;
  - `docs/PIEZAS.md`, `docs/FLUJO.md`, `README.md`, `openspec/config.yaml`.
- Quien usa el kit: marcar una ronda ya no pide copiar nada. Y una sesión abierta en otro
  repositorio ya no puede marcar las rondas de este.
- El guardián corre antes de cada `Edit`, `Write`, `MultiEdit`, `NotebookEdit` y `Bash`, también en
  los sub-agentes. Sin `agent-kit` en la entrada sale sin arrancar python. El camino rápido del de
  la aprobación cuesta 10-16 ms por llamada (medido el 2026-12-16).
- El desarrollo del kit desde una sesión abierta en AppStarter ya no marca las rondas del kit: se
  abre la sesión en `ios-agent-kit`.
- Aprobado por el owner: 2026-12-17 · /kit-aprueba
