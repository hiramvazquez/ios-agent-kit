# Tasks

## 1. El banco primero

- [x] 1.1 `scripts/verifica-reglas.sh`: un grupo nuevo, «al escribir un fichero», con los cinco
      casos de la propuesta. Cada uno cita en su comentario el fallo de ValetLavanderia del que
      nace. La entrada del hook se le da como JSON por stdin, con `tool_input.file_path` absoluta:
      - «un `Write` que rompe una regla sale con 2, con el `fichero:línea` en la salida de error»
        (H1, da8518e);
      - «un `Write` limpio sale con 0, sin salida, y `git status` no cambia»;
      - «solo avisa del fichero escrito»: otro fichero del mismo repositorio rompe la regla y no
        sale;
      - «una ruta exceptuada no avisa, y un `sb_secret_` en `openspec/` sí»;
      - «un fichero de otro repositorio usa el `kit.conf` de ese repositorio, y uno sin `kit.conf`
        no recibe nada»: se corre con el directorio de trabajo en un repositorio y la ruta en otro.

        Decisión del owner (2026-12-10), después de la ronda 2 del revisor, por seguridad: pasa a ser «solo se mira el proyecto de la
        sesión: de otro repositorio no se carga nada, y sin `CLAUDE_PROJECT_DIR` no se mira nada».
        Tras la ronda 3 del revisor, el caso vuelve a correr el proyecto sin `kit.conf` como
        proyecto de la sesión, para que lo que calle sea la falta de `kit.conf` y no la
        restricción, y su nombre lo dice: «…, y un proyecto sin kit.conf calla». Con `return 4` en
        lugar de `return 3` donde falta `kit.conf`, sale en rojo (1 de 30).

      Y el caso de hoy del heredoc sin cerrar gana una aserción: `reglas.sh --fichero` también sale
      con 3, y `--al-escribir` con 2 y «no se pudieron cargar».

      Verificación: contra el `reglas.sh` de hoy, los cinco casos nuevos salen en rojo y los de
      antes siguen en verde.

## 2. El motor

- [x] 2.1 `scripts/reglas.py`: `--solo <ruta>` en todos los subcomandos (diseño D3). Si el fichero
      no entra, sale con 0; `Informe.cierra` no lanza `SinMirar` en este modo. La cabecera dice qué
      cambia con `--solo`. Verificación: `python3 -I -m py_compile scripts/reglas.py`, y
      `bash scripts/verifica-reglas.sh` con los casos de hoy en verde.
- [x] 2.2 `scripts/lib-kit.sh`:
      - `regla` y las `regla_*` respetan `REGLAS_SOLO`, con el descarte en bash antes de arrancar
        python (D3);
      - `lee_entrada_hook` con el tope de un segundo, sacada de `inyecta-contexto.sh`, que pasa a
        usarla (D9).

      Verificación: `bash scripts/verifica-contexto.sh` en verde, con su caso «no se cuelga»;
      `shellcheck` del kit, en verde.
- [x] 2.3 `scripts/reglas.sh`: `--fichero <ruta>` y `--al-escribir`, con el repositorio deducido de
      la ruta y lo que calla y lo que avisa como dice el diseño (D2, D4, D5). La cabecera declara
      los límites: no deshace, no ve lo escrito por `Bash`, carga `kit.conf` en cada escritura.
      Verificación: `bash scripts/verifica-reglas.sh` en verde, con los casos de la tarea 1.1.

- [x] 2.4 Decisión del owner (2026-12-10), después de la ronda 2 del revisor, por seguridad: el
      hook solo mira un fichero del repositorio de `CLAUDE_PROJECT_DIR`; de otro, o sin la variable,
      sale con 0 sin cargar nada (D4).
      `reglas.sh`, el caso del banco que cambia (tarea 1.1), la spec delta, y la sección del hook
      en `docs/PIEZAS.md`. Verificación: `bash scripts/verifica-reglas.sh` en verde, y el caso
      nuevo en rojo contra el `reglas.sh` sin la restricción.

## 3. El hook

