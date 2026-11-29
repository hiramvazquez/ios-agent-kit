## 1. La línea del toolchain

- [x] 1.1 `scripts/lib-kit.sh`, `toolchain`: con `gradlew` o el wrapper en la raíz, JDK, Gradle y
      Kotlin según el diseño (§1, §2, §5). Sin ejecutar `gradlew` ni `java`. Su cabecera declara el
      límite del JDK que compila y los formatos que no lee. Verificación: `bash -n`, shellcheck, y
      la 1.2.
      *(2026-11-28: `toolchain_gradle`, con `version_jdk` y `sigue_enlaces`. Los avisos van al final de
      la línea, así que la de un repositorio sin Gradle no cambia. La cabecera declara el límite del
      JDK que compila y que solo lee la `distributionUrl` y un `kotlin = "…"` en `[versions]`.
      `bash -n` y shellcheck, limpios.)*
      *(2026-11-28, tras la ronda 1 del revisor, AMBER: con `/usr/bin/java` en el PATH y `JAVA_HOME`
      definido, la firma avisaba de dos JDK distintos que no lo eran —reproducido: «26.0.2» frente a
      «21.0.13.1», con `java -version` dando 26—. El lanzador ejecuta el de `JAVA_HOME`, y ahora se
      hace lo mismo. Por decisión del owner, en el código, con segunda ronda.)*
- [x] 1.2 `scripts/verifica-salidas.sh`, un caso por criterio de la propuesta:
      - Gradle, con un `gradlew` testigo que no se ejecuta;
      - `JAVA_HOME`;
      - el PATH, con un `java` testigo que no se ejecuta;
      - los dos distintos, con aviso y sin bloquear;
      - Kotlin desde el catálogo;
      - sin Gradle, la línea de antes.

      Verificación: banco en verde, también con `/bin/bash` 3.2.
      *(2026-11-28: `✅ verifica.sh cumple los 112 casos.`, también con `/bin/bash` 3.2; siete nuevos.
      Contra la versión anterior fallan los cinco de los criterios —Gradle, `JAVA_HOME`, PATH, los
      dos distintos y Kotlin—; los dos que vigilan que no se ejecute nada y que sin Gradle no cambie
      la línea pasan con las dos, como deben. El PATH llega al `java` por un enlace relativo, como el
      de Homebrew.)*
      *(2026-11-28, tras la ronda 1: 113 casos, también con `/bin/bash` 3.2. El enlace vive ahora a
      otra profundidad que el repositorio: antes, un `sigue_enlaces` que resolvía contra el
      directorio de trabajo pasaba igual; ahora fallan 2 casos con él. Y uno nuevo, solo donde existe
      el lanzador de macOS: con `/usr/bin/java` primero en el PATH, sin aviso; contra la versión de la
      ronda 1, falla.)*
- [x] 1.3 AppStarter: la línea del toolchain con la versión anterior y con esta. Verificación:
      idénticas, anotadas aquí.
      *(2026-11-28: antes «Swift 6.4 · Xcode 27.0»; después, «Swift 6.4 · Xcode 27.0», también con
      `JAVA_HOME` puesto. Idénticas.)*

## 2. Arrancar un proyecto Gradle

- [x] 2.1 `plantillas/kit.conf.ejemplo`: el bloque KMP comentado (diseño §3), con su `FUENTES` y
      sus `LIMITES`. `plantillas/openspec-config.yaml.ejemplo`: contexto neutro al lenguaje.
      Verificación: el bloque, descomentado con `sed`, pasa `bash -n`; `grep -iE
      'swift|spm|xcode'` no encuentra nada en la de OpenSpec; y el paso «variables pegadas» del
      kit sigue en verde.
      *(2026-11-28: el bloque va entre `#>>> KMP` y `#<<< KMP`; dentro, lo de `##` es explicación y
      lo de `# ` es código, así que `sed '/^#>>> KMP/,/^#<<< KMP/s/^# //'` lo descomenta y el fichero
      pasa `bash -n`. Cargado, da `JAVA_HOME`, `FUENTES` y tres pasos de Gradle. Sin `ANDROID_HOME`,
      por indicación del owner: lo resuelve `local.properties`. `grep -ciE 'swift|spm|xcode'` en la
      de OpenSpec: 0. «variables pegadas»: ninguna.)*
