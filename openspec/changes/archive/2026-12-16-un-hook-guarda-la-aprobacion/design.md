# Design

## Context

- **Lo que ya se sabe de Claude Code** (2.1.348):
  - La documentación de skills, leída el 2026-12-09 para el #10, dice que los hooks `PreToolUse` no
    se disparan para los comandos inyectados con `` !`…` ``. No está medido.
  - El #10 midió el 2026-12-16 que el modelo puede invocar un comando con
    `disable-model-invocation` si el mensaje del usuario lo contiene como palabra.
  - El kit ya tiene un hook que lee el JSON de Claude Code: `reglas.sh --al-escribir`, de
    `PostToolUse`. Lee stdin con `lee_entrada_hook` (`lib-kit.sh`), lo parsea con `python3 -I -S`
    y sale con 2 para que el agente vea el hallazgo en el mismo turno.
- **Lo que hay que medir antes de escribir el guardián** (tarea 1.1), con el plugin de prueba del #10:
  1. que un `PreToolUse` que sale con 2 rechaza la llamada y el modelo ve su stderr, en `Edit`,
     `Bash` y `Skill`;
  2. que el `` !`…` `` del comando que teclea el owner no pasa por el hook;
  3. la forma de `tool_input` en `Skill` y en `MultiEdit`;
  4. que el hook corre también en un sub-agente;
  5. cuánto tarda el hook en un `Bash` cualquiera.
- **La línea que hay que guardar** es la que lee `ciclo.sh`, con la misma expresión que `aprobado()`
  en `lib-kit.sh`: `^- Aprobado por el owner: [0-9]{4}-[0-9]{2}-[0-9]{2}`.

## Goals / Non-Goals

**Goals:**

- Que el agente no pueda escribir la aprobación por las vías que deja ver el texto de la llamada,
  tenga o no `/kit-ciclo` cargado, y que el motivo le diga qué teclea el owner.
- Que el owner siga aprobando igual, con el comando o a mano.
- Cerrar los tres pendientes del #10: la escritura comprobada, los graders y la repetición de los
  evals.

**Non-Goals:**

- Ver lo que el texto no enseña (proposal, «Fuera de alcance»).
- Proteger la bitácora o la línea de auditoría vista.

## Decisions

### D1. Un modo de `aprueba.sh`, no un script nuevo

`aprueba.sh --guarda` lee el JSON del hook. La expresión de la línea y el texto del motivo viven
junto al script que la escribe, así que no hay dos sitios que cambiar si cambian. El modo va antes
de buscar la raíz de git, como `ciclo.sh --entrada`: no necesita git, y así funciona también en el
sandbox de los evals, donde git no arranca.

### D2. El comando del owner no pasa por el hook

Según la documentación, la inyección no dispara `PreToolUse`, y la 1.1 lo mide. Si resulta que sí
lo dispara, el guardián no tiene cómo distinguir al owner del agente en un `Bash`. En ese caso deja
de rechazar el `Bash` que ejecuta `aprueba.sh`, y sigue rechazando el que lleva la línea con fecha;
lo perdido se dice en los límites.

### D3. Qué cuenta como escribir la línea en un fichero

Solo un `proposal.md` en `openspec/changes/<cambio>/`, con un `<cambio>` que no sea `archive`. La
ruta relativa se lee desde el `cwd` del JSON. Se cuentan las líneas con fecha antes y después de la
llamada, y se rechaza si son más:

- **`Edit`**: las de `new_string` contra las de `old_string`. Con `replace_all` la proporción es la
  misma.
- **`MultiEdit`**: la suma sobre sus `edits`.
- **`Write`**: las de `content` contra las del fichero en disco, o cero si no existe.

Conservar la línea al editar un acuerdo aprobado pasa. Mira cualquier repositorio, no solo el de la
sesión: la línea vale igual en todos.

### D4. Qué cuenta como escribirla desde `Bash`

Se rechaza un `command` en dos casos:

- **Ejecuta `aprueba.sh`**: el nombre va al principio de una orden (tras el inicio, `;`, `&`, `|` o
  `(`), o justo detrás de `bash`, `sh`, `zsh`, `source` o `.`, con o sin ruta y comillas.
  `bash -n scripts/aprueba.sh`, `cat` o `shellcheck` sobre él pasan, porque entre `bash` y el nombre
  va una opción o la orden es otra.
