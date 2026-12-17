# Tasks

## 1. La firma dice cuándo empezó

- [x] 1.1 `scripts/verifica.sh`: toma `empezado:` antes de la primera foto del árbol y lo escribe en
      la cabecera, antes de `verificado:` (diseño D3). Verificación:
      - caso nuevo en `scripts/verifica-salidas.sh`: «la firma dice cuándo empezó, y no es
        posterior a cuándo acabó»;
      - los casos de hoy, sin tocarlos, en verde;
      - `--comprueba` y el hook de commit siguen dando la firma por válida.

      Hecho (2026-12-16): `EMPEZADO` se toma justo antes de `ANTES="$(arbol_foto)"` y va la primera
      línea de la cabecera. `verifica-salidas.sh`: 136 de 136 con bash 5 y con `/bin/bash` 3.2, con el
      caso nuevo; contra el `verifica.sh` de HEAD solo falla ese. Los casos de `--comprueba` y los del
      hook de verdad (un `git commit` a través de `.git/hooks/pre-commit`) siguen en verde.

## 2. Las líneas y lo que toca un cambio

- [x] 2.1 `scripts/lib-kit.sh` (diseño D4 a D6):
      - `RE_VISTA`, `RE_RONDA_VISUAL` y `RE_SIN_COMPARAR`, que `huella_acuerdo` deja fuera;
      - una función que lista las pantallas aprobadas de los archivados, con su maqueta y su vista;
      - otra que dice cuáles toca un cambio y por qué fichero.

      Verificación: `bash -n` y shellcheck en verde, y en `scripts/verifica-rodaja.sh` el caso «ni la
      ronda del visual ni `- Vista:` mueven la huella».

      Hecho (2026-12-16): `RE_VISTA`, `RE_RONDA_VISUAL` y `RE_SIN_COMPARAR`, fuera de `huella_acuerdo`;
      `vistas_de`, `pantallas_aprobadas` y `pantallas_tocadas` (el cierre, en un solo `awk`: bash 3.2 no
      tiene arrays asociativos), y `pares_del_cambio`, que junta las del cambio y las aprobadas que toca.
      `bash -n` y `shellcheck -S warning` limpios. `verifica-rodaja.sh`: 56 de 56 con los dos bash, y el
      caso nuevo, con las tres líneas en un cambio sin `tasks.md`, falla contra la lib de HEAD.
      Nota de implementación: la línea `- Maqueta:` ya tenía dos lectores (`maquetas_de` en `ciclo.sh` y
      `maquetas_del_cambio` en la lib). `maquetas_de` pasa tal cual a `lib-kit.sh`, con `US`, y
      `maquetas_del_cambio` la usa: queda una sola lectura. `ciclo.sh` pierde esas líneas y no cambia lo
      que hace: sus 85 casos y los 13 de `verifica-estado.sh`, en verde.
      La frase del requisito «los de `COMPONENTES` que nombran a esos» se puede leer en los dos sentidos;
      se implementa el del escenario «El componente llega por otro»: la vista usa `Tarjetas.kt`, que usa
      `Tokens.kt`.
- [x] 2.2 Medir la función de la 2.1 contra una copia de ValetLavanderia en el scratchpad, con
      `- Vista:` y `- Maqueta:` sembradas a mano en `ds-5` para `ClienteNuevo` y `Clientes`, y como
      cambio el diff de `b73fc55`. Verificación: trae `ClienteNuevo` por `Cabecera.kt`; se anota aquí
      cuántas pantallas trae y cuánto tarda.

      Hecho (2026-12-16), en un `git clone --no-hardlinks` en el scratchpad, sin escribir en
      ValetLavanderia: `b73fc55^` con el diff de `b73fc55` aplicado sin commitear (20 ficheros fuera de
      `openspec/`), `COMPONENTES="platform/designsystem/src/commonMain"` (25 `.kt`) y las dos pantallas
      sembradas en el archivo de `ds-5` (`ClienteNuevo` con `EdicionDeClienteView.kt`, `Foto.kt` y
      `Mapa.kt`). Trae **2 pantallas, las dos por `Cabecera.kt`**: `ClienteNuevo` y `Clientes`, cuya
      vista también nombra `CabeceraDePantalla` (2 veces, con `grep -w`). Tarda **0,52 s**.

