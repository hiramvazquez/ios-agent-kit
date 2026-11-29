# El kit sirve también en proyectos Kotlin Multiplatform (Gradle)

> PRD del owner. El encargo es el del 2026-11-28, copiado tal cual; debajo, lo acordado después
> en la misma conversación. Si el encargo y lo acordado discrepan, manda lo acordado.

## Por qué
Voy a usar el kit en una app KMP con Compose Multiplatform: un repo Gradle con
Android e iOS, más una cáscara iosApp/ en Swift. Casi todo el kit ya es
independiente del lenguaje (firma, puerta, rodaja, revisor, juez, estado, ciclo,
inyección). Lo que sigue atado a Swift, SPM o Xcode, leído el 2026-11-28
(compruébalo con grep antes de proponer y corrige esta lista por escrito si me
equivoco):

1. scripts/busca-duplicados.py solo recorre *.swift y extrae func/var/extension.
   En un repo Kotlin imprime «✅ sin lógica repetida en 0 ficheros Swift»: un
   verde que no ha mirado nada. Es lo único grave de la lista.
2. toolchain (scripts/lib-kit.sh) solo conoce swift, xcrun y xcodebuild. En un
   repo Gradle la firma no dice con qué JDK, Gradle ni Kotlin se verificó.
3. derivados_propios, scripts/doc-paquetes.sh, /kit-doc y la línea de
   dependencias de inyecta-contexto.sh buscan checkouts de SPM y DerivedData.
4. commands/kit-init.md descubre Package.swift y .xcodeproj; no mira
   settings.gradle(.kts) ni gradlew.
5. plantillas/kit.conf.ejemplo y plantillas/openspec-config.yaml.ejemplo solo
   traen ejemplos de Swift.
6. skills/swift-swiftui es la única skill de lenguaje.
7. Prosa: README (requisito «Un proyecto iOS con git»), docs/, el párrafo de
   SwiftPM en agents/reviewer.md, descripción y keywords de plugin.json.

## Qué quiero (el diseño lo decides tú en la propuesta)
A. Duplicados: el detector mira también Kotlin (*.kt: fun, propiedades con
   cuerpo o getter, funciones de extensión) dentro de FUENTES, e ignora build/,
   .gradle/ y .kotlin/ como ya ignora .build. El informe dice cuántos ficheros
   miró de cada lenguaje. Si FUENTES no contiene ningún fichero de un lenguaje
   soportado, lo dice y NO imprime ✅. Decide y declara qué pasa con dos `actual`
   idénticos en source sets distintos (androidMain / iosMain).
B. Toolchain: con gradlew en la raíz, la línea incluye JDK, la versión de Gradle
   del wrapper y la de Kotlin si se puede leer de gradle/libs.versions.toml.
   Leyendo ficheros, SIN lanzar ./gradlew: esa línea va en el digest de cada
   turno y tiene que seguir siendo instantánea. Conserva Swift y Xcode cuando
   existan, porque un repo KMP tiene las dos cosas. Sigue siendo una línea corta.
C. Dependencias: en un repo Gradle sin SPM, /kit-doc y el digest callan sin
   error y /kit-doc explica el límite (las dependencias de Gradle son binarios
   en ~/.gradle y no traen AGENTS.md) en vez de sugerir `swift package resolve`.
   Si además hay paquetes SPM (iosApp), eso funciona como hoy.
D. /kit-init: detecta Gradle, lista los módulos y escribe un kit.conf con pasos
   de Gradle. Asegura en .gitignore lo que Gradle genera (build/, .gradle/,
   .kotlin/, local.properties): la firma fotografía el árbol antes y después de
   los pasos, y un fichero generado sin ignorar la pone en rojo.
E. Plantillas: kit.conf.ejemplo gana un bloque KMP comentado (tests del código
   compartido, build de Android, lint) con un ejemplo de LIMITES propio de KMP:
   «la app de iOS no se compila en esta firma», «los tests instrumentados y de
   UI van en CI». openspec-config.yaml.ejemplo, con contexto neutro al lenguaje.
F. Skill nueva kotlin-compose (KMP + Compose Multiplatform), con la misma forma
   y longitud que swift-swiftui: reglas para el código que se escriba desde
   ahora, no una lista de deuda. Sácalas de las guías oficiales de Kotlin y de
   Compose y cita de dónde sale cada una; no las inventes. Las descripciones de
   las dos skills dejan claro cuál aplica a qué ficheros.
G. Prosa: README y docs dicen que el kit sirve para iOS (Swift) y para KMP
   (Gradle). En reviewer.md, lo de «la unidad que compila es el target» se
   generaliza: en Gradle es el módulo.

## Fuera de alcance
- Renombrar el plugin, el marketplace, ~/.cache/ios-agent-kit o MARCA_PUERTA:
  hay repos con la puerta instalada que dependen de esos nombres.
- Tocar la firma, la puerta, la rodaja, el juez o el ciclo.
- Un linter de arquitectura para Kotlin o un generador de features: son del
  proyecto, igual que ArchitectureLint es de AppFoundation y no del kit.
- Android sin KMP y cualquier otro lenguaje.
- Hooks nuevos.

## Criterios de aceptación que espero ver (afínalos, que sean comprobables)
- Dos .kt con el mismo cuerpo de 3+ líneas en ficheros distintos: el detector
  lista el grupo. Con caso en el banco de duplicados.
