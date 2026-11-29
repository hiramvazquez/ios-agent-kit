## 1. Al cerrar

- [x] 1.1 `scripts/lib-kit.sh`: la expresión de la línea `- Sin revisar al cerrar: ` junto a las de
      ronda y presupuesto, y `huella_acuerdo` la excluye (diseño §4). Verificación: `bash -n` y
      shellcheck.
      *(2026-11-28: `RE_SIN_REVISAR`, y `huella_acuerdo` la excluye. `bash -n` y shellcheck,
      limpios.)*
- [x] 1.2 `scripts/rodaja.sh --cierra [<cambio>]`: con el mismo suelo, la misma frontera y los
      mismos ficheros nuevos que la rodaja de ese cambio. Sin nada, lo dice y no escribe. Con
      algo, escribe la línea con líneas y ficheros donde van las rondas, y pone la marca (diseño
      §1, §2). La cabecera declara el modo y que no decide si faltaba una pasada. Verificación:
      `bash -n`, shellcheck, y la 1.3.
      *(2026-11-28: hecho; sin cambio, se niega y pide la ruta. Al probarlo salió que la rodaja
      contaba como ficheros nuevos los de `.agent-kit/` —la marca del propio kit— en un repositorio
      que no los ignora, y que `--cierra` los habría declarado como código sin revisar. En la causa:
      la rodaja usa ahora la frontera de `ficheros_entregados` —fuera `openspec/`, `.agent-kit/` y
      `.claude/`— en el diff, en el aviso del archivado y en los ficheros de `--cierra`.)*
      *(2026-11-28: lo que `--cierra` compartía con `--revisada` —poner la marca y anotar una línea
      en el acuerdo— estaba copiado; ahora son `marca_aqui` y `anota`, que usan los dos.)*
- [x] 1.3 `scripts/verifica-rodaja.sh`, un caso por criterio de `--cierra`:
      - sin nada pendiente, no escribe y sale con 0;
      - con líneas pendientes, la línea en `tasks.md`, la marca puesta y la rodaja siguiente
        vacía;
      - sin `tasks.md`, en `proposal.md`;
      - lo de `openspec/` no cuenta;
      - la línea no cambia las rondas ni la huella.

      Verificación: banco en verde, también con `/bin/bash` 3.2; contra la versión anterior
      fallan estos casos, y solo estos.
      *(2026-11-28: `✅ rodaja.sh cumple los 37 casos.`, también con `/bin/bash` 3.2; siete nuevos.
      Contra la versión anterior fallan seis, los nuevos de comportamiento; el séptimo, «la línea no
      es una ronda», es una guarda, y con la anterior no hay `--cierra` que escriba. Contra un
      mutante cuya huella cuenta la línea de cierre, falla su caso. La función que lee rondas y
      huella pasaba en vacío al principio: con `pipefail`, `rondas_cambio` sale con 1 sin
      presupuesto y el `&&` cortaba; ahora no se encadena, y la comparación exige que no esté
      vacía.)*
      *(2026-11-28, tras la ronda 1 del revisor, RED, por decisión del owner con segunda ronda, tres
      arreglos con un caso de banco cada uno:*
      *- las líneas se contaban con `grep '^[+-][^+-]'`, que se salta las viñetas de markdown, las
        vacías y los cambios de modo; ahora `git diff --numstat` (`lineas`), y el aviso salta por
        ficheros, no por líneas;*
      *- la frontera había salido más ancha que la de la firma —también fuera `.claude/`— y un
        permiso nuevo en un `.claude/settings.json` en git no llegaba al revisor; vuelve a ser la de
        la firma, fuera solo `openspec/` y `.agent-kit/`;*
      *- con un fichero nuevo sin stagear, la marca de `--cierra` no lo guardaba y el cambio
        siguiente volvía a avisar; ahora se niega y pide stagearlo. Escrito en la spec y en el
        diseño.*
      *41 casos, también con `/bin/bash` 3.2. Contra la versión de la ronda 1 fallan los cuatro
      nuevos y el del aviso, este por el texto del mensaje; contra HEAD, los nueve nuevos de
      comportamiento.)*
      *(2026-11-28, tras la ronda 2 del revisor, AMBER, por decisión del owner con tercera ronda:*
      *- código: sin marca, la rodaja y `--cierra` cuentan desde el principio del cambio, no desde
        HEAD —daban un «nada» sobre código commiteado sin revisar—; y `--cierra` nombra los
        ficheros sin trackear de `.claude/` en vez de callar, sin obligar a stagearlos, porque
        pueden ser ajustes locales;*
      *- texto: la pasada va antes de `--cierra`, que mueve la marca —en su salida, en la spec y en
        FLUJO—; el aviso sin `--cierra` llega solo si el siguiente no ha commiteado su propuesta,
        en la spec y en el diseño; y el diseño ya no dice que `--cierra` no exagere.*
      *45 casos, también con `/bin/bash` 3.2; tres nuevos, que fallan contra la versión de la
      ronda 2, más el de un cambio de modo solo, que caza un aviso que saltara por líneas.)*

## 2. La rodaja no cruza un archivado