## 3. `capturas.sh` y su banco

- [x] 3.1 `scripts/capturas.sh <cambio>` (diseño D2, D3, D9): lee `CAPTURAS` y `COMPONENTES`, comprueba
      git y la firma, y da una línea por par, los del cambio y los de las aprobadas que toca. La
      cabecera lleva sus límites: el emparejado por nombre, la precisión de un segundo, los límites
      de texto del diseño D6 y que no mira la imagen. Verificación: `bash -n` y shellcheck en verde.

      Hecho (2026-12-16): `bash -n` y `shellcheck -S warning` limpios. Sale con 0, 1 (sin firma
      válida), 2 (orden mal escrita) o 3 (sin git o sin `CAPTURAS`). `--sin-comparar` saca por la salida
      estándar solo la línea, y el aviso de que no hay `CAPTURAS` por la de error: el juez copia la una
      y no la otra. La línea de cabecera y las de cada par siguen el diseño D9.
- [x] 3.2 `capturas.sh --comparada <cambio> <VEREDICTO>` (diseño D7). Verificación: el caso 12 de
      la 3.3.

      Hecho (2026-12-16): el caso 12, en verde. Un veredicto que no es BLOQUEA, AVISA ni COMO-LA-MAQUETA
      sale con 2 y tampoco escribe.
- [x] 3.3 `scripts/verifica-capturas.sh` con `lib-banco.sh`: los casos 1 a 12 y el 14 de la
      propuesta («Cómo se prueba en el kit»), cada uno con un comentario que cita el fallo de
      ValetLavanderia del que nace. Su `paso "capturas" bash scripts/verifica-capturas.sh` en el
      `kit.conf` del kit. Verificación:
      - todos en verde, con bash 5 y con `/bin/bash` 3.2;
      - sin la comprobación de fecha, el caso 3 falla; sin el cierre del diseño D6, el 9 falla. Se
        anota aquí.

      Hecho (2026-12-16): **19 de 19 con bash 5 y con `/bin/bash` 3.2**, en 22 s. Son los casos 1 a 15
      de la propuesta, y el 6 en tres: sin firma (sale con 1), sin git (3) y sin `CAPTURAS` (3). El
      12, en dos: con firma anota sin mover la huella; sin firma o con un veredicto que no existe, no
      escribe. Y el 13, también en dos: sin ronda, y con una sobre el diff vigente y después sobre otro.
      Mutantes, en una copia de `scripts/`:
      - **sin la comprobación de fecha** (`find ! -newer` sin efecto), falla **el 3** y solo él;
      - **sin el cierre de D6** (sin encolar lo que usa un componente), falla **el 9** y solo él;
      - también los cazan: vale el primer archivado (11), la ronda sin mirar el diff (13b), la lista y
        `--comparada` sin firma (6 y 12b), `--cierra` sin escribir (15), un «no aplica» que pide captura
        (5, 13, 13b y 15), la ambigua que elige una (4), cualquier fichero trae (7 a 10, 13, 13b y 15)
        y seguir sin `CAPTURAS` (6c).
      Un mutante sobrevivía, «un `private` cuenta como símbolo»: el caso 10 gana un componente nuevo con
      `private fun BottomActionBar`, que no debe traer «Clientes», y ya lo caza.
      El paso `capturas` va en el `kit.conf` del kit, y la numeración de sus comentarios pasa a 5-13 y 14.

## 4. Los avisos: una línea, tres lectores