- [x] 2.2 `commands/kit-init.md`: detectar Gradle, leer los módulos, escribir el `kit.conf` desde el
      bloque KMP y asegurar las cuatro rutas en `.gitignore` antes de verificar (diseño §4).
      Verificación: `scripts/autocomprueba.sh` y `claude plugin validate --strict .`, en verde.
      *(2026-11-28: las cuatro rutas se preguntan a `git check-ignore`, no se buscan como texto, por
      indicación del owner: un `.gitignore` puede decirlo de otra forma (`**/build/`, `.gradle`) y no
      se duplica. Durante la 2.3 se corrigió la prosa del JDK: `JavaVersion` y `JvmTarget` son el
      bytecode, no el JDK que ejecuta Gradle; sale de `jvmToolchain(…)` o del README. Y los pasos
      usan las tareas que el proyecto ya documenta. `autocomprueba.sh` «✅ kit sano» y `claude plugin
      validate --strict .` «✔ Validation passed».)*
      *(2026-11-28, tras la ronda 1: el bucle miraba la raíz y los módulos, y no `buildSrc/` ni los
      `includeBuild(…)`; con un `.gitignore` como el de Android Studio (`/build`), la primera firma
      salía en rojo por `buildSrc/build/`. Ahora cada build incluido se mira con sus cachés, y lo que
      falte se añade sin barra delante. Probado en un repositorio de juguete con `buildSrc/`: antes
      faltaban `./.kotlin/`, `buildSrc/build/` y `buildSrc/.kotlin/`; tras añadir `build/` y
      `.kotlin/`, nada, y un `.class` en `buildSrc/build/` queda ignorado.)*
      *(2026-11-28, tras la ronda 2 del revisor, AMBER: el `grep` no veía un `includeBuild 'x'` de
      Groovy, sin paréntesis y sangrado, y la primera firma salía en rojo —reproducido por el
      revisor—. En la causa: el bucle ya no enumera lo que declara `settings`, sino los ficheros que
      hacen que Gradle genere algo —cada `build.gradle*`, su `build/`; cada `settings.gradle*` o
      `buildSrc/`, sus cachés—, y el `grep` de módulos acepta `include` e `includeBuild` con o sin
      paréntesis. Probado en bash y zsh: en el caso Groovy del revisor echa en falta
      `build-logic/convention/build/`, la variante que él dejó como hipótesis; en ValetLavanderia,
      nada. Y su opcional: con `build/` va `!**/src/**/build/` —un `!src/**/build/` solo vale para un
      `src/` en la raíz—, comprobado con un `Foo.kt` en `…/kotlin/build/`. Es prosa: sin otra ronda.)*
- [x] 2.3 Prueba real: `/kit-init`, con los ficheros de esta versión, sobre la app KMP del owner, en
      la ruta que dé él. Verificación: `kit.conf` sin `swift build`, `.gitignore` con las cuatro
      rutas, y `/kit-verifica` en verde, con su línea del toolchain. Lo que salga, con sus salidas,
      se anota aquí.
      *(2026-11-28, sobre `~/Developer/PROYECTOS/ValetLavanderia`, siguiendo el `commands/kit-init.md`
      de esta versión:*
      *- descubrimiento: sin `Package.swift`; `gradlew` y `settings.gradle.kts`, con
        `include(":shared")` e `include(":androidApp")`; sin `jvmToolchain`, y el README pide JDK 21
        y documenta `:shared:jvmTest` y `:androidApp:assembleDebug`.*
      *- `kit.conf`: el bloque KMP con `export JAVA_HOME="$(/usr/libexec/java_home -v 21)"`,
        `FUENTES="shared androidApp iosApp"`, dos límites y tres pasos —`:shared:jvmTest`,
        `:androidApp:assembleDebug`, `lint`—. `grep -c 'swift build'`: 0.*
      *- `.gitignore`: `git check-ignore` da cubiertas `build/`, `shared/build/`, `androidApp/build/`,
        `.gradle/`, `.kotlin/` y `local.properties`; no se añadió ninguna. Solo `.agent-kit/`.*
      *- `/kit-verifica` con el `verifica.sh` de esta versión, rc=0 en 15 s con el daemon caliente:
        «✅ shared · tests», «✅ androidApp · build», «✅ lint», «✅ sin lógica repetida que toque este
        cambio (6 ficheros mirados: 2 Swift · 4 Kotlin)», y «✅ verde · toolchain: Swift 6.4 · Xcode
        27.0 · JDK 21.0.13.1 (JAVA_HOME) · Gradle 9.6.1 · Kotlin 2.4.10». El árbol sucio es solo lo
        que escribió `/kit-init`; ningún fichero del build. Puerta instalada; lo escrito, stageado y
        sin commitear; `--comprueba` sigue dando la firma por válida.)*

