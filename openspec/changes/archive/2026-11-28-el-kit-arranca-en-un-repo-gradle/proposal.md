# El kit arranca en un repositorio Gradle

- PRD: openspec/prd/kmp-gradle.md
- Trozo: B+D+E de cuatro (A; B+D+E; C; F+G), el segundo del orden acordado.
- Aprobado por el owner: 2026-11-28

## Why

En un repositorio Gradle el kit no sabe empezar ni decir con qué ha verificado:
- `/kit-init` solo descubre `Package.swift` y `.xcodeproj`;
- las plantillas solo traen ejemplos de Swift;
- la línea del toolchain solo conoce `swift`, `xcrun` y `xcodebuild`, así que una firma verde no
  dice con qué JDK, Gradle ni Kotlin se consiguió.

## What Changes

- **El toolchain (B).** Con `gradlew` o `gradle/wrapper/gradle-wrapper.properties` en la raíz, la
  línea añade el JDK, la versión de Gradle del wrapper y la de Kotlin si está en
  `gradle/libs.versions.toml`. Se conservan Swift y Xcode cuando existen. Sigue siendo una línea.
  - El JDK sale primero de `JAVA_HOME`, porque es el que usa `gradlew` cuando está definido; si no,
    del `java` del PATH. La línea dice de cuál de los dos salió.
  - Si los dos existen y difieren, lo avisa, como hoy con el swift del PATH frente al de Xcode.
  - Todo leyendo ficheros: sin lanzar `./gradlew` ni `java`.
- **`/kit-init` (D).** Detecta Gradle (`settings.gradle(.kts)`, `gradlew`), lista los módulos que
  declara `settings`, y escribe un `kit.conf` con pasos de Gradle. Antes de verificar asegura en
  `.gitignore` lo que Gradle genera: `build/`, `.gradle/`, `.kotlin/` y `local.properties`. La
  firma fotografía el árbol antes y después de los pasos, y un fichero generado sin ignorar la pone
  en rojo.
- **Las plantillas (E).**
  - `kit.conf.ejemplo` gana un bloque KMP comentado: `JAVA_HOME` fijado en vez de heredado del
    shell, tests del código compartido, build de Android, lint, su `FUENTES`, y un `LIMITES` propio
    («la app de iOS no se compila en esta firma», «los tests instrumentados y de UI van en CI»).
  - `openspec-config.yaml.ejemplo` pasa a un contexto neutro al lenguaje.
- La documentación de lo que cambia (`FLUJO.md`, `PIEZAS.md`), en este mismo cambio.

## Capabilities

### New Capabilities
- `preparacion-del-proyecto`: qué deja montado `/kit-init` y qué traen las plantillas, para un
  proyecto Swift o Gradle.

### Modified Capabilities
- `verificacion-firmada`: en un repositorio Gradle, la firma dice también con qué JDK, Gradle y
  Kotlin se verificó. Solo cambia esa línea: cómo se firma, cómo se juzga la firma y la puerta
  siguen igual.

## Fuera de alcance

- Lanzar `./gradlew`, `java` o cualquier herramienta de Gradle para conocer versiones.
- Comparar el JDK local con el del CI, igual que hoy no se compara Swift.
- La documentación de dependencias (`/kit-doc`), el detector y la skill: son los otros trozos.
- Android sin KMP, y cualquier otro lenguaje.
- Hooks nuevos.

## Criterios de aceptación

- [ ] Con `gradle/wrapper/gradle-wrapper.properties` y sin Swift, la cabecera `toolchain:` nombra la
      versión de Gradle. El `gradlew` del caso deja un fichero testigo si se ejecuta, y el testigo no
      existe después. Fijado por un caso de banco.
- [ ] Con un `JAVA_HOME` cuyo `release` dice una versión, la línea dice `JDK <versión> (JAVA_HOME)`.
      Fijado por un caso de banco.
- [ ] Sin `JAVA_HOME`, con un `java` en el PATH, la línea dice `JDK <versión> (PATH)`, y el `java`
      del caso, que también deja un testigo si se ejecuta, no se ejecuta. Fijado por un caso de
      banco.
- [ ] Con los dos, de versiones distintas, la línea lo avisa y la verificación no se bloquea.
      Fijado por un caso de banco.
- [ ] Con `kotlin = "…"` en `gradle/libs.versions.toml`, la línea nombra Kotlin. Fijado por un caso
      de banco.
- [ ] En AppStarter, que no tiene Gradle, la línea del toolchain es idéntica antes y después:
      salida de los dos.
- [ ] `kit.conf.ejemplo` trae el bloque KMP comentado, y descomentado pasa `bash -n`.
      `openspec-config.yaml.ejemplo` no nombra Swift, SPM ni Xcode: `grep`.
- [ ] `/kit-init` sobre la app KMP real del owner deja un `kit.conf` sin `swift build`, un
      `.gitignore` que cubre `build/`, `.gradle/`, `.kotlin/` y `local.properties`, y termina con
      `/kit-verifica` en verde. Es una prueba real, porque el comando es prosa: se anota con sus
      salidas.
- [ ] `claude plugin validate --strict`, `scripts/autocomprueba.sh` y `/kit-verifica` del kit, en
      verde.

## Impact

- **Cambia**: `scripts/lib-kit.sh` (`toolchain`), `scripts/verifica-salidas.sh` (casos nuevos),
  `commands/kit-init.md`, `plantillas/kit.conf.ejemplo`, `plantillas/openspec-config.yaml.ejemplo`,
  `docs/FLUJO.md`, `docs/PIEZAS.md`.
- **Quien usa el kit**: en un proyecto sin Gradle, nada. En uno Gradle, la firma dice más. Saldría
  como versión MINOR, con el resto de la serie.
- **Riesgo**: que la línea diga un JDK que no es el que compila. Se declara: `org.gradle.java.home`
  y `jvmToolchain` pueden elegir otro, y eso no se ve sin ejecutar Gradle.
