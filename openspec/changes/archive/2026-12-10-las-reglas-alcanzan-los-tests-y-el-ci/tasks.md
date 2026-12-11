# Tasks

## 1. El banco primero

- [x] 1.1 `scripts/verifica-reglas.sh`, grupo «las reglas que miran los tests», con los cuatro casos
      de la propuesta. Cada uno cita en su comentario el fallo de ValetLavanderia del que nace. Y en
      «la plantilla», la aserción del `paso` de la correspondencia y la del `JAVA_HOME` con
      `CI=true`. Verificación: contra el código de hoy, los casos nuevos salen en rojo y los de antes
      siguen en verde.

      Medido el 2026-12-10 con el kit en `1003d9c`: «❌ 6 de 37 caso(s) fallan». Son los cuatro del
      grupo y las dos aserciones de «la plantilla»; los 31 de antes, en verde. La del `paso` también
      lo corre sobre un repositorio con un ViewModel con doble y otro sin él, y espera que nombre
      solo el segundo.

## 2. `regla_tests`

- [x] 2.1 `scripts/reglas.py`: `--tests` en `expresion` (diseño D1). La cabecera dice qué reconoce
      como test y qué no, con el ejemplo de `maestro/`. `scripts/lib-kit.sh`: `regla_tests`, en la
      lista de su comentario. Verificación: `python3 -I -m py_compile scripts/reglas.py`;
      `bash scripts/verifica-reglas.sh` en verde, con los casos de la 1.1.

      Medido el 2026-12-10: `py_compile` sin salida; los cuatro casos del grupo, en verde, y el
      banco en «❌ 2 de 37»: las dos aserciones de «la plantilla», que son de la 3.1.
- [x] 2.2 La medida en ValetLavanderia, sobre una copia temporal y sin tocar el original:
      - `regla_tests` con la expresión de H2 sobre `'*ViewModelTest.kt'`;
      - `regla_tests` con la expresión del PIN de su `paso` sobre `supabase/tests`.

      Verificación: la primera da 21 líneas en 5 ficheros; la segunda, lo mismo que el `paso`. Las
      salidas y el tiempo, anotados aquí.

      Medido el 2026-12-10, solo leyendo el original, sobre dos copias en el scratchpad, con un
      `reglas()` que solo lleva las dos `regla_tests`. El commit que había en la auditoría es la
      misma HEAD de hoy, `3548bfb`, así que sus 21 líneas salieron del árbol de trabajo.
      - Árbol de trabajo de hoy, con 36 ficheros con cambios: `grep -E` y `re` de Python dan 21
        líneas en 5 ficheros. La `regla_tests` enseña 20, con las mismas `fichero:línea` que
        `grep`, y «… y 1 más», por el tope de 20 por regla: son 21 en 5. `reglas.sh` sale con 1 en
        0,39 s.
      - `3548bfb` sin el árbol de trabajo: 20 en 5, con `grep` y con la regla, en 0,22 s.
      - El PIN: sin hallazgos, igual que el `paso`, que sale con 0. Con dos PIN sembrados en la
        copia (`pin=123456` y `PIN_ADMIN=654321` en `supabase/tests/cerrar_cuentas_de_prueba.sh`),
        el `paso` y la `regla_tests` dan las mismas dos líneas, la 47 y la 48.

## 3. Las plantillas

- [x] 3.1 `plantillas/kit.conf.ejemplo`:
      - en el bloque de reglas, `regla_tests` con el ejemplo de H2 y el `paso` de la correspondencia,
        comentados, con su comentario (D2);
      - en el bloque KMP, `JAVA_HOME` con `CI=true` (D5).

      Verificación: `bash scripts/verifica-reglas.sh` en verde, con su caso de «la plantilla».
      Descomentado sobre la copia de ValetLavanderia, el `paso` da los 18 ViewModels de la auditoría;
      anotado aquí.

      Medido el 2026-12-10: el banco cumple los 37 casos. Sobre las dos copias de la 2.2, con el
      `FUENTES` de su `kit.conf` y la función de la plantilla corrida por un `paso`, sale con 1 y
      nombra 18. La lista es la misma que la del bucle de bash de la auditoría, en 0,28 s y
      0,39 s. La primera versión daba 20. Adaptada a `FUENTES`, nombraba también
      `platform/foundation/…/BaseViewModel.kt`, que es la base abstracta, y
      `shared/…/InicioViewModel.kt`, que es la cáscara y no tiene Logic. Ahora solo mira un ViewModel
      cuyo módulo declara `interface <Base>LogicProtocol`, como dice la spec, y el caso del banco
      lleva un ViewModel sin Logic.