- [x] 4.1 `scripts/lib-kit.sh`: la función que calcula `- Sin comparar al cerrar: <pantalla ·
      estado>, …` sobre la firma vigente y la última ronda del visual, o nada si está comparado
      (diseño D8). `capturas.sh --sin-comparar <cambio>` la imprime sin escribir. Verificación: el
      caso 15 de la propuesta, en `scripts/verifica-capturas.sh`.

      Hecho (2026-12-16): `sin_comparar`, en verde el caso 15. «Comparado» es: la última ronda del
      visual no es BLOQUEA, y su diff es el de la firma vigente, que es la que `verifica.sh --comprueba`
      da por válida (`firma_vigente`, una sola definición). Sin `CAPTURAS` sale con 3 y no imprime.
- [x] 4.2 `scripts/estado.sh`: bajo cada cambio activo con pares, `visual: comparado (ronda N,
      VEREDICTO)` o la línea, con lo que trae cada pantalla aprobada. Sigue sin compilar y solo
      leyendo. Verificación: el caso 13 de la propuesta, en `scripts/verifica-capturas.sh`.

      Hecho (2026-12-16): los dos casos del 13, en verde. Si `--cierra` ya escribió la línea y no hay
      ronda del visual detrás, enseña la escrita (diseño D8). Sin `CAPTURAS`, no dice nada.
      `verifica-estado.sh`, 13 de 13.
- [x] 4.3 `scripts/rodaja.sh --cierra`: escribe la línea de la 4.1 cuando la hay. Verificación: en
      `scripts/verifica-rodaja.sh`, el caso «`--cierra` escribe `- Sin comparar al cerrar:`» y su
      contrario, «comparado, no escribe nada»; los casos de hoy, en verde.

      Hecho (2026-12-16): `verifica-rodaja.sh`, **58 de 58** con los dos bash. Sin nada sin revisar y
      con la línea, la escribe sin mover la marca, como hasta ahora. El mutante que no la escribe hace
      fallar el primero de los dos casos.
- [x] 4.4 `agents/aceptacion.md`, en Entrada: ejecutar `capturas.sh --sin-comparar` con la ruta
      literal del cambio. En Salida: copiar la línea tal cual fuera de la tabla, sin que cambie el
      veredicto. Verificación:
      - `grep -n 'sin-comparar' agents/aceptacion.md` da sus dos sitios;
      - `claude plugin validate --strict .` en verde.

      Hecho (2026-12-16): `grep -n 'sin-comparar' agents/aceptacion.md` da las líneas 26 (Entrada) y
      159 (Salida, debajo de la tabla). `claude plugin validate --strict .`: «✔ Validation passed».

## 5. La plantilla y la documentación

- [x] 5.1 `plantillas/kit.conf.ejemplo`, bloque KMP: `CAPTURAS` y `COMPONENTES`, comentadas. Lleva un
      comentario con el patrón del test:
      - `runDesktopComposeUiTest(width = 390, height = 844)` con los datos de ejemplo de la maqueta;
      - `captureToImage()` guardada con el nombre del fichero de la maqueta, sin `runCatching`;
      - la tarea del módulo con `--rerun`.

      Nombra Roborazzi como `paso` opcional contra regresiones. Verificación:
      - `bash scripts/verifica-reglas.sh` en verde: el bloque descomentado pasa `bash -n`, y las dos
        variables siguen comentadas;
      - en un proyecto Compose de prueba, fuera del repo, se comprueba si `./gradlew jvmTest --rerun`
        vuelve a correr la tarea de cada módulo. Se anota aquí, y la plantilla dice lo medido.

      Hecho (2026-12-16): `verifica-reglas.sh`, **45 de 45** con los dos bash. El caso nuevo mira
      que la plantilla trae `## CAPTURAS=`, `## COMPONENTES=` y `runDesktopComposeUiTest`, y que el
      bloque KMP descomentado y cargado no define ninguna de las dos; en rojo antes de escribir la
      plantilla. Las dos van con `##`, como los `paso_externo` opcionales, y el `paso "capturas"`
      dentro de `verificaciones()`, comentado igual.
      Medido con Gradle 9.6.1 y Compose Multiplatform 1.11.1 sobre una copia de ValetLavanderia en
      `3548bfb`, en el scratchpad, con `--no-daemon --offline`:
      - `./gradlew jvmTest`, la primera vez: ejecuta el `jvmTest` de los 17 módulos con tests (el 18,
        `:platform:kits:mapa`, NO-SOURCE);
      - otra vez, sin tocar nada: 16 UP-TO-DATE, y solo `:shared:jvmTest` vuelve a correr;
      - con `--rerun`: vuelven a correr los 17, y las tareas de compilación siguen UP-TO-DATE.
      Así que `--rerun` alcanza a cada módulo que selecciona `jvmTest`. La plantilla lo dice, y
      nombra la tarea del módulo que captura, que basta y es más corta.
