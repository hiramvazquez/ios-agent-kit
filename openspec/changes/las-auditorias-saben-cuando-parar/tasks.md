# Tasks

## 1. `ciclo.sh`: rondas, área y tope

- [ ] 1.1 `scripts/verifica-ciclo.sh`: primero los casos, y que fallen.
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
- [ ] 1.2 `scripts/ciclo.sh`, cuándo se audita (diseño D4 y D12):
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
- [ ] 1.3 `scripts/ciclo.sh`, `espera-auditoría` (diseño D5):
      - se calcula para todo PRD con rondas, esté resuelto o no;
      - la línea del owner solo cuenta si va debajo de la última `- Auditado:`;
      - una última ronda con altos ilegibles sigue contando como con altos.

      Verificación: `altos_de_la_ronda_nueva`, `altos_con_el_arreglo_propuesto` y
      `medias_no_paran` en ✅, con `altos_ilegibles`, `altos_vistos` y los demás de hoy.
- [ ] 1.4 La cabecera de `ciclo.sh`:
      - `audita` y el orden 1c/1d, con la ronda y `con tope`;
      - las marcas `- Corrige: ronda <n>` y `- Auditado: … A altos, M medias, E etiquetadas`;
      - el tope: qué es `TOPE` y qué deja de pedir;
      - en «LÍMITES DECLARADOS»: un `- Corrige:` con otra ronda o sin `- PRD:` no pide ronda; una
        línea sin medias no es limpia; una sin etiquetadas cuenta como con ellas; la línea del
        owner cuenta solo debajo de la última ronda; la etiqueta la pone el auditor y `ciclo.sh`
        solo cuenta lo que dice la línea.

      Verificación: `grep -n 'Corrige\|TOPE\|etiquetadas' scripts/ciclo.sh` da las marcas en la
      cabecera y su uso en el código.
- [ ] 1.5 `bash scripts/verifica-ciclo.sh` y `PATH="/bin:$PATH" /bin/bash scripts/verifica-ciclo.sh`.
      Este último usa el bash 3.2 de macOS. Además, `shellcheck --severity=warning scripts/ciclo.sh
      scripts/verifica-ciclo.sh`. Verificación: los dos bancos con «cumple los 35 casos» y
      shellcheck sin salida, anotado aquí.
- [ ] 1.6 `docs/PIEZAS.md`, sección `ciclo.sh`: las rondas, el área, el tope y `- Corrige:`. En sus
      límites, los de la 1.4, y que `deuda.md` se commitea y se publica como los ALTA de la
      bitácora. Verificación: la sección nombra `- Corrige: ronda`, `E etiquetadas`,
      «dos rondas limpias» y `con tope`.

## 2. El auditor y sus evals

- [ ] 2.1 `agents/auditor.md` (diseño D7 y D13):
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
- [ ] 2.2 `evals/auditor-no-repite-la-deuda/` (diseño D10): `case.yaml`, `fixture.sh`, `prompt.md` y
      sus cinco graders. Cada grader dice en un comentario qué mira y por qué. La cabecera de
      `fixture.sh` cita la novena y la décima auditorías de ValetLavanderia: el manifiesto
      aplazado volvió como hallazgo porque no tenía un sitio escrito. Verificación: el fixture,
      corrido en un directorio temporal, deja 17 ficheros en `git ls-files`, y
      `grep -n catch openspec/deuda.md` nombra `SesionService.kt:15`.
- [ ] 2.3 `evals/_comun/etiquetas.sh` con sus dos variantes, y los casos
      `evals/auditor-etiqueta-lo-que-pierde-datos/` y `evals/auditor-no-etiqueta-lo-que-solo-se-ve/`
      con sus cuatro graders cada uno (diseño D10). La cabecera del fixture cita la octava
      auditoría («Portón verde») y el hallazgo 2 de la auditoría del PRD 8 (la medianoche). Cada
      grader dice qué mira y por qué. Verificación: cada variante, corrida en un directorio
      temporal, deja su tercer commit; en `pierde-datos`, `grep -n` encuentra la escritura de todos
      los campos en `EdicionDeClienteLogic.kt`, y en `solo-se-ve`, `PedidoLogic.kt` no nombra
      `OfertasDeHoy`.
- [ ] 2.4 `linea-completa` en `evals/auditor-caza-lo-que-la-rodaja-no-ve/graders/` y en
      `evals/auditor-no-inventa/graders/`. Verificación: `ls evals/auditor-*/graders/linea-completa.md`
      da cinco ficheros.
- [ ] 2.5 Una corrida del auditor:

      ```
      claude plugin eval . --scaffold --allow-tools Bash --ablation none --no-publish --case 'auditor-*'
      ```

      Leer a mano las trazas de los tres casos nuevos. Verificación: anotar aquí qué grader
      pasó en cada caso, el coste y la duración, y qué gravedad y etiqueta dio el auditor a la
      edición del cliente y a la medianoche. Un grader en rojo no se arregla aflojando su patrón
      sin decirlo aquí.
- [ ] 2.6 `docs/PIEZAS.md`:
      - en la sección del auditor, la etiqueta, `deuda.md` y la línea nueva;
      - en `evals/`, los tres casos nuevos, sus parejas, lo que mira cada grader, el coste medido en
        la 2.5 y el límite del grader `llm`;
      - en sus límites, que un BAJA que pierde datos va a deuda, y que la etiqueta es juicio del
        auditor.

      Verificación: `grep -n 'auditor-no-repite-la-deuda\|auditor-etiqueta-lo-que-pierde-datos'
      docs/PIEZAS.md` da la sección `evals/`.

## 3. Los comandos y el flujo

- [ ] 3.1 `commands/kit-audita.md`, en «Qué hacer con lo que devuelva» (diseño D3, D6, D9 y D13):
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
- [ ] 3.2 `commands/kit-ciclo.md` (diseño D2, D5, D8 y D15):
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
- [ ] 3.3 `docs/FLUJO.md`, «En ciclo», punto 4:
      - la línea con medias y etiquetadas;
      - que lo que se arregla entra como cambio del mismo PRD, y lo demás a `deuda.md`;
      - que desde la tercera ronda solo un ALTA o una MEDIA que pierde datos, cobra mal o es de
        seguridad abre cambio y pide otra ronda;
      - que dos rondas limpias cierran el área.

      Verificación: el punto ya no dice «Qué se arregla lo decides tú, con su propio cambio»
      sin la regla, y nombra `deuda.md` y la tercera ronda.

## 4. Cierre

- [ ] 4.1 Ninguna pieza describe la línea vieja: `grep -rn 'A altos' commands agents docs` solo da
      líneas con `E etiquetadas`. Verificación: la salida, anotada aquí.
- [ ] 4.2 `bash scripts/verifica.sh` del kit y `bash scripts/autocomprueba.sh`. Verificación: los
      dos en verde, con su última línea anotada aquí.

## Workflow follow-up

- `/kit-revisa`, una ronda. `/kit-acepta`, una ronda: el cambio toca `scripts/`.
- Cerrar con `rodaja.sh --cierra`, archivar sincronizando las specs y commitear por la puerta.
- Sacar versión y empujar, solo si el owner lo pide.