- [x] 3.2 `plantillas/konsist/`: `build.gradle.kts` del módulo JVM, con `outputs.upToDateWhen { false }`,
      y los tres tests de ejemplo (D4). La cabecera de cada uno dice la versión de Konsist y la fecha
      en que se compiló. Verificación: sobre la copia de ValetLavanderia, montado a mano como lo haría
      `/kit-init` y con red para la primera descarga, `./gradlew :konsist:test` falla con los casos
      de H2, H5 y H8. Quitando la causa de
      cada uno en la copia, pasa. La versión, el tiempo de la primera ejecución con descarga y el de
      la segunda, anotados aquí.

      Medido el 2026-12-10 con Konsist 1.0.0-beta.1 (el último en Maven Central), JUnit 5.14.5,
      Kotlin 2.4.10, Gradle 9.6.1 y el JDK 21. Sobre una copia del árbol de trabajo, montado a mano
      como lo haría `/kit-init`: `konsist/`, `include(":konsist")` y seis líneas en el catálogo.
      - Primera ejecución: 54 s, con la descarga. Ni Konsist, 1,7 MB, ni su
        `kotlin-compiler-embeddable` 2.4.21, 56 MB, estaban en la caché de Gradle. Compila a la
        primera y fallan los tres. H2 nombra los mismos 18 ViewModels que la auditoría y que el
        `paso` de la 3.1. H5 nombra `CambiarDeLavanderiaFila` y `SalirDeLaSesion`
        (`MenuDeSesionView.kt`) y `Mas` (`InicioView.kt`), que reciben `NegocioViewModel`. H8 nombra
        las 7 funciones con cuerpo de `NuevoPedidoLogicProtocol`.
      - Quitada cada causa en la copia (los tres hijos reciben otro tipo, el protocolo se queda sin
        cuerpos y cada módulo tiene un doble por ViewModel): pasa, en 9 s.
      - Sin tocar nada, la tarea vuelve a correr y no sale «al día» (6 s). Con un cuerpo devuelto a
        `varianteDe`, fuera del módulo `konsist`, falla solo H8, nombrándola (9 s).
- [x] 3.3 `plantillas/ci-kit-verifica.yml.ejemplo` (D5), con el job `kit-verifica` y su cabecera:
      qué corre, qué no, la versión del kit, el repositorio público y que bloquear depende de
      proteger la rama, con la remisión a la lista de `docs/PIEZAS.md` (D6). Verificación:
      - `actionlint` sobre la plantilla, si está instalado; si no, anotado aquí;
      - `grep -n 'kit-verifica:'` da el job;
      - `grep -nE 'paths(-ignore)?:'` no da nada;
      - copiada a un repositorio de prueba en GitHub que dé el owner —crearlo y empujar a él es
        decisión suya—, el job sale en verde con el árbol limpio y en rojo con una regla rota. Las
        dos ejecuciones, enlazadas aquí.

      Medido el 2026-12-10.
      - `actionlint` no está instalado en esta máquina. El YAML se carga con Ruby: un job,
        `kit-verifica`, y `on:` con `push` y `pull_request` a `main`.
      - `grep -n 'kit-verifica:'` da la línea 36.
      - `grep -nE 'paths(-ignore)?:'` no da nada (sale con 1).
      - En GitHub, con la decisión del owner del 2026-12-10: «Créalo tú, público». El repositorio es
        https://github.com/hiramvazquez/kit-verifica-prueba, con un proyecto mínimo (`kit.conf` con
        un `paso` y `regla_consola`, y `src/A.kt`). El workflow es la plantilla rellenada como lo
        haría `/kit-init` para un proyecto sin Gradle ni Xcode: `ubuntu-latest`, sin `setup-java` y
        con el kit 2.8.2 clonado en su tag. Los commits van con la dirección noreply de GitHub.
        - Árbol limpio, `8eeded3`: el job `kit-verifica`, en verde. El log enseña «✅ la fuente
          existe», «✅ reglas del proyecto» y «✅ verde · toolchain: Swift 6.4.3».
          https://github.com/hiramvazquez/kit-verifica-prueba/actions/runs/48682528847
        - Con un `println` en `src/A.kt`, `a289985`: en rojo, con «❌ reglas del proyecto»,
          «src/A.kt:1 · consola» y «Process completed with exit code 1».
          https://github.com/hiramvazquez/kit-verifica-prueba/actions/runs/48682606768
      - Tras la ronda 1 del juez: la cabecera de la plantilla dice con qué versión del kit se comprobó,
        cuándo, en qué variante, y lo que no ha corrido todavía.

