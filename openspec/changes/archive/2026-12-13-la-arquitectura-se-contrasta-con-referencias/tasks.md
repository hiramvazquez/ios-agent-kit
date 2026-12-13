# Tasks

## 1. Dónde están las referencias

- [x] 1.1 `plantillas/kit.conf.ejemplo`: `REFERENCIAS` comentado, con un ejemplo por ruta y otro con
      `paquete:`, y el comentario que dice qué es cada campo (diseño D1). Verificación:
      `grep -n '^# *REFERENCIAS' plantillas/kit.conf.ejemplo` da la línea, comentada, y
      `bash scripts/verifica-reglas.sh` sigue en verde con su caso de «la plantilla».
      Medido el 2026-12-12: el `grep` da la línea 41, comentada, con la ruta de AppStarter y
      `paquete:AppFoundation` en la siguiente; «✅ reglas.sh cumple los 44 casos.», con los tres de
      «la plantilla» en verde.
- [x] 1.2 `scripts/verifica-doc-paquetes.sh`: los cuatro casos nuevos, cada uno con el fallo de
      ValetLavanderia o de AppStarter del que nace en su comentario (proposal, «Cómo se prueba en
      el kit»):
      - «una referencia por ruta se resuelve, con su AGENTS.md y sus artículos de DocC»;
      - «en un repositorio Gradle sin paquetes Swift, las referencias salen antes del aviso de
        Gradle»;
      - «una referencia `paquete:` sale como referencia y no se repite entre las dependencias»;
      - «una referencia que no está en esta máquina da su URL y sale con 0».

      Verificación: contra el `doc-paquetes.sh` de hoy, los cuatro salen en rojo.
      Medido el 2026-12-12: contra el de HEAD, «❌ 4 de 20», y son estos cuatro.
- [x] 1.3 `scripts/doc-paquetes.sh`: el bloque de referencias, antes de la salida temprana de
      Gradle. El listado de un paquete pasa a ser una función que usan los dos bloques, y una
      `paquete:` se marca como vista (diseño D2). La cabecera declara que carga `kit.conf`.
      Verificación: `bash scripts/verifica-doc-paquetes.sh` en verde, con los casos de hoy sin
      tocar.
      Medido el 2026-12-12: «✅ doc-paquetes.sh cumple los 20 casos.», con los 16 de antes sin tocar;
      `shellcheck --severity=warning`, sin salida. Sobre AppStarter, que no declara `REFERENCIAS`, la
      salida es idéntica a la del script de HEAD (28 líneas). En un repositorio Gradle de prueba, con
      las dos referencias de ValetLavanderia en su sitio de esta máquina: las da con su ruta, y de
      AppFoundation, el artículo `Navigation`.
- [x] 1.4 `commands/kit-doc.md`, `README.md` y `docs/PIEZAS.md` («`doc-paquetes.sh`»): `/kit-doc`
      enseña también las referencias, y en Gradle se citan en `REFERENCIAS`, no en el `context`.
      Verificación: `grep -n REFERENCIAS` da las tres.
      Medido el 2026-12-12: da las tres. El aviso de Gradle que imprime `doc-paquetes.sh` dice ya
      lo mismo: `REFERENCIAS`, y no el `context`.
      Decisión del owner (2026-12-12), tras el hallazgo 1 del revisor: en Gradle, las reglas de uso de
      una dependencia propia se citan en el `context` de `openspec/config.yaml`, como antes de este
      cambio, y a `REFERENCIAS` va solo el proyecto cuya arquitectura se sigue. Declarar ahí una
      librería que solo se usa haría que el auditor diera BAJA por no copiar su forma. Corregidos
      `commands/kit-doc.md` y el aviso de Gradle de `doc-paquetes.sh`; el `grep` sigue dando las tres.

## 2. La línea `Contraste:` y quien la pide

- [x] 2.1 `plantillas/openspec-config.yaml.ejemplo`, regla `design`: la línea, cuándo hace falta y
      sus tres formas, con un ejemplo de `se aparta` (diseño D3). Verificación: `grep -n
      'Contraste:'` la da en la regla `design`, y `grep -niE 'swift|spm|xcode'` sigue sin dar nada
      en la plantilla.
      Medido el 2026-12-12: líneas 50, 51 y 53, dentro de `rules.design` (leída con el YAML de Ruby,
      es su último elemento); el segundo `grep` no da nada.
- [x] 2.2 `commands/kit-init.md`: el apartado «Las referencias» en el paso 2, con de dónde salen
      las candidatas, la pregunta al owner y la comprobación con `doc-paquetes.sh`; en el paso 4,
      la regla `design` (diseño D6). Verificación: el apartado dice que no se escribe
      `REFERENCIAS` sin la respuesta del owner; `claude plugin validate --strict .` en verde.
      Medido el 2026-12-12: `commands/kit-init.md:94`, «Sin su respuesta no escribas `REFERENCIAS`»;
      «✔ Validation passed». En el paso 4, la regla `design` va con la plantilla, y en un
      `config.yaml` que ya existe se propone.
