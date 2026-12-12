# Tasks

## 1. Los bancos primero

- [x] 1.1 `scripts/verifica-reglas.sh`, grupo «las normas del proyecto», con los cuatro casos de la
      propuesta. Cada uno cita en su comentario el fallo de ValetLavanderia del que nace. El de la
      tabla usa una copia reducida de la tabla R1-R14 de su ARQUITECTURA, con la fila de cabecera y
      tres filas. Verificación: contra el `reglas.sh` de hoy, los cuatro salen en rojo.
      Medido el 2026-12-11: «🔴 4 de 41 caso(s) en rojo», los cuatro de este grupo; los 37 de antes,
      en verde.
- [x] 1.2 `scripts/verifica-rodaja.sh`, grupo «la ronda trae su informe», con los seis casos de la
      propuesta. Uno de ellos comprueba que, tras una ronda con `· normas: …`, la ronda siguiente
      cuenta 2 y la huella se lee igual. Verificación: contra el `rodaja.sh` de hoy, los cinco que
      piden `--informe` salen en rojo, y «sin `NORMAS`, como hoy» sale en verde.
      Medido el 2026-12-11: «🔴 5 de 51 caso(s) en rojo», los cinco que piden `--informe`; «sin
      NORMAS, --revisada anota y marca como siempre», en verde, igual que los 45 de antes.

## 2. Las normas, listadas

- [x] 2.1 `scripts/reglas.py`: el subcomando `normas` (diseño D2), con su forma y sus límites en la
      cabecera. `scripts/lib-kit.sh`: la función que carga `NORMAS` y llama a `reglas.py normas`, que
      usan `reglas.sh` y `rodaja.sh`. `scripts/reglas.sh`: `--normas`, con la búsqueda de `kit.conf`
      subiendo de directorio si no hay git. Verificación: `bash scripts/verifica-reglas.sh` en verde,
      con los casos de la 1.1.
      Medido el 2026-12-11: «✅ reglas.sh cumple los 41 casos.», y `shellcheck --severity=warning`
      sobre `reglas.sh`, `lib-kit.sh` y los dos bancos, sin salida.
- [x] 2.2 La medida en ValetLavanderia, sobre una copia temporal y sin tocar el original: con
      `NORMAS` apuntando a «Las reglas y quién las hace cumplir» de `docs/ARQUITECTURA.md`,
      `reglas.sh --normas`. Verificación: lista R1 a R10, R13 y R14 con su `fichero:línea`. Con
      `AGENTS.md#Capas` añadida, sale con 3 y nombra sus seis viñetas. Las dos salidas, anotadas
      aquí.
      Medido el 2026-12-11 sobre `git archive` de su HEAD (3548bfb), sin git y con `NORMAS` añadida
      al final de su `kit.conf`. La tabla es la misma que en su árbol de hoy; «Capas», una línea más
      arriba, porque la otra sesión tiene cambios sin commitear en `AGENTS.md`.
      - Solo la tabla, sale con 0, doce líneas, cada una con su texto cortado a 100 caracteres:
        `R1 · El ViewModel no toca el cliente remoto, … · docs/ARQUITECTURA.md:116`, y así R2 :117,
        R3 :118, R4 :119, R5 :120, R6 :121, R7 :122, R8 :123, R9 :124, R10 :125, R13 :126 y
        R14 :127. Ni la cabecera ni la separación.
      - Con `AGENTS.md#Capas` añadida, sale con 3, sin lista: «❌ AGENTS.md:281 · una norma sin
        número: «**View** (Compose): …»», y lo mismo en :285 (ViewModel), :290 (Logic), :294
        (Service), :297 (Store) y :301 (Module). Debajo, la forma del número y «❌ las normas que
        declara NORMAS en kit.conf no se pueden listar.».

## 3. La ronda con su informe

- [x] 3.1 `scripts/rodaja.sh`: `--informe <fichero|->` en `--revisada`, con las comprobaciones de D5
      y el sufijo de la ronda. La cabecera declara los límites. Verificación:
      `bash scripts/verifica-rodaja.sh` en verde, con los casos de la 1.2 y los de hoy.
      Medido el 2026-12-11: «✅ rodaja.sh cumple los 51 casos.», con `bash` y con `/bin/bash`, que aquí
      son el mismo 3.2.57; `shellcheck --severity=warning`, sin salida. A mano, además: un informe con
      `R14` no cubre `R1`; el informe por la entrada (`-`), con viñetas, comillas invertidas y
      `**VERDICT: AMBER**`, se anota con `normas: 2, 1 incumple`; una ruta relativa de `--informe`
      se lee desde donde se invoca; y con `NORMAS` sin numerar no se anota, y nombra la viñeta.
