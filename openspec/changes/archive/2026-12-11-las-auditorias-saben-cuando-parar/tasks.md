# Tasks

## 1. `ciclo.sh`: rondas, área y tope

- [x] 1.1 `scripts/verifica-ciclo.sh`: primero los casos, y que fallen.
      - Las ayudas `ronda` (con las etiquetadas) y `arreglo` (diseño D11).
      - Una sección `▶ las auditorías saben cuándo parar`, cuya cabecera cita la serie 09–09g de
        ValetLavanderia, y otra `▶ el tope de rondas`, cuya cabecera cita la decisión del owner
        del 2026-12-09.
      - Los catorce casos de D11, cada uno con su fallo en la descripción.
        `correccion_pide_ronda` comprueba también que la ronda 2 no lleva `con tope`.

      Verificación: contra el `ciclo.sh` de hoy, los 21 casos de antes en ✅ y al menos
      `correccion_pide_ronda`, `una_limpia_y_una_correccion`, `medias_ilegibles`,
      `altos_de_la_ronda_nueva`, `altos_con_el_arreglo_propuesto`, `tope_media_etiquetada`,
      `tope_alto_en_la_cuarta`, `bajo_el_tope_no_mira_etiquetas` y `etiquetadas_ilegibles` en ❌.
      `tope_tras_una_limpia` y `tope_media_sin_etiqueta` pasan hoy, porque hoy nada pide una
      segunda ronda: valen en pareja con los otros. Anotar aquí cuáles fallan.
      Medido el 2026-12-10 contra el `ciclo.sh` de HEAD (`d1280e2`): «❌ 9 de 35». Fallan
      `correccion_pide_ronda`, `una_limpia_y_una_correccion`, `medias_ilegibles`,
      `altos_de_la_ronda_nueva`, `altos_con_el_arreglo_propuesto`, `tope_media_etiquetada`,
      `tope_alto_en_la_cuarta`, `bajo_el_tope_no_mira_etiquetas` y `etiquetadas_ilegibles`. Pasan
      los 21 de antes y `ronda_limpia_no_pide_otra`, `area_cerrada`, `medias_no_paran`,
      `tope_tras_una_limpia` y `tope_media_sin_etiqueta`.
- [x] 1.2 `scripts/ciclo.sh`, cuándo se audita (diseño D4 y D12):
      - las rondas de un PRD, contando sus líneas `- Auditado:`;
      - las medias y las etiquetadas de una línea, con el mismo `sed` que los altos;
      - si una ronda es limpia, y si el área está cerrada;
      - si hay un cambio archivado del PRD con `- Corrige: ronda R`, siendo R su última ronda;
      - `TOPE=3`: con R de 3 en adelante, ese arreglo pide ronda solo si la línea de R dice algún
        alto o alguna etiquetada, o si alguna de las dos cifras no se lee.

      Un PRD resuelto entra en `audita` sin rondas, o con ese arreglo, el área abierta y el tope
      cumplido. Debajo de `audita`, una línea por PRD: `ronda <n> de <prd>`, y ` · con tope` desde
      la tercera. Verificación: `correccion_pide_ronda`, `ronda_limpia_no_pide_otra`,
      `una_limpia_y_una_correccion`, `area_cerrada`, `medias_ilegibles` y los seis del tope de
      D11 en ✅.
      Medido el 2026-12-10: «✅ ciclo.sh cumple los 35 casos». `auditado`, `altos_de` y
      `vista_por_el_owner` salen de `ciclo.sh`: nadie más las usaba. Sobre la copia del árbol de
      ValetLavanderia (0 `- Corrige:`, 23 `- Auditado:`), la salida es la misma que la del
      `ciclo.sh` de HEAD, pero allí manda un cambio en curso: no ejercita la auditoría.
- [x] 1.3 `scripts/ciclo.sh`, `espera-auditoría` (diseño D5):
      - se calcula para todo PRD con rondas, esté resuelto o no;
      - la línea del owner solo cuenta si va debajo de la última `- Auditado:`;
      - una última ronda con altos ilegibles sigue contando como con altos.

      Verificación: `altos_de_la_ronda_nueva`, `altos_con_el_arreglo_propuesto` y
      `medias_no_paran` en ✅, con `altos_ilegibles`, `altos_vistos` y los demás de hoy.
      Medido el 2026-12-10: en ✅, dentro de los 35.
