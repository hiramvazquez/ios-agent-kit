## 1. La skill

- [x] 1.1 Abrir las guías del diseño (§1) y escribir `skills/kotlin-compose/SKILL.md` con la forma de
      `swift-swiftui`: cabecera con la descripción (los `.kt` de un proyecto KMP o Compose
      Multiplatform), reglas por tema, cada una con su enlace, y las que solo valen en Android
      marcadas. Verificación: de 55 a 85 líneas, y la lista de enlaces abiertos, con fecha y qué dice
      cada uno, anotada aquí.
      *(2026-11-28: 84 líneas, 39 reglas y 41 enlaces. Las diez páginas se abrieron ese día, y cada
      ancla se comprobó contra el `id` real del HTML descargado; las de androidx, contra el HTML que
      GitHub genera del markdown. Las supuestas que no existían —en las páginas de Android— se
      cambiaron por las reales. Qué dice cada sección, en una línea:*
      *- kotlinlang.org/docs/coding-conventions.html: `#immutability` datos inmutables y colecciones
        de solo lectura · `#default-parameter-values` valores por defecto antes que sobrecargas ·
        `#named-arguments` con nombre si hay varios del mismo primitivo o un `Boolean` ·
        `#if-versus-when` `if` para dos, `when` para tres o más · `#expression-bodies` cuerpo de
        expresión para una sola expresión · `#naming-rules` las mayúsculas de cada tipo de nombre ·
        `#choose-good-names` evitar palabras vacías como `Manager` o `Wrapper` · `#string-templates`
        plantillas antes que concatenar · `#extension-functions` restringir su visibilidad.*
      *- kotlinlang.org/docs/multiplatform/multiplatform-expect-actual.html:
        `#recommendations-on-dependency-injection` construcciones estándar e interfaces antes que
        `expect`/`actual` · `#expected-and-actual-classes` las clases están en Beta ·
        `#rules-for-expected-and-actual-declarations` `iosMain` como source set intermedio que lleva
        los `actual`.*
      *- …/multiplatform-hierarchy.html: `#default-hierarchy-template` la plantilla recomendada ·
        `#additional-configuration` un `dependsOn` a mano anula la plantilla y da un aviso.*
      *- …/compose-multiplatform-resources-setup.html `#build-script-and-directory-setup`:
        `composeResources` en el source set, con `drawable`, `font`, `values` y `files`.
        …/compose-multiplatform-resources-usage.html `#importing-the-generated-class` la clase `Res`
        generada · `#strings` `stringResource()` en composables y `getString()` suspendida.*
      *- developer.android.com/kotlin/coroutines/coroutines-best-practices: `#inject-dispatchers` ·
        `#main-safe` · `#mutable-types` · `#coroutines-data-layer` · `#global-scope` ·
        `#coroutine-cancellable` (`ensureActive`) · `#exceptions` (tipos concretos y relanzar
        `CancellationException`) · `#test-coroutine-dispatcher` · `#viewmodel-coroutines`, esta
        última de Android, marcada aparte.*
      *- developer.android.com/develop/ui/compose/state-hoisting: `#best-practice` el ancestro común
        más bajo · `#no-state-hoisting` el estado trivial se queda dentro · `#viewmodels-as-state-owner`
        no pasar el `ViewModel` hacia abajo, y en otros módulos un state holder propio; marcada aparte.*
      *- developer.android.com/develop/ui/compose/performance/bestpractices: `#use-remember` ·
        `#use-lazylist-keys` (nunca índices ni `hashCode()`) · `#use-derivedstateof` · `#defer-reads` ·
        `#avoid-backwards`.*
      *- github.com/androidx/androidx/…/compose-api-guidelines.md:
        `#naming-unit-composable-functions-as-entities` sustantivos en PascalCase ·
        `#emit-xor-return-a-value` emitir o devolver, no las dos.
        …/compose-component-api-guidelines.md: `#modifier-parameter` · `#parameters-order` ·
        `#mutablestatet-as-a-parameter` · `#slot-parameters` · `#nullable-parameter`.)*
      *(2026-11-28, tras la ronda 1 del revisor, AMBER: tres enlaces llevaban a una sección vecina de
      la que dice la regla, y lo de arriba les atribuía lo que no dicen. `#expression-bodies` solo
      formatea un cuerpo largo: la preferencia está en `#functions`. `#string-templates` trata las
      llaves: «templates antes que concatenar» está en `#strings`. No pasar el `ViewModel` hacia
      abajo está en `#screen-ui-state`; `#viewmodels-as-state-owner` respalda solo el state holder
      propio. Además, tres reglas decían más que su guía: `computedStateOf` es lo preferido desde
      Compose Runtime 1.13, y `derivedStateOf` antes o para un cálculo caro; un `dependsOn` a mano
      cabe detrás de `applyDefaultHierarchyTemplate()` (`#creating-additional-source-sets`); y diferir
      lecturas es para un problema de rendimiento ya visto. Y tres matices: `GlobalScope` no se fija
      en una clase, sin estado propio «si se puede», y captura de excepciones concretas. Cada sección,
      leída en el HTML descargado. 84 líneas, 42 enlaces, todos a un `id` real.)*