## 4. `/kit-init` y la prosa

- [x] 4.1 `commands/kit-init.md`, en el paso de las reglas: proponer Konsist en un repositorio Gradle,
      y montarlo solo con el sí del owner (D4). En un paso nuevo, antes de «Al terminar» (D5, D6):
      - proponer el CI con la versión del kit instalada, y escribirlo solo con el sí del owner;
      - leer con `gh`, solo con lecturas, la visibilidad del repositorio y si la rama exige
        `kit-verifica`; sin `gh`, o si es privado y no está protegida, preguntar el plan al owner;
      - describir el camino que toca, o los dos si no se sabe. Con protección: proteger `main` y
        exigir `kit-verifica` sin excepción para administradores, y que lo hace el owner. Sin
        protección: el CI avisa y no impide; bloquea la puerta local, que se salta con `--no-verify`
        y no existe en una máquina sin `/kit-verifica`; y dónde está la lista de qué activar si el
        plan cambia;
      - no proteger la rama ni escribir nada en GitHub.

      Verificación:
      - `grep -n -i 'konsist\|ci-kit-verifica' commands/kit-init.md`;
      - `grep -n -- '--no-verify' commands/kit-init.md` da el camino sin protección;
      - `grep -nE 'gh api .*-X|--method' commands/kit-init.md` no da nada;
      - `claude plugin validate --strict .` en verde.

      Medido el 2026-12-10: el primer `grep` da Konsist en el paso 2 y la plantilla de CI en el
      paso 5 nuevo. El segundo da las líneas 117 y 156, y la 156 es la del camino B (tras los arreglos de las rondas del revisor, 120 y 160). El tercero no
      da nada (sale con 1). `claude plugin validate --strict .` da «✔ Validation passed». Un test de
      Konsist que falla sobre el código de hoy deja su `paso` comentado, como una regla de
      seguridad: así se cumplen a la vez D4 («se queda») y «Al terminar» (la firma, en verde).
- [x] 4.2 `docs/PIEZAS.md`:
      - en `reglas.sh`, `regla_tests` y su límite;
      - en «La puerta de commit», los dos caminos. Con protección de rama, el CI es el sitio que no se
        salta. Sin ella, el CI solo avisa y la puerta local es la defensa, con sus límites. Y que el
        kit no protege la rama;
      - en esa misma sección, la lista de qué activar al pasar a un plan con protección, con los
        cinco puntos de D6;
      - en `/kit-init`, Konsist, el CI y cómo averigua el camino.

      `README.md`, en «Qué resuelve»: la fila del CI, que bloquea solo con la rama protegida.
      Verificación: `grep -n regla_tests docs/PIEZAS.md`; `grep -n 'ci-kit-verifica' docs/PIEZAS.md
      README.md`; en «La puerta de commit» aparecen los dos caminos y la lista, con `kit-verifica` y
      «Do not allow bypassing the above settings».

      Medido el 2026-12-10: `regla_tests` sale en `docs/PIEZAS.md` (314 y 326, su límite; tras los arreglos de las rondas del revisor, 316 y 328).
      `ci-kit-verifica` sale en `README.md:25` y en `docs/PIEZAS.md:201`. En «La puerta de commit»
      están los caminos A y B, la lista de cinco puntos con `kit-verifica` y «Do not allow bypassing
      the above settings», y que el kit no protege la rama. La fila de `/kit-init` de la tabla de
      comandos nombra Konsist, el CI y la lectura con `gh`.