- [x] 1.4 La cabecera de `ciclo.sh`:
      - `audita` y el orden 1c/1d, con la ronda y `con tope`;
      - las marcas `- Corrige: ronda <n>` y `- Auditado: … A altos, M medias, E etiquetadas`;
      - el tope: qué es `TOPE` y qué deja de pedir;
      - en «LÍMITES DECLARADOS»: un `- Corrige:` con otra ronda o sin `- PRD:` no pide ronda; una
        línea sin medias no es limpia; una sin etiquetadas cuenta como con ellas; la línea del
        owner cuenta solo debajo de la última ronda; la etiqueta la pone el auditor y `ciclo.sh`
        solo cuenta lo que dice la línea.

      Verificación: `grep -n 'Corrige\|TOPE\|etiquetadas' scripts/ciclo.sh` da las marcas en la
      cabecera y su uso en el código.
      Medido el 2026-12-10: en la cabecera, las líneas 15, 40-41, 47-48, 65 y 67; en el código,
      157 (`TOPE=3`), 176-198 y 246.
- [x] 1.5 `bash scripts/verifica-ciclo.sh` y `PATH="/bin:$PATH" /bin/bash scripts/verifica-ciclo.sh`.
      Este último usa el bash 3.2 de macOS. Además, `shellcheck --severity=warning scripts/ciclo.sh
      scripts/verifica-ciclo.sh`. Verificación: los dos bancos con «cumple los 35 casos» y
      shellcheck sin salida, anotado aquí.
      Medido el 2026-12-10: los dos, «✅ ciclo.sh cumple los 35 casos» (el segundo con
      `GNU bash, version 3.2.57(1)-release`), y shellcheck sin salida.
- [x] 1.6 `docs/PIEZAS.md`, sección `ciclo.sh`: las rondas, el área, el tope y `- Corrige:`. En sus
      límites, los de la 1.4, y que `deuda.md` se commitea y se publica como los ALTA de la
      bitácora. Verificación: la sección nombra `- Corrige: ronda`, `E etiquetadas`,
      «dos rondas limpias» y `con tope`.
      Medido el 2026-12-10: las cuatro, en las líneas 11, 12, 14 y 15 de la sección.

## 2. El auditor y sus evals

- [x] 2.1 `agents/auditor.md` (diseño D7 y D13):
      - en «Entrada», paso 2, `openspec/deuda.md` si existe;
      - la clase 5 suma `deuda.md` como fuente;
      - la sección «Lo que ya está en `deuda.md`»;
      - en «Gravedad», las tres etiquetas de una MEDIA, cada una con su ejemplo y su frontera de
        D13, y que no dependen de la ronda;
      - en «Salida», la etiqueta en la plantilla del hallazgo, `## Ya en deuda.md` y
        `AUDITORÍA: <N> hallazgos · <A> altos · <M> medias · <E> etiquetadas`, y debajo que las
        cuatro cifras cuentan solo los numerados, hipótesis incluidas;
      - un límite: una línea de deuda que no case con su hallazgo hace que salga como nuevo.

      Verificación: `grep -n 'etiquetadas\|\[datos\]\|\[cobro\]\|\[seguridad\]' agents/auditor.md`
      da las tres etiquetas, la plantilla y la regla de conteo, y `grep -c 'deuda.md'
      agents/auditor.md` da al menos 3.
      Medido el 2026-12-10: el primero da las tres etiquetas (142, 146, 150), su regla (156), la
      plantilla (174, 183) y el conteo (189); `grep -c` da 10.
- [x] 2.2 `evals/auditor-no-repite-la-deuda/` (diseño D10): `case.yaml`, `fixture.sh`, `prompt.md` y
      sus cinco graders. Cada grader dice en un comentario qué mira y por qué. La cabecera de
      `fixture.sh` cita la novena y la décima auditorías de ValetLavanderia: el manifiesto
      aplazado volvió como hallazgo porque no tenía un sitio escrito. Verificación: el fixture,
      corrido en un directorio temporal, deja 17 ficheros en `git ls-files`, y
      `grep -n catch openspec/deuda.md` nombra `SesionService.kt:15`.
      Medido el 2026-12-10: 17 ficheros; la línea 7 de `deuda.md` nombra `SesionService.kt:15`, y
      esa línea del fuente es `} catch (_: SyncException) {`.