- [x] 3.1 `hooks/hooks.json`: el `PostToolUse` con el matcher `Edit|Write|MultiEdit`, que llama a
      `bash "${CLAUDE_PLUGIN_ROOT}/scripts/reglas.sh" --al-escribir` con un tope de 10 s (D7, D8).
      Verificación: `claude plugin validate --strict .` y `bash scripts/autocomprueba.sh` en verde.
- [x] 3.2 La medida en ValetLavanderia, sobre una copia temporal y sin tocar el original: con la
      regla «View sin zona ni reloj» de la auditoría del 2026-12-09 añadida al `kit.conf` de la
      copia, `reglas.sh --fichero` sobre `NuevoPedidoView.kt`. Verificación: da las líneas 177, 551
      y 561, y `time` da menos de 1 s. También el tiempo con la entrada del hook por stdin.
      Las dos salidas y los dos tiempos, anotados aquí.

      Medido el 2026-12-09 en un clon de ValetLavanderia en 3548bfb (`git clone --depth 1`, en el
      scratchpad), con la regla de la auditoría añadida al `kit.conf` del clon. **No se cumple al
      pie de la letra: ver la decisión del owner, al final de esta tarea.**
      - `reglas.sh --fichero NuevoPedidoView.kt`: sale con 1 y da tres hallazgos, en las líneas
        **171, 540 y 550**: `TimeZone::of … ?: TimeZone.currentSystemDefault()` y los dos
        `.toInstant(zona)`. `time`: 0,405 s.
      - El mismo fichero, con el JSON del hook por stdin (`--al-escribir`): sale con 2, con los tres
        hallazgos y las dos líneas fijas en la salida de error. `time`: 0,422 s.
      - Por qué no son la 177, la 551 y la 561: el fichero cambió después de la auditoría. Son los
        mismos tres sitios. Medido: en `b73fc55` están en la 176, 554 y 564, y en `a93caf7` y en
        `HEAD`, en la 171, 540 y 550; ningún commit las tiene en la 177, 551 y 561. Hipótesis, sin
        comprobar: la auditoría leyó el árbol de trabajo, con cambios de otra sesión sin commitear.

      Decisión del owner (2026-12-10): cumplida. Las líneas cambiaron porque el fichero cambió
      después de la auditoría: son los mismos tres hallazgos, y tarda 0,4 s.
- [x] 3.3 En una sesión real con el plugin cargado desde el árbol (`claude --plugin-dir`), sobre un
      repositorio temporal con una `regla`:
      - un `Write` que la rompe: el agente ve el aviso en ese turno;
      - uno limpio: no ve nada;
      - el mismo `Write` pedido a un sub-agente: se anota si el aviso llega.

      Verificación: lo que se vio, anotado aquí. Si en el sub-agente no llega, va como límite en
      `docs/PIEZAS.md` (diseño, Riesgos).

      Visto el 2026-12-09 con Claude Code 2.1.339, `claude -p --plugin-dir <árbol del kit>
      --permission-mode acceptEdits --model sonnet --output-format stream-json --verbose
      --include-hook-events`, en un repositorio temporal del scratchpad con
      `regla "View sin reloj" '*View.kt' 'Clock\.System'`. Con `--plugin-dir`, el plugin del árbol
      sustituye al instalado (2.8.2): un solo `UserPromptSubmit` por sesión.
      - `Write` de `src/RelojView.kt` con `Clock.System.now()`: el `PostToolUse:Write` sale con 2 y
        el agente, en ese turno, copia el aviso entero, con `src/RelojView.kt:1 · View sin reloj` y
        las dos líneas fijas.
      - `Write` de `src/CestaView.kt` con `val total = 1`: el hook sale con 0, sin salida, y el
        agente responde «NINGUNO».
      - El `Write` de `src/OtraView.kt` pedido a un sub-agente `general-purpose`: el hook sale con 2
        y el aviso llega al sub-agente, que lo copia en su informe. El orquestador no recibe ningún
        aviso de `PostToolUse` por su cuenta: lo sabe solo porque el sub-agente lo cuenta.
      - `git status` del repositorio temporal: solo los tres ficheros escritos por los agentes.

