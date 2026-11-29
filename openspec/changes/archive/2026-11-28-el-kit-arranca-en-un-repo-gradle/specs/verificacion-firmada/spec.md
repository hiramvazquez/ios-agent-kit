## ADDED Requirements

### Requirement: En un repositorio Gradle, la firma nombra JDK, Gradle y Kotlin sin ejecutar nada

Con `gradlew` o `gradle/wrapper/gradle-wrapper.properties` en la raíz, la línea del toolchain SHALL
añadir el JDK, la versión de Gradle del wrapper y, si `gradle/libs.versions.toml` la declara, la de
Kotlin, y SHALL conservar Swift y Xcode cuando existan. SHALL leerlo de ficheros: NO SHALL ejecutar
`gradlew` ni `java`. Sin Gradle, la línea SHALL quedar como hoy.

**Límite declarado.** El JDK que nombra puede no ser el que compila: `org.gradle.java.home` y
`jvmToolchain` pueden elegir otro.

#### Scenario: La versión de Gradle, sin ejecutar el wrapper

- **WHEN** el repositorio tiene `gradle/wrapper/gradle-wrapper.properties` y un `gradlew` que deja
  un fichero testigo si se ejecuta
- **THEN** la cabecera `toolchain:` nombra la versión de Gradle del wrapper
- **AND** el testigo no existe

#### Scenario: Kotlin, del catálogo de versiones

- **WHEN** `gradle/libs.versions.toml` declara `kotlin = "<versión>"`
- **THEN** la línea nombra esa versión de Kotlin

#### Scenario: Un repositorio sin Gradle

- **WHEN** el repositorio no tiene `gradlew` ni el wrapper
- **THEN** la línea del toolchain es la de antes de este cambio

### Requirement: El JDK sale de JAVA_HOME antes que del PATH, y se avisa si difieren

El JDK SHALL salir de `JAVA_HOME` cuando está definido, porque es el que usa `gradlew`, y si no, del
`java` del PATH, siguiendo sus enlaces hasta el `release` de su JDK. La línea SHALL decir de cuál de
los dos salió. Si los dos existen y anuncian versiones distintas, SHALL decirlo, sin bloquear.

#### Scenario: Con JAVA_HOME

- **WHEN** `JAVA_HOME` apunta a un JDK cuyo `release` dice una versión
- **THEN** la línea dice `JDK <esa versión> (JAVA_HOME)`

#### Scenario: Sin JAVA_HOME

- **WHEN** `JAVA_HOME` no está definido y hay un `java` en el PATH que deja un testigo si se ejecuta
- **THEN** la línea dice `JDK <su versión> (PATH)`
- **AND** el testigo no existe

#### Scenario: Los dos, distintos

- **WHEN** el JDK de `JAVA_HOME` y el del PATH anuncian versiones distintas
- **THEN** la línea lo avisa
- **AND** la verificación no se bloquea por ello