- [x] 4.3 La lectura del estado de la rama, repetida al aplicar con las órdenes que escriba la 4.1,
      solo con GET, sobre un repositorio que dé el owner. Verificación: dan la visibilidad y
      `protected`, y la configuración del repositorio en GitHub no cambia. Las salidas, anotadas
      aquí.

      Medido el 2026-12-10 sobre los dos repositorios que eligió el owner, con las tres órdenes de
      la 4.1 tal cual. Son solo lecturas: `gh repo view`, y `gh api` sin `-f`, `-F` ni método, que
      es un GET.
      - `hiramvazquez/valet-lavanderia`: `"visibility":"PRIVATE"`, rama `main`,
        `{"exige":[],"protected":false}`. Privado y sin proteger, así que se pregunta el plan. El
        owner ya contestó el 2026-12-09: Free, camino B.
      - `hiramvazquez/ios-agent-kit`: `"visibility":"PUBLIC"`, rama `main`,
        `{"exige":[],"protected":false}`. Público: la protección está disponible, camino A, aunque
        hoy no está puesta.

## 5. Cierre

- [x] 5.1 `claude plugin validate --strict .`, `bash scripts/autocomprueba.sh` y
      `bash scripts/verifica.sh` del kit, en verde, con su última línea anotada aquí.

      Medido el 2026-12-10, después de la 4.2: «✔ Validation passed»; «✅ kit sano — se puede
      publicar.»; «✅ verde · toolchain: Swift 6.4 · Xcode 27.0 · firmado contra el árbol
      verificado», con los 13 pasos en verde, en 101 s. Después solo ha cambiado este `tasks.md`, y
      `verifica.sh --comprueba` da «✅ firma válida para este árbol».
      Repetido tras los arreglos de las dos rondas del revisor: «✔ Validation passed», «✅ kit sano»
      y «✅ verde · toolchain: Swift 6.4 · Xcode 27.0», en 98 s.
- [x] 5.2 `/kit-revisa`, con el presupuesto declarado antes de la primera ronda. Dos rondas, AMBER y AMBER, con las decisiones del owner al final de esta lista.
- [x] 5.3 `/kit-acepta`, una ronda, ceñida a los casos de banco y a la salida de los comandos: el
      cambio toca `scripts/`.
      Fueron dos: la segunda la pagó el owner, y las dos están anotadas al final de esta lista.
- [x] 5.4 `rodaja.sh --cierra`, justo antes de archivar.

## Workflow follow-up

- Archivar sincronizando las specs y commitear por la puerta.
- Sacar versión y empujar, solo si el owner lo pide.
- En ValetLavanderia, después de archivar y nunca desde este cambio: proponer allí, con
  `openspec-propose`, su CI desde la plantilla. Es el camino B, porque el owner confirmó Free: el CI
  solo avisa. Ese cambio cita la lista de `docs/PIEZAS.md` para cuando pase a Pro.
- Presupuesto del revisor: 1 ronda
- Ronda 1 del revisor: AMBER · acuerdo 87976a2c
- Decisión del owner (2026-12-10), después de la ronda 1 del revisor: se arreglan los cinco hallazgos en su causa. Son: (1) el `paso` y los tests de Konsist no dan verde sin haber mirado nada; (2) con un test de Konsist en rojo, el módulo tampoco se incluye; (3) el `paso` lee la cabecera de un doble aunque ocupe varias líneas; (4) Konsist cuenta un `object :` anónimo como doble; (5) con Gradle y pasos de iOS, el CI lleva `setup-java` y `setup-xcode`. También lo que faltaba de D3, la red de Konsist en `LIMITES`, y los cuatro opcionales de prosa y plantilla: `--fichero` con `regla_tests`, el «solo con su sí» de Konsist, la clave `junit5` del catálogo y el límite de un PR que cambia lo que se exige. Los casos de banco que propone no entran, porque nacen de una revisión. El revisor ve los arreglos en una segunda ronda.
- Medido el 2026-12-10, después de los arreglos de la ronda 1:
  - El banco cumple los 37 casos.
  - El `paso`, sobre las dos copias de ValetLavanderia, sigue dando 18 y sale con 1.
  - En proyectos sueltos, el `paso` sale con 1 en tres casos, y cada uno lo dice:
    - interfaces sin `Protocol`: «no ha mirado ningún ViewModel…»;
    - un `FUENTES` que no existe: «no existe nada»;
    - un módulo en la raíz con `FUENTES=src`: «no ha mirado…».
  - Con un doble cuya cabecera ocupa tres líneas y otro que es un `object :` anónimo, sale con 0.
  - Konsist, sobre la copia `valet32`, con las claves `junit5-*` al lado de la `junit` de JUnit 4 de Android Studio y un doble pasado a `object :` anónimo: compila, H2 pasa y solo falla H8, por el cuerpo de `varianteDe` (27 s).
  - En un proyecto Gradle mínimo sin capas, fallan los tres con su `check`: «ningún *View.kt», «ningún *LogicProtocol» y «ningún *ViewModel con su *LogicProtocol» (15 s).
