## Context

Ver `proposal.md`, «Why». `doc-paquetes.sh` busca `checkouts` de SwiftPM en el repositorio y en su
`DerivedData`, y si no encuentra ninguno da el mensaje de «sin paquetes resueltos». El hook de
contexto hace su propia búsqueda de `AGENTS.md` dentro de `checkouts`, y solo añade la línea si
encuentra alguno.

## Goals / Non-Goals

**Goals:** que el mensaje vacío diga la verdad en un repositorio Gradle.

**Non-Goals:** encontrar documentación de dependencias de Gradle.

## Decisions

### 1. Qué es «Gradle sin paquetes Swift»

- **Elegido:** hay `gradlew`, `settings.gradle` o `settings.gradle.kts` en la raíz y, fuera de lo
  generado (`.build/`, `build/`, `checkouts`…) y a cualquier profundidad, no hay ningún
  `Package.swift`, ningún `Package.resolved` (donde Xcode apunta lo que resolvió), ningún
  `project.pbxproj` que declare paquetes de SwiftPM (`XCRemoteSwiftPackageReference`,
  `XCLocalSwiftPackageReference`) y ningún `project.yml` de XcodeGen con `packages:`, aunque aún
  no los haya resuelto. El de XcodeGen, porque con el `.xcodeproj` fuera de git es lo único que hay
  en un clon recién hecho.
- Solo decide **qué mensaje** se da cuando no hay `checkouts`. Si los hay, se listan como hoy,
  sea o no un repositorio Gradle.
- **Descartado:** mirar solo `gradlew`. Un KMP con un `iosApp/` que use SwiftPM recibiría el
  límite de Gradle, cuando lo que le falta es resolver sus paquetes.

### 2. El mensaje

Dice tres cosas: que es un repositorio Gradle sin paquetes Swift; que sus dependencias son
binarios en la caché de Gradle y no traen `AGENTS.md`; y que si una dependencia propia tiene reglas
para agentes, el sitio para citarlas es `openspec/config.yaml`. Sale con 0: no es un fallo, es lo
que hay.

### 3. El contexto de cada turno no se toca

Ya calla, porque no encuentra nada. Se comprueba con la salida del hook en un repositorio de
juguete, sin caso de banco: no hay fallo que fijar.

## Risks / Trade-offs

- **[Un paquete Swift que no se ve]** → Recibe el mensaje de Gradle, que ahí es falso. Por eso no
  hay tope de profundidad y se leen el `project.pbxproj` y el `project.yml`. Lo que queda fuera es
  lo que solo declara otro fichero —un `.xcworkspace`, un `Project.swift` de Tuist, un spec de
  XcodeGen con otro nombre o incluido—, y está declarado en la cabecera de `gradle_sin_swift`.
- **[Recorrer el repositorio entero]** → Se salta lo generado, que es donde están los ficheros.