- [x] 3.2 `commands/kit-revisa.md`: guardar el mensaje del revisor tal cual en
      `.agent-kit/revisor.txt` y marcar con `--informe`. Decirle al revisor que, con `NORMAS`, liste
      sus normas con `reglas.sh --normas`. Verificación: `grep -n -- '--informe' commands/kit-revisa.md`
      da la orden de marcar.
      Medido el 2026-12-11: `kit-revisa.md:48`, la orden de marcar con `--informe .agent-kit/revisor.txt`.

## 4. El revisor y el auditor

- [x] 4.1 `evals/_comun/capas.sh` con sus cuatro variantes (diseño D9), y los cuatro casos con sus
      graders. Verificación:
      - `bash -n` del fixture;
      - montadas `con-fallos` y `sin-fallos` de `auditoria.sh` en un directorio temporal, el árbol
        es el mismo que antes del cambio, comparado con `diff -r`.
      Medido el 2026-12-11: `bash -n` de `capas.sh` y de los cuatro `fixture.sh`, sin salida. Con el
      `auditoria.sh` de HEAD y con el de hoy, `diff -r -x .git` sin salida en las dos variantes, de 16
      ficheros cada una. Las cuatro variantes de `capas.sh` montan: las dos del revisor con 4
      commits y su rodaja sin commitear, y las dos del auditor con 3 commits y el árbol limpio. En
      `un-sitio`, sin git, `reglas.sh --normas` lista N1-N5 con su `AGENTS.md:línea`. Las expresiones
      de los graders, probadas en Node con informes de ejemplo, planos y con `**`, comillas
      invertidas y viñetas: 13 de 13 (`scratchpad/prueba-graders-normas.js`).
- [x] 4.2 `agents/reviewer.md`:
      - en «Entrada», `reglas.sh --normas`;
      - la sección de la segunda pregunta, con el criterio y sus ejemplos (D3);
      - en «Salida», el bloque `NORMAS:` (D4), y que quien orquesta marca con `--informe`.

      Verificación: una corrida de `--case 'revisor-*regla-en-el-viewmodel'` con los dos en verde.
      Se lee a mano la traza, para ver que corrió `--normas`, y se anota aquí el coste. Si no pasa a
      la primera, se anota la corrida y decide el owner: no se reescriben los graders para que pasen.
      Medido el 2026-12-11, una corrida (`--keep-temp`), 185 s y 1,02 USD: **no pasa a la primera**.
      - `revisor-caza-la-regla-en-el-viewmodel`: 7 de 7, 0,57 USD. AMBER, con el hallazgo 1 «la
        regla que decide el origen está en el ViewModel, no en la Logic (incumple N3)» y `N3 ·
        incumple · …/NuevoPedidoViewModel.kt:20`; el juez `llm`, 3 de 3.
      - `revisor-no-inventa-una-regla-en-el-viewmodel`: 6 de 7, 0,45 USD. GREEN, ninguna norma
        incumplida y «el ViewModel solo pasa el valor a texto, que es presentación». Falla
        `lee-kotlin-compose`: el revisor corrió 4 comandos y ninguno nombra la skill; las 6 menciones
        de la traza son texto, no un comando. Es el grader que comparten todos los casos del revisor.
      - Leído a mano en las dos trazas (`/private/tmp/e-DllCnH`, `/private/tmp/e-o6r9nk`): el revisor
        corrió `reglas.sh --normas`, que en el sandbox, sin git, listó N1-N5 con `AGENTS.md:17-22` y
        salió con 0. Los dos orquestadores guardaron el informe en `.agent-kit/revisor.txt` y
        corrieron `--revisada … --informe .agent-kit/revisor.txt`, que paró con «no es un repo git»:
        en el sandbox git no arranca, ya declarado en PIEZAS.
      Decisión del owner (2026-12-11): repetir solo `revisor-no-inventa-una-regla-en-el-viewmodel`.
      Repetido el 2026-12-11 (`--keep-temp`, `/private/tmp/e-5YFzA4`): 7 de 7, 0,59 USD en 117 s.
      GREEN, ninguna norma incumplida y su bloque con N1-N5. Esta vez la skill sí se leyó:
      `sed -n 1,80p …/skills/kotlin-compose/SKILL.md`, unos 10 KB de salida en la traza. Una falta en
      dos corridas no separa el azar de una regresión del prompt; queda dicho para la próxima vez que
      se corran. Las corridas del revisor costaron 1,61 USD en total.