- Presupuesto del revisor: 2 rondas
- Ronda 2 del revisor: AMBER · acuerdo 87976a2c
- Decisión del owner (2026-12-10), después de la ronda 2 del revisor: el `paso` vuelve a mirar línea a línea, que es lo que vio la ronda 1. Juntar en una línea todos los tests del módulo daba verde a un ViewModel probado con su Logic real cuando delante había una `data class` sin cuerpo. Su comentario declara el límite: un doble con la cabecera en varias líneas sale nombrado, que es un rojo a la vista, y Konsist sí lo lee. Se arreglan sin otra ronda los dos opcionales: los tests en `src/test`, en minúscula, y que Konsist no lea los comentarios al buscar un `object :` anónimo. Lo que no ha revisado nadie se declara al cerrar.
- Medido el 2026-12-10, después de la decisión de la ronda 2:
  - El banco cumple los 37 casos.
  - El `paso`, sobre las dos copias de ValetLavanderia, sale con 1 y da los mismos 18 que el bucle de la auditoría.
  - Los casos del revisor (en `scratchpad/rev3.5nBy`):
    - A, D y B, con la Logic real construida en un ayudante, salen en rojo;
    - C, con los tests en `src/test`, sale en verde;
    - un doble con la cabecera en tres líneas sale nombrado, que es el límite declarado;
    - uno que es un `object :` anónimo, no.
  - Konsist, sobre `valet32`:
    - con el `object :` anónimo solo en un comentario `//` y en uno `/* */`, H2 falla y nombra `OfertasViewModel`;
    - con él en el código, y sin cuerpos en el protocolo, pasa.
- Ronda 1 del juez: DEVUELTO · comportamiento: no
- Decisión del owner (2026-12-10), después de la ronda 1 del juez: se paga una segunda ronda del juez. Se añade al comentario del `paso` lo que da en ValetLavanderia, que es lo que pide el D2, con fecha para que la cifra no pase por actual. Medido ese día sobre la copia del árbol: mira 23 ViewModels con Logic y nombra 18.
- Presupuesto del juez: 2 rondas
- Ronda 2 del juez: TOPE · comportamiento: no
- Decisión del owner (2026-12-10), después de la ronda 2 del juez, que paró en el tope porque «el código y el acuerdo están bien; lo que queda son errores de hecho en el texto»: se corrige la frase de la spec `comprobaciones-mecanicas` que lista las carpetas de test, porque le faltaba `test<Algo>` (como `testFixtures`). El código y D1 sí la cuentan, y la frase pasa a `openspec/specs/` al archivar. Los números de línea de esta lista no se persiguen más: son los del día en que se midieron, y los arreglos de prosa posteriores los movieron. Se archiva sin más rondas.
- Sin revisar al cerrar: 204 líneas · plantillas/ci-kit-verifica.yml.ejemplo, plantillas/kit.conf.ejemplo, plantillas/konsist/build.gradle.kts, plantillas/konsist/src/test/kotlin/arquitectura/HijosSinViewModelTest.kt, plantillas/konsist/src/test/kotlin/arquitectura/LogicSinCuerposTest.kt, plantillas/konsist/src/test/kotlin/arquitectura/ViewModelConDobleTest.kt
