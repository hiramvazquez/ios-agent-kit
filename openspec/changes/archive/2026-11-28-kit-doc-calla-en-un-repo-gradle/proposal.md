# `/kit-doc` explica el límite en un repositorio Gradle, en vez de pedir `swift package resolve`

- PRD: openspec/prd/kmp-gradle.md
- Trozo: C de cuatro (A; B+D+E; C; F+G), el tercero del orden acordado.
- Aprobado por el owner: 2026-11-28

## Why

En un repositorio Gradle sin paquetes Swift, `/kit-doc` responde «Sin paquetes resueltos
todavía… corre el build del proyecto (o `swift package resolve` en el paquete que las declara)»
(`scripts/doc-paquetes.sh:52`). Es un consejo que no aplica: las dependencias de Gradle son
binarios en `~/.gradle`, no traen `AGENTS.md`, y ningún build va a hacer aparecer nada ahí.

## What Changes

- **`doc-paquetes.sh`:** en un repositorio Gradle sin paquetes Swift, explica ese límite y sale con
  0, sin mencionar SwiftPM. Con paquetes Swift (un `iosApp/` con SPM, por ejemplo) hace lo de hoy.
- **`commands/kit-doc.md`:** dice lo mismo al owner, junto a lo que ya explica de SwiftPM.
- **El contexto de cada turno ya calla** en un repositorio así: no encuentra `AGENTS.md` en ningún
  `checkouts` y no añade la línea. Se comprueba, no se cambia.
- La documentación de `doc-paquetes.sh` en `docs/PIEZAS.md`, en este mismo cambio.

## Capabilities

### New Capabilities

### Modified Capabilities
- `doc-de-paquetes`: un repositorio Gradle sin paquetes Swift recibe el límite, no el mensaje de
  SwiftPM.

## Fuera de alcance

- Buscar documentación dentro de los jars de `~/.gradle`, o en los `sources.jar`.
- Encontrar el `DerivedData` de un `iosApp.xcodeproj` que no se llama como el repositorio: es la
  heurística declarada de `derivados_propios`, y falla hacia el lado seguro.
- Toolchain, `/kit-init`, detector y skill: son los otros trozos.

## Criterios de aceptación

- [ ] En un repositorio con `settings.gradle.kts` y sin `Package.swift`, `doc-paquetes.sh` explica
      el límite, no menciona `swift package resolve` y sale con 0. Fijado por un caso de banco.
- [ ] En un repositorio Gradle con un paquete Swift resuelto en `.build/checkouts/`, la salida lo
      nombra como hoy. Fijado por un caso de banco.
- [ ] Un repositorio sin Gradle y sin nada resuelto sigue recibiendo el mensaje de hoy: el caso de
      banco que ya existe sigue en verde.
- [ ] El hook de contexto, en un repositorio Gradle sin paquetes Swift, no añade la línea de
      dependencias y termina con 0: salida del hook en un repositorio de juguete.
- [ ] `/kit-verifica` del kit en verde.

## Impact

- **Cambia**: `scripts/doc-paquetes.sh`, `scripts/verifica-doc-paquetes.sh` (casos nuevos),
  `commands/kit-doc.md`, `docs/PIEZAS.md`.
- **Quien usa el kit**: en un proyecto Swift, nada. En uno Gradle sin Swift, un mensaje que aplica.
  Saldría como versión MINOR, con el resto de la serie.
- **Riesgo**: bajo. Solo cambia qué mensaje se da cuando no hay nada que listar.