- [x] 2.1 `scripts/rodaja.sh`: con cambio en curso, sin principio conocido y una marca, si en
      `<marca>..HEAD` hay commits que añaden un `openspec/changes/archive/*/proposal.md`, el suelo
      es el último, y avisa de las líneas de antes, con los cambios y los ficheros. Con cero líneas
      no avisa (diseño §3). Verificación: `bash -n`, shellcheck, y la 2.2.
      *(2026-11-28: hecho, con `--no-renames`, para que un cambio commiteado antes y movido después
      cuente como archivado. `bash -n` y shellcheck, limpios.)*
- [x] 2.2 `scripts/verifica-rodaja.sh`:
      - un archivado con código sin revisar tras la marca, y el cambio siguiente sin propuesta
        commiteada: la rodaja no lo trae, avisa con sus números y trae entero lo del cambio
        siguiente;
      - el mismo archivado cerrado antes con `--cierra`: sin aviso.

      El escenario de hoy, «un archivado entre la marca y el cambio siguiente», cambia con la spec:
      su caso de banco se reescribe a lo nuevo y se dice aquí. Verificación: banco en verde,
      también con `/bin/bash` 3.2.
      *(2026-11-28: el caso de hoy afirmaba que la rodaja seguía trayendo «el código commiteado
      desde la marca»; esa mitad sale, y la de la spec del archivado queda. Dos casos nuevos: el del
      aviso, con «1 líneas de cambio-anterior» y `hecho.txt`, y el del archivado cerrado con
      `--cierra`, sin aviso. Los dos fallan contra la versión anterior.)*

## 3. La norma

- [x] 3.1 `docs/FLUJO.md`, en «Archivar»: `--cierra` antes de archivar, qué escribe y que no decide
      si faltaba una pasada. `commands/kit-ciclo.md` (paso 6) y `commands/kit-revisa.md` remiten
      ahí, sin repetirla. `docs/PIEZAS.md`, en la sección de `rodaja.sh`: el modo nuevo y el suelo en
      el archivado. Verificación: `grep -rn 'cierra' docs commands` da la norma en un solo sitio.
      *(2026-11-28: la norma, en `FLUJO.md:210-222`; `kit-ciclo.md:52` y `kit-revisa.md` remiten a
      «Archivar»; `PIEZAS.md` describe el modo y enlaza la norma. El `grep` da además el
      `--revisada … cierra una ronda` de `PIEZAS.md:196`, que es otra cosa.)*

## 4. Cierre

- [x] 4.1 `bash scripts/verifica.sh` del kit en verde.
      *(2026-11-28: los 12 pasos en verde, `verificado: 2026-11-29T02:43:12Z`. La duplicación de bash entre ficheros, a mano:
      las 9 líneas de antes.)*
- [x] 4.2 `/kit-revisa`, con el presupuesto declarado antes de la primera ronda.
      *(2026-11-28: tres rondas, el presupuesto subido por el owner tras la 1 y tras la 2. RED: el
      contador, la frontera de `.claude/` y los ficheros sin stagear al cerrar. AMBER: sin marca,
      `.claude/` sin trackear y tres de texto. GREEN, con dos opcionales: el aviso de marca perdida
      prometía «todo el cambio» sin principio conocido —corregido tras la marca: dice «desde HEAD»
      cuando no se conoce—; y los nombres no ASCII sin trackear, que `ls-files` devuelve entre
      comillas sin `core.quotePath=false` —viene de antes de este cambio y queda para otro—.)*
- [x] 4.3 `rodaja.sh --cierra` sobre este mismo cambio, antes de archivarlo: su salida, aquí.
      *(2026-11-28, después del juez y no antes, porque cerrar mueve la marca —es la norma que este
      cambio deja en FLUJO—: «📝 anotado en …/tasks.md: 3 líneas sin revisar (desde la última
      revisión) · scripts/rodaja.sh». Son las del aviso de marca perdida, corregido dos veces tras la
      ronda 3: la primera corrección pegaba el SHA del principio al texto, y la cazó el juez; la
      segunda, comprobada con el principio conocido y sin él, es la que se declara aquí.)*
- [x] 4.4 `/kit-acepta`, una ronda, ceñida a los criterios con evidencia de banco o de comando
      (regla del repositorio: el cambio toca `scripts/`).
      *(2026-11-28: ACEPTADO, los nueve criterios ejecutados por el juez; contra HEAD fallan 13 de
      45 casos, todos de este cambio. Señaló el fallo del mensaje corregido tras la marca, que no
      cubría ningún criterio: ver la 4.3.)*
- Presupuesto del revisor: 1 ronda
- Ronda 1 del revisor: RED · acuerdo 669fb9e6
- Presupuesto del revisor: 2 rondas
- Ronda 2 del revisor: AMBER · acuerdo c5cbcbdd
- Presupuesto del revisor: 3 rondas
- Ronda 3 del revisor: GREEN · acuerdo 0e66f375
- Ronda 1 del juez: ACEPTADO · comportamiento: sí
- Sin revisar al cerrar: 3 líneas · scripts/rodaja.sh
