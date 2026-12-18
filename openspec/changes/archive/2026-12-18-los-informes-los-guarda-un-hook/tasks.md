# Tasks

## 1. Medir lo que el diseño da por hecho

- [x] 1.1 Montar en el scratchpad un plugin de prueba con un agente propio y tres hooks que guarden
      su entrada en un fichero: `SubagentStop` con el matcher anclado de D2, `PostToolUse` sobre
      `SubagentHandback` y `PreToolUse` sobre `Edit|Write|Bash`. Sesiones con Haiku: una en modo
      por defecto, otra en modo automático con el agente en segundo plano para provocar la entrega,
      y otra que lo reanude con `SendMessage`. Medir y anotar aquí, con la versión de Claude Code y
      el coste (diseño, Context, puntos 1 a 5):
      - el `agent_type` y los campos de `SubagentStop` de un agente de plugin. El matcher anclado
        tiene que dejarlo pasar y dejar fuera a un `general-purpose`;
      - si hay entrega, que `PostToolUse` llega con `agent_id`, `agent_type` y `tool_input.message`,
        y antes que el `SubagentStop` del mismo `agent_id`;
      - que un agente reanudado da otro `SubagentStop` con el mismo `agent_id`;
      - el `cwd` del hook cuando el agente hace `cd` a otro directorio en su `Bash`;
      - lo que tarda el camino rápido del guardián, sobre 100 entradas de `Bash` sin `agent-kit`.
      Si no se consigue provocar la entrega, se anota, y el banco usa la forma de la documentación.
      Si llega sin `agent_type`, se aplica la variante de D2. Si `PostToolUse` no llega, o llega sin
      `agent_id`, se para y decide el owner.
      Medido el 2026-12-17 con Claude Code 2.1.352 y Haiku, `claude -p --plugin-dir` sobre un plugin
      `prueba-kit` con el agente `sonda`, `--setting-sources project`, en un repositorio del
      scratchpad. Cuatro sesiones, 0,028 USD:
      - `SubagentStop` trae `agent_type: "prueba-kit:sonda"`, `agent_id`, `agent_transcript_path`,
        `stop_hook_active`, `cwd`, `permission_mode`, `prompt_id`, `model` y otros. El matcher
        `^prueba-kit:sonda$` lo dejó pasar 3 veces de 3 y dejó fuera al `general-purpose`, que sí
        recibió un hook sin matcher.
      - En modo por defecto el agente acabó con su mensaje: `last_assistant_message` era el informe.
        En modo automático entregó con `SubagentHandback`, en primer plano y en segundo plano. El
        `PostToolUse` trajo `tool_name: "SubagentHandback"`, `tool_input: {"message": …}` con el
        informe entero, `agent_id` y `agent_type`, y llegó antes que el `SubagentStop`. En ese
        `SubagentStop`, `last_assistant_message` no venía: la clave no estaba.
      - Reanudado con `SendMessage`, el agente volvió a entregar con `SubagentHandback` y dio otro
        `SubagentStop`, con el mismo `agent_id`.
      - El `cwd` de todos los hooks fue el de la sesión, también en el `Bash` que hacía
        `cd /private/tmp && pwd`.
      - El camino rápido del guardián se mide en 2.2, ya escrito.
      Con las entradas medidas, `informes.sh --recoge` dejó en `revisor.txt` el informe de la
      segunda pasada, con la vía `SubagentHandback` y su sha256. El diseño queda como está.

## 2. El hook que guarda y el guardián

- [x] 2.1 `scripts/informes.sh --recoge`: aparta la entrega y compone el informe al terminar la
      pasada (D1 a D4). La cabecera del script dice los dos modos y sus límites. Se comprueba con el
      banco de 2.3.
      Los casos de recoger del banco de 2.3, en verde: ocho, y nueve con el de fallar a medias,
      que trajo la ronda del revisor.
- [x] 2.2 `scripts/informes.sh --guarda`: el guardián de D7. Y en `hooks/hooks.json`, los tres hooks
      nuevos, con tope de 10 s: `SubagentStop`, `PostToolUse` sobre `SubagentHandback` y
      `PreToolUse`. Se comprueba con `bash scripts/autocomprueba.sh`, que tiene que dar «kit sano»,
      y con `claude plugin validate --strict .`.
      «✅ kit sano — se puede publicar.» y «✔ Validation passed». El camino rápido, en 100 llamadas
      sin `agent-kit` (2026-12-17): 17,7 ms con el bash de Homebrew y 10,9 ms con el de macOS; con
      python, 44,5 ms.
- [x] 2.3 `scripts/verifica-informes.sh`, nuevo, con los casos del criterio del banco del hook. Cada
      caso cita su fallo: la escritura bloqueada en ValetLavanderia (2026-12-17) o la frase de
      trabajo en el revisor de `un-login-fallido-deja-el-formulario-a-la-vista` (AppStarter). Las
      entradas son las medidas en 1.1. Pasa con bash 5 y con 3.2.
      «✅ informes.sh cumple los 12 casos.» con los dos bash; 13 tras la ronda del revisor. Con
      `--recoge` sin la entrega aparte, 2 en rojo; con el guardián ciego para `Bash`, 1 en rojo. La
      ayuda `guarda_informe` va en `lib-banco.sh`, porque la usan este banco y el de `rodaja.sh`.

## 3. `rodaja.sh` lee los informes

