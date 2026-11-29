## Context

Ver `proposal.md`, «Why». Lo que condiciona el cómo:

- `toolchain` (`lib-kit.sh`) corre una vez por verificación y su línea se guarda en la firma. El
  contexto de cada turno, `/kit-estado` y la comprobación de firma válida la leen de ahí, y nadie
  la compara. Añadirle datos no invalida ninguna firma existente.
- `verifica.sh` carga `kit.conf` antes de los pasos y calcula el toolchain después, así que un
  `JAVA_HOME` exportado en `kit.conf` lo ven tanto los pasos como la línea.
- Medido en la máquina del owner el 2026-11-28:
  - en su terminal, `JAVA_HOME` es temurin-21 (lo pone `.zshrc`) y el `java` del PATH es el 26 de
    Homebrew;
  - en una sesión de Claude Code no se carga `.zshrc`: `JAVA_HOME` está vacío, y un `gradlew`
    lanzado desde ahí usaría el 26.
- `/kit-init` es prosa, sin banco. Las plantillas, también, salvo el paso del kit que mira
  variables pegadas en `kit.conf.ejemplo`.

## Goals / Non-Goals

**Goals:** que la firma de un proyecto Gradle diga con qué se consiguió, tan barato como hoy; y que
`/kit-init` monte un proyecto KMP sin que la primera firma salga en rojo.

**Non-Goals:** conocer el JDK con el que compila Gradle de verdad, y comparar con el CI.

## Decisions

### 1. Todo sale de ficheros

| dato | de dónde |
|---|---|
| Gradle | la `distributionUrl` de `gradle/wrapper/gradle-wrapper.properties` (`gradle-<versión>-bin.zip`) |
| Kotlin | `kotlin = "<versión>"` en la sección `[versions]` de `gradle/libs.versions.toml`; sin él, no se nombra |
| JDK | el `JAVA_VERSION` del fichero `release` de su JDK |

- **Descartado:** `./gradlew --version`. Arranca un daemon, tarda segundos y puede descargar
  Gradle entero.
- **Descartado:** `java -version`. Medio segundo de JVM por verificación, para un dato que ya está
  en un fichero.

### 2. El JDK: JAVA_HOME, si no el PATH, y dicho

- **Elegido:**
  1. Con `JAVA_HOME` definido, su `release`.
  2. Si no, el `java` del PATH, siguiendo sus enlaces hasta su JDK y su `release`.
  3. Si ese `java` es el lanzador de macOS (`/usr/bin/java`), que no es un JDK, se hace lo que
     haría él: el JDK de `JAVA_HOME` si está definido y, si no, el que elige
     `/usr/libexec/java_home`. No arranca ninguna JVM. *(2026-11-28, tras la ronda 1 del revisor:
     antes decía que el lanzador va siempre a `java_home`, y con `JAVA_HOME` definido no es así.)*
  - La línea dice `JDK 21.0.13 (JAVA_HOME)` o `JDK 26.0.2 (PATH)`.
  - Con los dos definidos y versiones distintas: `OJO: el JDK de JAVA_HOME (21.0.13) no es el del
    PATH (26.0.2)`.
- Es el orden de `gradlew`: usa `JAVA_HOME` si está y, si no, el `java` del PATH. El aviso es el
  mismo que ya existe para el swift del PATH frente al de Xcode.
- **Sin identificar:** si no hay JDK legible, `JDK sin identificar`, sin bloquear, como el resto de
  la línea.

### 3. `JAVA_HOME`, fijado en el `kit.conf`

El bloque KMP de la plantilla lo exporta al principio, con un ejemplo para macOS:
`export JAVA_HOME="$(/usr/libexec/java_home -v 21)"`. La verificación no depende así de qué shell
la lance, y la línea del toolchain nombra el mismo JDK que usan los pasos. Queda comentado: la
versión es del proyecto.

### 4. `/kit-init` con Gradle

- Detecta `settings.gradle(.kts)` y `gradlew` con `find`, por la misma razón por la que ya lo usa
  para `.xcodeproj`: en zsh, un patrón sin coincidencias aborta la línea.
- Lee los módulos de los `include(…)` de `settings`.
- Propone los pasos a partir del bloque KMP, con los nombres reales de los módulos.
- Añade a `.gitignore` las cuatro rutas que falten, como hoy hace con `.agent-kit/`.
- Un repositorio KMP con `iosApp/` y paquetes Swift recibe las dos cosas.

### 5. La línea sigue siendo una

El formato: `Swift 6.4 · Xcode 27.0 · JDK 21.0.13 (JAVA_HOME) · Gradle 8.10.2 · Kotlin 2.1.0`. Cada
dato que no está no ocupa sitio.

## Risks / Trade-offs

- **[El JDK de la línea no es el que compila]** → Límite declarado en la spec, en la cabecera de
  `toolchain` y en `PIEZAS.md`.
- **[Un `kit.conf` que fija `JAVA_HOME` con `java_home` corre en cada lectura de `kit.conf`]** →
  `estado.sh` y `ciclo.sh` lo cargan en un subshell; `java_home` tarda milisegundos.
- **[Un wrapper o un catálogo con otro formato]** → No se nombra lo que no se lee, y se declara en
  la cabecera.

## Migration Plan

Nada que migrar. Las firmas existentes siguen valiendo; la línea nueva aparece en la siguiente
verificación de un proyecto Gradle.
