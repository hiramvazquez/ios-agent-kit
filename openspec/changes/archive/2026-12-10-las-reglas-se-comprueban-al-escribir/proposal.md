# Las reglas se comprueban al escribir

Depende de: ninguno de esta serie. Lo completan `las-reglas-alcanzan-los-tests-y-el-ci`, que hace
que el mismo aviso salga al escribir un test, y `el-revisor-responde-de-cada-regla-del-proyecto`,
que cubre lo que no es texto. Comparte `docs/PIEZAS.md` con casi todos, en otra sección.

## Why

El owner lo pide así: las reglas de arquitectura no se pueden romper, y con tres personas en un
proyecto no vale descubrirlo semanas después y tener que volver atrás. No se obliga a leer la
regla: se obliga el resultado, comprobado lo antes posible.

Hoy las reglas de `kit.conf` (`reglas()`) solo corren en `/kit-verifica` y en el auditor. En
ValetLavanderia eso es tarde:

- **En Kotlin, lo más pequeño que se verifica es el módulo.** `pedidos-2-armar-y-guardar` entró en
  un commit de 64 ficheros y 3226 líneas (da8518e, 2026-12-07), con un `NuevoPedidoView.kt` de 643.
  Ahí entró H1 de la auditoría de arquitectura del 2026-12-09: la View calcula la zona del negocio
  y construye el `Instant` que se guarda (`NuevoPedidoView.kt`, líneas 177, 551 y 561).
- **La regla existe y caza.** La auditoría escribió «View sin zona ni reloj» y la probó con el
  motor del kit: 3 aciertos, los de H1, y 0 falsos positivos. Con ella en `kit.conf`, la
  verificación lo habría visto al cerrar la tarea, con la feature entera escrita encima. Al
  escribir la View, lo habría visto en esa escritura.
- **Lo que nadie vio, creció.** `pedidos-2c` (b73fc55) movió ese código y lo dejó en la View. Lo
  encontró una auditoría hecha a mano dos días después.

Lo que este cambio no arregla, dicho claro: las `reglas()` de ValetLavanderia salieron en verde en
todas las verificaciones archivadas que las citan. Las reglas que habrían cazado H1, H4, H5, H6 y
H8 no estaban escritas. Este cambio adelanta cuándo se comprueba una regla escrita; escribirlas es
del proyecto, y mirar los tests es de `las-reglas-alcanzan-los-tests-y-el-ci`.

`docs/PIEZAS.md` pide que un tercer hook de Claude Code traiga escrito el fallo que lo motiva. Es
este.

## What Changes

- **Un hook nuevo, `PostToolUse`**, en `hooks/hooks.json`, para `Edit`, `Write` y `MultiEdit`.
  Corre `reglas.sh --al-escribir`: las reglas de `kit.conf` sobre el fichero recién escrito, y nada
  más (diseño D1, D2).
- **Si el fichero rompe una regla, el agente lo ve en ese paso.** El hook sale con 2 y escribe en
  la salida de error cada hallazgo con su `fichero:línea`, y qué hacer. Según la documentación de
  Claude Code, un `PostToolUse` que sale con 2 enseña esa salida al modelo; la herramienta ya
  corrió (D1). El fichero queda escrito: el hook avisa, no deshace.
- **Solo ese fichero, en su repositorio.** El repositorio sale de la ruta del fichero, no del
  directorio de la sesión. Una regla mira el fichero si está en sus directorios y no está
  exceptuado. `regla_secretos` lo mira si git lo ve, esté donde esté (D3, D4).

  Decisión del owner (2026-12-10), después de la ronda 2 del revisor, por seguridad: el hook solo mira un fichero si ese repositorio es
  el del proyecto de la sesión (`CLAUDE_PROJECT_DIR`); de otro, sale con 0 sin cargar nada (D4).
- **Sin `kit.conf`, sin `reglas()`, fuera de git o sin regla rota: sale con 0, calla y no escribe
  nada.** Un `kit.conf` que declara `reglas()` y no la deja definida sí avisa (D4).
- **`reglas.sh --fichero <ruta>`**: lo mismo a mano, con la salida de siempre (D2).
- **El motor mira un fichero.** `reglas.py` gana `--solo <ruta>`. Una regla que no aplica a ese
  fichero no dice nada; no cuenta como «no puede mirar» (D3).