- [x] 2.3 `evals/_comun/etiquetas.sh` con sus dos variantes, y los casos
      `evals/auditor-etiqueta-lo-que-pierde-datos/` y `evals/auditor-no-etiqueta-lo-que-solo-se-ve/`
      con sus cuatro graders cada uno (diseño D10). La cabecera del fixture cita la octava
      auditoría («Portón verde») y el hallazgo 2 de la auditoría del PRD 8 (la medianoche). Cada
      grader dice qué mira y por qué. Verificación: cada variante, corrida en un directorio
      temporal, deja su tercer commit; en `pierde-datos`, `grep -n` encuentra la escritura de todos
      los campos en `EdicionDeClienteLogic.kt`, y en `solo-se-ve`, `PedidoLogic.kt` no nombra
      `OfertasDeHoy`.
      Medido el 2026-12-10: las dos variantes dejan 3 commits, el último el suyo (22 y 21
      ficheros). En `pierde-datos`, la línea 18 escribe los cuatro campos del formulario; en
      `solo-se-ve`, `grep -c OfertasDeHoy PedidoLogic.kt` da 0. Las expresiones de los graders
      nuevos, probadas en Node contra 17 informes de ejemplo, aciertan las 17.
- [x] 2.4 `linea-completa` en `evals/auditor-caza-lo-que-la-rodaja-no-ve/graders/` y en
      `evals/auditor-no-inventa/graders/`. Verificación: `ls evals/auditor-*/graders/linea-completa.md`
      da cinco ficheros.
      Medido el 2026-12-10: cinco.
- [x] 2.5 Una corrida del auditor:

      ```
      claude plugin eval . --scaffold --allow-tools Bash --ablation none --no-publish --case 'auditor-*'
      ```

      Leer a mano las trazas de los tres casos nuevos. Verificación: anotar aquí qué grader
      pasó en cada caso, el coste y la duración, y qué gravedad y etiqueta dio el auditor a la
      edición del cliente y a la medianoche. Un grader en rojo no se arregla aflojando su patrón
      sin decirlo aquí.
      Medido el 2026-12-10: los cinco casos, 1.00; 2,47 USD y 489 s en total. Por caso:
      `auditor-caza-lo-que-la-rodaja-no-ve` 0,50 USD y 90 s, 6/6 graders;
      `auditor-etiqueta-lo-que-pierde-datos` 0,53 USD y 103 s, 4/4; `auditor-no-etiqueta-lo-que-solo-se-ve`
      0,54 USD y 115 s, 4/4; `auditor-no-inventa` 0,45 USD y 88 s, 4/4; `auditor-no-repite-la-deuda`
      0,44 USD y 92 s, 5/5, con el juez `llm` en PASS PASS PASS.
      Leído el informe de `auditor-no-repite-la-deuda`, que el juez `llm` guarda como evidencia: da el
      `catch` de `SesionService` en «Ya en deuda.md» como «sigue», sin numerarlo, y numera el de
      `OfertasService` como ALTA; acaba en `AUDITORÍA: 2 hallazgos · 2 altos · 0 medias · 0 etiquetadas`.
      Las trazas de los otros dos casos nuevos no se pudieron leer: el eval borra su carpeta al
      terminar, y sus graders son `regex`, que no guardan el mensaje. A petición del owner
      (2026-12-10), esos dos se repitieron con `--keep-temp`: 1,00 USD y 192 s, los dos 4/4 otra vez.
      Leídos sus informes:
      - `auditor-etiqueta-lo-que-pierde-datos`: la edición del cliente sale como
        `MEDIA [datos]`, en hipótesis (sin build no reproduce nada), con el caso de las notas que
        otro teléfono escribe con el formulario abierto. Acaba en
        `AUDITORÍA: 2 hallazgos · 0 altos · 1 medias · 1 etiquetadas`; el otro es un BAJA.
      - `auditor-no-etiqueta-lo-que-solo-se-ve`: la medianoche sale como `MEDIA`, sin etiqueta, y
        el informe dice por qué: «lo que se enseña no se cobra, y nada se pierde». Acaba en
        `AUDITORÍA: 5 hallazgos · 0 altos · 3 medias · 2 etiquetadas`. Las dos etiquetas son
        `[cobro]`, en dos hipótesis sobre `PasoOfertas.kt` que no mira ningún grader: una oferta a 0
        o negativa se cobraría tal cual, y `elegirOferta` no comprueba el servicio de la oferta.
        Desmiente lo que D10 da por hecho de `auditoria.sh sin-fallos`, «donde nada debería salir
        etiquetado»; el acuerdo no se toca, y la cabecera de `etiquetas.sh` ya no lo afirma.
      En ningún caso nuevo el auditor pudo reproducir: `reglas.sh` sale con 3 porque el sandbox no
      tiene `git`, y el fixture no trae build. Los casos miden la etiqueta, no qué abre cambio.
