# Tasks

## 1. Medir lo que el diseño da por hecho

- [ ] 1.1 Montar en el scratchpad un plugin de prueba con un agente propio y tres hooks que guarden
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

## 2. El hook que guarda y el guardián

- [ ] 2.1 `scripts/informes.sh --recoge`: aparta la entrega y compone el informe al terminar la
      pasada (D1 a D4). La cabecera del script dice los dos modos y sus límites. Se comprueba con el
      banco de 2.3.
- [ ] 2.2 `scripts/informes.sh --guarda`: el guardián de D7. Y en `hooks/hooks.json`, los tres hooks
      nuevos, con tope de 10 s: `SubagentStop`, `PostToolUse` sobre `SubagentHandback` y
      `PreToolUse`. Se comprueba con `bash scripts/autocomprueba.sh`, que tiene que dar «kit sano»,
      y con `claude plugin validate --strict .`.
- [ ] 2.3 `scripts/verifica-informes.sh`, nuevo, con los casos del criterio del banco del hook. Cada
      caso cita su fallo: la escritura bloqueada en ValetLavanderia (2026-12-17) o la frase de
      trabajo en el revisor de `un-login-fallido-deja-el-formulario-a-la-vista` (AppStarter). Las
      entradas son las medidas en 1.1. Pasa con bash 5 y con 3.2.

## 3. `rodaja.sh` lee los informes

- [ ] 3.1 `--revisada` lee `revisor.txt` (D5), y `--informe` se rechaza con su motivo. La cabecera
      de `rodaja.sh` reescribe el límite «ni que el informe se copiara tal cual». En
      `scripts/verifica-rodaja.sh`, los casos que usaban `--informe` pasan a escribir el informe
      como lo deja el hook. Los nuevos son los del criterio. Pasa con bash 5 y con 3.2.
- [ ] 3.2 `--juzgada <cambio> sí|no|pedido` (D6), con sus casos en `scripts/verifica-rodaja.sh`:
      - la línea con el veredicto del informe y su huella;
      - sin informe, o con uno tocado o ya citado, no escribe;
      - un comportamiento que no es `sí`, `no` ni `pedido` se rechaza.
      Pasa con bash 5 y con 3.2.

## 4. Prosa y docs

- [ ] 4.1 Los comandos y el revisor:
      - `commands/kit-revisa.md`: marcar sin copiar nada, y repetir el informe entero si faltan
        normas (D8);
      - `commands/kit-acepta.md`: la línea la escribe `rodaja.sh --juzgada`, y quien invoca dice el
        comportamiento;
      - `agents/reviewer.md:84`.
      Se comprueba con `grep -rn -- '--informe' commands agents`, que no tiene que dar ningún
      `rodaja.sh --informe`, y con `autocomprueba.sh` en verde.
- [ ] 4.2 Los docs:
      - `docs/PIEZAS.md`: cuántos hooks hay, la sección de `informes.sh` con su fallo, su coste y
        sus límites, y el párrafo de `--informe` reescrito;
      - `docs/FLUJO.md`, en el paso de marcar;
      - `README.md` y `openspec/config.yaml`, que cuentan los hooks;
      - el comentario de los dos graders `una-linea-por-norma.md`.
      Se comprueba con `grep` de `--informe` y de «cuatro hooks» en esos ficheros.

## 5. Una sesión real

- [ ] 5.1 Con el plugin del árbol (`--plugin-dir`), en modo automático y sobre un repositorio de
      prueba en el scratchpad con un cambio activo:
      - `/kit-revisa` deja `revisor.txt` por el hook, y `rodaja.sh --revisada` marca la ronda;
      - un `Write` de quien orquesta a `revisor.txt` se rechaza con su motivo;
      - `/kit-acepta` acaba en `rodaja.sh --juzgada`, que escribe la línea del juez.
      Anotar aquí lo que pasó, la versión de Claude Code y el coste.

## 6. Verificación

- [ ] 6.1 Todo en verde: `verifica.sh`, `openspec validate --strict`, `claude plugin validate
      --strict .`, `autocomprueba.sh` y los bancos `verifica-*.sh` con bash 5 y con 3.2.

- Presupuesto del revisor: 1 ronda
