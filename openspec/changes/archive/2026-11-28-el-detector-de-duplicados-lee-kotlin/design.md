## Context

Ver `proposal.md`, «Why». Lo que condiciona el cómo:

- El detector es un python de un fichero: recorre `FUENTES`, saca cuerpos por llaves, los
  normaliza (sin comentarios ni espacios) y agrupa por huella. Dos suelos de ruido: 3 líneas y 60
  caracteres normalizados, medidos y declarados en la spec `deteccion-de-duplicados`.
- Dos consumidores leen su salida por el texto:
  - `verifica.sh` copia al informe tal cual lo que contiene «sin lógica repetida», y lo demás lo
    pone bajo «⚠️ lógica repetida (mírala, no bloquea)»;
  - `estado.sh` se queda con las líneas que empiezan por `✅`, `❌` o `⚠`, y con `❌` o `⚠` manda a
    `/kit-duplicados`.
- La spec ya pide deduplicar por identidad del fichero, no por una lista de directorios. Ignorar
  `build/`, `.gradle/` y `.kotlin/` es otra cosa: es código generado, por la misma razón que hoy
  se ignoran `.build` y `checkouts`.

## Goals / Non-Goals

**Goals:** que un proyecto KMP tenga el mismo detector que uno Swift, y que ningún verde salga de
no haber mirado.

**Non-Goals:** un parser de Kotlin, y tocar el extractor de Swift.

## Decisions

### 1. Kotlin con el mismo extractor por llaves, con su propia forma de encontrar el cuerpo

- **Elegido:**
  - Una `fun` se reconoce por la palabra `fun`, con receptor opcional (`fun Tipo.nombre`) y
    genéricos opcionales.
  - Desde su `(` se cuentan paréntesis hasta el `)` que lo cierra, así que la firma puede ocupar
    varias líneas, que es lo normal en una `@Composable`.
  - Tras el `)`, el cuerpo es la primera `{` de esa misma línea, venga directamente o tras un `=`.
  - Un getter es `get()` seguido de `{`.
  - A partir de ahí se reutiliza lo que ya existe: el bloque por llaves, la normalización y los
    dos suelos.
- **Descartado:** el patrón de Swift tal cual (`fun … {` en una línea). Perdería todas las firmas
  en varias líneas.
- **Descartado:** un parser de Kotlin. Es una dependencia nueva para un aviso que no bloquea.
- Un nombre entre comillas invertidas se lee entero, con lo que lleve dentro: espacios,
  paréntesis, comas. Es como se nombran los tests en Kotlin *(añadido tras el revisor, ronda 1)*.
- Un `get()` cuyo `(` es el de una `fun` ya leída no cuenta como getter: es esa función, y
  contarla en los dos sitios duplicaba sus copias. Se compara la posición, no el texto de alrededor
  *(añadido tras el revisor, ronda 1, y corregido tras la ronda 2: la regla por el texto anterior
  —«ni `fun` ni un `.` delante»— perdía un getter con un comentario terminado en punto encima)*.
  Efecto aceptado por el owner el 2026-11-28, tras el juez: una llamada `x.get() { … }`, con
  lambda, vuelve a leerse como un getter, como en la ronda 1. Está declarado en la spec, en la
  cabecera del detector y en `PIEZAS.md`. *(Antes de esa fecha esta línea lo daba por aceptado
  cuando solo se le había comunicado al owner: lo cazó el juez.)*
- **Límite que se declara:** un paréntesis o una llave dentro de un string de la firma puede
  desviar el conteo. Igual que hoy en Swift.

### 2. La huella incluye el lenguaje

Una copia Swift↔Kotlin no se puede extraer a una función común, así que no es el duplicado que
este detector busca. Mezclar los dos lenguajes solo añadiría coincidencias de forma.

### 3. Sin nada que mirar: aviso, sin verde, y código 3

- **Elegido:**
  - Una línea `⚠️  no he mirado nada: en <FUENTES> no hay ficheros .swift ni .kt`, y salir con
    3, el código del kit para «no pude mirar» (`verifica.sh` lo usa igual).
  - `verifica.sh` reconoce esa línea y la copia al informe tal cual, no bajo la cabecera de
    lógica repetida.
  - `estado.sh` la muestra sin mandar a `/kit-duplicados`, porque no hay lista que ver.
- **Descartado:** imprimir `✅` con un 0. Es exactamente el verde falso que este cambio quita.
- **Descartado:** salir con 1. Es el código de «encontré duplicados».

### 4. `actual` idénticos: se listan, con una nota

Si todas las copias de un grupo llevan el modificador `actual`, el grupo sale con una línea más:
«todas son `actual`: ¿`commonMain` o un source set intermedio?». No se ocultan: hacerlo sería otra
forma del verde falso, y dos `actual` iguales casi siempre significan que el `expect` sobra o que
falta un source set intermedio (`jvm` y `android`, por ejemplo).

### 5. Extensiones en Kotlin: solo tipos del proyecto

El receptor de `fun Tipo.nombre(…)` cuenta como extensión de `Tipo` solo si `Tipo` está declarado
en `FUENTES`, como `class`, `interface`, `object` o `typealias`, con cualquiera de sus
modificadores. Un receptor genérico (`List<T>`) cuenta por su nombre base, que casi nunca es del
proyecto. Swift se queda como está: `extension X` cuenta para cualquier `X`.

### 6. El recuento, por lenguaje

«N ficheros mirados: S Swift · K Kotlin», nombrando solo los lenguajes que tienen ficheros. En
AppStarter esa es la única línea que cambia.

## Risks / Trade-offs

- **[Falsos positivos en Kotlin]**, sobre todo en Compose, donde muchas pantallas comparten forma →
  Los dos suelos de siempre, y el detector avisa sin bloquear. Si aparecen en un proyecto real,
  se miden como se midió el suelo de Swift.
- **[El extractor de Swift se queda con su límite de firmas en varias líneas]** → Se declara.
  Arreglarlo movería las huellas de AppStarter, y es otro cambio.
- **[Un consumidor nuevo que lea la salida por el texto]** → Los dos que hay se cambian en este
  mismo cambio. Lo comprueba la salida de los dos comandos, anotada en la tarea 2.1, y no el banco
  de `verifica.sh` *(corregido tras el revisor, ronda 1: decía que el banco lo cubría, y no lo
  cubre)*.

## Migration Plan

Nada que migrar. Un proyecto Swift ve otra línea de recuento. Un proyecto sin `.swift` ni `.kt`,
como este, pasa de `✅` a un aviso.
