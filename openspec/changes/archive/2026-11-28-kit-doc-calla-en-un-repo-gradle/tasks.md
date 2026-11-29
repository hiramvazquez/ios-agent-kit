## 1. El mensaje

- [x] 1.1 `scripts/doc-paquetes.sh`: «Gradle sin paquetes Swift» según el diseño (§1), con su
      mensaje (§2) y salida 0; con paquetes Swift, lo de hoy. Su cabecera declara qué cuenta como
      paquete Swift. Verificación: `bash -n`, shellcheck, y la 1.2.
      *(2026-11-28: `gradle_sin_swift`, con el mensaje y salida 0. La cabecera remite a la función,
      que declara su límite: un `Package.swift` a más de 6 niveles no se ve. `bash -n` y
      shellcheck, limpios.)*
      *(2026-11-28, tras la ronda 1 del revisor, AMBER: el límite estaba escrito al revés. Un paquete
      Swift que no se veía recibía el mensaje de Gradle, no el de SwiftPM. Por decisión del owner se
      arregla en el código: se lee el `project.pbxproj` (`XC(Remote|Local)SwiftPackageReference`) y
      no hay tope de profundidad. El límite que queda, declarado: lo que solo declara un `project.yml`
      de XcodeGen sin generar, un `.xcworkspace` o un `Project.swift` de Tuist. En un árbol de
      180.021 ficheros, 0,5 s. Las tres repros del revisor dan ya el mensaje de SwiftPM.)*
      *(2026-11-28, tras la ronda 2 del revisor, GREEN: por decisión del owner, también el
      `project.yml` de XcodeGen con `packages:`, que con el `.xcodeproj` fuera de git es lo único
      que hay en un clon recién hecho. El límite que queda: un `.xcworkspace`, un `Project.swift`
      de Tuist, o un spec de XcodeGen con otro nombre o incluido desde `project.yml`.)*
- [x] 1.2 `scripts/verifica-doc-paquetes.sh`: Gradle sin `Package.swift` (el límite, sin `swift
      package resolve`, salida 0) y Gradle con un paquete resuelto en `.build/checkouts/` (lo
      nombra). Verificación: banco en verde, también con `/bin/bash` 3.2, con los casos de antes
      intactos.
      *(2026-11-28: `✅ doc-paquetes.sh cumple los 11 casos.`, también con `/bin/bash` 3.2: los 7 de
      antes y 4 nuevos —Gradle solo, con un paquete resuelto, con un `Package.swift` sin resolver, y
      con un `Package.resolved` de Xcode—. Contra la versión anterior falla 1, el de Gradle solo:
      los otros tres comprueban que no cambia lo de siempre.)*
      *(2026-11-28, tras la ronda 1: 14 casos, también con `/bin/bash` 3.2. Tres nuevos: el
      `Package.resolved` de Xcode a 7 niveles, como en un monorepo; un `project.pbxproj` que declara
      paquetes sin resolver; y el de la plantilla KMP, que no declara ninguno. Contra la versión de la
      ronda 1 fallan los dos primeros; contra un mutante que toma cualquier `project.pbxproj` por
      paquete Swift, el tercero.)*
      *(2026-11-28, tras la ronda 2: 16 casos, también con `/bin/bash` 3.2. Dos nuevos: un
      `project.yml` de XcodeGen con `packages:` sin generar, y uno sin `packages:`. Contra la versión
      de la ronda 2 falla el primero; contra un mutante que toma cualquier `project.yml` por paquete
      Swift, el segundo.)*
      *(2026-11-28, tras la ronda 1 del juez, DEVUELTO: todos los repositorios Gradle del banco
      llevaban `gradlew`, así que el caso de Gradle solo no fijaba el `settings.gradle.kts` que nombra
      el criterio 1. Ahora ese repositorio no lleva `gradlew`. Con el código de hoy, 16 casos en verde,
      también con `/bin/bash` 3.2; contra un mutante que solo reconoce `gradlew`, falla ese caso:
      «❌ Gradle sin paquetes Swift: explica el límite, sin mencionar swift package resolve, y sale
      con 0». Solo cambia el banco, por decisión del owner, sin otra ronda del revisor ni del juez.)*
- [x] 1.3 El hook de contexto en un repositorio Gradle de juguete, sin paquetes Swift.
      Verificación: no añade la línea de dependencias y termina con 0; la salida se anota aquí.
      *(2026-11-28: en un repositorio de juguete con `settings.gradle.kts`, `gradlew` y `kit.conf`,
      el hook sale con 0, sin nada en stderr y sin línea de dependencias. El control, el mismo
      repositorio con `iosApp/.build/checkouts/MiPaquete/AGENTS.md`, sí la añade: «Estos paquetes
      traen sus PROPIAS reglas…: MiPaquete».)*

## 2. Documentación

- [x] 2.1 `commands/kit-doc.md` y la sección de `doc-paquetes.sh` en `docs/PIEZAS.md`: el límite en
      un repositorio Gradle.
      *(2026-11-28: hecho. `scripts/autocomprueba.sh`: «✅ kit sano».)*
      *(2026-11-28, tras la ronda 1: `PIEZAS.md` remite a `gradle_sin_swift` en vez de repetir el
      límite, que estaba al revés; `kit-doc.md` deja de prometer que los paquetes Swift de `iosApp/`
      se listan, porque los que deja Xcode en un `DerivedData` llamado `iosApp-<hash>` no se ven.)*

## 3. Cierre

- [x] 3.1 `/kit-verifica` del kit en verde.
      *(2026-11-28: con el `scripts/verifica.sh` de esta versión, `verificado:
      2026-11-28T21:35:11Z`, verde. La duplicación de bash, a mano: las 9 líneas de antes.)*
- [x] 3.2 `/kit-revisa`, con el presupuesto declarado antes de la primera ronda.
      *(2026-11-28: tres rondas, presupuesto subido por el owner tras la 1 y tras la 2. AMBER: el
      límite, escrito al revés; arreglado en el código. GREEN, y el owner pide además el
      `project.yml` de XcodeGen. GREEN, con tres opcionales que no bloquean: formas raras de escribir
      `packages:` —JSON, entre comillas, sangrado— que no se ven; un error de `grep` que se cuela si
      `project.yml` o `project.pbxproj` no se pueden leer, como ya pasaba; y ningún caso fija el `^`
      de `^packages:`.)*
- [x] 3.3 `/kit-acepta`, una ronda, ceñida a los criterios con evidencia de banco o de comando
      (regla del repositorio: el cambio toca `scripts/`).
      *(2026-11-28: DEVUELTO. El código cumple los cinco criterios, ejecutados por el juez; el banco
      no fijaba el `settings.gradle.kts` del criterio 1. Arreglado en el banco, ver la 1.2. El owner
      decide archivar sin segunda ronda.)*

## Workflow follow-up

- Paso `aplica` de `/kit-ciclo`: antes de tocar nada, la línea `- En curso: AAAA-MM-DD`.
- Archivar y commit por la puerta, con la entrada de la bitácora. El push y la versión los decide
  el owner.
- En curso: 2026-11-28
- Presupuesto del revisor: 1 ronda
- Ronda 1 del revisor: AMBER · acuerdo 51021650
- Presupuesto del revisor: 2 rondas
- Ronda 2 del revisor: GREEN · acuerdo 3aaa42d2
- Presupuesto del revisor: 3 rondas
- Ronda 3 del revisor: GREEN · acuerdo fefa944e
- Ronda 1 del juez: DEVUELTO · comportamiento: sí