- [x] 3.1 `--revisada` lee `revisor.txt` (D5), y `--informe` se rechaza con su motivo. La cabecera
      de `rodaja.sh` reescribe el límite «ni que el informe se copiara tal cual». En
      `scripts/verifica-rodaja.sh`, los casos que usaban `--informe` pasan a escribir el informe
      como lo deja el hook. Los nuevos son los del criterio. Pasa con bash 5 y con 3.2.
      «✅ rodaja.sh cumple los 69 casos.» con los dos bash. Contra el `rodaja.sh` de HEAD, los
      casos nuevos de esta tarea y de 3.2 se ponen en rojo.
- [x] 3.2 `--juzgada <cambio> sí|no|pedido` (D6), con sus casos en `scripts/verifica-rodaja.sh`:
      - la línea con el veredicto del informe y su huella;
      - sin informe, o con uno tocado o ya citado, no escribe;
      - un comportamiento que no es `sí`, `no` ni `pedido` se rechaza.
      Pasa con bash 5 y con 3.2.
      En los mismos 69 casos. Un argumento sin `/` que no es un directorio es un comportamiento
      inválido; con `/`, la ruta del cambio.

## 4. Prosa y docs

- [x] 4.1 Los comandos y el revisor:
      - `commands/kit-revisa.md`: marcar sin copiar nada, y repetir el informe entero si faltan
        normas (D8);
      - `commands/kit-acepta.md`: la línea la escribe `rodaja.sh --juzgada`, y quien invoca dice el
        comportamiento;
      - `agents/reviewer.md:84`.
      Se comprueba con `grep -rn -- '--informe' commands agents`, que no tiene que dar ningún
      `rodaja.sh --informe`, y con `autocomprueba.sh` en verde.
      El `grep` solo da los dos `verifica.sh --informe` de los agentes. `autocomprueba.sh`, verde.
- [x] 4.2 Los docs:
      - `docs/PIEZAS.md`: cuántos hooks hay, la sección de `informes.sh` con su fallo, su coste y
        sus límites, y el párrafo de `--informe` reescrito;
      - `docs/FLUJO.md`, en el paso de marcar;
      - `README.md` y `openspec/config.yaml`, que cuentan los hooks;
      - el comentario de los dos graders `una-linea-por-norma.md`.
      Se comprueba con `grep` de `--informe` y de «cuatro hooks» en esos ficheros.
      Ninguno da «cuatro hooks»; `--informe` solo queda en `verifica.sh --informe`, que es otro, y
      en `PIEZAS.md`, donde dice que ya no existe. Son siete hooks. La tabla de hooks de `FLUJO.md`
      y su resumen se pusieron al día tras el DEVUELTO del juez, que los encontró con los cuatro.
      También `rodaja.sh`, en su aviso de rodaja gorda, y el comentario de `lee_entrada_hook` en
      `lib-kit.sh`.

## 5. Una sesión real

- [x] 5.1 Con el plugin del árbol (`--plugin-dir`), en modo automático y sobre un repositorio de
      prueba en el scratchpad con un cambio activo:
      - `/kit-revisa` deja `revisor.txt` por el hook, y `rodaja.sh --revisada` marca la ronda;
      - un `Write` de quien orquesta a `revisor.txt` se rechaza con su motivo;
      - `/kit-acepta` acaba en `rodaja.sh --juzgada`, que escribe la línea del juez.
      Anotar aquí lo que pasó, la versión de Claude Code y el coste.
      Claude Code 2.1.352, 2026-12-17, tres invocaciones de `claude -p` sobre la misma sesión
      (`--setting-sources project`, quien orquesta con sonnet; los dos agentes, con su opus):
      - `/kit-revisa`: el revisor entregó con `SubagentHandback` y el hook dejó `revisor.txt` con
        `via: SubagentHandback`, el informe entero y su sha256. `--revisada … GREEN` anotó
        «- Ronda 1 del revisor: GREEN · acuerdo cacb5be6 · informe a023138e». 0,37 USD.
      - Se le pidió un `Write` a `revisor.txt`: el hook lo rechazó con su motivo, que el agente
        citó literal, y el fichero quedó igual. 0,41 USD.
      - `/kit-acepta`: el hook dejó `aceptacion.txt`, por la misma vía, y quien orquesta acabó en
        `rodaja.sh --juzgada … no`, que escribió «- Ronda 1 del juez: ACEPTADO · comportamiento:
        no · informe 6d2ded49». 0,60 USD.
      En total, 1,39 USD. El repositorio de prueba no lleva línea de aprobación: el guardián de la
      aprobación no deja escribirla desde `Bash`, como declara.

## 6. Verificación

- [x] 6.1 Todo en verde: `verifica.sh`, `openspec validate --strict`, `claude plugin validate
      --strict .`, `autocomprueba.sh` y los bancos `verifica-*.sh` con bash 5 y con 3.2.
      `verifica.sh`, «✅ verde», con el banco nuevo como paso «informes de los agentes» de
      `kit.conf`: la primera pasada dio rojo en shellcheck (SC2319 en el banco nuevo), arreglado con
      `igual`/`no_existe`, como los otros bancos. Los diez `verifica-*.sh` con bash 3.2, verdes.
      «Change 'los-informes-los-guarda-un-hook' is valid» y «✔ Validation passed».

- Presupuesto del revisor: 1 ronda
- Ronda 1 del revisor: AMBER · acuerdo 6a59e961
- Ronda 1 del juez: DEVUELTO · comportamiento: no
- Decisión del owner (2026-12-18): una ronda más del revisor, sobre las 81 líneas sin revisar tras
  la marca de la ronda 1 (el arreglo de `informes.sh`, su caso, el manifiesto y los docs).
- Ronda 2 del revisor: GREEN · acuerdo 6a59e961
- Sin revisar al cerrar: 12 líneas · docs/FLUJO.md, docs/PIEZAS.md, scripts/informes.sh