## 3. Documentación

- [x] 3.1 `docs/FLUJO.md`, donde enseña la línea del toolchain, y `docs/PIEZAS.md`, en la sección de
      `verifica.sh` y en la fila de `/kit-init`: lo que dice la línea en un proyecto Gradle, su
      límite, y lo que monta `/kit-init`.
      *(2026-11-28: hecho. Y fuera de esa lista, porque dejaba de ser verdad: la frase del README que
      F escribió —«En un proyecto Gradle, hoy, `/kit-init` solo descubre paquetes Swift…»— se borra.)*

## 4. Cierre

- [x] 4.0 `.claude-plugin/plugin.json`: la versión a 2.6.0, o a la MINOR siguiente a la última
      publicada. Decisión del owner (2026-11-28): sube aquí, porque B es ahora el último cambio de la
      serie, y F no la subió. Verificación: `claude plugin validate --strict .` y
      `scripts/autocomprueba.sh` en verde.
      *(2026-11-28: 2.5.0 → 2.6.0; la última publicada es la 2.5.0, así que las dos reglas dan lo
      mismo. «✔ Validation passed» y «✅ kit sano».)*
- [x] 4.1 `/kit-verifica` del kit en verde.
      *(2026-11-28: `bash scripts/verifica.sh`, los 12 pasos en verde, `verificado:
      2026-11-29T01:26:57Z`. La duplicación de bash, a mano: las 9 líneas de antes.)*
- [x] 4.2 `/kit-revisa`, con el presupuesto declarado antes de la primera ronda.
      *(2026-11-28: dos rondas, el presupuesto subido por el owner tras la 1. AMBER: tres hallazgos,
      arreglados —el del `/usr/bin/java` en el código—. AMBER: el `includeBuild` de Groovy, arreglado
      en la prosa de `/kit-init`; ver la 2.2. Firma del kit tras el último arreglo, verde.)*
- [x] 4.3 `/kit-acepta`, una ronda, ceñida a los criterios con evidencia de banco o de comando
      (regla del repositorio: el cambio toca `scripts/`).
      *(2026-11-28: ACEPTADO, con los nueve criterios y las dos indicaciones del owner ejecutados por
      el juez. Contra HEAD fallan 6 de 113 casos del banco. Deja anotado que la rama «salvo que haya
      `Package.swift`» de `/kit-init` no la ha ejercitado nadie: es prosa y queda fuera del juicio.)*

## Workflow follow-up

- Paso `aplica` de `/kit-ciclo`: antes de tocar nada, la línea `- En curso: AAAA-MM-DD`.
- Archivar y commit por la puerta, con la entrada de la bitácora. El push y la versión los decide
  el owner.
- En curso: 2026-11-28
- Presupuesto del revisor: 1 ronda
- Ronda 1 del revisor: AMBER · acuerdo 8da8c1cf
- Presupuesto del revisor: 2 rondas
- Ronda 2 del revisor: AMBER · acuerdo d12f7dc9
- Ronda 1 del juez: ACEPTADO · comportamiento: sí