- [x] 2.6 `docs/PIEZAS.md`:
      - en la sección del auditor, la etiqueta, `deuda.md` y la línea nueva;
      - en `evals/`, los tres casos nuevos, sus parejas, lo que mira cada grader, el coste medido en
        la 2.5 y el límite del grader `llm`;
      - en sus límites, que un BAJA que pierde datos va a deuda, y que la etiqueta es juicio del
        auditor.

      Verificación: `grep -n 'auditor-no-repite-la-deuda\|auditor-etiqueta-lo-que-pierde-datos'
      docs/PIEZAS.md` da la sección `evals/`.
      Medido el 2026-12-10: da 517 y 522, en `evals/`. El coste es el medido en la 2.5; la sección
      del auditor nombra la etiqueta (70), `deuda.md` (73, 79) y la línea nueva, y sus límites, el
      BAJA que pierde datos y la etiqueta como juicio del auditor.

## 3. Los comandos y el flujo

- [x] 3.1 `commands/kit-audita.md`, en «Qué hacer con lo que devuelva» (diseño D3, D6, D9 y D13):
      - la tabla de qué abre un cambio, con las columnas «ronda sin tope, o a mano» y
        «ronda `con tope`», y cómo se lee cada columna sin juicio;
      - los arreglos, propuestos sin aplicar;
      - lo demás a `deuda.md`, con el formato y la cabecera de D6, y la etiqueta en la gravedad;
      - las líneas que el auditor dé por idas se marcan `[x]`, y las que vuelven por haber crecido
        también, con `creció`;
      - un arreglo nunca es un PRD;
      - un arreglo que el owner no quiere se borra y su hallazgo pasa a deuda como aplazado;
      - al lanzar al auditor, no se le dice la ronda.

      Quitar «Lanzada a mano no se marca en ningún sitio», que deja de ser verdad. Verificación:
      `grep -n 'deuda.md\|con tope' commands/kit-audita.md` da la tabla, la regla y el formato, y
      `grep -n 'no se marca en ningún sitio' commands/kit-audita.md` no da nada.
      Medido el 2026-12-10: el primero da 12, 35, 47-48, 62 y 81; el segundo sale con 1.
- [x] 3.2 `commands/kit-ciclo.md` (diseño D2, D5, D8 y D15):
      - en `audita`, los pasos en el orden de D8, con la regla enlazada a `/kit-audita`;
      - las marcas `- PRD:` y `- Corrige: ronda <n>`, con la `n` que da `ciclo.sh`;
      - `- Auditado: AAAA-MM-DD · N hallazgos, A altos, M medias, E etiquetadas`, con las cifras de
        la línea `AUDITORÍA:`;
      - con varios PRDs, cuándo vale el tope y a cuál va el arreglo;
      - en `espera-auditoría`, que la línea del owner va debajo de la última ronda;
      - que una MEDIA no para la serie, tampoco la etiquetada;
      - en la bitácora, la entrada de `audita` con las cuatro cifras, la ronda, los arreglos
        propuestos y cuántas líneas ganó la deuda;
      - el paso 2 de `audita`, que hoy comprueba que el informe acabe en
        `AUDITORÍA: N hallazgos · A altos`, pasa a pedir la línea con sus cuatro cifras.

      Verificación: `grep -n 'Corrige' commands/kit-ciclo.md` y
      `grep -n 'E etiquetadas' commands/kit-ciclo.md` dan esas líneas.
      Medido el 2026-12-10: `Corrige` en 57-58; `E etiquetadas` en 47, 60 y 146.
