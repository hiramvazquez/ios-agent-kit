---
name: kotlin-compose
description: Reglas de Kotlin, Kotlin Multiplatform y Compose Multiplatform para código escrito por agentes, resumidas de las guías oficiales y cada una con su enlace; las que dependen de Android, marcadas aparte, y dos del kit que citan el fallo real del que salen. Úsala al escribir o revisar cualquier fichero .kt de un proyecto KMP o Compose Multiplatform; para los .swift, `swift-swiftui`.
---

# Kotlin, KMP y Compose — reglas de código

Resumidas de las guías oficiales: las de Kotlin y KMP (kotlinlang.org), las de Compose y corrutinas
de Android (developer.android.com) y las guías de API de Compose de androidx. Cada regla enlaza la
sección de la que sale, y si discrepan, manda la guía. De las de Android solo entra lo que también
vale en Compose Multiplatform; lo que depende de Android va aparte, hacia el final. Las de «Del
kit», después, no resumen ninguna guía: citan el fallo real que las motiva.

No es una lista de deuda, es una barandilla para el código que se escriba a partir de ahora.

## Kotlin

- `val` salvo que haga falta reasignar, y colecciones de solo lectura (`List`, `listOf`). [Immutability](https://kotlinlang.org/docs/coding-conventions.html#immutability)
- Parámetros con valor por defecto antes que sobrecargas. [Default parameter values](https://kotlinlang.org/docs/coding-conventions.html#default-parameter-values)
- Argumentos con nombre si hay varios del mismo tipo primitivo, o un `Boolean`. [Named arguments](https://kotlinlang.org/docs/coding-conventions.html#named-arguments)
- `if` para dos ramas, `when` para tres o más. [if versus when](https://kotlinlang.org/docs/coding-conventions.html#if-versus-when)
- Una función que es una sola expresión, con cuerpo de expresión (`= …`). [Functions](https://kotlinlang.org/docs/coding-conventions.html#functions)
- Clases en UpperCamelCase, funciones y propiedades en lowerCamelCase, constantes en
  SCREAMING_SNAKE_CASE. [Naming rules](https://kotlinlang.org/docs/coding-conventions.html#naming-rules)
- Nombres que dicen para qué sirve la cosa: nada de `Manager` ni `Wrapper`. [Choose good names](https://kotlinlang.org/docs/coding-conventions.html#choose-good-names)
- Plantillas de cadena, no concatenación. [Strings](https://kotlinlang.org/docs/coding-conventions.html#strings)
- Una función de extensión, con la visibilidad más estrecha que sirva. [Extension functions](https://kotlinlang.org/docs/coding-conventions.html#extension-functions)

## Kotlin Multiplatform

- Antes que `expect`/`actual`, una interfaz en `commonMain` y una implementación por plataforma,
  inyectada. [Recommendations on dependency injection](https://kotlinlang.org/docs/multiplatform/multiplatform-expect-actual.html#recommendations-on-dependency-injection)
- Las clases `expect`/`actual` están en Beta: no las uses donde baste una interfaz. [Expected and actual classes](https://kotlinlang.org/docs/multiplatform/multiplatform-expect-actual.html#expected-and-actual-classes)
- Un `actual` común a los targets de iOS va en `iosMain`, no repetido en cada uno. [Rules for expected and actual declarations](https://kotlinlang.org/docs/multiplatform/multiplatform-expect-actual.html#rules-for-expected-and-actual-declarations)
- La plantilla jerárquica por defecto. Un `dependsOn` a mano la anula, salvo detrás de `applyDefaultHierarchyTemplate()`, que es como se añade un source set que no trae. [Default hierarchy template](https://kotlinlang.org/docs/multiplatform/multiplatform-hierarchy.html#default-hierarchy-template) · [Creating additional source sets](https://kotlinlang.org/docs/multiplatform/multiplatform-hierarchy.html#creating-additional-source-sets)
- Recursos en `composeResources/` del source set (`drawable`, `font`, `values`, `files`). [Build script and directory setup](https://kotlinlang.org/docs/multiplatform/compose-multiplatform-resources-setup.html#build-script-and-directory-setup)
- Y se leen por la clase `Res` generada: `stringResource()` en un composable, `getString()` fuera. [Importing the generated class](https://kotlinlang.org/docs/multiplatform/compose-multiplatform-resources-usage.html#importing-the-generated-class) · [Strings](https://kotlinlang.org/docs/multiplatform/compose-multiplatform-resources-usage.html#strings)

## Corrutinas

- Dispatchers inyectados, nunca fijados en `withContext` ni al lanzar. [Inject Dispatchers](https://developer.android.com/kotlin/coroutines/coroutines-best-practices#inject-dispatchers)
- Una función `suspend` se puede llamar desde el hilo principal: si bloquea, cambia ella de
  dispatcher. [Main-safe](https://developer.android.com/kotlin/coroutines/coroutines-best-practices#main-safe)
- Lo mutable, privado; hacia fuera, `StateFlow` o `Flow` de solo lectura. [Don't expose mutable types](https://developer.android.com/kotlin/coroutines/coroutines-best-practices#mutable-types)
- Datos y negocio exponen `suspend` para una llamada y `Flow` para los cambios. [Data and business layer](https://developer.android.com/kotlin/coroutines/coroutines-best-practices#coroutines-data-layer)
- `GlobalScope` no se fija en una clase: el trabajo que sobrevive a la pantalla, en un `CoroutineScope` inyectado. [Avoid GlobalScope](https://developer.android.com/kotlin/coroutines/coroutines-best-practices#global-scope)
- Cancelable: un bucle que bloquea comprueba `ensureActive()`. [Make your coroutine cancellable](https://developer.android.com/kotlin/coroutines/coroutines-best-practices#coroutine-cancellable)
- Captura excepciones concretas, no `Exception` a secas, y relanza `CancellationException`. [Watch out for exceptions](https://developer.android.com/kotlin/coroutines/coroutines-best-practices#exceptions)
- En los tests, `TestDispatcher` inyectado y `runTest`. [Inject TestDispatchers in tests](https://developer.android.com/kotlin/coroutines/coroutines-best-practices#test-coroutine-dispatcher)

## Compose

- Un `@Composable` que devuelve `Unit` se nombra como un sustantivo en PascalCase. [Naming](https://github.com/androidx/androidx/blob/androidx-main/compose/docs/compose-api-guidelines.md#naming-unit-composable-functions-as-entities)
- Emite UI o devuelve un valor, nunca las dos cosas. [Emit XOR return a value](https://github.com/androidx/androidx/blob/androidx-main/compose/docs/compose-api-guidelines.md#emit-xor-return-a-value)
- Todo componente que emite UI acepta `modifier: Modifier = Modifier`, el primero de los
  opcionales, y lo aplica una vez, a su raíz. [modifier parameter](https://github.com/androidx/androidx/blob/androidx-main/compose/docs/compose-component-api-guidelines.md#modifier-parameter)
- Orden: obligatorios, `modifier`, opcionales y, al final, la lambda `@Composable` de contenido. [Parameters order](https://github.com/androidx/androidx/blob/androidx-main/compose/docs/compose-component-api-guidelines.md#parameters-order)
- Sin estado propio si se puede: valor y callback, no `MutableState<T>` como parámetro. [MutableState<T> as a parameter](https://github.com/androidx/androidx/blob/androidx-main/compose/docs/compose-component-api-guidelines.md#mutablestatet-as-a-parameter)
- El estado, en el ancestro común más bajo que lo lee y lo escribe. [Best practice](https://developer.android.com/develop/ui/compose/state-hoisting#best-practice)
- Si solo lo usa un composable y es trivial, se queda dentro. [No state hoisting needed](https://developer.android.com/develop/ui/compose/state-hoisting#no-state-hoisting)
- Sub-jerarquías como slots (`content: @Composable () -> Unit`), no como un `String`. [Slot parameters](https://github.com/androidx/androidx/blob/androidx-main/compose/docs/compose-component-api-guidelines.md#slot-parameters)
- `null` significa «no hay», nunca «usa el valor por defecto». [Nullable parameter](https://github.com/androidx/androidx/blob/androidx-main/compose/docs/compose-component-api-guidelines.md#nullable-parameter)
- Un cálculo caro, en `remember` con sus claves. [Use remember](https://developer.android.com/develop/ui/compose/performance/bestpractices#use-remember)
- Una lista lazy, con `key` única y estable; nunca el índice ni `hashCode()`. [Lazy layout keys](https://developer.android.com/develop/ui/compose/performance/bestpractices#use-lazylist-keys)
- Para derivar de un estado que cambia rápido, como el scroll, `computedStateOf` desde Compose Runtime 1.13; `derivedStateOf` antes, o si el cálculo es caro y se lee varias veces. [computedStateOf or derivedStateOf](https://developer.android.com/develop/ui/compose/performance/bestpractices#use-derivedstateof)
- Ante un problema de rendimiento, lecturas de estado diferidas: lambdas como `() -> Int` o `Modifier.offset { }`. [Defer reads](https://developer.android.com/develop/ui/compose/performance/bestpractices#defer-reads)
- Nunca escribas un estado que ya se ha leído en la misma composición. [Avoid backwards writes](https://developer.android.com/develop/ui/compose/performance/bestpractices#avoid-backwards)
- Lo que toca un test de interfaz lleva `Modifier.testTag`, aunque el proyecto aún no tenga esos
  tests, estable y distinto del texto visible, que cambia con cada traducción. En iOS, Compose
  Multiplatform lo da como su `accessibilityIdentifier`. [Test accessibility with XCTest framework](https://kotlinlang.org/docs/multiplatform/compose-ios-accessibility.html#test-accessibility-with-xctest-framework)

## Marcadas aparte: dependen del `ViewModel` de Android

Aplícalas si tu proyecto usa ese `ViewModel` también en código común; si no, en su lugar va un
state holder propio, como admite la guía. [ViewModels as state owner](https://developer.android.com/develop/ui/compose/state-hoisting#viewmodels-as-state-owner)

- La pantalla recibe el `ViewModel` y pasa a sus hijos estado y lambdas, nunca el `ViewModel`. [Screen UI state](https://developer.android.com/develop/ui/compose/state-hoisting#screen-ui-state)
- El `ViewModel` lanza las corrutinas del negocio y expone estado, no funciones `suspend`. [The ViewModel should create coroutines](https://developer.android.com/kotlin/coroutines/coroutines-best-practices#viewmodel-coroutines)

## Marcada aparte: solo en Android

Va en el código de Android de tu proyecto, no en el común: la describe la guía de Android, y
ninguna de las de kotlinlang.org que enlaza esta skill la menciona.

- Para que una herramienta que lee la jerarquía desde fuera de Compose, como UiAutomator, encuentre
  un composable por su `testTag`, un ancestro lleva `Modifier.semantics { testTagsAsResourceId = true }`.
  Sin él, solo lo encuentra por su texto o su descripción. [Interoperability with UiAutomator](https://developer.android.com/develop/ui/compose/testing/interoperability#uiautomator-interop)

## Del kit: lo que cazó una auditoría

Estas dos no salen de una guía oficial: salen de una auditoría a mano de una app real, y cada una
cita el fallo en lugar del enlace. Las guías dicen qué excepción capturar y que un `ViewModel` vive
lo que su dueño; no dicen dónde queda el error ni dónde se escribe quién es ese dueño.

- Un `catch` que no relanza —ni lanza otro error en su lugar, como uno de dominio— deja rastro en
  el registro de errores del proyecto; si aún no lo tiene, en un punto único que lo recibirá
  después. Nunca en silencio. Fallo: ValetLavanderia, `platform/data/src/commonMain/.../sesion/SesionService.kt`
  antes de su commit `0c4aac0`, dos `catch (_: PowerSyncException)` mudos: si la sincronización
  fallaba al conectar, la sesión entera se quedaba sin sincronizar y la app solo decía «Sin
  conexión».
- Todo ámbito, almacén de ViewModels, conexión o suscripción tiene un dueño que lo crea y lo
  destruye, escrito en la doc de arquitectura del proyecto. No vale «lo destruye Compose al salir
  de la composición» si el dueño real vive más. Fallo, como hipótesis de la auditoría sin
  reproducir: ValetLavanderia, `shared/src/commonMain/.../RootView.kt` antes de su commit `0c4aac0`,
  donde los ViewModels de la navegación del negocio se guardan en el almacén de la actividad, que
  vive más que la sesión.

## Por encima de esta skill: las reglas de tu proyecto

Esta skill viaja instalada en el plugin, así que no sabe nada de tu repositorio:

- **Donde una guía y las reglas de tu proyecto discrepen, ganan las de tu proyecto.** Búscalas
  donde tu repositorio las tenga —un `AGENTS.md`, un `CLAUDE.md`, la configuración de su linter— y
  léelas antes que esto.
- **El linter que tenga tu proyecto, en verde antes de commitear.** Cuál es, y si lo hay, lo dice
  tu repositorio.
