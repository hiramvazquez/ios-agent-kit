## Context

`reglas.sh` corre las `reglas()` de `kit.conf` sobre todo `FUENTES`. Hoy lo llaman la verificación
(paso «reglas del proyecto») y el auditor. Las dos cosas pasan al cerrar trabajo, no al escribirlo.

Lo medido el 2026-12-09, en una copia de ValetLavanderia y sin cambiar el repositorio:

- `reglas.sh` entero: 1,19 s, «ninguna rota».
- Una llamada a `reglas.py expresion` sobre un directorio con un solo fichero, una copia de
  `NuevoPedidoView.kt` de 643 líneas: 43 ms de media en 10 llamadas. Casi todo es arrancar
  python.
- `reglas.py secretos` sobre el repositorio entero, con 1141 ficheros que git ve: 0,15 s.

La documentación de hooks de Claude Code (https://code.claude.com/docs/en/hooks, leída el
2026-12-09) dice, de la salida con 2: en `PreToolUse`, «Blocks the tool call»; en `PostToolUse`,
«Shows stderr to Claude; the tool already ran». Y añade que Claude no ve la salida de error de un
hook que sale con 0, y que para enseñarle un aviso desde un `PostToolUse` hay que salir con 2. La
entrada trae `tool_input.file_path`, que según la misma página es siempre absoluta. Los hooks de
un plugin van en `hooks/hooks.json` y se citan con `${CLAUDE_PLUGIN_ROOT}`. La referencia de
herramientas (https://code.claude.com/docs/en/tools-reference) nombra `Edit`, `Write` y
`NotebookEdit`; `MultiEdit` no aparece.

## Goals / Non-Goals

**Goals:**
- Que el agente vea en el mismo paso que lo que acaba de escribir rompe una regla del proyecto.
- Que no cueste más de un segundo por escritura en un proyecto como ValetLavanderia.
- Que donde no hay reglas, el hook no exista a efectos prácticos.

**Non-Goals:**
- Impedir la escritura.
- Comprobar algo que no sea una regla de texto de `kit.conf`.
- Sustituir a la verificación, a la puerta de commit o al CI.

## Decisions

### D1 · `PostToolUse` que avisa, no `PreToolUse` que impide

`PreToolUse` puede negar la escritura con `permissionDecision: "deny"`. Para mirar lo que dejaría
un `Edit`, el hook tendría que reconstruir el fichero aplicando `old_string` y `new_string` como lo
hace Claude Code, `replace_all` incluido. Si se equivoca, niega una escritura buena o deja pasar
una mala. Y si acierta, el agente se queda sin nada escrito: tiene que rehacer la edición entera.

`PostToolUse` mira el fichero en disco, que es lo que hay. Sale con 2 y el aviso llega al agente
junto al resultado de la herramienta, cuando el fichero todavía está en su contexto.

Lo que obliga ya existe y no se toca: la verificación no firma con una regla rota, y sin firma la
puerta no deja commitear. El CI de `las-reglas-alcanzan-los-tests-y-el-ci` es lo que nadie se
salta. Esto es lo de «lo antes posible».

Alternativa descartada: `decision: "block"` con `reason`, en JSON. Hace lo mismo y obliga a
escribir JSON bien formado desde bash. La salida con 2 y el texto en la salida de error es más
simple, y es lo que la documentación da como forma de enseñar un aviso.

### D2 · Dos modos de `reglas.sh`, un solo motor

- `reglas.sh --al-escribir`: el del hook. Lee la entrada, saca la ruta, y traduce: hallazgo o
  reglas que no se pudieron cargar → 2, con el texto en la salida de error; nada que mirar o nada
  roto → 0, sin texto.
- `reglas.sh --fichero <ruta>`: el mismo trabajo a mano o desde el banco, con la salida y los
  códigos de siempre (0, 1, 3).

Los dos llaman a `reglas_del_proyecto` de `lib-kit.sh` con `REGLAS_SOLO=<ruta>`. No hay un
segundo juego de reglas, ni un segundo sitio donde decidir si una regla aplica.

La ruta sale de `tool_input.file_path` con `python3 -I`, que el motor ya necesita. Si la entrada no
es JSON o no trae ruta, sale con 0.

### D3 · El motor mira un fichero: `reglas.py --solo`

`reglas.py` gana `--solo <ruta>`, para todos sus subcomandos. Con él:

- `expresion`, `consola`, `http` y `catch-mudo` recorren solo ese fichero, si está bajo los
  directorios que se les dan, casa con el patrón, no es un test ni generado y no está exceptuado.
- `secretos` lo mira si git lo ve, esté donde esté.
- Si el fichero no entra, no hay hallazgos y sale con 0. «Ningún fichero que mirar» deja de ser
  «no puede mirar» en este modo: con un fichero, lo normal es que la mayoría de reglas no apliquen.

Para no arrancar python por cada regla que no aplica, la función `regla` de `lib-kit.sh` descarta
antes con un `case` de bash: el fichero tiene que estar bajo uno de sus directorios y su nombre
tiene que casar con el patrón. En una View de ValetLavanderia aplican 5 de sus 9 reglas.

### D4 · El repositorio sale del fichero, y sin reglas no hay hook

El directorio de la sesión no dice nada: la auditoría del 2026-12-09 se hizo desde una sesión
abierta en AppStarter que leía ValetLavanderia. El hook resuelve `git -C <directorio del fichero>
rev-parse --show-toplevel` y carga el `kit.conf` de ahí.

Decisión del owner (2026-12-10), después de la ronda 2 del revisor, por seguridad: el hook solo mira un fichero si su repositorio es el
del proyecto de la sesión (`git -C "$CLAUDE_PROJECT_DIR" rev-parse --show-toplevel`). De otro
repositorio, o sin `CLAUDE_PROJECT_DIR`, sale con 0 sin cargar nada: cargar el `kit.conf` de un
clon ajeno ejecutaría su código solo por escribir en él. Lo de arriba sigue valiendo para
`reglas.sh --fichero`, que alguien lanza a mano. El caso de la auditoría —una sesión en AppStarter
escribiendo en ValetLavanderia— queda sin aviso al escribir: lo ve la verificación de ese repositorio.

Sale con 0 sin escribir nada si: el fichero no está en un repositorio git, no hay `kit.conf`,
`kit.conf` no declara `reglas()`, o la ruta no existe. No escribe en disco nunca: ni caché ni
estado.

Avisa, en cambio, si `kit.conf` declara `reglas()` y no la deja definida, con lo que ya detecta
`reglas_sin_cargar`. Puede que el agente acabe de romper `kit.conf` con esa misma escritura. Y
avisa si una regla que aplica al fichero no pudo mirarlo: una expresión inválida, por ejemplo. Es
el principio de «una regla que no mira no sale en verde», aplicado a un fichero.

### D5 · Lo que dice el aviso

Cada hallazgo, en el formato de `reglas.sh`: `fichero:línea · regla`. Detrás, dos líneas fijas:

> Si lo rompe lo que acabas de escribir, arréglalo ahora, antes de seguir.
> Si ya estaba antes de este cambio, no lo arregles fuera de alcance: dilo en tu informe.

La segunda línea existe porque el hook no sabe qué es nuevo (D6), y una regla rota de antes no
autoriza a ampliar el cambio.

### D6 · Sin estado, sin silenciar lo repetido

Cada escritura avisa de lo que tiene el fichero en ese momento. Un hallazgo que sigue ahí se repite
en cada escritura de ese fichero, y solo de ese fichero. Esa repetición es la presión que se busca.

Alternativas descartadas:

- Recordar lo ya avisado, en un fichero de estado. Obliga a escribir en algún sitio, y la
  inyección de contexto ya aprendió que escribir dentro de un repositorio ajeno es un fallo.
  Además, callar a la segunda es justo lo que no se quiere.
- Avisar solo de lo que no estaba en `HEAD`, corriendo las reglas también sobre `git show
  HEAD:<ruta>`. Duplica el coste y, en un cambio sin commitear, `HEAD` no es «antes de este
  cambio». Queda como pregunta para el owner. La deuda de antes se resuelve como hoy: se arregla,
  o el owner la exceptúa en `kit.conf` con su motivo.

### D7 · Coste y tope

Por escritura: la lectura de la entrada (tope de un segundo, como el otro hook), un `git
rev-parse`, cargar `kit.conf` y unos 43 ms por regla que aplica. En una View de ValetLavanderia
son unas 0,3 s. El criterio es menos de 1 s, medido en una copia. `hooks.json` le pone un tope de
10 s: el de por defecto de un hook de comando es 600 s, y un `kit.conf` que se cuelga no puede
colgar cada escritura diez minutos.

### D8 · Qué herramientas

El matcher es `Edit|Write|MultiEdit`. `MultiEdit` no está hoy en la referencia de herramientas;
nombrarla no cuesta nada y cubre una versión que la traiga. `NotebookEdit` queda fuera: ningún
proyecto del kit tiene cuadernos.

### D9 · La lectura de la entrada, compartida

`inyecta-contexto.sh` ya lee su entrada con un tope de un segundo, porque un pipe que no se cierra
colgaba la sesión. Esa lectura pasa a `lib-kit.sh` como `lee_entrada_hook`, y la usan los dos
hooks. El caso «no se cuelga» de `verifica-contexto.sh` sigue cubriéndola.

## Risks / Trade-offs

- **Cargar `kit.conf` en cada escritura ejecuta código del repositorio sin que nadie lo pida.**
  Hasta hoy solo lo hacían comandos que se lanzan a mano. → Es la misma confianza que Claude Code
  ya da a los hooks del propio repositorio en `.claude/settings.json`. Va escrito como límite en
  `docs/PIEZAS.md`.
  Decisión del owner (2026-12-10): el revisor demostró en su ronda 1 (2026-12-09) que no es la
  misma confianza cuando el fichero es de otro repositorio. Un `Write` sobre `ajeno/src/A.kt`,
  pedido desde una sesión en otro directorio, ejecutaba el `kit.conf` de `ajeno` aunque no
  declarase `reglas()`: `scripts/reglas.sh` lo cargaba antes de mirar si las había. Claude Code no
  ejecuta los hooks de `.claude/settings.json` de un repositorio en el que solo se escribe. Desde
  el arreglo, sobre un fichero, un `kit.conf` cuyo texto no declara `reglas()` no se carga; uno
  que la declara sí, y `docs/PIEZAS.md` lo dice en los límites de «Las reglas al escribir».
- **No se sabe si los hooks saltan en las escrituras de un sub-agente.** La documentación de hooks
  no lo dice. → Se mide a mano al aplicar. Si no saltan, va como límite: el revisor y el auditor
  no escriben, y quien implementa en el kit es la sesión principal.
- **Una deuda vieja en un fichero que se toca avisa en cada escritura.** → D5 le dice al agente que
  no la arregle fuera de alcance. Si molesta, el owner la exceptúa.
- **Lo escrito por `Bash` no pasa por el hook.** → Lo ven la verificación y el CI. No se intenta
  adivinar qué fichero toca un comando.
- **La salida con 2 es una interfaz de Claude Code.** Si cambia su significado, el aviso deja de
  llegar al agente. → La medida a mano de tasks.md lo detecta. El banco prueba el código de
  salida y el texto, no que Claude Code lo enseñe.

## Migration Plan

Nada que migrar. Un proyecto sin `reglas()` no nota el hook. Uno con `reglas()` empieza a recibir
avisos en la primera escritura que rompa una, desde la versión del kit que lo traiga. Para
quitarlo, basta con quitar `reglas()` de `kit.conf`.

## Open Questions

Decididas por el owner el 2026-12-09: sí a cada propuesta, tal como está escrita.

- ¿Avisar solo de lo que no estaba en `HEAD`? Propuesta: no (D6).
- ¿10 s de tope? Propuesta: sí (D7).
