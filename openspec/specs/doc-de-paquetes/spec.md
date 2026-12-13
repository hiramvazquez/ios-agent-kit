# doc-de-paquetes Specification

## Purpose
Que la documentación de un paquete propio deje de ser invisible desde el proyecto que lo
consume: un SPM bien documentado —AGENTS.md, DocC, ejemplos— se declara por URL, así que sus
fuentes acaban en `.build/checkouts/` o en `DerivedData/.../SourcePackages/checkouts/`, rutas
que git ignora, que no existen hasta que alguien compila, y que todo el mundo trata como ruido
de build.

Lo que **no** pretende: resumir esa documentación ni inyectarla, porque un digest de
documentación ajena envejece y miente. Da direcciones, resueltas hoy, y avisa de que caducan al
subir la versión del paquete.

## Requirements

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

### Requirement: Los paquetes anunciados se acotan al prefijo del repositorio

`doc-paquetes.sh` SHALL anunciar únicamente los paquetes resueltos en su propio
`.build/checkouts` o en un DerivedData cuyo nombre case con `<carpeta del repositorio>-*`.

1. En un repositorio sin `.build/checkouts` y sin ningún DerivedData que case con ese
   prefijo, NO SHALL anunciar ningún paquete, aunque la máquina tenga DerivedData de otros
   proyectos.
2. En un repositorio con DerivedData propio, SHALL anunciar los suyos igual que antes.
3. La resolución de qué DerivedData casa SHALL existir una sola vez en el código, y
   compartirse con el hook que ya la necesitaba.
4. **El acotado es por prefijo y no por identidad**, así que un proyecto cuyo nombre empiece
   por el del repositorio más un guion casa igual: un repositorio `spm` recibe lo de
   `spm-pro-<hash>`. Ese límite SHALL estar declarado en dos sitios y solo en dos: la función
   que resuelve el acotado, y la referencia de piezas (`docs/PIEZAS.md`).

Muerde más aquí que en el hook: la salida de este script manda leer las reglas de los paquetes
que anuncia, así que anunciar los de otro proyecto no es ruido, es una instrucción falsa.

#### Scenario: Un repositorio sin dependencias propias en una máquina con otros proyectos

- **WHEN** se invoca en un repositorio sin `.build/checkouts`, en una máquina cuyo DerivedData
  tiene paquetes de un proyecto cuyo nombre NO empieza por el suyo
- **THEN** no anuncia ningún paquete
- **AND** dice que no hay paquetes resueltos todavía

#### Scenario: Un proyecto vecino cuyo nombre empieza por el del repositorio

- **WHEN** se invoca en un repositorio `spm` y la máquina tiene DerivedData de `spm-pro`
- **THEN** todavía anuncia los de `spm-pro`
- **AND** ese límite está escrito donde vive la resolución

#### Scenario: Un repositorio con su propio DerivedData

- **WHEN** se invoca en un repositorio cuyo DerivedData tiene paquetes resueltos
- **THEN** los anuncia, igual que antes de este cambio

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

### Requirement: Las referencias de kit.conf se localizan

Si `kit.conf` declara `REFERENCIAS`, `doc-paquetes.sh` SHALL listarlas antes que las dependencias,
cada una con la ruta en la que la encontró y lo que trae: `AGENTS.md`, artículos de DocC y
ejemplos. Una referencia por ruta SHALL resolverse desde la raíz del repositorio, o desde `~`. Una
`paquete:<Nombre>` SHALL buscarse entre las dependencias resueltas del proyecto, y SHALL salir una
sola vez, como referencia.

#### Scenario: Una referencia fuera del repositorio

- **WHEN** `kit.conf` declara una referencia con la ruta de otro clon, y esa ruta tiene `AGENTS.md`
  y un catálogo de DocC
- **THEN** la salida la nombra como referencia, con su ruta resuelta
- **AND** nombra su `AGENTS.md` y sus artículos

#### Scenario: Una referencia que es una dependencia

- **WHEN** `kit.conf` declara `paquete:AppFoundation` y el proyecto tiene AppFoundation resuelto en
  `.build/checkouts/`
- **THEN** AppFoundation sale como referencia
- **AND** no sale otra vez entre las dependencias

### Requirement: Las referencias salen también en un repositorio Gradle

En un repositorio Gradle sin paquetes Swift, `doc-paquetes.sh` SHALL listar las referencias de
`kit.conf` igual que en uno Swift, antes del aviso de que sus dependencias son binarios de Gradle.

#### Scenario: Una app KMP que sigue a AppFoundation

- **WHEN** se corre `doc-paquetes.sh` en un repositorio con `settings.gradle.kts`, sin ningún
  `Package.swift`, y con una referencia en `kit.conf`
- **THEN** la salida lista la referencia
- **AND** después dice que las dependencias de Gradle no traen `AGENTS.md`
- **AND** sale con 0

### Requirement: Una referencia que no está no es un error

Una referencia cuya ruta no existe, o una `paquete:` que no está resuelta, SHALL salir como tal,
con la URL que declare `kit.conf` si la declara, y `doc-paquetes.sh` SHALL seguir y salir con 0.
NO SHALL clonar ni descargar nada.

#### Scenario: Otra máquina

- **WHEN** `kit.conf` declara una referencia con una ruta que no existe en esta máquina y una URL
- **THEN** la salida dice que no está y da la URL
- **AND** sale con 0, sin tocar la red