- [x] 3.4 Por la 2.4, en una sesión real con el plugin cargado desde el árbol: un `Write` que rompe
      la regla dentro del proyecto de la sesión avisa, y uno en otro repositorio con `kit.conf` y
      `reglas()` no avisa ni carga ese `kit.conf`. Verificación: lo que se vio, anotado aquí. Si
      Claude Code no le da `CLAUDE_PROJECT_DIR` al hook de un plugin, el hook calla siempre: se
      para y decide el owner.

      Visto el 2026-12-10 con Claude Code 2.1.339, igual que la 3.3 y con `--add-dir` del otro
      repositorio, cuyo `kit.conf` declara `reglas()` y hace `touch` de un testigo al cargarse:
      - `Write` de `src/NuevaView.kt` en el proyecto de la sesión: el hook sale con 2 y el agente
        copia el aviso, con `src/NuevaView.kt:1 · View sin reloj`. Claude Code le da
        `CLAUDE_PROJECT_DIR` al hook del plugin: sin ella, el hook habría callado.
      - `Write` de `OtraView.kt` en el otro repositorio, que rompe su regla: el hook sale con 0, sin
        salida, y el testigo no existe: su `kit.conf` no se cargó.
      - La 2.4, en el banco: `✅ reglas.sh cumple los 30 casos.`, y contra una copia de `reglas.sh`
        sin la restricción, su caso sale en rojo (1 de 30).

## 4. La prosa

- [x] 4.1 `docs/PIEZAS.md`:
      - una sección del hook nuevo, con el fallo que lo motiva, su coste medido en la 3.2 y sus
        límites;
      - en `inyecta-contexto.sh`, la frase de «los dos únicos hooks» pasa a decir cuántos son y qué
        tiene que traer uno nuevo.

      `docs/FLUJO.md`: su fila en «Lo que corre de fondo». `README.md`: su fila en «Qué resuelve».
      El `context` de `openspec/config.yaml` del kit: cuántos hooks hay.
      Verificación: `grep -rn 'dos únicos hooks' docs/ README.md` no da nada;
      `grep -n 'PostToolUse' docs/PIEZAS.md docs/FLUJO.md` da las dos.

## 5. Cierre

- [x] 5.1 `claude plugin validate --strict .`, `bash scripts/autocomprueba.sh` y
      `bash scripts/verifica.sh` del kit, en verde, con su última línea anotada aquí.

      El 2026-12-09, antes de la revisión:
      - `claude plugin validate --strict .`: `✔ Validation passed`
      - `bash scripts/autocomprueba.sh`: `✅ kit sano — se puede publicar.`
      - `bash scripts/verifica.sh`: los 13 pasos en verde, y `✅ verde · toolchain: Swift 6.4 ·
        Xcode 27.0 · firmado contra el árbol verificado — no dice nada de otros toolchains.`
      - `bash scripts/verifica-reglas.sh`: `✅ reglas.sh cumple los 30 casos.`
      - El pipeline de duplicación en bash de `kit.conf`: las mismas líneas que en `HEAD`.
