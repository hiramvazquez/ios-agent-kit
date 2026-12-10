# deteccion-de-duplicados Specification

## Purpose

Cazar el mismo cuerpo de función escrito en dos sitios: ningún linter lo ve —cada copia es
correcta por separado— y ninguna revisión lo caza, porque el revisor mira UN diff y las copias
nacen en semanas distintas. Lo que sí exige de sí mismo: contar una vez lo que es un fichero, y
no mover su suelo de ruido con una medición que solo cuente grupos.

Lo que **no** pretende: detección semántica —dos funciones que hacen lo mismo escritas distinto
no se parecen para él— ni distinguir la copia deliberada de la accidental, que la decide quien
tiene el cambio delante; por eso avisa y no bloquea.

## Requirements

### Requirement: Un fichero real cuenta una vez

El detector de lógica repetida SHALL contar una sola vez un fichero alcanzable por más de
una ruta.

1. Dos rutas que resuelven al mismo fichero real NO SHALL producir un grupo de duplicados.
2. La deduplicación SHALL hacerse por identidad del fichero, no por una lista de directorios
   excluidos escrita a mano.

Un symlink no es una copia deliberada: es el mismo fichero. Enlazar fuentes es el apaño
estándar cuando un build tool plugin de SwiftPM no puede depender de un target de librería,
así que esto reaparece en cualquier repositorio de paquetes.

La 2 existe porque una lista de excepciones envejece y hay que mantenerla, y porque la
pregunta que hay que responder no es «¿ignoro este directorio?» sino «¿son dos ficheros o
uno?».

#### Scenario: Fuentes enlazadas desde un plugin de SwiftPM

- **WHEN** el detector recorre un repositorio donde un directorio de plugin enlaza las
  fuentes de un target
- **THEN** no reporta ningún grupo por esas rutas enlazadas
- **AND** sigue reportando los duplicados que sí son ficheros distintos

### Requirement: El suelo de ruido está declarado, y medido por identidad

El detector SHALL ignorar los cuerpos por debajo de **dos** suelos declarados —uno de tamaño
en líneas y otro de tamaño en caracteres normalizados—, y los dos SHALL ir acompañados de la
razón que los justifica.

1. Los dos suelos SHALL estar escritos en el propio script, cada uno con su razón. El de
   líneas SHALL llevar además la medición que lo fija.
2. Un cuerpo de DOS líneas repetido en ficheros distintos NO SHALL reportarse.
3. Un cuerpo de TRES líneas **que supere el suelo de caracteres** repetido en ficheros
   distintos SÍ SHALL reportarse.
4. Toda medición que justifique mover cualquiera de los dos suelos SHALL decir QUÉ grupos
   cambian de lado, no solo cuántos.

Los suelos son **3 líneas** y **60 caracteres normalizados**. «Un cuerpo de N líneas» significa
N saltos de línea dentro de las llaves, que son N−1 sentencias; spec, banco y salida del
detector usan la misma cuenta.

El intento de subir el suelo de líneas está medido, porque alguien lo volverá a intentar:

| suelo | falsos positivos que elimina | verdaderos que se lleva por delante |
|---|---|---|
| 3 (el que hay) | — | — |
| 4 | `ProfileLogicMock.loadProfile()` / `ProfileServiceMock.me()`, en `AppStarter` | `pascalCase()` y `displayPath()`, copiados entre `Sources/ArchInitSupport` y `Plugins/GenerateFeature` en `spm-pro` |
| 5 | los mismos | los anteriores, más `loadingView()`, `errorView()` y `emptyView()` (entre `Background.swift` y `ScreenContainer.swift`, en `iOSandbox`) y `load()` (entre `getting-started-view.swift` y `getting-started-viewmodel.swift`, en `spm-pro`) |

Medido el 2026-09-08. Subir a 4 cambia un falso positivo por dos duplicados de verdad; a 5, por
cinco. La tabla va con nombres y no con cuentas porque lo exige la cláusula 4: un recuento
agregado no dice si lo que se fue era lo que sobraba.

#### Scenario: Dos cuerpos de dos líneas iguales

- **WHEN** dos ficheros distintos tienen el mismo cuerpo de dos líneas
- **THEN** el detector no lo reporta

#### Scenario: Un ayudante de tres líneas copiado entre dos módulos

- **WHEN** dos ficheros distintos tienen el mismo cuerpo de tres líneas, por encima del suelo
  de caracteres
- **THEN** el detector lo reporta

#### Scenario: Un cuerpo de tres líneas por debajo del suelo de caracteres

- **WHEN** dos ficheros distintos tienen el mismo cuerpo de tres líneas y menos caracteres
  normalizados que el suelo
- **THEN** el detector no lo reporta
- **AND** el suelo que lo explica está escrito en el script

### Requirement: Un fichero nuevo cuenta como tocado

Al verificar, los ficheros sin trackear que git no ignora SHALL contar como tocados por el
cambio en curso, igual que los modificados y los stageados.

#### Scenario: La copia vive en un fichero recién creado

- **WHEN** un fichero nuevo, sin trackear, repite un cuerpo que ya existía en otro
- **THEN** la verificación reporta el grupo entero
- **AND** no lo cuenta como preexistente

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

### Requirement: El detector no ejecuta código del venv del proyecto

El detector, desde la verificación, el estado y `/kit-duplicados`, SHALL arrancar sin la carpeta
del script, sin las variables `PYTHON*` y sin `site`: un `.pth` o un `sitecustomize.py` del venv
del proyecto NO SHALL ejecutarse, y lo que informa SHALL ser lo mismo que sin ellos.

#### Scenario: Un sitecustomize del proyecto con su venv en el PATH

- **WHEN** el detector corre con el venv del proyecto el primero en el PATH, un `.pth` de ese venv
  que añade la raíz y un `sitecustomize.py` en ella que escribe en la salida estándar o termina el
  proceso
- **THEN** su salida es la misma que sin el `sitecustomize.py`
- **AND** el código de ese `sitecustomize.py` no se ejecuta

#### Scenario: Un proyecto sin ficheros .py en la raíz

- **WHEN** el detector corre en un repositorio sin ningún `.py` en la raíz
- **THEN** su salida es la misma que sin `-I -S`

Decisión del owner (2026-12-10), tras el juez: este escenario vale cuando `site` no ejecuta nada del
proyecto: sin su venv en el PATH, o con uno sin `.pth` que ejecuten código ni `sitecustomize.py`.
Con un `.pth` que ejecuta código, la salida cambia, y ese cambio es lo que pide el requisito. Y vale con un
locale UTF-8, sin locale o con `LC_ALL=C`. Con uno que no es UTF-8, `-I` deja de obedecer
`PYTHONUTF8` y `PYTHONIOENCODING`, y el detector falla a la vista al imprimir, sin falso verde.