- [x] 1.2 `skills/swift-swiftui/SKILL.md`: la descripción nombra los `.swift`. Verificación: las dos
      descripciones leídas juntas no se pisan.
      *(2026-11-28: ya nombraba los `.swift`; ahora remite a `kotlin-compose` para los `.kt`, y la de
      `kotlin-compose` nombra los `.kt` de un proyecto KMP o Compose Multiplatform y remite a
      `swift-swiftui` para los `.swift`.)*

## 2. Lo que queda de G

- [x] 2.1 `README.md` (descripción, requisitos y tabla de piezas), `.claude-plugin/plugin.json`
      (descripción y keywords) y `.claude-plugin/marketplace.json` (descripción): iOS (Swift) y KMP
      (Gradle). Verificación: `grep -iE 'kmp|gradle'` en los tres, y el requisito del README ya no es
      solo iOS.
      *(2026-11-28: `grep -ciE 'kmp|gradle|kotlin multiplatform'` → README 5, `plugin.json` 3,
      `marketplace.json` 1. El requisito dice «Un proyecto iOS (Swift) o Kotlin Multiplatform
      (Gradle), con git», y debajo, lo que hoy falta en Gradle hasta que llegue B: `/kit-init` solo
      descubre paquetes Swift y la firma no nombra el JDK ni Gradle.)*
- [x] 2.2 `agents/reviewer.md`: la unidad que compila, target en SwiftPM y módulo en Gradle.
      `docs/FLUJO.md` remite a ella. Verificación: `grep -rn 'unidad que compila'` fuera de
      `openspec/` da una sola línea de norma.
      *(2026-11-28: `grep -rn 'unidad que compila' . --exclude-dir=openspec --exclude-dir=.git` →
      una línea, `agents/reviewer.md:34`. `docs/FLUJO.md` remite al revisor.)*
- [x] 2.3 `docs/PIEZAS.md`: la sección de skills, con `kotlin-compose` y de dónde salen sus reglas.
      *(2026-11-28: «Skills», con una línea común —cada descripción dice a qué ficheros aplica— y la
      subsección `kotlin-compose`.)*

## 3. Cierre

- [x] 3.1 `.claude-plugin/plugin.json`: la versión a la MINOR siguiente a la última publicada.
      Verificación: `claude plugin validate --strict .` y `scripts/autocomprueba.sh` en verde.
      Decisión del owner (2026-11-28): en F no sube. El PRD la pone en el último cambio de la serie,
      y el último es ahora B, que espera a la app KMP; `plugin.json` se queda en 2.4.1. Con la skill
      nueva: `claude plugin validate --strict .` → «✔ Validation passed», y `scripts/autocomprueba.sh`
      → «✅ kit sano — se puede publicar».
- [x] 3.2 `/kit-verifica` del kit en verde, y en AppStarter con los scripts de esta versión.
      Verificación: las dos firmas, anotadas aquí.
      *(2026-11-28: el kit, con `bash scripts/verifica.sh` y los ocho ficheros stageados,
      `verificado: 2026-11-29T00:27:42Z`, «✅ verde · toolchain: Swift 6.4 · Xcode 27.0». AppStarter,
      con `scripts/verifica.sh` de esta versión, `verificado: 2026-11-29T00:29:03Z`, los 10 pasos en
      verde y «✅ sin lógica repetida que toque este cambio (166 ficheros mirados: 166 Swift)». El
      árbol sucio que avisa en AppStarter son los borrados de `.claude/` de antes, sin relación.)*
- [x] 3.3 `/kit-revisa`, con el presupuesto declarado antes de la primera ronda. Sin juez: el cambio
      no toca `scripts/` (regla del repositorio).
      *(2026-11-28: una ronda, AMBER, arreglada en `SKILL.md` —ver la 1.1—; es prosa, así que no se
      vuelve a pasar. Después, `claude plugin validate --strict .` «✔ Validation passed»,
      `autocomprueba.sh` «✅ kit sano», y la firma del kit `verificado: 2026-11-29T00:38:59Z`, verde.
      La rodaja trajo además la línea de banco de C escrita tras su última marca; el revisor la miró
      y es correcta.)*

## Workflow follow-up

- Paso `aplica` de `/kit-ciclo`: antes de tocar nada, la línea `- En curso: AAAA-MM-DD`.
- Archivar y commit por la puerta, con la entrada de la bitácora. El push y la versión publicada los
  decide el owner.
- En curso: 2026-11-28
- Presupuesto del revisor: 1 ronda
- Ronda 1 del revisor: AMBER · acuerdo 6fd56919