- [x] 5.2 `docs/FLUJO.md`: `- Vista:` al implementar una pantalla con maqueta, y qué es una
      pantalla aprobada. `docs/PIEZAS.md`: `empezado:`, `capturas.sh`, la línea `visual:` de
      `estado.sh`, `- Sin comparar al cerrar:` y los límites del diseño D6. Verificación:
      `grep -n 'capturas.sh' docs/PIEZAS.md` y `grep -n -- '- Vista:' docs/FLUJO.md` dan sus líneas;
      `bash scripts/autocomprueba.sh` en verde.

      Hecho (2026-12-16): `grep -n 'capturas.sh' docs/PIEZAS.md` da las líneas 168 (`empezado:`, en
      `verifica.sh`), 409 (`--cierra`), 604 (`estado.sh`), 608 (su sección) y 631; `grep -n -- '- Vista:'
      docs/FLUJO.md`, las 102, 103 y 106, en el paso 3. Los límites de D6 van en la sección de
      `capturas.sh`. `autocomprueba.sh`: «✅ kit sano — se puede publicar».

## 6. Cierre

- [x] 6.1 `bash scripts/verifica.sh` del kit. Verificación: verde, con la última línea de cada banco
      y la de `claude plugin validate --strict .` anotadas aquí.

      Hecho (2026-12-16), con el cambio stageado por nombre: `verifica.sh` sale con 0, sus 15 pasos en
      verde —el paso `capturas` entre ellos— y «✅ verde · toolchain: Swift 6.4.4 · Xcode 27.3 ·
      firmado contra el árbol verificado». El aviso de árbol sucio es `openspec/prd/auditoria.md`, sin
      trackear y fuera de este cambio. La última línea de cada banco:
      - «✅ el hook cumple los 39 casos.» (`verifica-contexto.sh`)
      - «✅ el detector cumple los 26 casos.» (`verifica-duplicados.sh`)
      - «✅ rodaja.sh cumple los 58 casos.»
      - «✅ verifica.sh cumple los 136 casos.» (`verifica-salidas.sh`)
      - «✅ doc-paquetes.sh cumple los 20 casos.»
      - «✅ ciclo.sh cumple los 85 casos.»
      - «✅ reglas.sh cumple los 45 casos.»
      - «✅ estado.sh cumple los 13 casos.»
      - «✅ capturas.sh cumple los 19 casos.»
      - `claude plugin validate --strict .`: «✔ Validation passed».

## Workflow follow-up

- `/kit-revisa`, una ronda. Toca `scripts/`, así que el juez pasa una ronda ceñida a los bancos.
- Cerrar con `rodaja.sh --cierra`, archivar sincronizando `revision-visual`,
  `verificacion-firmada` y `preparacion-del-proyecto`, y commitear por la puerta.
- Después, `el-revisor-visual-compara-con-la-maqueta`.
- En ValetLavanderia, después de archivar y nunca desde este cambio: proponer allí, con
  `openspec-propose`, el cambio sin código que añade `- Maqueta:` y `- Vista:` a sus pantallas ya
  aprobadas (diseño D10). Antes, se vuelven a comprobar las hipótesis de D10 y lo que se archivó
  desde el 2026-12-09. El kit no escribe allí, y el owner lo aprueba allí. Está hecho cuando el
  cambio existe en `ValetLavanderia/openspec/changes/`, `openspec validate` lo da en verde y está
  sin la línea de aprobación. Con su `kit.conf` declarando `CAPTURAS` y `COMPONENTES`,
  `capturas.sh` sobre el diff de `b73fc55` trae `NuevoCliente` por `Cabecera.kt`. No es una tarea
  con casilla: se hace después de archivar, y una casilla sin marcar haría que `openspec archive`
  la diera por pendiente.

