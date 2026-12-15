# Tasks

## 1. El paso, fuera de la condición

- [x] 1.1 `scripts/verifica.sh`, `_kit_corre_paso`: lo que dice el diseño D1, con un comentario de dos
      o tres líneas que diga por qué el paso no va en la condición del `if`. Verificación:
      - `bash -n` y shellcheck en verde;
      - `verifica-reglas.sh`, 44 de 44 con bash 5 y con `/bin/bash` 3.2. Antes del arreglo, 43 de 44
        con 5;
      - a mano, con los dos bash y en un repositorio de prueba fuera de este, anotando aquí la
        salida: una errata en `reglas()`, una función con `set -e` que falla, la misma con
        `paso_externo` y `--externos`, un `kit.conf` con `set -e` y un paso en rojo, un comando
        suelto que falla tras un paso con `set -e` activo, una función que usa un `e` y un `r`
        globales del `kit.conf`, y todo verde.

      Medido (2026-12-14), en un repositorio de prueba, con 3.2.57 y 5.3.20, contra `HEAD` y contra
      el arreglo. «Firma» es lo que dice `--comprueba` después:

      | caso | `HEAD`, 3.2 | `HEAD`, 5 | arreglo, los dos |
      |---|---|---|---|
      | errata en `reglas()` | salida 1, sin firma | **0, firma** | 1, sin firma |
      | función con `set -e` | 1, sin firma | **0, firma** | 1, sin firma |
      | la misma, `--externos` | 1, rojo | **0, verde** | 1, rojo |
      | `kit.conf` con `set -e`: rojo y verde | 1, informe con los dos | igual | igual |
      | comando suelto que falla tras un paso, con `set -e` | 1, corta ahí | igual | igual |
      | función que usa `e` y `r` del `kit.conf` | 0, firma | igual | igual |
      | todo verde | 0, firma | igual | igual |

      `bash -n` y shellcheck, en verde. `verifica-reglas.sh`, 44 de 44 con los dos.

      Fuera de lo pedido, medido también: un `kit.conf` con `set -E` y un `trap … ERR` que hace
      `exit` corta la verificación en el primer paso en rojo, con su código y sin informe; antes la
      condición lo tapaba. Sin `set -E`, no cambia nada. No consta ningún `kit.conf` así. Con
      `return` en vez de `exit` firmaba en verde: lo cazó la ronda 1, y se arregla en la 3.1.
- [x] 1.2 `docs/PIEZAS.md`, en los límites de `verifica.sh`: que un `paso` no se llame dentro de un
      `if` ni delante de un `||` o un `&&`, y por qué, en una o dos frases. Verificación:
      `grep -n 'set -e' docs/PIEZAS.md`.
- [x] 1.3 `kit.conf`, `LIMITES`: los bancos corren con el `bash` del PATH, y con el otro no se han
      probado. Verificación: sale en el informe de la 2.2.

## 2. Cierre

- [x] 2.1 Todos los bancos, con bash 5 y con `/bin/bash` 3.2, en verde. Verificación: anotar aquí la
      última línea de cada uno.

      Medido (2026-12-14), los ocho con salida 0 y las mismas líneas con 5.3.20 y con 3.2.57:
      - ✅ el hook cumple los 39 casos.
      - ✅ el detector cumple los 26 casos.
      - ✅ rodaja.sh cumple los 51 casos.
      - ✅ verifica.sh cumple los 135 casos.
      - ✅ doc-paquetes.sh cumple los 20 casos.
      - ✅ ciclo.sh cumple los 35 casos.
      - ✅ reglas.sh cumple los 44 casos.
      - ✅ estado.sh cumple los 9 casos.
- [x] 2.2 `bash scripts/verifica.sh` del kit en verde con el `bash` del PATH, que es 5. Verificación:
      anotar aquí la última línea.

      Con `/opt/homebrew/bin/bash` (2026-12-14): «✅ verde · toolchain: Swift 6.4 · Xcode 27.0 ·
      firmado contra el árbol verificado — no dice nada de otros toolchains.» El informe lleva la
      línea nueva de `LIMITES`.
- [x] 2.3 `claude plugin validate --strict .` y `bash scripts/autocomprueba.sh` en verde.
      Verificación: anotar aquí sus últimas líneas.

      «✔ Validation passed» y «✅ kit sano — se puede publicar.»

## 3. Tras la ronda 1 del revisor

- [x] 3.1 `scripts/verifica.sh`: el paso cuenta como fallido hasta que acaba bien, y `set +e; trap - ERR`
      después del último paso. Verificación: a mano, con los dos bash y contra `HEAD`, anotando aquí
      la salida: `set -E` con `trap 'return 1' ERR`; `set -e` sin ficheros Swift ni Kotlin, en rojo y
      en verde; `set -e` con un duplicado; `trap 'exit 1' ERR` sin `set -E`; y otra vez los siete de
      la 1.1.

      Medido (2026-12-14), igual con 3.2.57 que con 5.3.20:

      | caso | `HEAD` | arreglo |
      |---|---|---|
      | `set -E; trap 'return 1' ERR`, rojo y verde | 1, informe con los dos | 1, sin firma; el informe no nombra el paso |
      | `set -e`, sin Swift ni Kotlin, rojo y verde | **3, sin informe** | 1, informe con los dos |
      | `set -e`, sin Swift ni Kotlin, todo verde | **3, sin informe ni firma** | 0, firma |
      | `set -e`, con un duplicado | **1, sin informe** | 1, informe con los dos y el duplicado |
      | `trap 'exit 1' ERR`, sin Swift ni Kotlin | **1, sin informe** | 1, informe con los dos |

      Los siete de la 1.1, como en su tabla. Y tres pasos en rojo de cuatro, con un `paso_externo`:
      «3 paso(s) en rojo», como antes.
