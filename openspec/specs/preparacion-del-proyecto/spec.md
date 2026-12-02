# preparacion-del-proyecto Specification

## Purpose

Que `/kit-init` deje un proyecto listo para el kit mirando lo que hay en él —Swift o Gradle—, y
que las plantillas den un punto de partida para los dos, sin que la primera firma salga en rojo por
algo que el propio build genera.

## Requirements

### Requirement: `/kit-init` reconoce un repositorio Gradle

`/kit-init` SHALL detectar un repositorio Gradle por `settings.gradle`, `settings.gradle.kts` o
`gradlew`, SHALL listar los módulos que declara `settings`, y SHALL escribir un `kit.conf` con pasos
de Gradle, a partir del bloque KMP de la plantilla. En ese `kit.conf` NO SHALL haber pasos de
SwiftPM, salvo que el repositorio tenga además paquetes Swift.

#### Scenario: Una app KMP

- **WHEN** se corre `/kit-init` sobre un repositorio con `settings.gradle.kts`
- **THEN** el `kit.conf` que escribe no contiene `swift build`
- **AND** termina con `/kit-verifica` en verde

### Requirement: Lo que Gradle genera se ignora antes de la primera firma

En un repositorio Gradle, `/kit-init` SHALL asegurar en `.gitignore` las rutas que Gradle genera
—`build/`, `.gradle/`, `.kotlin/` y `local.properties`— antes de verificar, sin duplicar las que ya
estén.

#### Scenario: Un .gitignore sin las rutas de Gradle

- **WHEN** el `.gitignore` del repositorio no las cubre
- **THEN** después de `/kit-init` las cubre, y la primera firma no sale en rojo por un fichero
  generado

### Requirement: Las plantillas sirven para Swift y para KMP

`plantillas/kit.conf.ejemplo` SHALL traer un bloque KMP comentado: `JAVA_HOME` fijado en vez de
heredado del shell, tests del código compartido, build de Android, lint, `FUENTES` y un `LIMITES`
propio de KMP. `plantillas/openspec-config.yaml.ejemplo` SHALL tener un contexto que no dependa del
lenguaje.

#### Scenario: El bloque KMP, descomentado

- **WHEN** se descomenta el bloque KMP de `kit.conf.ejemplo`
- **THEN** el fichero pasa `bash -n`

#### Scenario: Una configuración de OpenSpec neutra

- **WHEN** se busca Swift, SPM o Xcode en `openspec-config.yaml.ejemplo`
- **THEN** no aparece

### Requirement: /kit-init propone las comprobaciones mecánicas

`plantillas/kit.conf.ejemplo` SHALL traer, comentadas y en un bloque propio que descomentar el
bloque KMP no activa, reglas de capa para un proyecto KMP con View, ViewModel, Logic y Module, y las
cuatro reglas con nombre. `/kit-init` SHALL proponerlas en un proyecto que tenga esas capas, y NO
SHALL activarlas sin decirlo.

#### Scenario: Una app KMP con capas

- **WHEN** se corre `/kit-init` en un proyecto con ficheros `*View.kt` y `*Logic.kt`
- **THEN** propone las reglas de capa de la plantilla con los nombres de sus módulos

### Requirement: Las propuestas de dinero llevan la configuración mal

`plantillas/openspec-config.yaml.ejemplo` SHALL pedir, en las reglas de la propuesta, que una
propuesta que toca dinero, permisos o borrado de datos incluya al menos un escenario con la
configuración equivocada o desfasada.

#### Scenario: Un proyecto recién preparado

- **WHEN** `/kit-init` deja el `openspec/config.yaml` de la plantilla
- **THEN** sus reglas de propuesta llevan esa regla

### Requirement: La plantilla enseña un paso externo de interfaz

`plantillas/kit.conf.ejemplo` SHALL traer, comentado, un `paso_externo` que ejecuta los flujos de
interfaz con Maestro, en el bloque Swift y en el KMP. Su comentario SHALL decir por qué es externo
y no `paso`: necesita un dispositivo arrancado y puede fallar por él. Y SHALL decir que arrancar el
dispositivo y fijar la versión de Maestro son cosa del proyecto.

#### Scenario: La plantilla, tal cual

- **WHEN** se busca `maestro test` en `kit.conf.ejemplo`
- **THEN** aparece en una línea comentada con `paso_externo`, en el bloque Swift y en el KMP
- **AND** el comentario dice que el dispositivo y la versión de Maestro los pone el proyecto

#### Scenario: Los bloques, descomentados

- **WHEN** se descomentan el bloque KMP y el de REGLAS de `kit.conf.ejemplo`, cada uno con su `sed`
- **THEN** los dos pasan `bash -n`
- **AND** el paso de Maestro sigue comentado: descomentar un bloque no lo activa