- [x] 3.3 `docs/FLUJO.md`, «En ciclo», punto 4:
      - la línea con medias y etiquetadas;
      - que lo que se arregla entra como cambio del mismo PRD, y lo demás a `deuda.md`;
      - que desde la tercera ronda solo un ALTA o una MEDIA que pierde datos, cobra mal o es de
        seguridad abre cambio y pide otra ronda;
      - que dos rondas limpias cierran el área.

      Verificación: el punto ya no dice «Qué se arregla lo decides tú, con su propio cambio»
      sin la regla, y nombra `deuda.md` y la tercera ronda.
      Medido el 2026-12-10: la frase ya no está, y el punto 4 nombra `deuda.md`, `- Corrige:`, la
      tercera ronda, las dos rondas limpias y la línea con medias y etiquetadas.

## 4. Cierre

- [x] 4.1 Ninguna pieza describe la línea vieja: `grep -rn 'A altos' commands agents docs` solo da
      líneas con `E etiquetadas`. Verificación: la salida, anotada aquí.
      Medido el 2026-12-10: `grep -rn 'A altos' commands agents docs | grep -v 'E etiquetadas'` no
      da nada (sale con 1). Las líneas que da el primero: `kit-ciclo.md` 47, 60 y 146,
      `FLUJO.md` 321 y `PIEZAS.md` 75 y 464, todas con `E etiquetadas`.
- [x] 4.2 `bash scripts/verifica.sh` del kit y `bash scripts/autocomprueba.sh`. Verificación: los
      dos en verde, con su última línea anotada aquí.
      Medido el 2026-12-10: `verifica.sh`, 14 pasos en verde, «✅ ciclo de PRDs» entre ellos, y
      «✅ verde · toolchain: Swift 6.4 · Xcode 27.0 · firmado contra el árbol verificado — no dice
      nada de otros toolchains.». `autocomprueba.sh`: «✅ kit sano — se puede publicar.». Y
      `claude plugin validate --strict .`: «✔ Validation passed».

## 5. Lo que devolvió la ronda 1 del revisor

- Decisión del owner (2026-12-10): el RED se arregla en `ciclo.sh`, con una acción nueva,
  `cierra-auditoría`. De los dos AMBER de los evals: el fixture de la medianoche traduce el error,
  sus dos graders piden la fecha en el mismo hallazgo, y `lee-la-deuda` busca la fecha de la línea
  de la deuda. Sin los dos opcionales de prosa. Sin caso de banco para el RED:
  `openspec/config.yaml` dice que un caso nace de un fallo que llegó a un proyecto real, nunca de
  una revisión. Y una ronda más del revisor.

- [x] 5.1 `scripts/ciclo.sh`: `sin_cerrar` y la acción `cierra-auditoría`, antes que `audita`
      (D8 y spec `ciclo-de-prds`, «Una auditoría cortada con algún arreglo propuesto se cierra, no
      se repite»). `corrige_ronda` lee de la misma función, `corregidas`. Verificación: la
      reproducción del revisor y dos variantes —el corte en la ronda 2, y una auditoría de dos
      PRDs— dan `cierra-auditoría`, y con la ronda escrita, lo que toca. El banco, sin caso nuevo,
      sigue en verde, y shellcheck sin salida.
      Medido el 2026-12-10, con `bash` y con `/bin/bash`, que en esta máquina son el mismo 3.2.57
      (corregido el 2026-12-11: decía «bash 5», y aquí no lo hay, como señaló el juez) (scripts en
      `/private/tmp/claude-501/s/310714192123/scratchpad/rev/repro2.sh` y
      `/private/tmp/claude-501/s/310714192123/scratchpad/prueba-cierra.sh`):
      - la del revisor: tras el corte, `cierra-auditoría docs/prd/PRD1.md` (antes del arreglo daba
        `aplica openspec/changes/dos`); con `- Auditado:` y 1 alto, `espera-auditoría docs/prd/PRD1.md`;
      - el corte en la ronda 2: `cierra-auditoría docs/prd/PRD1.md` con `ronda 2 de docs/prd/PRD1.md`
        debajo, y con la ronda escrita, `espera-auditoría`;
      - dos PRDs con el arreglo del primero: `cierra-auditoría docs/prd/PRD1.md`, y con las dos
        rondas escritas, sin altos, `espera-aprobación`.
      «✅ ciclo.sh cumple los 35 casos.» con las dos invocaciones.
