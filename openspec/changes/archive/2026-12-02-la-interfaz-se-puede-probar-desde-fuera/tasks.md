# Tasks

## 1. La plantilla

- [x] 1.1 `plantillas/kit.conf.ejemplo`, bloque Swift: debajo del ejemplo de «servidor · tests», un
      párrafo y la línea comentada `# paso_externo "interfaz · maestro" maestro test .maestro/`
      (diseño D1). El párrafo dice:
      - por qué es externo y no `paso`;
      - que el dispositivo se arranca antes y que Maestro y su versión los pone el proyecto, con el
        enlace a su CLI;
      - que `LIMITES` diga dónde corren los tests de UI (diseño D2).

      Verificación: `grep -n 'maestro test' plantillas/kit.conf.ejemplo` da la línea, comentada.

      Tras la ronda 1, por decisión del owner (al final de esta lista), la línea es
      `# paso_externo "interfaz · maestro" bash -c './scripts/instala-app.sh && maestro test .maestro/'`,
      y el párrafo pide compilar e instalar la app desde el árbol en ese mismo comando, en vez de
      tenerla instalada antes. Lo mismo en la línea `##` de la 1.2.
- [x] 1.2 Bloque KMP: una línea `##` con el mismo paso, que remite al párrafo de arriba, como la del
      servidor. Verificación:
      - `bash scripts/verifica-reglas.sh` en verde, con su caso de «la plantilla»;
      - con el `sed` del bloque KMP aplicado, `grep -n '^[^#]*maestro'` no da nada: el paso sigue
        comentado.

## 2. Las skills

- [x] 2.1 Abrir los tres enlaces con su ancla y comprobar que la sección dice lo que resumirá la
      regla (diseño, Riesgos). Son la página de accesibilidad en iOS de kotlinlang, «Interoperability
      with UiAutomator» de developer.android.com y `accessibilityIdentifier(_:)` de Apple.
      Verificación: el ancla de cada uno existe en la página, anotado aquí con la fecha.

      Leídos el 2026-12-02 con `curl`:
      - kotlinlang, `compose-ios-accessibility.html#test-accessibility-with-xctest-framework`: la
        sección dice que `testTag` se corresponde con `accessibilityIdentifier` y que así lo ve
        XCTest.
      - developer.android.com, `compose/testing/interoperability#uiautomator-interop`: sin
        `testTagsAsResourceId` en el subárbol, UiAutomator solo encuentra un composable por su
        texto o su descripción, no por su `Modifier.testTag`.
      - Apple, `swiftui/view/accessibilityidentifier(_:)`: la página, sin ancla. Su resumen dice que
        identifica la vista y su «Discussion», que sirve para tests y el usuario no lo ve.
- [x] 2.2 `skills/kotlin-compose/SKILL.md`:
      - en «Compose», la regla de `Modifier.testTag` con el enlace de kotlinlang;
      - después de la sección del `ViewModel`, una nueva «Marcada aparte: solo en Android», con
        `testTagsAsResourceId` en un ancestro, puesto en el código de Android del proyecto, y el
        enlace de developer.android.com (diseño D4).

      Verificación: `grep -n testTagsAsResourceId skills/kotlin-compose/SKILL.md` solo da líneas
      de esa sección.
- [x] 2.3 `skills/swift-swiftui/SKILL.md`: una sección «Además de SwiftAgents», antes de «Por encima
      de esta skill», con la regla de `accessibilityIdentifier(_:)` y el enlace de Apple (diseño
      D4). La sección dice que la regla no sale de SwiftAgents y que no entra en la medición del
      2026-09-05. Verificación: la frontmatter de las dos skills, sin cambios en `git diff`
      (diseño D5).
- [x] 2.4 `README.md`, en la tabla de piezas, y `docs/PIEZAS.md`, en las secciones de las dos skills:
      lo nuevo de cada una. Verificación: las dos describen la regla del identificador, y la de
      `kotlin-compose` dice «lo que depende de Android va aparte», no solo el `ViewModel`.

## 3. Cierre

- [x] 3.1 `claude plugin validate --strict .` y `bash scripts/autocomprueba.sh`. Verificación:
      los dos en verde, con su última línea anotada aquí.

      El 2026-12-02, los dos salen con 0:
      - `claude plugin validate --strict .` → `✔ Validation passed`
      - `bash scripts/autocomprueba.sh` → `✅ kit sano — se puede publicar.`

## Workflow follow-up

- `/kit-revisa`, con una ronda. El cambio solo toca prosa, así que no pasa por el juez.
- Cerrar con `rodaja.sh --cierra`, archivar sincronizando las specs y commitear por la puerta.
- Sacar versión y empujar, solo si el owner lo pide.

- En curso: 2026-12-02

- Presupuesto del revisor: 1 ronda
- Ronda 1 del revisor: AMBER · acuerdo 2413ceb9
- Presupuesto del revisor: 2 rondas · decisión del owner, 2026-12-02, tras el AMBER de la ronda 1 con el presupuesto agotado: arreglar los dos hallazgos —el ejemplo de Maestro instala la app desde el árbol en el mismo comando; los tamaños de las skills en `docs/PIEZAS.md`— y el opcional de D3 —la regla vale aunque el proyecto aún no tenga tests de interfaz—, y pasar una segunda ronda
- Ronda 2 del revisor: GREEN · acuerdo 2413ceb9
