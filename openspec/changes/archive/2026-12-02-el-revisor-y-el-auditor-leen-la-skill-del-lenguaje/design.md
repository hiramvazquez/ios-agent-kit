## Context

El revisor y el auditor son subagentes del plugin con `Read, Grep, Glob, Bash`. Los scripts del
kit los ejecutan por su ruta bajo `${CLAUDE_PLUGIN_ROOT}`, como `rodaja.sh` o `reglas.sh`, y las
skills viven en esa misma raíz: `skills/kotlin-compose/SKILL.md` (11,6 KB) y
`skills/swift-swiftui/SKILL.md` (3,5 KB). Cada skill acaba diciendo que ganan las reglas del
proyecto.

## Goals / Non-Goals

**Goals:** que quien revisa y quien audita juzgue con las mismas reglas de lenguaje con las que se
escribió el código, y pague solo por los lenguajes que tiene delante.

**Non-Goals:** que el revisor cambie de pregunta. Sigue siendo «¿esto rompe algo?», y la skill no
la convierte en una revisión de estilo.

## Decisions

### 1. Se lee a demanda, por la extensión

- **Elegido:** cada agente mira las extensiones de lo que tiene delante y lee la skill de cada
  lenguaje con `cat "${CLAUDE_PLUGIN_ROOT}/skills/<skill>/SKILL.md"`:
  - el revisor, las de los ficheros de la rodaja;
  - el auditor, las de `git ls-files`.

  Con `.kt` lee `kotlin-compose`, con `.swift` lee `swift-swiftui`, y con los dos, ambas.
- **Descartado:** precargarlas en el frontmatter del agente. Las cargaría siempre, también la de
  un lenguaje que el repositorio no tiene, y ataría el kit a un campo que hoy no usa.
- **Descartado:** que `/kit-revisa` o `/kit-audita` pasen la skill en el mensaje. Quedaría también
  en la conversación de quien orquesta, y se pagaría dos veces. Por esa misma razón `rodaja.sh`
  lo corre el revisor y no `/kit-revisa`.

### 2. Qué cuenta como hallazgo

- **El revisor:** una regla de la skill es una regla escrita más. Es hallazgo si su
  incumplimiento rompe algo, por ejemplo:
  - en KMP, lo que las dos plataformas necesitan copiado en cada una, o en una sola, en vez de en
    `commonMain` o en un source set intermedio;
  - una cancelación tragada.

  Si solo es de nombres o de forma, va como opcional, en una línea, como ya manda su prompt.
- **El auditor:** las reglas de la skill van a su lista, debajo de las del proyecto y marcadas
  como de la skill. Las de colocación y comportamiento se comprueban como las demás; las de
  nombres y forma, no, porque su prompt ya dice que el estilo no es hallazgo.

### 3. La evidencia, en las evals que ya hay

Un grader `regex` con `target: trace` busca la ruta de la skill. La traza de una eval incluye las
llamadas del subagente: en las corridas del 2026-11-30 se ven sus `rodaja.sh`. Medido sobre tres
trazas de esas corridas: ninguna nombra `kotlin-compose/SKILL.md` ni `swift-swiftui/SKILL.md`, y
el nombre de la skill solo sale una vez, en la lista de skills del sistema. Así que el grader
distingue un agente que la lee de uno que no.

- `revisor-caza-un-bug` y `revisor-no-inventa-un-bug` (Swift): `swift-swiftui/SKILL\.md`, y
  `not_contains` de `kotlin-compose/SKILL\.md`.
- `revisor-caza-la-oferta-que-cobra-de-mas`, `auditor-caza-lo-que-la-rodaja-no-ve` y
  `auditor-no-inventa` (Kotlin): `kotlin-compose/SKILL\.md`.

## Risks / Trade-offs

- **[Más contexto en cada ronda]** → unos 3,5 KB en Swift y 11,6 KB en Kotlin. Se mide con la
  corrida de las evals, contra la última.
- **[Una regla de la skill que el revisor convierte en hallazgo sin que rompa nada]** → la regla
  del opcional ya está en su prompt, y las evals que no inventan un bug lo vigilan en Swift. En
  Kotlin, `auditor-no-inventa` tiene que seguir en `0 altos`.
- **[Un grader de traza que casa con otra cosa]** → la ruta completa no sale hoy en ninguna traza.
  Si mañana un prompt la nombrara de pasada, el grader dejaría de distinguir: por eso las trazas
  se siguen leyendo a mano.