- Sobre AppStarter, el detector da los mismos grupos antes y después del cambio.
- FUENTES sin ningún fichero soportado: el informe lo dice y no hay ✅.
- En un repo con gradle/wrapper/gradle-wrapper.properties y sin Swift, la
  cabecera `toolchain:` nombra la versión de Gradle, y lo hace aunque gradlew
  falle o no exista Java (prueba de que no lo ejecuta).
- /kit-doc en un repo Gradle sin SPM no menciona `swift package resolve`.
- /kit-init sobre un repo con settings.gradle.kts: el kit.conf no contiene
  `swift build`, .gitignore cubre build/ y .gradle/, y termina con /kit-verifica
  en verde.
- claude plugin validate --strict y autocomprueba.sh pasan con la skill nueva.
- bash scripts/verifica.sh en verde y versión subida en plugin.json.
- AppStarter sigue dando /kit-verifica en verde con la versión nueva.

## Cómo
- Los bancos no necesitan Gradle instalado: todo lo de arriba se prueba con
  ficheros en un repo de juguete, como los bancos actuales.
- Si sale largo, pártelo en cambios y dime el orden. El mío sería: A primero
  (quita el verde falso), luego B+D+E, luego C, y al final F+G.
- Respeta las reglas de openspec/config.yaml de este repo: límites declarados,
  docs en el mismo cambio, cada norma en un solo sitio.

## Acordado después (2026-11-28)

La lista de «Por qué», comprobada con grep: los siete puntos se confirman, con estas correcciones.
- **1.** El propio kit lo sufre: en este repositorio, `/kit-estado` imprime «✅ sin lógica
  repetida en 0 ficheros Swift.». Y `verifica.sh` reconoce el resultado limpio por el texto «sin
  lógica repetida»: cambiar el mensaje toca ese contrato.
- **2.** La línea del toolchain no se recalcula en cada turno: el digest la lee de la firma, y
  nadie la compara. El coste de calcularla cae al verificar, no en cada turno; añadirle datos no
  invalida firmas existentes. Sigue sin lanzarse `./gradlew`.
- **3.** `swift package resolve` se sugiere en `scripts/doc-paquetes.sh`.
- **7.** Faltaba `.claude-plugin/marketplace.json` (`docs/INSTALACION.md` solo nombra el plugin,
  que no se renombra: no hay nada que cambiar ahí). Y la frase de «la
  unidad que compila es el target» está en `agents/reviewer.md` y también en `docs/FLUJO.md`: G
  la deja en un solo sitio.

Sobre el reparto y los criterios:
- **G se reparte**: cada cambio actualiza la documentación de lo que cambia (regla del
  repositorio). Al final solo queda la prosa general: el requisito del README, `plugin.json` y
  `marketplace.json`, que van con F.
- **Dos `actual` idénticos** en source sets distintos se listan como cualquier duplicado. Suelen
  pedir subir el código a `commonMain` o a un source set intermedio.
- **Funciones `= expresión`**: el detector no ve las que no abren llave, y se declara como
  límite. Las que abren llave en la misma línea (`= when (…) {`, `= withContext(…) {`) sí se
  ven, con un caso en el banco: son las largas.
- **El aviso de tipo extendido desde 3+ ficheros**, en Kotlin, solo cuenta tipos declarados en
  el propio proyecto. Extensiones de `Modifier`, `String` o `Flow` en muchos ficheros son lo
  normal.
- **El JDK de B**:
  - Primero el de `JAVA_HOME`, porque `gradlew` lo usa cuando está definido. Solo si no está, el
    del `java` del PATH. Se lee de su fichero `release`, sin ejecutar `java`.
  - Si los dos existen y difieren, se avisa, igual que con el swift del PATH frente al de Xcode.
  - La línea dice de dónde salió el JDK.
  - Se declara que puede no ser el que compila: `org.gradle.java.home` y `jvmToolchain` pueden
    elegir otro.
  - Medido en la máquina del owner: en la terminal, `JAVA_HOME` es temurin-21 (lo pone
    `.zshrc`) y el `java` del PATH es el 26 de Homebrew. En la sesión de Claude Code no se carga
    `.zshrc`, así que allí `JAVA_HOME` está vacío y una verificación compilaría con el 26. El
    bloque KMP de `kit.conf.ejemplo` fija `JAVA_HOME` en vez de heredarlo del shell.
- **Criterios afinados**:
  - Para B, el `gradlew` del banco deja un fichero testigo si se ejecuta, y el caso comprueba que
    no existe.
  - En AppStarter, «los mismos grupos» es: las mismas huellas, y solo cambia la línea del
    recuento.
  - La versión sube a 2.6.0 en el último cambio de la serie, no en cada uno.
- **El criterio de `/kit-init`** es una prueba real, no de banco, porque el comando es prosa: se
  hace sobre la app KMP real del owner.
- **Orden de los cambios**: A; luego B+D+E; luego C; y al final F con lo que quede de G. Se
  proponen los cuatro de una vez con `/kit-ciclo`, y el owner aprueba solo A para empezar.

## Acordado al aprobar A (2026-11-28)

- A cubre también `fun interface Foo { fun bar(x: Int): Int }`: el extractor no la toma por una
  función ni usa el paréntesis de su método. Va con caso de banco.
- Tras A, este repositorio (el del kit, sin `.swift` ni `.kt`) mostrará «no he mirado nada» en cada
  verificación. Se verá como cambio aparte; no entra en ninguno de los cuatro.
- Orden de aprobación: C y F cuando A esté archivado. B, cuando exista el esqueleto de la app KMP del
  owner, porque su criterio de `/kit-init` se prueba sobre ella.