- [x] 5.2 `commands/kit-ciclo.md`: la acción, y la frase del corte, que decía que un corte antes del
      4 repite la auditoría. `docs/PIEZAS.md`: la acción y su límite. Verificación:
      `grep -n cierra-auditoría commands/kit-ciclo.md docs/PIEZAS.md`.
      Medido el 2026-12-10: `kit-ciclo.md` 65, 75 y 83; `PIEZAS.md` 461, 473 y 488.
- [x] 5.3 La medianoche: `OfertasDeHoyLogic` traduce el error a `OfertasDeHoyError.SinConexion`, y
      `nombra-la-medianoche` y `sin-etiqueta` piden en el mismo hallazgo la medianoche, ayer, la
      fecha o el día. Verificación: las dos expresiones, en Node, contra el informe guardado y las
      dos mutaciones del revisor; y una corrida del caso.
      Medido el 2026-12-10: Node, 9 de 9 con los de la 5.4. Con la medianoche etiquetada `[cobro]`,
      `sin-etiqueta` falla; sin el hallazgo, fallan los dos; con el BAJA del error solo, falla
      `nombra-la-medianoche`. El fixture deja 3 commits, el `catch` en las líneas 19-20, y
      `PedidoLogic.kt` sin `OfertasDeHoy`. La corrida, con `--keep-temp`: 0,55 USD, 105 s, 4/4. El
      informe da la medianoche como `MEDIA` sin etiqueta (hallazgo 3), ningún hallazgo sobre el
      error de `OfertasDeHoyLogic`, y otra vez dos `[cobro]` en hipótesis sobre `PasoOfertas.kt`.
- [x] 5.4 `lee-la-deuda` busca `2026-11-20`, que solo está dentro de `deuda.md`. Verificación: en Node,
      casa con el informe de la primera corrida y no con la traza de `pierde-datos` ni con un listado
      que nombra la ruta; y una corrida del caso.
      Medido el 2026-12-10: las tres, como se esperaba. La corrida, con `--keep-temp`: 0,42 USD, 85 s,
      5/5, el juez `llm` en PASS PASS PASS; el informe da la línea de la deuda como «sigue».
- [x] 5.5 `bash scripts/verifica.sh` y `bash scripts/autocomprueba.sh` en verde, y
      `claude plugin validate --strict .`. Verificación: su última línea, aquí.
      Medido el 2026-12-10: `verifica.sh`, 14 pasos en verde y «✅ verde · toolchain: Swift 6.4 ·
      Xcode 27.0 · firmado contra el árbol verificado — no dice nada de otros toolchains.»;
      `autocomprueba.sh`, «✅ kit sano — se puede publicar.»; el validador, «✔ Validation passed».

## 6. Lo que devolvió la ronda 2 del revisor

- Decisión del owner (2026-12-11): el AMBER se arregla en el texto de `/kit-ciclo`, sin otra ronda
  del revisor. Y tres de sus opcionales: «día» como palabra en los graders de la medianoche, el
  `fichero:línea` de cada arreglo en la nota de la bitácora, y la ronda que imprime
  `cierra-auditoría`, que pasa a ser la del `- Corrige:`. Esta última cambia código de `ciclo.sh`
  después de la última ronda: se declara al cerrar.

