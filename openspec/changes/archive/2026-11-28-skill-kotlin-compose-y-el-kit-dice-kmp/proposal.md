# Una skill de Kotlin y Compose, y el kit dice que sirve para KMP

- PRD: openspec/prd/kmp-gradle.md
- Trozo: F, con lo que queda de G, de cuatro (A; B+D+E; C; F+G). El último del orden acordado.
- Aprobado por el owner: 2026-11-28

## Why

`swift-swiftui` es la única skill de lenguaje, y el kit se presenta como de iOS: el README pide
«Un proyecto iOS con git», y `plugin.json` y `marketplace.json` lo describen así. Tras los tres
trozos anteriores, el kit funciona en un proyecto KMP, pero quien escriba Kotlin no tiene reglas, y
quien lo instale no sabe que sirve.

## What Changes

- **La skill `kotlin-compose` (F).**
  - Reglas de Kotlin, KMP y Compose Multiplatform para el código que se escriba desde ahora, no
    una lista de deuda.
  - Misma forma y longitud que `swift-swiftui`.
  - Cada regla sale de una guía oficial de Kotlin, de KMP o de Compose, y cita la URL de donde
    sale: resumida, nunca copiada.
  - Las descripciones de las dos skills dicen a qué ficheros aplica cada una: `.swift` una, `.kt`
    la otra.
- **Lo que queda de G**, porque el resto ya fue en cada trozo:
  - el README dice que el kit sirve para iOS (Swift) y para KMP (Gradle), en su descripción, sus
    requisitos y su tabla de piezas;
  - `plugin.json` cambia la descripción y añade keywords; `marketplace.json`, la descripción;
  - «la unidad que compila es el target» se generaliza: en Gradle es el módulo. La norma vive solo
    en `agents/reviewer.md`, y `docs/FLUJO.md` remite a ella en vez de repetirla.
- **La versión:** `plugin.json` sube a 2.6.0, o a la MINOR siguiente a la última publicada. Es el
  último cambio de la serie.
  Decisión del owner (2026-11-28): en F no sube, porque el último cambio de la serie es ahora B, que
  espera a la app KMP; la sube B (su tarea 4.0). `plugin.json` se queda en 2.4.1.
- `docs/PIEZAS.md`: la sección de skills, con la nueva.

## Capabilities

### New Capabilities
- `skills-de-lenguaje`: una skill por lenguaje, que dice a qué ficheros aplica, con reglas para el
  código nuevo y cada una con su fuente.

### Modified Capabilities

## Fuera de alcance

- Renombrar el plugin, su `displayName`, el marketplace, `~/.cache/ios-agent-kit` o `MARCA_PUERTA`.
- Reglas que no salgan de una guía oficial, y reglas de arquitectura del proyecto: son del
  proyecto, como `ArchitectureLint` es de AppFoundation.
- Un linter de Kotlin o un generador de features.
- Android sin KMP, y cualquier otro lenguaje.

## Criterios de aceptación

- [ ] `skills/kotlin-compose/SKILL.md` existe, con la forma de `swift-swiftui` y una longitud
      parecida (de 55 a 85 líneas, frente a sus 68).
- [ ] Cada regla lleva el enlace de la guía oficial de la que sale, y cada enlace se ha abierto y
      dice lo que la regla resume: lista de enlaces, comprobada y anotada en `tasks.md`.
- [ ] La descripción de `swift-swiftui` nombra los `.swift`, y la de `kotlin-compose` los `.kt` de
      un proyecto KMP o Compose Multiplatform.
- [ ] README, `plugin.json` y `marketplace.json` nombran KMP o Gradle, y el requisito del README ya
      no es solo «Un proyecto iOS con git»: `grep`.
- [ ] «La unidad que compila» se dice en un solo sitio, `agents/reviewer.md`, y nombra el target de
      SwiftPM y el módulo de Gradle: `grep` sobre el repositorio.
- [ ] `claude plugin validate --strict .` y `scripts/autocomprueba.sh` pasan con la skill nueva.
- [ ] `bash scripts/verifica.sh` del kit en verde, con la versión subida en `plugin.json`.
  Decisión del owner (2026-11-28): en F no sube, porque el último cambio de la serie es ahora B, que
  espera a la app KMP; la sube B (su tarea 4.0). `plugin.json` se queda en 2.4.1.
- [ ] AppStarter sigue dando `/kit-verifica` en verde con los scripts de esta versión.

## Impact

- **Nuevo**: `skills/kotlin-compose/SKILL.md`.
- **Cambia**: `skills/swift-swiftui/SKILL.md` (solo la descripción), `README.md`,
  `.claude-plugin/plugin.json`, `.claude-plugin/marketplace.json`, `agents/reviewer.md`,
  `docs/FLUJO.md`, `docs/PIEZAS.md`.
- **Quien usa el kit**: una skill más, que solo se carga con ficheros Kotlin. Cierra la versión
  MINOR de la serie.
  Decisión del owner (2026-11-28): en F no sube, porque el último cambio de la serie es ahora B, que
  espera a la app KMP; la sube B (su tarea 4.0). `plugin.json` se queda en 2.4.1.
- **Juez**: este trozo no toca `scripts/`, así que por la regla del repositorio no pasa ronda de
  juez. Sí la del revisor.