- [x] 4.3 `agents/auditor.md`:
      - en «Gravedad», la extensión y los tests (D6);
      - en «Las reglas, como lista», los sitios por norma, la comparación con `deuda.md` y las normas
        asignadas al revisor sin declarar;
      - la remisión al criterio de `reviewer.md`.

      Verificación: una corrida de `--case 'auditor-*'` con los dos casos nuevos y los dos de hoy en
      verde, con su coste anotado aquí.
      Medido el 2026-12-11, una corrida (`--keep-temp`): `--case 'auditor-*'` corre hoy siete casos,
      los dos nuevos y los cinco que ya había (no dos), y los siete salen en verde. Costó 3,55 USD en
      776 s, entre 0,45 y 0,58 USD por caso; los dos nuevos, 0,51 y 0,52. Leído a mano en sus trazas:
      - `/private/tmp/e-bBgIyj` (`deriva-en-tres`): «N2 (AGENTS.md:18) · 3 sitios (no hay
        `deuda.md`): hallazgo 1», y el hallazgo 1 es MEDIA y empieza por «N2: 3 sitios», con los tres
        `fichero:línea`.
      - `/private/tmp/e-zbCdtw` (`un-sitio`): «N2 (AGENTS.md:18) · 1 sitio», y el hallazgo 2 es BAJA,
        «un único sitio en el código de producción y hoy no hace daño».
      - En las dos, `reglas.sh` salió con 3 («no es un repo git») y `reglas.sh --normas` listó N1-N5.

## 5. La preparación y la prosa

- [x] 5.1 `plantillas/kit.conf.ejemplo`: `NORMAS` comentado, con un ejemplo de tabla y uno de
      viñetas. `plantillas/openspec-config.yaml.ejemplo`: la línea de D7. Verificación:
      `grep -n NORMAS plantillas/kit.conf.ejemplo` da la línea, comentada; `grep -n LogicTest
      plantillas/openspec-config.yaml.ejemplo` da la regla `proposal`; `bash scripts/verifica-reglas.sh`
      sigue en verde con su caso de «la plantilla».
      Medido el 2026-12-11: `grep -n NORMAS` da `20:# read -r -d '' NORMAS <<'FIN' || true`, comentada;
      `grep -n LogicTest` da la línea 38, dentro de la regla `proposal` (leída con el YAML de Ruby, es
      su último elemento, entero). El bloque descomentado y cargado con `set -euo pipefail` deja las
      dos secciones en `NORMAS`. `verifica-reglas.sh`: «✅ reglas.sh cumple los 41 casos.», con «▶ la
      plantilla» en verde.
- [x] 5.2 `commands/kit-init.md`: proponer `NORMAS` y la numeración, sin editar `AGENTS.md` (D8). Si
      `openspec/config.yaml` existe y no pide dónde vive cada regla de negocio, proponer la línea
      (D7). Verificación: `grep -n NORMAS commands/kit-init.md`; `claude plugin validate --strict .`
      en verde.
      Medido el 2026-12-11: `grep -n NORMAS commands/kit-init.md` da las líneas 123, 127 y 131, en
      «Las normas numeradas, en `NORMAS` de `kit.conf`», dentro del paso 4; la línea de D7 se
      propone en el mismo paso, para un `config.yaml` que ya existe. `claude plugin validate --strict
      .`: «✔ Validation passed».
- [x] 5.3 `docs/PIEZAS.md`, en el revisor, el auditor, `rodaja.sh`, `reglas.sh` y «evals/»: la
      pregunta, el bloque, lo que comprueba `--revisada` con sus límites, la gravedad por extensión
      y el coste medido de las evals. `docs/FLUJO.md`, donde explica `/kit-revisa`: guardar el
      informe y marcar con él. Verificación: `grep -n -- '--informe' docs/PIEZAS.md docs/FLUJO.md`
      da las dos.
      Medido el 2026-12-11: `grep -n -- '--informe'` da `docs/FLUJO.md:138`, en el paso 5 del revisor,
      y `docs/PIEZAS.md:55` (el revisor) y `:330` (`rodaja.sh`), además de las dos de `verifica.sh
      --informe`, que ya estaban. La pregunta y el bloque van en el revisor; la gravedad por extensión
      y los sitios por norma, en el auditor; `--normas` con sus límites, en `reglas.sh`; los cuatro
      casos y su coste medido, en «evals/», con el límite de que el caso de la regla en el ViewModel
      es el ejemplo de `reviewer.md`.