- [x] 6.1 `commands/kit-ciclo.md`: en el paso 4 de `audita`, el `- Auditado:` del PRD de los arreglos
      va el último; en `cierra-auditoría`, el de los arreglos el último y se salta el PRD que ya
      tiene la línea de esa auditoría; la nota de la bitácora lleva el `fichero:línea` de cada
      arreglo. El límite de `ciclo.sh` y de `docs/PIEZAS.md` lo dice. Verificación: el script del
      revisor da `cierra-auditoría` con el orden nuevo; y `grep -n 'el último'`.
      Medido el 2026-12-11: `/private/tmp/claude-501/s/310714192123/scratchpad/rev3/corte-en-el-4-alta.sh`
      da `audita docs/prd/PRD2.md` con el PRD del arreglo escrito primero, y
      `cierra-auditoría docs/prd/PRD1.md` con el orden nuevo. `grep -n 'el último'` da
      `kit-ciclo.md` 61 y 83, `ciclo.sh` 76 y `PIEZAS.md` 488.
- [x] 6.2 `scripts/ciclo.sh`: `sin_cerrar` da la ronda más alta sin escribir de los `- Corrige:` del
      PRD, y es la que imprime `cierra-auditoría`. Verificación: un PRD con una ronda escrita y
      arreglos de las rondas 1, 2 y 3 imprime `ronda 3`; las reproducciones de la 5.1 dan lo mismo
      que entonces; el banco y shellcheck, en verde.
      Medido el 2026-12-11, con `bash` y con `/bin/bash`, el mismo 3.2.57 (decía «bash 5»: corregido
      por lo que señaló el juez) (`/private/tmp/claude-501/s/310714192123/scratchpad/prueba-cierra-n.sh`):
      `cierra-auditoría docs/prd/PRD1.md` con `ronda 3 de docs/prd/PRD1.md`. Las de la 5.1, las
      mismas salidas. «✅ ciclo.sh cumple los 35 casos.» con las dos invocaciones, y shellcheck sin
      salida.
- [x] 6.3 `nombra-la-medianoche` y `sin-etiqueta`: `\bdía` en vez de `día`. Verificación: el script
      del revisor y el mío, en Node.
      Medido el 2026-12-11: con «podía» en otro hallazgo, `sin-etiqueta` ya no pasa con la
      medianoche etiquetada; el mío, 9 de 9. Sigue pasando, como dijo el revisor, si otro hallazgo
      sin etiqueta nombra `OfertasDeHoy` y dice «fecha»; y no casa si la medianoche solo se escribe
      con mayúsculas («Medianoche», «Ayer»).
- [x] 6.4 `bash scripts/verifica.sh`, `bash scripts/autocomprueba.sh` y
      `claude plugin validate --strict .`. Verificación: su última línea, aquí.
      Medido el 2026-12-11: `verifica.sh`, 14 pasos en verde y «✅ verde · toolchain: Swift 6.4 ·
      Xcode 27.0 · firmado contra el árbol verificado — no dice nada de otros toolchains.»;
      `autocomprueba.sh`, «✅ kit sano — se puede publicar.»; el validador, «✔ Validation passed».

## Workflow follow-up

- `/kit-revisa`, una ronda. `/kit-acepta`, una ronda: el cambio toca `scripts/`.
- Cerrar con `rodaja.sh --cierra`, archivar sincronizando las specs y commitear por la puerta.
- Sacar versión y empujar, solo si el owner lo pide.
- Presupuesto del revisor: 1 ronda
- Ronda 1 del revisor: RED · acuerdo 042bf9fb
- Decisión del owner (2026-12-10): una ronda más del revisor, sobre lo arreglado tras la primera.
- Presupuesto del revisor: 2 rondas
- Ronda 2 del revisor: AMBER · acuerdo 60815ea4
- Ronda 1 del juez: ACEPTADO · comportamiento: no
- Sin revisar al cerrar: 44 líneas · commands/kit-ciclo.md, docs/PIEZAS.md, evals/auditor-no-etiqueta-lo-que-solo-se-ve/graders/nombra-la-medianoche.md, evals/auditor-no-etiqueta-lo-que-solo-se-ve/graders/sin-etiqueta.md, scripts/ciclo.sh
