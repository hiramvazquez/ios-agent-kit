## ADDED Requirements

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