- **No se guarda estado.** Cada escritura avisa de lo que el fichero tiene en ese momento (D6).
- **`docs/PIEZAS.md`**: el hook nuevo, con el fallo que lo motiva y sus límites. **`docs/FLUJO.md`**:
  su fila en «Lo que corre de fondo». **`README.md`**: su fila en «Qué resuelve». El `context` de
  `openspec/config.yaml` del kit deja de decir que los hooks son dos.

## Capabilities

### New Capabilities

### Modified Capabilities
- `comprobaciones-mecanicas`: las reglas de `kit.conf` se comprueban también al escribir un
  fichero, solo sobre ese fichero.

## Fuera de alcance

- Impedir la escritura (`PreToolUse`). Diseño, D1.
- Correr un `paso`, un build o un test al escribir.
- Escribir las reglas de ValetLavanderia que propone la auditoría. Son del proyecto.
- Que las reglas miren los tests: `las-reglas-alcanzan-los-tests-y-el-ci`.
- Lo que se escribe sin `Edit` ni `Write`: un `sed -i` o un `cat >` por `Bash`, un generador, o una
  persona en su editor. Lo ven la verificación y el CI.

## Criterios de aceptación

- [ ] `scripts/verifica-reglas.sh` en verde con sus cinco casos nuevos (abajo). Contra el
      `reglas.sh` de hoy, salen en rojo.
- [ ] `hooks/hooks.json` declara el `PostToolUse` con el matcher `Edit|Write|MultiEdit`, y
      `claude plugin validate --strict .` y `bash scripts/autocomprueba.sh` salen en verde.
- [ ] En una copia temporal de ValetLavanderia, con la regla «View sin zona ni reloj» en su
      `kit.conf`, `reglas.sh --fichero` sobre `NuevoPedidoView.kt` da las líneas 177, 551 y 561, y
      tarda menos de 1 s. La medida queda en `tasks.md`.
- [ ] En una sesión real con el plugin cargado desde el árbol, un `Write` que rompe una regla
      enseña el aviso al agente en ese turno, y uno limpio no enseña nada. Queda anotado en
      `tasks.md`, con lo que se vio también en la escritura de un sub-agente.
- [ ] `docs/PIEZAS.md` describe el hook con su fallo y sus límites, y ya no dice que los hooks de
      Claude Code sean dos. `docs/FLUJO.md` y `README.md` lo nombran.
- [ ] `bash scripts/verifica.sh` del kit en verde.

## Cómo se prueba en el kit

- **Banco, `scripts/verifica-reglas.sh`**, porque el hook es un modo de `reglas.sh`. Casos nuevos,
  cada uno con el fallo de ValetLavanderia del que nace:
  - «un `Write` que rompe una regla sale con 2, con el `fichero:línea` en la salida de error»: H1,
    `TimeZone.currentSystemDefault()` en `NuevoPedidoView.kt` (da8518e).
  - «un `Write` limpio sale con 0, sin salida, y `git status` no cambia»: la misma regla da 0
    falsos positivos en las demás Views de ValetLavanderia. Es la pareja del anterior.
  - «solo avisa del fichero escrito»: con las reglas B, D, F', G y H de la auditoría activadas
    hoy, 22 líneas de otros ficheros darían hallazgo, y no son de esa escritura.
  - «una ruta exceptuada no avisa, y un `sb_secret_` fuera de `FUENTES` sí»: la regla «View sin
    Logic ni datos» de ValetLavanderia exceptúa `shared/*` (H6), y sus secretos de `supabase/`
    estaban «pendiente de mecanizar» en la auditoría del 2026-11-30.
  - «un fichero de otro repositorio usa el `kit.conf` de ese repositorio, y uno sin `kit.conf` no
    recibe nada»: la auditoría de ValetLavanderia del 2026-12-09 se hizo desde una sesión abierta
    en AppStarter.

    Decisión del owner (2026-12-10), después de la ronda 2 del revisor, por seguridad: el caso pasa a ser «solo se mira el proyecto de
    la sesión: de otro repositorio no se carga nada, y sin `CLAUDE_PROJECT_DIR` no se mira nada».
    Tras la ronda 3 del revisor, su nombre acaba en «…, y un proyecto sin kit.conf calla» (tarea 1.1).

  Además, el caso de hoy del heredoc sin cerrar gana una aserción: `--fichero` también sale con
  aviso. Y la lectura de la entrada del hook, con su tope de un segundo, pasa a `lib-kit.sh` y la
  usan los dos hooks: la cubre el caso «no se cuelga» de `scripts/verifica-contexto.sh`.