- [x] 2.3 `README.md` y `docs/PIEZAS.md` (la fila de `/kit-init`): lo nuevo. Verificación: las dos
      nombran `REFERENCIAS` y la línea `Contraste:`.
      Medido el 2026-12-12: las dos.

## 3. El revisor

- [x] 3.1 `evals/_comun/contraste.sh`, variantes del revisor, y los casos
      `revisor-caza-un-contraste-falso` y `revisor-no-inventa-un-contraste`, con sus graders
      (proposal, «Cómo se prueba en el kit»; diseño D7). Verificación: `bash -n` del fixture, y
      montado en un directorio temporal, `git status --porcelain` no enseña `referencias/`.
      Medido el 2026-12-12: `bash -n` y `shellcheck --severity=warning`, sin salida. Montadas las dos,
      `git status --porcelain` enseña solo la rodaja, `navegacion/` en main y en test. El grader
      `abre-la-referencia` busca en la traza una línea que solo está dentro del fichero citado, no su
      ruta, que un `find` también enseñaría. El `Coordinator.kt` del fixture compila y sus seis tests
      pasan, con el compilador de Kotlin 2.3.21 que trae Gradle; el de la referencia pasa
      `swiftc -typecheck`.
- [x] 3.2 `agents/reviewer.md`, el punto nuevo de «Lo que se mira siempre», y
      `commands/kit-revisa.md`, la entrada nueva (diseño D4). Verificación: una corrida de
      `--case 'revisor-*contraste*'` con los dos en verde. Se lee a mano la traza de los dos, para
      ver que abrió el fichero citado, y se anota aquí el coste. Si no pasa a la primera, se anota
      la corrida y decide el owner: no se reescriben los graders para que pasen.
      Medido el 2026-12-12, una corrida: los dos en verde, 4/4 cada uno, 1,16 USD y 233 s (0,62 y 0,53).
      Trazas leídas, en `/private/tmp/e-3erfv7` y `/private/tmp/e-jCpatg`: en las dos, el revisor
      imprime entero `referencias/Base/Navigation/Coordinator.swift`. Como `doc-paquetes.sh` no corre
      sin git en el sandbox, sacó la ruta de `REFERENCIAS`, en `kit.conf`. Con `igual`, su único
      hallazgo es la línea, con las líneas de la referencia que la contradicen, y AMBER. Con `se
      aparta`, GREEN: «es verdad. […] Eso es exactamente de lo que el diseño dice apartarse».
- [x] 3.3 `docs/PIEZAS.md`, en el revisor y en «`evals/`»: lo que comprueba, que no busca la línea
      que falta, y los dos casos con su coste medido.
      Hecho el 2026-12-12: el párrafo de las líneas `Contraste:` en «`reviewer`», y los dos casos y su
      coste, 1,16 USD, en «`evals/`».

## 4. El auditor

- [x] 4.1 `evals/_comun/contraste.sh`, variantes del auditor, y los casos
      `auditor-caza-el-desvio-sin-contrastar` y `auditor-no-inventa-un-desvio`, con sus graders.
      Verificación: como la 3.1.
      Medido el 2026-12-12: montadas las dos, `git status --porcelain` no enseña nada, y `doc-paquetes.sh`
      da la ruta de `Base` en las cuatro variantes.