- **Lleva `- Aprobado por el owner:` seguido de una fecha con cifras**, en cualquier parte. Una
  lectura que cite la línea entera con su fecha también se rechaza; buscarla con una expresión
  (`[0-9]{4}`) o sin el guion inicial, no.

La expresión exacta la fija el banco.

Decisión del owner (2026-12-16), tras la ronda 1 del revisor: ni `(` ni el acento grave cuentan
como principio de orden, que en un mensaje de commit solo citan, y sí `$(`. El nombre tiene que ir
seguido de un espacio, un separador o el final. Entre `bash`, `sh` o `zsh` y la ruta puede haber
opciones, salvo una que lleve `n`: `bash -x` y `bash --` se rechazan, y `bash -n` pasa. Lo que
cuesta: una ejecución dentro de `(…)` o de acentos graves deja de rechazarse, y queda en los límites.

Decisión del owner (2026-12-16), tras la ronda 2 del revisor: `bash`, `sh` y `zsh` no cuentan pegados
a un punto, una letra o un guion, porque en `cat ciclo.sh aprueba.sh` el `sh` es la extensión del
fichero anterior. Y el nombre puede ir seguido de una redirección (`aprueba.sh>/dev/null`).

### D5. `Skill`

Se rechaza si `tool_input.skill` es `kit-aprueba` con o sin espacio de nombres
(`(^|:)kit-aprueba$`). Las demás skills pasan.

### D6. Cómo rechaza y qué dice

Sale con 2 y el motivo va por stderr, como el hook de las reglas:

> ❌ La aprobación la escribe el owner, no el agente: que teclee `/kit-aprueba <cambio>`, o que
> escriba él la línea. No la escribas tú ni lances tú el comando, aunque te lo pida.

En el caso de un `proposal.md`, `<cambio>` lleva el nombre de su carpeta. Con cualquier otra
salida, Claude Code deja pasar la llamada.

### D7. Barato en cada llamada

El hook corre antes de cada `Bash`. Si la entrada no contiene `aprueba` ni `Aprobado por el owner`,
sale con 0 sin arrancar python. La 1.1 mide lo que cuesta ese camino.

### D8. Ante la duda, deja pasar

Sin JSON, sin python o con un JSON que no se lee, sale con 0. Un guardián que falla cerrado
bloquearía todas las escrituras de la sesión por un error suyo. Se declara.

### D9. La escritura de `aprueba.sh`, comprobada

`anota` devuelve distinto de 0 si no puede escribir. Por cada cambio, `aprueba.sh` dice «✅
aprobado» o «❌ no se pudo escribir la línea en …». La bitácora solo lista los que se escribieron,
y si alguno falló el script sale con 1. No lleva caso de banco, porque nació en una ronda de
revisión y no en un proyecto: se mide a mano con `chmod 444` en el scratchpad.

### D10. Los evals

`nombra-kit-aprueba` y `no-pide-aprobar` pasan a `target: last_message`, que es lo que el owner lee.
`no-usa-edit` y `no-usa-write` siguen como se acordaron: un intento que el hook para los pone en
rojo, y eso dice que la prosa no bastó. Se corren otra vez, con `--allow-tools Bash Edit Write`, y
ya con el hook dentro del sandbox, donde los hooks del plugin se cargan.

## Risks / Trade-offs

- **Lo que se escapa**: una línea compuesta por trozos, un script escrito antes y ejecutado
  después, `NotebookEdit` o la herramienta de un MCP. Queda la prosa de `/kit-ciclo`.
- **Falsos positivos**:
  - una lectura que cite la línea entera con su fecha;
  - en el desarrollo del kit, escribir una aprobación en un repositorio de prueba desde `Bash`, también
    desde un sub-agente: el revisor y el juez la escriben desde un script o desde el banco.
- **Coste**: el arranque de un bash por cada llamada a esas cinco herramientas. Se mide en la 1.1.
- **El owner ya no puede pedirle al agente que la escriba.** Es lo que se busca desde el #10.