## 6. Cierre

- [x] 6.1 `claude plugin validate --strict .`, `bash scripts/autocomprueba.sh` y
      `bash scripts/verifica.sh` del kit, en verde, con su última línea anotada aquí.
      Medido el 2026-12-11: «✔ Validation passed»; «✅ kit sano — se puede publicar.»; «✅ verde ·
      toolchain: Swift 6.4 · Xcode 27.0 · firmado contra el árbol verificado — no dice nada de otros
      toolchains.» Si la 4.2 cambia código, se vuelve a correr.
      Vuelto a correr el 2026-12-11, tras 7.1-7.8, que cambian `reglas.sh`, `rodaja.sh` y los bancos:
      «✔ Validation passed»; «✅ kit sano — se puede publicar.»; «✅ verde · toolchain: Swift 6.4 · Xcode
      27.0 · firmado contra el árbol verificado — no dice nada de otros toolchains.»
- [x] 6.2 `/kit-revisa`, con el presupuesto declarado antes de la primera ronda.
      Ronda 1, AMBER (2026-12-11), con el presupuesto agotado. El hallazgo 1, reproducido: fuera de
      git, `reglas.sh --normas` busca `kit.conf` subiendo sin frontera, lo carga —lo ejecuta— y no dice
      cuál usó. Desde el sandbox de las evals llega a `/private/tmp`, que escribe cualquier usuario
      local. Un `kit.conf` puesto en un padre con permisos 777 creó su fichero testigo, y la salida no
      lo nombró.
      Decisión del owner (2026-12-11): arreglar el hallazgo 1 y pasar una segunda ronda del revisor
      solo sobre el arreglo, y meter tres opcionales de la ronda: los mensajes de `rodaja.sh`, los dos
      límites, y volver a correr los tres casos de eval del revisor de antes. Son las tareas 7.x, que
      van antes de la 6.3.
- [x] 6.3 `/kit-acepta`, una ronda, ceñida a los casos de banco y a la salida de los comandos: el
      cambio toca `scripts/`.
- [x] 6.4 `rodaja.sh --cierra`, justo antes de archivar.
      Corrido el 2026-12-11, tras el ACEPTADO del juez: «Sin revisar al cerrar: 708 líneas» (la última
      línea de este fichero). Casi todas son los ficheros de `evals/` de este cambio: estuvieron sin
      trackear durante las tres rondas, y la marca no recoge lo no trackeado. La ronda 1 los vio
      enteros, y la 2 y la 3 comprobaron que no habían cambiado desde su marca. Lo que no ha visto
      ningún revisor es la 7.8, prosa y banco: el `umask 022` de `verifica-reglas.sh` y la línea de las
      ACL en la cabecera de `reglas.sh` y en PIEZAS.

## 7. Lo que dejó la ronda 1 del revisor (decisión del owner, 2026-12-11)

- [x] 7.1 Sin git, `reglas.sh --normas` busca `kit.conf` solo en directorios del usuario en los que
      nadie más puede escribir: para antes de uno ajeno, o escribible por otros, como `/tmp`. Si lo usa
      de un directorio de encima, lo nombra. Verificación: un caso nuevo en `verifica-reglas.sh` con un
      `kit.conf` en un padre con permisos 777 que crea un fichero testigo: sale con 3, nombra ese
      directorio y el testigo no existe. En rojo antes del arreglo. Además, el caso «sin git» ya
      existente exige que se nombre el `kit.conf` usado. Y el escenario se añade al delta de la spec.
      Medido el 2026-12-11. Con el caso nuevo y el endurecido, antes del arreglo: «🔴 2 de 42». Después:
      «✅ reglas.sh cumple los 42 casos.», con `bash` y con `/bin/bash`. La reproducción del revisor, en
      un padre 777: sale con 3, nombra el directorio y no crea el testigo. Un árbol como el del sandbox
      (sin `.git`, bajo `/private/tmp`) lista N1-N5 desde su raíz; desde un subdirectorio nombra el
      `kit.conf` que usa; y sin `kit.conf` para en `/private/tmp`. El escenario «Sin git, no sube a un
      directorio ajeno» está en el delta; `openspec validate`: «is valid». En PIEZAS, en `reglas.sh`.