- **Sin eval**: el hook no tiene juicio. Lo que no cubre un banco —que Claude Code enseñe el aviso
  y que salte en un sub-agente— se mide a mano en una sesión real (criterio de arriba).
- **Prosa** (`docs/`, `README.md`, `config.yaml`): `claude plugin validate --strict .`,
  `scripts/autocomprueba.sh` y un `grep -n 'dos únicos hooks'` en `docs/` que no dé nada.

## Decisiones del owner

Decisión del owner (2026-12-09): sí a cada una de las propuestas de abajo, tal como están escritas.

1. **¿Avisar o impedir?** Propuesta: avisar, con `PostToolUse`. Impedir obliga a reconstruir lo que
   dejaría cada `Edit` antes de escribirlo, y deja al agente sin nada escrito que corregir. La
   puerta de commit y el CI son lo que obliga; esto es lo antes posible (D1).
2. **¿Silenciar lo que ya estaba en el último commit?** Propuesta: no. Una regla rota en un fichero
   que se toca se avisa en cada escritura de ese fichero hasta que se arregle o el owner la
   exceptúe en `kit.conf` (D6).
3. **¿Tope de 10 s?** Propuesta: sí. Lo medido en ValetLavanderia son décimas (D7).
4. **¿Cargar `kit.conf` en cada escritura?** Hasta hoy solo lo cargan comandos que alguien lanza.
   Propuesta: sí, con el límite escrito en `docs/PIEZAS.md`. Es la confianza que Claude Code ya da
   a los hooks del propio repositorio, y sin cargarlo no hay reglas que mirar.

   Decisión del owner (2026-12-10): el revisor demostró en su ronda 1 (2026-12-09) que no es la
   misma confianza cuando el fichero es de otro repositorio. Un `Write` sobre `ajeno/src/A.kt`,
   pedido desde una sesión en otro directorio, ejecutaba el `kit.conf` de `ajeno` aunque no
   declarase `reglas()`: `scripts/reglas.sh` lo cargaba antes de mirar si las había. Claude Code no
   ejecuta los hooks de `.claude/settings.json` de un repositorio en el que solo se escribe. Desde
   el arreglo, sobre un fichero, un `kit.conf` cuyo texto no declara `reglas()` no se carga; uno
   que la declara sí, y `docs/PIEZAS.md` lo dice en los límites de «Las reglas al escribir».

   Decisión del owner (2026-12-10), después de la ronda 2 del revisor, por seguridad: ni eso. El hook solo mira ficheros del repositorio
   del proyecto de la sesión (`CLAUDE_PROJECT_DIR`); de otro, no carga nada. Ver D4.

## Impact

- **Cambia**: `hooks/hooks.json`, `scripts/reglas.sh`, `scripts/reglas.py`, `scripts/lib-kit.sh`,
  `scripts/inyecta-contexto.sh` (la lectura de la entrada pasa a la lib), `scripts/verifica-reglas.sh`,
  `docs/PIEZAS.md`, `docs/FLUJO.md`, `README.md`, `openspec/config.yaml` del kit.
- Toca `scripts/`, así que pasa una ronda del juez, ceñida al banco. El revisor da una ronda.
- **Quien usa el kit**: desde la versión que lo traiga, cada `Edit` o `Write` en un repositorio con
  `reglas()` carga su `kit.conf` y corre sus reglas sobre ese fichero. Cargar `kit.conf` ejecuta
  código del repositorio, como ya hacen `/kit-verifica` y `reglas.sh`; ahora, en cada escritura.

  Decisión del owner (2026-12-10), después de la ronda 2 del revisor, por seguridad: solo en el repositorio del proyecto de la sesión.
  Lo que se escribe en otro no pasa por las reglas al escribir.

- Aprobado por el owner: 2026-12-09
