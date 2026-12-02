# La interfaz se puede probar desde fuera

- Aprobado por el owner: 2026-12-02

## Why

Un proyecto con el kit puede querer pruebas de interfaz que corran fuera del código, con Maestro
por ejemplo, que en una app KMP usa el mismo flujo para Android y para iOS. Hoy le faltan dos
cosas, y ninguna es Maestro en sí:

1. **La plantilla no enseña dónde va un paso así.** `paso_externo` ya sirve para esto. Pero
   `kit.conf.ejemplo` solo lo presenta para lo que necesita red o credenciales, y su `LIMITES`
   manda los tests de UI al CI.
2. **Lo que escribe el agente no lo encuentra un flujo.** Las dos skills de lenguaje no piden un
   identificador en lo que se toca. Sin él, un flujo tiene que buscar por el texto visible, que
   cambia con cada traducción o cada ajuste de redacción. Y en Android hay un caso que no se ve:
   ValetLavanderia usa `Modifier.testTag` en 28 sitios y `testTagsAsResourceId` en ninguno, así
   que para una herramienta de fuera de Compose esos 28 identificadores no existen (medido el
   2026-12-02).

## What Changes

- **`plantillas/kit.conf.ejemplo`** gana un ejemplo comentado de `paso_externo` con Maestro, en el
  bloque Swift y en el KMP. El comentario explica:
  - por qué es externo y no `paso`: necesita un emulador o un simulador arrancado, tarda minutos y
    puede fallar por el dispositivo y no por el código;
  - que arrancar el dispositivo y fijar la versión de Maestro son cosa del proyecto.
- **`skills/kotlin-compose/SKILL.md`** gana dos reglas, cada una con el enlace a su guía oficial:
  - en «Compose», lo que un test toca lleva `Modifier.testTag`, y en iOS Compose Multiplatform lo
    da como su `accessibilityIdentifier`;
  - marcada aparte, por ser solo de Android, `testTagsAsResourceId = true` en un ancestro, para que
    lo vean las herramientas que leen la jerarquía desde fuera de Compose.
- **`skills/swift-swiftui/SKILL.md`** gana una regla: lo que un test toca lleva
  `accessibilityIdentifier(_:)`. Va en una sección propia, con el enlace a Apple, porque no sale de
  SwiftAgents, y SwiftAgents no tiene ninguna parecida.
- **`README.md` y `docs/PIEZAS.md`**, donde describen las dos skills.

## Capabilities

### New Capabilities

### Modified Capabilities
- `skills-de-lenguaje`: las dos skills piden un identificador estable en lo que toca un test de
  interfaz, con su fuente citada.
- `preparacion-del-proyecto`: la plantilla de `kit.conf` enseña un paso externo de interfaz.

## Fuera de alcance

- Instalar Maestro, fijar su versión o traerlo con el kit.
- Los flujos (`.maestro/*.yaml`): describen las pantallas de cada app.
- Arrancar el emulador o el simulador, en local o en el CI.
- Cualquier cambio en `verifica.sh` o en cómo se ejecuta un `paso_externo`.
- Que el revisor o el auditor traten como hallazgo un identificador que falta. Ya aplican el punto
  que tienen: una regla de la skill incumplida que no rompe nada va como opcional.
- Poner identificadores en el código que ya existe, en AppStarter o en ValetLavanderia. Las reglas
  son para el código que se escriba desde ahora.

## Criterios de aceptación

- [ ] `kit.conf.ejemplo` trae, comentado, `paso_externo` con `maestro test .maestro/` en el bloque
      Swift y en el KMP, y dice por qué es externo y qué pone el proyecto.
- [ ] El bloque KMP y el de REGLAS, descomentados, siguen pasando su caso de
      `scripts/verifica-reglas.sh`.
- [ ] `kotlin-compose` trae la regla de `testTag` en «Compose» y la de `testTagsAsResourceId`
      marcada aparte como de Android. Cada una enlaza una sección que dice lo que la regla resume.
- [ ] `swift-swiftui` trae la regla de `accessibilityIdentifier(_:)` en una sección que dice que no
      sale de SwiftAgents, con el enlace a Apple.
- [ ] `README.md` y `docs/PIEZAS.md` describen las dos skills con su contenido nuevo.
- [ ] `claude plugin validate --strict .` y `scripts/autocomprueba.sh` en verde.

## Impact

- `plantillas/kit.conf.ejemplo`, `skills/kotlin-compose/SKILL.md`, `skills/swift-swiftui/SKILL.md`,
  `README.md`, `docs/PIEZAS.md`.
- Nada de `scripts/`, `agents/`, `commands/` ni `hooks/`. Según el contexto de este repo, el cambio
  es solo de prosa, así que no lleva ronda de juez. El revisor da una ronda.
- Los proyectos ya preparados no cambian: la plantilla solo la copia `/kit-init`. Las skills se
  aplican al código que se escriba a partir de la versión que las traiga.