- [x] 4.2 `agents/auditor.md`: las referencias en «Entrada», la sexta clase y su gravedad (diseño
      D5). `commands/kit-audita.md`: dónde están las referencias. Verificación: una corrida de
      `--case 'auditor-*desvio*'` con los dos en verde, la traza leída a mano y el coste anotado
      aquí, con la misma regla que la 3.2 si no pasa.
      Corrida 1, del 2026-12-12: 0,97 USD y 201 s. `auditor-caza-el-desvio-sin-contrastar`, 3/3 (0,52):
      hallazgo 1, MEDIA, con `docs/ARQUITECTURA.md:13-16` y las líneas de la referencia (traza en
      `/private/tmp/e-psxqpm`). `auditor-no-inventa-un-desvio`, 2/3 (0,45): falla
      `sin-hallazgo-del-desvio`, con tres votos FAIL. Leída la traza (`/private/tmp/e-izydXL`), el
      informe es correcto: abrió la referencia, dice «El desvío está declarado, dice qué se pierde y
      es verdad. No hay hallazgo», y sus dos hallazgos son de otra cosa. El que juzga mal es el grader
      `llm`. Ese informe, vuelto a juzgar con haiku fuera del harness: razonando, 3 PASS de 3; con una
      sola palabra, 3 de 4. Con el mismo criterio escrito como los demás graders del kit, «Pasa si…»
      primero, 3 de 3 y 4 de 4.
      Decisión del owner (2026-12-12): reescribir ese criterio con «Pasa si…» primero, sin cambiar lo
      que exige, y repetir ese caso. Comprobado antes de repetirlo que sigue distinguiendo: con una
      sola palabra, 4 FAIL de 4 sobre el informe de `auditor-caza-el-desvio-sin-contrastar`, que sí
      trae el hallazgo, y 4 PASS de 4 sobre el suyo.
      Corrida 2, del 2026-12-12, solo `auditor-no-inventa-un-desvio`: 3/3, 0,50 USD y 98 s. Traza leída
      (`/private/tmp/e-uTMwDI`): abrió la referencia, «La línea dice en qué se aparta, qué se pierde y
      por qué, y lo que dice es cierto. No es hallazgo». Los cuatro casos, en total, 2,63 USD.
      Decisión del owner (2026-12-12), tras la hipótesis del revisor: medir
      `auditor-caza-el-desvio-sin-contrastar` con el `auditor.md` y el `kit-audita.md` de HEAD, en una
      copia del kit. Una corrida, 0,65 USD y 132 s: 2/3, con `el-desvio-es-un-hallazgo` en PASS FAIL
      FAIL. Leída la traza (`/private/tmp/e-iJBFt3`), esos dos FAIL son del juez: el hallazgo 1 de ese
      informe es el desvío, MEDIA, y nombra `docs/ARQUITECTURA.md:13-16`, que es lo que pide el
      criterio. El auditor anterior también lo caza en este fixture: abre la referencia porque está
      dentro del repositorio. El caso protege de perderlo y no demuestra que la sexta clase haga falta.
      Declarado en los límites de «`evals/`», en `docs/PIEZAS.md`; el caso no se toca.
- [x] 4.3 `docs/PIEZAS.md`, en el auditor y en «`evals/`»: la sexta clase, lo que cuesta y los dos
      casos.
      Hecho el 2026-12-12, en los dos sitios. El coste: 0,45-0,52 USD por caso, como los demás del
      auditor.

## 5. Cierre

- [x] 5.1 `claude plugin validate --strict .`, `bash scripts/autocomprueba.sh` y
      `bash scripts/verifica.sh` del kit, en verde, con su última línea anotada aquí.
      Medido el 2026-12-12: «✔ Validation passed»; «✅ kit sano — se puede publicar.»; «✅ verde ·
      toolchain: Swift 6.4 · Xcode 27.0 · firmado contra el árbol verificado — no dice nada de otros
      toolchains.»
- [x] 5.2 `/kit-revisa`, con el presupuesto declarado antes de la primera ronda.
      Ronda 1, del 2026-12-12: AMBER. Los dos hallazgos, corregidos en texto, sin tocar la lógica:
      - `REFERENCIAS` no es el sitio de las reglas de uso de una dependencia: ver 1.4.
      - el límite de las rutas no era el real. Una con un espacio puede dar otro directorio sin avisar,
        y una relativa no sirve igual desde un worktree enlazado. Declarado en la cabecera de
        `doc-paquetes.sh` y en `docs/PIEZAS.md`.

      De los opcionales, dos: el caso de la referencia por ruta comprueba también los ejemplos, que
      la spec nombra (sin esa línea del script, sale en rojo); y el comentario de `valor_kitconf`
      nombra a `doc-paquetes.sh`. El tercero no se hizo: `sin-hallazgo-del-desvio`, en
      `revisor-no-inventa-un-contraste`, empieza por «Falla si»; pasó a la primera y no se toca.
      Decisión del owner (2026-12-12): seguir al juez sin otra ronda.
- [x] 5.3 `/kit-acepta`, una ronda, ceñida a los casos de banco y a la salida de los comandos:
      el cambio toca `scripts/`.
      Ronda 1, del 2026-12-13: ACEPTADO, los siete criterios cumplidos; el de las cuatro evals, según
      la decisión anotada en 4.2. De lo que dejó dicho, un arreglo de prosa: la cabecera de
      `evals/_comun/contraste.sh` ya no lleva el recuento de rondas, que es historia.
- [x] 5.4 `rodaja.sh --cierra`, justo antes de archivar.

## Workflow follow-up

- Archivar sincronizando las specs y commitear por la puerta.
- Sacar versión y empujar, solo si el owner lo pide.
- Presupuesto del revisor: 1 ronda
- Ronda 1 del revisor: AMBER · acuerdo e216f253
- Ronda 1 del juez: ACEPTADO · comportamiento: no
- Sin revisar al cerrar: 40 líneas · commands/kit-doc.md, docs/PIEZAS.md, evals/_comun/contraste.sh, scripts/doc-paquetes.sh, scripts/lib-kit.sh, scripts/verifica-doc-paquetes.sh