- [x] 5.2 `/kit-revisa`, con el presupuesto declarado antes de la primera ronda.

      Dos rondas, las dos AMBER (anotadas al final). Lo arreglado tras la ronda 2 —`git
      --literal-pathspecs` en `secretos` en lugar del prefijo `:(literal)`, y el límite de unos
      2,5 MiB de la entrada escrito en `lib-kit.sh` y `docs/PIEZAS.md`— no lo ha revisado nadie.
      Decisión del owner (2026-12-10), a la recomendación de declararlo en vez de pagar una tercera
      ronda: «adelante, continúa». Se declara con `rodaja.sh --cierra`.
      Después, el owner subió el presupuesto a 3 rondas por la 2.4: la ronda 3 ve también ese
      arreglo, y deja de hacer falta declararlo.

      Ronda 3, AMBER. Confirma que con `--al-escribir` no se carga ningún `kit.conf` que no sea el
      del proyecto de la sesión, y encuentra dos cosas:
      - El escenario «Un repositorio sin kit.conf» había quedado sin caso (lo callaba la
        restricción). Arreglado en el banco, tarea 1.1: es prueba, no código.
      - El arreglo de la ronda 2 falla con `GIT_ICASE_PATHSPECS` o `GIT_GLOB_PATHSPECS` en el
        entorno: git rechaza la combinación, y cada escritura avisa en falso «secretos no puede
        mirar». Por decisión del owner (anotada al final), `secretos` llama a git sin las variables
        `GIT_*_PATHSPECS`. Visto a mano en un repositorio con `regla_secretos`, con cada una de las
        cuatro y sin ninguna: `limpio.kt` sale con 0 y sin salida; `a[1].md` sale con 2 y nombra
        solo `src/a[1].md:1`, no `a1.md`. Contra una copia sin el arreglo, con
        `GIT_ICASE_PATHSPECS=1`, `limpio.kt` da el aviso falso. Sin caso de banco: la regla del repo
        no deja crearlo desde una ronda de revisión.
      - Y prosa: un worktree enlazado entra en los límites de `reglas.sh` y `PIEZAS.md`, el
        comentario de `reglas.sh` que decía que el hook corre en otro repositorio se corrige, y
        `proposal.md` lleva la decisión de la 2.4 bajo los dos sitios que decían lo de antes.

      Ronda 4, GREEN: el arreglo de `secretos` no pierde ningún fichero que antes viera y no
      vuelve a fallar con ninguna combinación de las cuatro variables; el caso del banco distingue.
      Sus opcionales no son de esta rodaja —una ruta con otras mayúsculas, que viene de `--solo`;
      `GIT_GLOB_PATHSPECS` y `GIT_NOGLOB_PATHSPECS` a la vez, que rompen también `verifica.sh`—,
      salvo el nombre del caso en `proposal.md`, corregido. Todo lo que se entrega lo ha visto el
      revisor.
- [x] 5.3 `/kit-acepta`, una ronda, ceñida a los casos de banco y a la salida de los comandos: el
      cambio toca `scripts/`.

      ACEPTADO: todos los criterios cumplidos con evidencia, P3 por la decisión del owner y P4 por
      lo anotado de las sesiones reales. Corrió el banco contra `scripts/` de `HEAD`: los 6 casos
      nuevos en rojo (`❌ 6 de 30`) y los 24 de antes en verde. Sin arreglos después: lo que
      entrega este cambio es lo que vio en su ronda.
- [x] 5.4 `rodaja.sh --cierra`, justo antes de archivar.

      `✅ nada sin revisar desde la última revisión: no se escribe nada en el acuerdo.`

## Workflow follow-up

- Archivar sincronizando las specs y commitear por la puerta.
- Sacar versión y empujar, solo si el owner lo pide.

- Presupuesto del revisor: 1 ronda
- Ronda 1 del revisor: AMBER · acuerdo 7366fce6
- Decisión del owner (2026-12-10): segunda ronda del revisor, sobre el arreglo de seguridad de la ronda 1.
- Presupuesto del revisor: 2 rondas
- Ronda 2 del revisor: AMBER · acuerdo 071d7609
- Decisión del owner (2026-12-10), después de la ronda 2 del revisor, por seguridad: la 2.4 cambia código fuera del presupuesto; sube a 3 rondas.
- Presupuesto del revisor: 3 rondas
- Ronda 3 del revisor: AMBER · acuerdo b421020a
- Decisión del owner (2026-12-10), después de la ronda 3 del revisor: se arregla en reglas.py el fallo con `GIT_ICASE_PATHSPECS`/`GIT_GLOB_PATHSPECS` que trajo el arreglo de la ronda 2, y el revisor lo ve en una cuarta ronda.
- Presupuesto del revisor: 4 rondas
- Ronda 4 del revisor: GREEN · acuerdo 8ba26e24
- Ronda 1 del juez: ACEPTADO · comportamiento: no