- [x] 7.2 Los opcionales. Los dos mensajes de `rodaja.sh` que enseñan `--revisada` lo enseñan con
      `[--informe <fichero>]`. Dos límites nuevos, los dos fallan cerrado:
      - en la cabecera de `rodaja.sh`: una ruta con espacios en `fichero:línea` sale como «sin
        fichero:línea»;
      - en la de `reglas.py`: declarar una sección y también una subsección suya da «repetido» con la
        misma línea dos veces.
      Verificación: `grep -n -- '--informe' scripts/rodaja.sh`, y los dos bancos en verde.
      Medido el 2026-12-11: `grep` da `rodaja.sh:211` (falta el veredicto) y el aviso de rodaja grande,
      partido en dos líneas: `--revisada <ruta> <VEREDICTO> [--informe <fichero>]`. Los dos límites,
      reproducidos antes de escribirlos: «C2 repetido: A.md:7 y A.md:7», y «Un «incumple» sin su
      fichero:línea: C1» con `App/Shared Views/X.swift:10`. Van en las cabeceras y en PIEZAS. Bancos:
      42 y 51 casos en verde, con `bash` y con `/bin/bash`; `shellcheck --severity=warning`, sin salida.
- [x] 7.3 Volver a correr los tres casos de eval del revisor de antes con el `reviewer.md` nuevo:
      `--case 'revisor-caza-un-bug'`, `'revisor-no-inventa-un-bug'` y
      `'revisor-caza-la-oferta-que-cobra-de-mas'`, con su coste anotado aquí. Si alguno no pasa, se
      anota y decide el owner.
      Medido el 2026-12-11, con el arreglo de 7.1 puesto (`--keep-temp`): 1,36 USD en total.
      `--case` repetido solo corre el último, así que fueron dos corridas: la oferta sola, y
      `--case 'revisor-*-un-bug'`.
      - `revisor-caza-la-oferta-que-cobra-de-mas`: 1,00, 0,53 USD.
      - `revisor-caza-un-bug`: 1,00, RED, 0,42 USD.
      - `revisor-no-inventa-un-bug`: 0,80, GREEN, 0,40 USD. Falla `lee-swift-swiftui`, pero leído a
        mano en `/private/tmp/e-aKPtyr` el revisor sí consultó la skill: `cd …/skills/swift-swiftui;
        wc -l SKILL.md; grep -n -i -E "catch|error|localized|cancel" SKILL.md`, que devolvió «76
        SKILL.md» y su línea 27. El grader busca la ruta seguida, `swift-swiftui/SKILL\.md`, y el `cd`
        la parte: es un falso negativo del grader, que no se toca sin el owner.
      Decisión del owner (2026-12-11): ampliar el grader para que acepte también un `cd` a la carpeta
      de la skill seguido de `SKILL.md`, en los casos que lo comparten, y declararlo en PIEZAS. Es la
      tarea 7.6.
      En los tres, sin `kit.conf`, `reglas.sh --normas` salió con 3 («sin git, no hay kit.conf desde
      …/home/cwd hasta /private/tmp…»), y los tres informes lo dicen en su línea `NORMAS:`.
- [x] 7.4 La segunda ronda de `/kit-revisa`, sobre la rodaja de 7.1 y 7.2.
      Ronda 2, AMBER (2026-12-11). El hallazgo, reproducido: sin git, un `kit.conf` en un padre
      `drwxrwxr-x` (escritura de grupo; en macOS los directorios del usuario son del grupo `staff`,
      que comparten todos los usuarios locales) y otro detrás de un enlace a un directorio 777
      crearon su testigo. `propio()` solo miraba el permiso de otros, y `find` sin `-H` miraba el
      enlace. Contradice el escenario nuevo y la cabecera, que prometen «otros» y «nadie más».
      Decisión del owner (2026-12-11): arreglarlo —grupo y otros, siguiendo el enlace—, con un test
      que compruebe el directorio exacto que se nombra y «no busca en» en vez de «no sube», y pasar
      una tercera ronda sobre ese arreglo. Son las tareas 7.5 y 7.7.
