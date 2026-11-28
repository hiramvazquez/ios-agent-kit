# El detector de duplicados lee Kotlin, y no da un verde sin haber mirado

- PRD: openspec/prd/kmp-gradle.md
- Trozo: A de cuatro (A; B+D+E; C; F+G), el primero del orden acordado.
- Aprobado por el owner: 2026-11-28

## Why

`busca-duplicados.py` solo recorre `*.swift`. En un repositorio Kotlin imprime «✅ sin lógica
repetida en 0 ficheros Swift»: un verde que no ha mirado nada, y es lo único grave de la lista del
PRD. El propio kit ya lo sufre: en este repositorio, `/kit-estado` imprime literalmente esa línea,
y solo la salva un `LIMITES` de su `kit.conf`.

## What Changes

- El detector lee también `*.kt` dentro de `FUENTES`:
  - las `fun` con cuerpo entre llaves, incluidas las funciones de extensión y las de firma en
    varias líneas;
  - las `= expresión` que abren llave en la misma línea (`= when (…) {`, `= withContext(…) {`);
  - los getters con cuerpo (`get() {`).
- Ignora `build/`, `.gradle/` y `.kotlin/`, como ya ignora `.build` y los `checkouts`.
- La línea limpia dice cuántos ficheros miró de cada lenguaje.
- **Sin ningún fichero soportado en `FUENTES`**, lo dice con `⚠️`, sin `✅`, y sale con 3, el código
  que el kit usa para «no pude mirar». `/kit-verifica` y `/kit-estado` lo muestran así: hoy
  reconocen el resultado limpio por el texto «sin lógica repetida» y por el emoji.
- **Dos `actual` idénticos** en source sets distintos se listan como cualquier grupo, con una nota:
  suelen pedir subir el código a `commonMain` o a un source set intermedio.
- **El aviso de tipo extendido desde 3+ ficheros**, en Kotlin, solo cuenta los tipos declarados en
  el propio proyecto. Extensiones de `Modifier`, `String` o `Flow` en muchos ficheros son lo normal.
- Swift no cambia: en AppStarter salen las mismas huellas, y solo cambia la línea del recuento.
- Documentación del detector en `docs/PIEZAS.md`, su cabecera, y el `LIMITES` del `kit.conf` del
  kit, en este mismo cambio.

## Capabilities

### New Capabilities

### Modified Capabilities
- `deteccion-de-duplicados`: lee Kotlin; un resultado limpio dice qué miró, y sin nada que mirar
  no hay verde; `actual` idénticos; el aviso de extensiones, solo con tipos del proyecto.

## Fuera de alcance

- Otros lenguajes: Java, los scripts `.kts` de Gradle, Groovy.
- Detección semántica: dos funciones que hacen lo mismo escritas distinto siguen sin parecerse.
- Cambiar cómo se lee Swift. Su extractor tiene el mismo límite de firmas en varias líneas, y
  arreglarlo movería las huellas de AppStarter.
- Toolchain, `/kit-init`, plantillas, dependencias y skill: son los otros tres trozos del PRD.
- Hooks nuevos.
- Que este repositorio deje de mostrar «no he mirado nada» en cada verificación: tras este
  cambio lo hará siempre, porque no tiene `.swift` ni `.kt`. Se verá como cambio aparte (decisión
  del owner, 2026-11-28).

## Criterios de aceptación

- [ ] Dos `.kt` con el mismo cuerpo de 3+ líneas, en ficheros distintos: el detector lista el
      grupo. Fijado por un caso de banco.
- [ ] Una `fun … = when (…) {` de 3+ líneas copiada en otro fichero: el detector lista el grupo.
      Una `fun … = expresión` sin llave no se ve, y está declarado en su cabecera y en
      `PIEZAS.md`. Fijado por un caso de banco.
- [ ] Una `@Composable fun` con los parámetros en varias líneas, copiada: el detector la lista.
      Fijado por un caso de banco.
- [ ] Dos `actual fun` idénticas en `androidMain` e `iosMain`: el grupo sale, con la nota de
      `actual`. Fijado por un caso de banco.
- [ ] Lo que hay bajo `build/`, `.gradle/` y `.kotlin/` no cuenta. Fijado por un caso de banco.
- [ ] Extensiones de un tipo declarado en `FUENTES`, en 3+ ficheros: aviso. De `String`,
      `Modifier` o `Flow`, en 3+ ficheros: sin aviso. Fijado por casos de banco.
- [ ] Un cuerpo Swift y uno Kotlin con el mismo texto no forman grupo. Fijado por un caso de
      banco.
- [ ] Dos tests con el mismo cuerpo y nombre entre comillas invertidas, con espacios y signos
      (``fun `muestra (vacío) el mensaje, si no hay datos`() = runTest {``): el detector lista el
      grupo. Y una `override fun get() {` copiada sale con sus dos copias, no con cuatro. Fijado por
      casos de banco *(añadido tras el revisor, ronda 1; decisión del owner, 2026-11-28)*.
- [ ] Un getter con un comentario terminado en punto justo encima se sigue viendo, y una `inline
      fun <reified T> get() {` copiada sale con dos copias. Fijado por casos de banco *(añadido
      tras el revisor, ronda 2; decisión del owner, 2026-11-28)*.
- [ ] Una `fun interface Foo { fun bar(x: Int): Int }` no se toma por una función: el extractor no
      usa el paréntesis del método de dentro. Fijado por un caso de banco *(añadido por el owner al
      aprobar, el 2026-11-28)*.
- [ ] La línea limpia dice los ficheros mirados de cada lenguaje. Fijado por un caso de banco.
- [ ] `FUENTES` sin ningún `.swift` ni `.kt`: el detector lo dice con `⚠️`, sin `✅`, y sale con 3.
      Fijado por un caso de banco. En este repositorio, `/kit-verifica` y `/kit-estado` muestran
      esa línea, sin `✅` y sin mandar a `/kit-duplicados`: salida de los dos comandos.
- [ ] En AppStarter, el detector da las mismas huellas antes y después del cambio, y solo cambia
      la línea del recuento: `diff` de las dos salidas.
- [ ] Los casos Swift del banco de duplicados y el banco de `verifica.sh` siguen en verde, y
      `/kit-verifica` del kit sale en verde.

## Impact

- **Cambia**: `scripts/busca-duplicados.py`, `scripts/verifica-duplicados.sh` (casos nuevos),
  `scripts/verifica.sh` (cómo se copia el resultado al informe), `scripts/estado.sh` (cómo se
  resume), `docs/PIEZAS.md`, `kit.conf` del kit (`LIMITES` y el comentario de `FUENTES`).
- **Quien usa el kit**: en un proyecto Swift solo cambia la línea del recuento. En uno con `.kt`,
  aparecen sus duplicados. En uno sin ninguno de los dos, el verde falso pasa a ser un aviso.
  Saldría como versión MINOR, junto con el resto de la serie.
- **Riesgo**: falsos positivos en Kotlin hasta que se vea en un proyecto real. Lo acotan los dos
  suelos de ruido de siempre (3 líneas, 60 caracteres normalizados), y que el detector avisa y no
  bloquea.
