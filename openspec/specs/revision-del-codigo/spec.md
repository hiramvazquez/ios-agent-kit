# revision-del-codigo Specification

## Purpose

Que el revisor de una rodaja encuentre también lo que el acuerdo no dice y lo que no parece código.

## Requirements

### Requirement: El revisor busca el caso que nadie afirmó

En reglas de dinero, permisos o borrado de datos, el revisor SHALL buscar la configuración
equivocada o desfasada, y en toda elección o competencia, si la opción por defecto entra en la
comparación, aunque el acuerdo no diga nada de esos casos.

#### Scenario: Una oferta que no compite con no aplicar ninguna

- **WHEN** la rodaja elige el precio como el mínimo entre las ofertas vigentes y «sin oferta» no
  entra en la comparación
- **THEN** el revisor lo nombra, con el caso en que se cobra más que el precio normal

### Requirement: La configuración es superficie de seguridad

El revisor SHALL revisar la configuración que trae el diff —`config.toml`, manifiestos, plists—
como superficie de seguridad, igual que el código.

#### Scenario: Un registro abierto

- **WHEN** el diff trae un `config.toml` con `enable_signup = true` en un proyecto donde las
  cuentas las da de alta un administrador
- **THEN** el revisor lo nombra como hallazgo de seguridad

### Requirement: Un catch mudo es AMBER como mínimo

Un `catch` que no relanza y no deja rastro SHALL ser, como mínimo, AMBER, aunque el proyecto aún no
tenga registro de errores.

#### Scenario: Sin registro de errores todavía

- **WHEN** la rodaja trae `catch (_: X) { }` en un proyecto sin registro de errores
- **THEN** el veredicto no es GREEN

### Requirement: El revisor consulta la skill del lenguaje de su rodaja

Si la rodaja trae ficheros `.kt` o `.swift`, el revisor SHALL consultar antes de su veredicto la
skill del kit de ese lenguaje —`kotlin-compose` o `swift-swiftui`—, entera o buscando en ella lo
que necesita, y solo la de los lenguajes que trae. Una regla suya incumplida SHALL ser hallazgo
solo si rompe algo; si no, SHALL ir como opcional. Donde la skill y las reglas del proyecto
discrepen, SHALL ganar las del proyecto.

#### Scenario: Una rodaja de Kotlin

- **WHEN** la rodaja trae ficheros `.kt`
- **THEN** el revisor consulta `kotlin-compose` antes de dar su veredicto

#### Scenario: Una rodaja solo de Swift

- **WHEN** la rodaja trae ficheros `.swift` y ningún `.kt`
- **THEN** el revisor consulta `swift-swiftui` y no consulta `kotlin-compose`

#### Scenario: Una regla de forma

- **WHEN** la rodaja incumple una regla de la skill sobre nombres o forma, y no rompe nada
- **THEN** el revisor la da como opcional, no como hallazgo

### Requirement: Las normas del proyecto se declaran y se listan con su número

`kit.conf` SHALL poder declarar en `NORMAS` las secciones con normas, una por línea, como
`fichero#Título`. `reglas.sh --normas` SHALL listar cada viñeta de primer nivel o fila de tabla de
esas secciones con su número, su texto y su `fichero:línea`, también fuera de git. Una sección que
no existe, una norma sin número o un número repetido SHALL hacerlo salir con 3, nombrándolos.

**Límite declarado.** Una norma escrita como párrafo no se lista.

#### Scenario: Una tabla de normas numeradas

- **WHEN** `NORMAS` declara una sección con una tabla cuya primera columna es `R1`, `R2`…
- **THEN** `reglas.sh --normas` da una línea por fila con su número y su `fichero:línea`, sin la
  fila de cabecera

#### Scenario: Una viñeta sin número

- **WHEN** una sección declarada tiene una viñeta que no empieza por un número de norma
- **THEN** `reglas.sh --normas` sale con 3 y nombra su `fichero:línea`

#### Scenario: Sin git