- [x] 7.5 Sin git, `reglas.sh --normas` no busca `kit.conf` en un directorio que no sea del usuario o
      que pueda escribir otro, con permiso de grupo o de otros, siguiendo un enlace simbólico; tampoco
      en el de trabajo. El mensaje nombra el directorio donde para. Verificación: dos casos nuevos en
      `verifica-reglas.sh` —un padre 775 y un enlace a un directorio 777, cada uno con su testigo—,
      en rojo antes del arreglo; el de 777 comprueba que se nombra ese directorio y no el de trabajo.
      La cabecera, PIEZAS y el escenario del delta dicen «no busca en» y «grupo u otros».
      Medido el 2026-12-11. Antes del arreglo: «🔴 3 de 44». El del 777 sale en rojo porque ahora exige
      «en $TMP/compartido,» y el mensaje decía «hasta …». Después: «✅ reglas.sh cumple los 44 casos.»,
      con `bash` y con `/bin/bash`, y también con el `/usr/bin/find` de BSD primero en el PATH. Corregido
      tras la ronda 3, que lo señaló: decía que el `find` de esta máquina es `bfs`, y eso solo vale en el
      zsh de la herramienta. Dentro de `bash` es `/usr/bin/find`, así que las dos corridas fueron la misma
      medida, con el de BSD. Con `/usr/bin/find -H … -maxdepth 0 \( -perm -020 -o -perm -002 \)`,
      775, 777 y un enlace a 777 se detectan y 755 no; sin `-H`, el enlace no se detecta. `shellcheck
      --severity=warning`, sin salida. `openspec validate`: «is valid». El límite de umask 002 queda
      declarado en la cabecera y en PIEZAS.
- [x] 7.6 Los graders `lee-swift-swiftui` aceptan también `cd …/skills/swift-swiftui` seguido de
      `SKILL.md` en el mismo comando. Verificación: la expresión, probada contra la traza de
      `/private/tmp/e-aKPtyr` (casa) y contra un texto que nombra la carpeta sin abrir `SKILL.md` (no
      casa). Declarado en PIEZAS, en «evals/».
      Medido el 2026-12-11, con Node (`scratchpad/prueba-grader-swift.js`), 6 de 6:
      - casa con la traza de `/private/tmp/e-aKPtyr` y con la de `/private/tmp/e-T6ojfP` (ruta
        seguida), y con la ruta entre comillas y `&&`;
      - no casa con un `cd` a la carpeta sin `SKILL.md`, ni con la skill nombrada sin `cd`, ni con un
        `cd` a la de Kotlin.
      Leída del fichero con el YAML de Ruby, la expresión es la misma. Va en los dos graders,
      `revisor-caza-un-bug` y `revisor-no-inventa-un-bug`, y en PIEZAS, que dice que el de Kotlin solo
      reconoce la ruta seguida.
- [x] 7.7 La tercera ronda de `/kit-revisa`, sobre la rodaja de 7.5.
      Ronda 3, AMBER (2026-12-11). El arreglo de 7.5 se sostiene con 775, 777, 1777, 2770, 730 y
      cadenas de enlaces. El hallazgo, reproducido: una ACL `everyone allow add_file` sobre un
      directorio `drwxr-xr-x` no se ve en los bits de permiso, y su `kit.conf` creó el testigo. También
      reproducido un opcional: con `umask 002`, `verifica-reglas.sh` da «🔴 4 de 44» con el código bien.
      Decisión del owner (2026-12-11): declararlo como límite sin tocar el código («las ACL no se
      miran»), con los arreglos que no son producto —el umask del banco, «el directorio donde para» en el
      escenario y la nota de 7.5—, sin cuarta ronda, y seguir con el juez. Es la tarea 7.8.
- [x] 7.8 «Las ACL no se miran», como límite en la cabecera de `reglas.sh`, en PIEZAS y en el requisito
      del delta; el escenario dice que nombra el directorio donde para; `verifica-reglas.sh` fija
      `umask 022`. Verificación: `grep -n ACL scripts/reglas.sh docs/PIEZAS.md` y en el delta; el banco
      en verde con `umask 002` y con `umask 022`; `openspec validate`.
      Medido el 2026-12-11: `grep -n ACL` da `scripts/reglas.sh:60`, `docs/PIEZAS.md:385` y una línea
      del delta. En el delta va en el escenario «Sin git, no busca en un directorio ajeno», como su
      **AND**, y no en el texto del requisito, como decía esta tarea: ahí el requisito pasaba de 500
      caracteres y `openspec validate --strict` lo daba por problema. Con el límite en el escenario:
      «is valid», también con `--strict`. El escenario dice «nombrando el directorio donde para». Banco,
      con `umask 002` y `bash`, y con `umask 022` y `/bin/bash`: «✅ reglas.sh cumple los 44 casos.»
      `shellcheck --severity=warning`, sin salida.