- [x] 3.2 La spec y `docs/PIEZAS.md`: el límite de `[[ … ]]` y `(( … ))`, y el resto de condiciones.
      Verificación: los ejemplos del límite, medidos con los dos bash.

      Medido: `paso "f" f || true` y `while ! paso "f" f`, rojo con 3.2 y verde con 5. Un `[[ … ]]` en
      `reglas()` y un `(( … ))` en una función con `set -e`, verde con 3.2 y rojo con 5. Los mismos dos
      con `[ … ]`, rojo con los dos.
- [x] 3.3 Los ocho bancos con los dos bash, y `bash scripts/verifica.sh` en verde con el del PATH.
      Verificación: anotarlo aquí.

      Los ocho con salida 0 y las mismas líneas de la 2.1, con los dos. `verifica.sh`, con bash 5:
      «✅ verde · … firmado contra el árbol verificado». `claude plugin validate --strict .` y
      `autocomprueba.sh`, en verde.

## 4. Tras la ronda 2 del revisor

- [x] 4.1 `scripts/verifica.sh`: el `trap … ERR` del proyecto se aparta del código del kit y se repone
      dentro del paso; se quita la cuenta previa de la 3.1. Verificación: la matriz de 24 `kit.conf`,
      con los dos bash, contra `HEAD`; anotar aquí lo que difiere de `HEAD` con 3.2 y con 5.

      Medido (2026-12-14) sobre el fichero del repositorio. Cada `kit.conf` da código de salida,
      firma y pasos nombrados en el informe:
      - con 3.2, los 24 igual que `HEAD` con 3.2. Los 24 llevan un fichero Swift, y son los de
        `b5r3.*/matriz.sh` en el scratchpad de la sesión;
      - con 5, igual que `HEAD` con 3.2 salvo:
        - `trap 'return 0'` con `set -E`, verde y firma. Es el límite declarado;
        - `trap 'echo fallo; return'` y `'echo fallo; exit'` con `set -E`, rojo; con 3.2, verde;
        - `( noexiste )` en `reglas()`, rojo; con 3.2, verde.

        En las dos últimas el lado de 5 es el rojo. La de `( … )` es una diferencia declarada; la del
        trap sin código la declaró después la ronda 3, que también vio que `return 0` sale rojo con 3.2.

      Lo que cazaron las rondas, cerrado con los dos bash: un paso que lee `FALLOS`; `trap 'return 1'`;
      `set -e` sin Swift ni Kotlin y con un duplicado; `trap 'exit 1'` sin `set -E`. Comprobado también:
      - un trap con comillas y un salto de línea se repone igual;
      - `--externos` con `set -E` y `trap 'exit 1'` sale en rojo;
      - el trap sigue avisando en los comandos de `kit.conf` de después de un `paso` suelto;
      - con `trap 'exit 1'`, un rojo sobre un árbol que tenía firma verde la deja sin validez.
- [x] 4.2 La spec y `docs/PIEZAS.md`: el límite del `( … )` en `reglas()` y el del trap que acaba en
      éxito, sin decir que las diferencias son dos. Verificación: medidos en la 4.1.

      Los dos, con los ejemplos de la matriz de la 4.1. Corregido tras la ronda 3, solo texto: sin decir
      cuántas diferencias son, con el trap sin código de 3.2 y con `set -E` como condición del trap.
- [x] 4.3 Los ocho bancos con los dos bash, y `bash scripts/verifica.sh` en verde con el del PATH.
      Verificación: anotarlo aquí.

      Los ocho con salida 0 y las líneas de la 2.1, con 5.3.20 y con 3.2.57. La firma, tras el texto de
      la ronda 3, con bash 5: «✅ verde · … firmado contra el árbol verificado», y `--comprueba` válida.

## Workflow follow-up

- `/kit-revisa`, con el presupuesto declarado antes de la primera ronda.
- `/kit-acepta`, una ronda: el cambio toca `scripts/`.
- Cerrar con `rodaja.sh --cierra`, archivar sincronizando las specs y commitear por la puerta.
- Sacar versión y empujar, solo si el owner lo pide.

- Presupuesto del revisor: 1 ronda
- Ronda 1 del revisor: AMBER · acuerdo fbf344a1
- Presupuesto del revisor: 2 rondas · decisión del owner, 2026-12-14: arreglar los dos hallazgos de código de la ronda 1 y que el revisor mire esos arreglos
- Ronda 2 del revisor: AMBER · acuerdo 886b49bd
- Presupuesto del revisor: 3 rondas · decisión del owner, 2026-12-14: apartar el trap del proyecto del código del kit y que el revisor mire solo esas líneas
- Ronda 3 del revisor: AMBER · acuerdo f990c536
- Ronda 1 del juez: ACEPTADO · comportamiento: no

## Al cerrar

- Lo que la decisión del owner 1 cambia también con 3.2: un `kit.conf` con `set -e` o con un
  `trap … ERR`, sin Swift ni Kotlin o con un duplicado, salía sin informe y ahora lo da, y con todo
  en verde firma. Por eso dejan de ser exactas al pie de la letra tres frases escritas antes de esa
  decisión: «con bash 3.2, nada» (Impact), «que ya es así» (Capabilities) y «sin cambiar lo que ve un
  proyecto con 3.2» (Goals del diseño). Lo señaló el juez; no se reescriben.
- Tras el juez, solo prosa: el límite del trap en la spec y en `docs/PIEZAS.md` dice «puede dejar»,
  porque con 3.2 `return 0` sale en rojo. Y las dos anotaciones de la 4.1 y la 4.3.
- Sin revisar al cerrar: 7 líneas · docs/PIEZAS.md
