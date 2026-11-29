## Context

Ver `proposal.md`, «Why». `swift-swiftui` tiene 68 líneas: una cabecera con su descripción, reglas
agrupadas por tema, y las que exigen una versión nueva del sistema marcadas aparte. Viene de
SwiftAgents, de Paul Hudson, adaptada al deployment target del proyecto.

## Goals / Non-Goals

**Goals:** reglas de Kotlin, KMP y Compose con la misma forma y una fuente comprobable cada una.

**Non-Goals:** cubrir todo Kotlin, ni la arquitectura de un proyecto concreto.

## Decisions

### 1. Las fuentes, candidatas

Se abren al implementar, y solo entra una regla si la guía la dice:

| tema | guía |
|---|---|
| Estilo y nombres | Kotlin, *Coding conventions* — kotlinlang.org/docs/coding-conventions.html |
| `expect`/`actual` y source sets | KMP, *Expected and actual declarations* y *Hierarchical project structure* — kotlinlang.org/docs/multiplatform/ |
| Corrutinas | *Best practices for coroutines in Android* — developer.android.com/kotlin/coroutines/coroutines-best-practices |
| API de componentes | *API Guidelines for Jetpack Compose* — en el repositorio de androidx |
| Estado | *State hoisting* — developer.android.com/develop/ui/compose/state-hoisting |
| Rendimiento | *Follow best practices* (Compose) — developer.android.com/develop/ui/compose/performance/bestpractices |
| Recursos multiplataforma | *Compose Multiplatform resources* — kotlinlang.org/docs/multiplatform/ |

Una guía de Android se usa solo en lo que también aplica a Compose Multiplatform, y se marca
cuando no.

### 2. Resumir, no copiar

Cada regla es una línea propia y el enlace a la sección. Nada de pegar texto de la guía: así no hay
problema de licencia, y la regla se lee en el contexto del agente sin gastar más de lo necesario.

### 3. La norma de la unidad que compila, en un sitio

Vive en `agents/reviewer.md`, que es quien la aplica: «en SwiftPM la unidad que compila es el
target; en Gradle, el módulo». `docs/FLUJO.md` deja de repetirla y remite al revisor.

## Risks / Trade-offs

- **[Una guía que cambia de URL]** → Se cita la sección, y la lista de enlaces comprobados queda en
  `tasks.md` con la fecha.
- **[Reglas de Android que no valen en iOS]** → Solo entran las que aplican a Compose
  Multiplatform; si una solo vale en Android, se marca como en `swift-swiftui` se marcan las de
  iOS 26.