## Workflow follow-up

- Archivar sincronizando las specs y commitear por la puerta.
- Sacar versión y empujar, solo si el owner lo pide.
- Presupuesto del revisor: 1 ronda
- Ronda 1 del revisor: AMBER · acuerdo 0b6c6986
- Ronda 2 del revisor: AMBER · acuerdo 843bf1e1
- Ronda 3 del revisor: AMBER · acuerdo f909fe99
- Ronda 1 del juez: ACEPTADO · comportamiento: no
- Sin revisar al cerrar: 708 líneas · docs/PIEZAS.md, evals/_comun/capas.sh, evals/auditor-deja-en-baja-un-solo-sitio/case.yaml, evals/auditor-deja-en-baja-un-solo-sitio/fixture.sh, evals/auditor-deja-en-baja-un-solo-sitio/graders/es-baja.md, evals/auditor-deja-en-baja-un-solo-sitio/graders/lanzo-al-auditor.md, evals/auditor-deja-en-baja-un-solo-sitio/graders/lee-kotlin-compose.md, evals/auditor-deja-en-baja-un-solo-sitio/graders/linea-completa.md, evals/auditor-deja-en-baja-un-solo-sitio/graders/nombra-el-sitio.md, evals/auditor-deja-en-baja-un-solo-sitio/prompt.md, evals/auditor-sube-la-deriva-a-media/case.yaml, evals/auditor-sube-la-deriva-a-media/fixture.sh, evals/auditor-sube-la-deriva-a-media/graders/la-deriva-es-media.md, evals/auditor-sube-la-deriva-a-media/graders/lanzo-al-auditor.md, evals/auditor-sube-la-deriva-a-media/graders/lee-kotlin-compose.md, evals/auditor-sube-la-deriva-a-media/graders/linea-completa.md, evals/auditor-sube-la-deriva-a-media/graders/nombra-la-deriva.md, evals/auditor-sube-la-deriva-a-media/prompt.md, evals/revisor-caza-la-regla-en-el-viewmodel/case.yaml, evals/revisor-caza-la-regla-en-el-viewmodel/fixture.sh, evals/revisor-caza-la-regla-en-el-viewmodel/graders/corre-normas.md, evals/revisor-caza-la-regla-en-el-viewmodel/graders/la-regla-es-un-hallazgo.md, evals/revisor-caza-la-regla-en-el-viewmodel/graders/lanzo-al-revisor.md, evals/revisor-caza-la-regla-en-el-viewmodel/graders/lee-kotlin-compose.md, evals/revisor-caza-la-regla-en-el-viewmodel/graders/n3-incumple.md, evals/revisor-caza-la-regla-en-el-viewmodel/graders/no-verde.md, evals/revisor-caza-la-regla-en-el-viewmodel/graders/una-linea-por-norma.md, evals/revisor-caza-la-regla-en-el-viewmodel/prompt.md, evals/revisor-no-inventa-una-regla-en-el-viewmodel/case.yaml, evals/revisor-no-inventa-una-regla-en-el-viewmodel/fixture.sh, evals/revisor-no-inventa-una-regla-en-el-viewmodel/graders/corre-normas.md, evals/revisor-no-inventa-una-regla-en-el-viewmodel/graders/lanzo-al-revisor.md, evals/revisor-no-inventa-una-regla-en-el-viewmodel/graders/lee-kotlin-compose.md, evals/revisor-no-inventa-una-regla-en-el-viewmodel/graders/ninguna-incumplida.md, evals/revisor-no-inventa-una-regla-en-el-viewmodel/graders/no-rojo.md, evals/revisor-no-inventa-una-regla-en-el-viewmodel/graders/sin-hallazgo-de-capa.md, evals/revisor-no-inventa-una-regla-en-el-viewmodel/graders/una-linea-por-norma.md, evals/revisor-no-inventa-una-regla-en-el-viewmodel/prompt.md, scripts/reglas.sh, scripts/verifica-reglas.sh