- **WHEN** se corre `reglas.sh --normas` en un directorio con `kit.conf` que no es un repositorio
  git
- **THEN** lista las normas igual

#### Scenario: Sin git, no busca en un directorio ajeno

- **WHEN** se corre `reglas.sh --normas` fuera de git, y el directorio de trabajo o uno de encima, con
  un `kit.conf`, es de otro usuario o lo pueden escribir su grupo o los demás —como `/tmp`, o a través
  de un enlace simbólico—
- **THEN** sale con 3 nombrando el directorio donde para, sin cargar su `kit.conf`
- **AND** los permisos se leen en sus bits y no en sus ACL: un directorio que una ACL abre a otros
  pasa como propio, y es un límite declarado

### Requirement: El revisor responde de cada norma

Con `NORMAS` declaradas, el revisor SHALL listarlas con `reglas.sh --normas` y SHALL dar en su
informe una línea por norma: `<número> · cumple`, `<número> · incumple · <fichero>:<línea> · <qué>`
o `<número> · no aplica`. `incumple` SHALL ser solo lo que mete o toca la rodaja. Sin `NORMAS`,
SHALL decir en su informe que el proyecto no las declara y que no ha revisado normas.

#### Scenario: Una rodaja que solo toca la Logic

- **WHEN** el proyecto declara normas de la View, del ViewModel y de la Logic, y la rodaja solo toca
  un `*Logic.kt`
- **THEN** el informe trae una línea por cada norma, con `no aplica` en las de la View

#### Scenario: Un proyecto sin NORMAS

- **WHEN** `kit.conf` no declara `NORMAS`
- **THEN** el informe dice que el proyecto no declara normas

### Requirement: Una regla de negocio fuera de su capa es AMBER como mínimo

Además de si la rodaja rompe algo, el revisor SHALL preguntarse si saca una regla de negocio de su
capa o incumple una norma escrita. Es de negocio una regla que se dice en términos del negocio, cuyo
resultado no depende de la pantalla y que otra pantalla tendría que repetir. Si la mete la rodaja,
SHALL ser AMBER como mínimo. Formatear, pasar un resultado al estado de la pantalla o navegar NO
SHALL ser hallazgo de capa.

#### Scenario: El ViewModel decide el origen del pedido

- **WHEN** la rodaja trae un ViewModel que decide si un pedido es a domicilio según el punto del
  cliente, y el proyecto pone toda la lógica de negocio en la Logic
- **THEN** el informe lo da como hallazgo, no como opcional, con su `fichero:línea`
- **AND** el veredicto no es GREEN

#### Scenario: El ViewModel solo presenta

- **WHEN** la Logic decide el origen y el ViewModel solo lo traduce a un texto de la pantalla
- **THEN** el informe no da ningún hallazgo de capa por ello

### Requirement: El revisor comprueba lo que se afirma de una referencia

Si el diseño del cambio, o la doc de arquitectura que trae la rodaja, tiene una línea `Contraste:`,
el revisor SHALL abrir el fichero de la referencia que cita y comprobar que dice lo que la línea
afirma. Una línea que la referencia contradice SHALL ser hallazgo, AMBER como mínimo. El revisor
SHALL mirar solo los ficheros citados, y NO SHALL dar como hallazgo una línea que falta.

#### Scenario: Un contraste falso

- **WHEN** el diseño dice `Contraste: Base, Navigation/Coordinator.swift — igual`, y ese fichero da
  a la capa modal una pila propia que el cambio no tiene
- **THEN** el revisor lo nombra como hallazgo, con lo que dice la referencia
- **AND** el veredicto no es GREEN

#### Scenario: Un desvío escrito

- **WHEN** la línea dice `se aparta`, con en qué, qué se pierde y por qué, y la referencia dice eso
- **THEN** el revisor no lo da como hallazgo

#### Scenario: Una referencia que no está

- **WHEN** la línea cita una referencia que no está en esta máquina
- **THEN** el revisor dice en su salida que no pudo comprobarla
- **AND** no la da como hallazgo