- Presupuesto del revisor: 1 ronda
- Ronda 1 del revisor: AMBER · acuerdo d6f9f339
- Decisión del owner (2026-12-16): tras el AMBER de la ronda 1, se arreglan los tres fallos y dos de los
  opcionales, cada uno con su caso, y pasa una segunda ronda del revisor, corta, solo sobre esa rodaja,
  fuera del presupuesto. Los arreglos:
  - `--cierra` ya no repite `- Sin comparar al cerrar:` si es la que ya está escrita sin ronda del
    visual detrás; la lee `sin_comparar_escrita`, que también usa `estado.sh` (caso 15b);
  - la ruta de la maqueta pasa por `limpia_ruta`, como en `ciclo.sh`, en `maquetas_rutas` (caso 4b);
  - las rutas de `COMPONENTES` se normalizan, y `"."` o `"ds/."` traen igual (caso 8b);
  - `--comparada` sin `CAPTURAS` sale con 3 sin escribir, como dice el spec (caso 6c);
  - una anotación con paréntesis anidados ya no esconde el símbolo (caso 8c);
  - y casos sin arreglo de código: «falta la vista», «vista rota» y «aprobada sin vista» (11b), y la
    línea escrita que enseña `estado.sh` (15c).
  Los cinco casos con arreglo fallan contra el código de antes; el 11b caza el mutante del revisor.
  `verifica-capturas.sh`, 25 de 25 con bash 5 y 3.2; `verifica-rodaja.sh` 58, `verifica-estado.sh` 13
  y `verifica-ciclo.sh` 85, con los dos. La frase del requisito «los de `COMPONENTES` que nombran a
  esos» se queda, con la decisión fechada en el escenario «El componente llega por otro»: en el texto
  del requisito pasaba de 500 caracteres y `openspec validate --strict` lo rechazaba. PIEZAS y el
  comentario de `pantallas_tocadas` dicen la dirección del escenario. Quedan sin cambiar, a propósito:
  `EMPEZADO` sin prefijo, como `ANTES` y `FALLOS` en el mismo shell; un archivado posterior sin
  `- Vista:` tapa la vista del anterior, que es «vale el último» y `capturas.sh` lo nombra; y
  `estado.sh` calcula dos veces por cambio, que solo cuesta tiempo.
- Ronda 2 del revisor: GREEN · acuerdo 08d737cd
- Tras la ronda 2 (2026-12-16), sin tocar lo que hace el código: dos casos que fijan las ramas que el
  revisor rompió sin que el banco lo viera. En el 15d, si lo que falta comparar cambia, el `--cierra`
  siguiente escribe la línea nueva, y una ronda del visual anula la escrita: con AVISA, `estado.sh` dice
  «comparado»; con BLOQUEA, `--cierra` la vuelve a escribir. Cada uno caza su mutante («cualquier
  línea basta» y «la ronda no anula»). `verifica-capturas.sh`, 27 de 27 con bash 5 y 3.2. El límite
  que señaló del `gsub` de paréntesis —un `(` sin cerrar en una cadena de la misma línea esconde el
  nombre— queda declarado en el comentario de `pantallas_tocadas` y en PIEZAS.
- Ronda 1 del juez: ACEPTADO · comportamiento: no
- Tras el juez (2026-12-16): el comentario del caso 9 de `verifica-capturas.sh` fecha su recuento («las
  seis vistas con `BottomActionBar`, contadas el 2026-12-09»), que el juez señaló porque envejece. El
  del caso 11, las nueve pantallas que rehízo `ds-5`, es un hecho pasado y no cambia.
- Sin revisar al cerrar: 29 líneas · docs/PIEZAS.md, scripts/lib-kit.sh, scripts/verifica-capturas.sh
