## MODIFIED Requirements

### Requirement: Las dependencias resueltas por SwiftPM se encuentran donde SwiftPM las deja

`doc-paquetes.sh` SHALL localizar los paquetes resueltos en los **dos** sitios que declara su
propia cabecera: el `.build/checkouts/` del repositorio y el `SourcePackages/checkouts/` de
`DerivedData`.

1. Un paquete resuelto en el `.build/checkouts/` del repositorio SHALL aparecer en la
   salida, sin que haga falta ningún `DerivedData`.
2. Un repositorio sin ningún paquete resuelto SHALL seguir recibiendo el mensaje que ya
   recibe, y no una lista vacía, salvo que sea un repositorio Gradle sin paquetes Swift (ver el
   requisito siguiente).
3. SHALL existir un banco que lo compruebe.

Un proyecto SwiftPM puro —el que resuelve con `swift build` y no abre Xcode— solo tiene el
primero de los dos sitios.

#### Scenario: Un paquete resuelto por SwiftPM en el propio repositorio

- **WHEN** el repositorio tiene un paquete con `Package.swift` y `AGENTS.md` en
  `.build/checkouts/`
- **THEN** la salida lo nombra
- **AND** nombra su `AGENTS.md`

#### Scenario: Un repositorio sin nada resuelto

- **WHEN** el repositorio no tiene ningún paquete resuelto en ninguno de los dos sitios, y no es
  un repositorio Gradle sin paquetes Swift
- **THEN** la salida dice que no hay paquetes resueltos todavía

## ADDED Requirements

### Requirement: Un repositorio Gradle sin paquetes Swift recibe el límite, no un consejo de SwiftPM

En un repositorio Gradle (`gradlew` o `settings.gradle(.kts)`) sin ningún `Package.swift` ni
dependencias Swift de un proyecto de Xcode, `doc-paquetes.sh` SHALL decir que sus dependencias son
binarios en la caché de Gradle y no traen `AGENTS.md`, SHALL NOT sugerir `swift package resolve`,
y SHALL salir con 0. El contexto de cada turno SHALL seguir sin línea de dependencias, y sin error.
Un repositorio Gradle con paquetes Swift SHALL recibir lo de hoy.

#### Scenario: Una app KMP sin paquetes Swift

- **WHEN** se corre `doc-paquetes.sh` en un repositorio con `settings.gradle.kts` y sin ningún
  `Package.swift`
- **THEN** la salida explica el límite de las dependencias de Gradle
- **AND** no menciona `swift package resolve`
- **AND** sale con 0

#### Scenario: Una app KMP con un paquete Swift resuelto

- **WHEN** el repositorio Gradle tiene además un paquete Swift resuelto en `.build/checkouts/`
- **THEN** la salida lo nombra, como hoy

#### Scenario: El contexto de cada turno en una app KMP

- **WHEN** el hook de contexto corre en un repositorio Gradle sin paquetes Swift
- **THEN** no añade la línea de dependencias
- **AND** termina sin error
