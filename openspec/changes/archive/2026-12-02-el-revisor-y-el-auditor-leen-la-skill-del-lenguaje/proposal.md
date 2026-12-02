# El revisor y el auditor leen la skill del lenguaje que miran

- Aprobado por el owner: 2026-12-02

## Why

En una app KMP, la skill `kotlin-compose` dice dónde va cada cosa: una interfaz en `commonMain`
inyectada antes que `expect`/`actual`, el `actual` común a iOS en `iosMain`, y los recursos en
`composeResources/`. Pero solo la lee el agente que escribe el código. El revisor y el auditor no
la cargan: sus herramientas son `Read, Grep, Glob, Bash` y su prompt no la nombra. Así que lo que
la skill dice de colocación no lo comprueba nadie después de escribirlo, y con `swift-swiftui`
pasa lo mismo.

## What Changes

- **`agents/reviewer.md`**: si la rodaja trae `.kt` o `.swift`, el revisor lee antes la skill de
  ese lenguaje, solo la que toca. Una regla suya incumplida es hallazgo si rompe algo, por
  ejemplo:
  - lo que las dos plataformas necesitan, copiado en cada una en vez de en `commonMain` o en un
    source set intermedio;
  - una cancelación que se traga.

  Si no rompe nada, va como opcional, en una línea. Donde la skill y las reglas del proyecto
  discrepen, ganan las del proyecto.
- **`agents/auditor.md`**: la skill de cada lenguaje del repositorio entra en su lista de reglas,
  por debajo de las del proyecto. Las de nombres y forma no son hallazgos.
- **Las evals que ya hay lo comprueban.** Cada caso gana un grader sobre la traza:
  - las dos del revisor en Swift comprueban que lee `swift-swiftui` y no `kotlin-compose`;
  - la de la oferta y las dos del auditor, en Kotlin, comprueban que lee `kotlin-compose`.
- `docs/PIEZAS.md`, donde describe al revisor, al auditor y lo que cuestan sus evals.

## Capabilities

### New Capabilities

### Modified Capabilities
- `revision-del-codigo`: el revisor lee la skill del lenguaje de la rodaja.
- `auditoria-del-repositorio`: las reglas de la skill del lenguaje entran en la lista del auditor.

## Fuera de alcance

- Una clase nueva del auditor, «¿está cada cosa en el source set que le toca?».
- Las reglas de colocación de cada proyecto: van en su `AGENTS.md`, y el auditor ya las comprueba
  como cualquier regla escrita.
- El juez: sigue comparando solo con el acuerdo.
- Cambiar el contenido de `kotlin-compose` o de `swift-swiftui`.
- Una eval nueva con un fallo de colocación sembrado. No ha llegado ninguno de un proyecto real,
  y la A/B de D enseñó que un caso evidente no distingue un prompt de otro.

## Criterios de aceptación

- [ ] `agents/reviewer.md` dice cuándo y cómo leer la skill —por la extensión de los ficheros de
      la rodaja, con su ruta bajo `${CLAUDE_PLUGIN_ROOT}`— y cuándo una regla suya es hallazgo y
      cuándo opcional.
- [ ] `agents/auditor.md` mete la skill de cada lenguaje del repositorio en «Las reglas, como
      lista», por debajo de las del proyecto, y dice que las de nombres y forma no son hallazgos.
- [ ] Una corrida de `--case 'revisor-*'` con los graders nuevos, anotada:
      - los tres casos, en verde;
      - en las dos de Swift, la traza lee `swift-swiftui/SKILL.md` y no `kotlin-compose/SKILL.md`;
      - en la de la oferta, lee `kotlin-compose/SKILL.md`;
      - y su coste, contra los 1,02 USD de la corrida del 2026-11-30.
- [ ] Una corrida de `--case 'auditor-*'`, anotada:
      - los dos casos, en verde, con la lectura de `kotlin-compose/SKILL.md` en la traza;
      - y su coste, contra los 0,81–0,88 USD por caso del 2026-11-30.
- [ ] `claude plugin validate --strict .`, `scripts/autocomprueba.sh` y `bash scripts/verifica.sh`,
      en verde.

## Impact

- **Cambia**: `agents/reviewer.md`, `agents/auditor.md`, los graders de las cinco evals de
  `evals/`, `docs/PIEZAS.md`.
- **Quien usa el kit**: cada ronda del revisor lee además la skill del lenguaje de su rodaja, y
  cada auditoría la de cada lenguaje del repositorio: unos 3,5 KB en Swift y 11,6 KB en Kotlin.
  En una app KMP con `iosApp` en Swift, las dos.
- **Juez**: no toca `scripts/`, así que no pasa ronda. Las evals son su evidencia.
