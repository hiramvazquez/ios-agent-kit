## ADDED Requirements

### Requirement: El detector lee Kotlin además de Swift

El detector SHALL buscar cuerpos repetidos también en los ficheros `.kt` de `FUENTES`. En Kotlin
cuenta como cuerpo el bloque entre llaves de una `fun` (con receptor o sin él, y con la firma en
una o en varias líneas), el de una `fun … = …` que abre la llave en la línea donde cierra el `)` de
su firma, y el de un getter *(corregido tras el juez, decisión del owner del 2026-11-28: decía «en
la misma línea que el `=`»; manda el diseño)*.

#### Scenario: El mismo cuerpo en dos ficheros Kotlin

- **WHEN** dos `.kt` distintos tienen una `fun` con el mismo cuerpo de 3+ líneas
- **THEN** el detector lista el grupo con las dos copias

#### Scenario: Una función de expresión que abre llave

- **WHEN** dos ficheros tienen la misma `fun … = when (…) {` de 3+ líneas
- **THEN** el detector lista el grupo

#### Scenario: Un test con nombre entre comillas invertidas

- **WHEN** dos ficheros tienen el mismo test, con un nombre entre comillas invertidas que lleva
  espacios, comas, paréntesis o un apóstrofo
- **THEN** el detector lista el grupo

#### Scenario: Una `fun get()`

- **WHEN** dos ficheros tienen la misma `override fun get() {` de 3+ líneas
- **THEN** el grupo sale con dos copias, una por fichero

#### Scenario: Un getter con un comentario encima

- **WHEN** dos ficheros tienen el mismo getter de 3+ líneas, con un comentario terminado en punto
  justo encima
- **THEN** el detector lista el grupo, con dos copias

#### Scenario: Una `fun interface`

- **WHEN** un fichero declara `fun interface Foo { fun bar(x: Int): Int }`
- **THEN** el detector no la toma por una función con cuerpo, ni usa el paréntesis de `bar`

#### Scenario: Una firma en varias líneas

- **WHEN** dos ficheros tienen la misma `@Composable fun` con los parámetros en varias líneas
- **THEN** el detector lista el grupo

### Requirement: Lo que el detector no lee de Kotlin está declarado

Una `fun` que no abre la llave en la línea donde cierra su `)` —una `= expresión` sin llave, o con
el `=` o la `{` en la línea siguiente— NO SHALL contar como cuerpo, y SHALL estar declarado en la
cabecera del detector y en `PIEZAS.md`, igual que una llamada `x.get() { … }`, con lambda, que se
lee como un getter (aceptado por el owner, 2026-11-28).

#### Scenario: Una función de expresión sin llave

- **WHEN** dos ficheros tienen la misma `fun … =` con la expresión, sin llave, en las líneas
  siguientes
- **THEN** el detector no lista ningún grupo

### Requirement: Ni lo generado ni otro lenguaje forman grupo

El detector SHALL ignorar lo que hay bajo `build/`, `.gradle/` y `.kotlin/`, igual que `.build` y
los `checkouts`. Dos cuerpos de lenguajes distintos NO SHALL formar grupo: una copia Swift↔Kotlin
no se puede extraer a una función común.

#### Scenario: Código generado

- **WHEN** la única otra copia de un cuerpo está bajo `build/`, `.gradle/` o `.kotlin/`
- **THEN** el detector no lista ningún grupo

#### Scenario: El mismo texto en Swift y en Kotlin

- **WHEN** un `.swift` y un `.kt` tienen un cuerpo con el mismo texto
- **THEN** el detector no los agrupa

### Requirement: Un resultado limpio dice qué miró, y sin nada que mirar no hay verde

La línea con la que el detector dice que no hay lógica repetida SHALL decir cuántos ficheros miró
de cada lenguaje. Si en `FUENTES` no hay ningún fichero de un lenguaje que lea, el detector SHALL
decirlo con un aviso, SHALL NOT imprimir `✅` y SHALL salir con 3. El informe de `/kit-verifica` y
`/kit-estado` SHALL mostrar ese aviso tal cual, sin presentarlo como limpio ni como una lista de
duplicados que mirar.

#### Scenario: Ficheros de los dos lenguajes, sin repetición

- **WHEN** `FUENTES` tiene ficheros Swift y Kotlin sin ningún cuerpo repetido
- **THEN** la línea limpia dice cuántos ficheros de cada lenguaje miró

#### Scenario: Nada que mirar

- **WHEN** `FUENTES` no tiene ningún `.swift` ni `.kt`
- **THEN** el detector dice que no ha mirado nada, sin `✅`, y sale con 3
- **AND** `/kit-verifica` y `/kit-estado` muestran ese aviso, sin `✅` y sin mandar a
  `/kit-duplicados`

#### Scenario: Un proyecto Swift no cambia

- **WHEN** se corre el detector sobre AppStarter antes y después de este cambio
- **THEN** salen las mismas huellas, y solo cambia la línea del recuento

### Requirement: Dos `actual` idénticos son un duplicado

Dos `actual` con el mismo cuerpo, en source sets distintos, SHALL listarse como un grupo más, con
una nota de que suelen pedir subir el código a `commonMain` o a un source set intermedio.

#### Scenario: El mismo `actual` en Android y en iOS

- **WHEN** `androidMain` e `iosMain` tienen una `actual fun` con el mismo cuerpo de 3+ líneas
- **THEN** el detector lista el grupo con la nota de `actual`

### Requirement: En Kotlin, el aviso de extensiones solo cuenta tipos del proyecto

El aviso de un tipo extendido desde 3+ ficheros SHALL contar, en Kotlin, las funciones de extensión
cuyo receptor es un tipo declarado en `FUENTES`. Las extensiones de tipos de fuera —`String`,
`Modifier`, `Flow`— NO SHALL contar. En Swift el aviso SHALL seguir como hoy.

#### Scenario: Un tipo del proyecto extendido desde tres ficheros

- **WHEN** tres `.kt` distintos declaran funciones de extensión sobre una clase declarada en
  `FUENTES`
- **THEN** el detector avisa de ese tipo y nombra los tres ficheros

#### Scenario: Extensiones de un tipo de la biblioteca

- **WHEN** tres `.kt` distintos declaran funciones de extensión sobre `Modifier`
- **THEN** el detector no avisa
