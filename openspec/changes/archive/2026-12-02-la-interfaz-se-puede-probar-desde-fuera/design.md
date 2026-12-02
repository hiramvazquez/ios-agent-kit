# Design

## Context

- **`paso_externo` ya hace lo que hace falta.** `verificacion-firmada` no lo limita a red o
  credenciales: la verificación no lo ejecuta, la firma dice cuándo corrió, y un fallo no la pone
  en rojo. Para que lo marque bien, el comando tiene que salir distinto de 0 cuando falla. Con
  Maestro eso está comprobado en su código, no en su documentación: `TestCommand.kt`, en la rama
  `main` de `mobile-dev-inc/maestro` leída el 2026-12-02, devuelve `if (passed == total) 0 else 1`.
- **Sin dispositivo, Maestro no lo arranca.** Su CLI dice que los tests corren contra un emulador,
  un simulador o un dispositivo ya arrancado. En el código, sin ninguno, `call()` lanza un
  `CliError`. Con qué código sale el proceso entonces no está leído.
- **Las fuentes de las reglas nuevas**, leídas el 2026-12-02:
  - kotlinlang.org, accesibilidad de Compose Multiplatform en iOS: el `testTag` pasa a ser el
    `accessibilityIdentifier`, y así lo ve XCTest.
  - developer.android.com, «Interoperability with UiAutomator»: sin
    `Modifier.semantics { testTagsAsResourceId = true }` en un ancestro, UI Automator no encuentra
    un composable por su tag.
  - Apple, `accessibilityIdentifier(_:)`: identifica la vista, sirve para tests y el usuario no lo
    ve.
  - La documentación de Maestro dice lo mismo desde su lado: su selector `id` es el resource-id en
    Android y el `accessibilityIdentifier` en iOS, y en Compose pide `testTagsAsResourceId`.
- **SwiftAgents no tiene ninguna regla de identificadores.** Lo más cercano es «solo tests de UI si
  no se puede con unitarios», que no choca con esta.
- `scripts/verifica-reglas.sh` ya prueba la plantilla: descomenta el bloque KMP y el de REGLAS con
  sus `sed` y les pasa `bash -n`.

## Goals / Non-Goals

**Goals:**
- Que quien copie la plantilla vea dónde va un paso de Maestro y por qué ahí.
- Que el código que escribe un agente se pueda encontrar desde un flujo sin depender del texto.

**Non-Goals:**
- Que el kit sepa si un proyecto usa Maestro, o le avise si no.
- Que el comentario de la plantilla documente Maestro. Enlaza su CLI y nada más.

## Decisions

### D1. El ejemplo va junto al `paso_externo` que ya tiene la plantilla

En el bloque Swift, debajo del ejemplo de «servidor · tests», con su propio párrafo. En el KMP, una
línea `##` como la del servidor, que remite al de arriba. Así sigue comentada cuando el `sed` del
bloque KMP lo descomenta, como pide el escenario de la spec.

- **Alternativa descartada:** un bloque `#>>> MAESTRO` con su propio `sed`. Es una línea, y otro
  bloque sería otra cosa que mantener en el banco.

### D2. El `LIMITES` de la plantilla no cambia

Sigue diciendo que los tests de UI van en CI, porque es lo que pasa en un proyecto que no declara
el paso. Uno que sí lo declare sigue sin correrlos en cada firma; lo que cambia es dónde corren. El
comentario del ejemplo le pide decirlo en su `LIMITES`: con `--externos`, y la línea `externos:`
de la firma dice cuándo fue.

### D3. La regla es para todo lo que se toca, no solo en proyectos que ya tienen flujos

La regla se escribe sin condición. Añadir identificadores después obliga a pasar por todas las
pantallas. Ponerlos al escribir cuesta un modificador por elemento.

- **Alternativa descartada:** «si tu proyecto tiene tests de interfaz». La regla sale casi siempre
  como no aplicable, y el día que llegan los flujos el código ya está escrito sin identificadores.
- **Lo que no cambia:** en el revisor, el punto 8 la trata como cualquier otra regla de la skill.
  Un identificador que falta no rompe nada, así que va como opcional, salvo que un flujo del
  proyecto ya dependa de él.

### D4. Dónde va cada regla

- **`kotlin-compose`, regla común:** en «Compose», porque vale en los dos targets. El enlace va a la
  página de kotlinlang, que es la que dice lo de iOS.
- **`kotlin-compose`, `testTagsAsResourceId`:** en una sección nueva, «Marcada aparte: solo en
  Android», después de la del `ViewModel`. Esa sección se titula por el `ViewModel`, y meter ahí
  algo que no lo es la haría mentir. La regla dice que se pone en el código de Android del
  proyecto, porque ninguna fuente leída confirma que exista en `commonMain`.
- **`swift-swiftui`:** en una sección «Además de SwiftAgents», antes de «Por encima de esta skill».
  La cabecera de la skill dice que sus reglas se adaptan de SwiftAgents, y la medición del
  2026-09-05 (cero infracciones) no incluye esta regla. La sección dice las dos cosas.

### D5. La descripción del frontmatter no cambia

Se carga en cada sesión, y sirve para decidir a qué ficheros aplica la skill: eso no cambia. Lo que
la skill trae lo describen `README.md` y `docs/PIEZAS.md`.

### D6. `docs/FLUJO.md` y la parte de `verifica.sh` en `PIEZAS.md` no se tocan

Cuentan «lo que necesita red o credenciales» como ejemplo, sin limitar el paso externo a eso, y el
comportamiento de `verifica.sh` no cambia. Ampliarlos sería tocar todos los sitios que mencionan
la norma, y la norma vive en la spec.

## Risks / Trade-offs

- **[Sin dispositivo, el código de salida no está leído]** → El comentario no dice qué pasa sin
  dispositivo. Dice que hay que arrancarlo antes.
- **[Las anclas de los enlaces pueden no existir]** → Una tarea abre cada enlace con su ancla antes
  de darlo por bueno, y lo mismo con el enlace de Apple.
- **[Ruido en proyectos sin tests de interfaz]** → Un modificador por elemento interactivo. Lo
  aceptamos según D3.
- **[El código de Maestro puede cambiar]** → El contexto da la fecha de la lectura. La plantilla no
  cita el código de Maestro, solo su comando.
