# Un prompt grande no deja el turno sin acuerdo

Depende de: `las-reglas-se-comprueban-al-escribir`, archivado y commiteado. Toca el mismo fichero
(`scripts/inyecta-contexto.sh`), y la lectura de la entrada con tope que usa aquí, `lee_entrada_hook`,
la lleva ese cambio a `lib-kit.sh`. Ninguno de los otros cambios aprobados toca este script.

## Why

`inyecta-contexto.sh` le pasa a python el JSON de entrada del hook en una variable de entorno. En
macOS, por encima de `ARG_MAX` (1 MiB, entre argumentos y entorno), python no arranca: el hook sale
con 126 y ese turno se queda sin el acuerdo inyectado, sin que nadie lo vea. En `UserPromptSubmit`,
ese JSON lleva el prompt entero.

Reproducido el 2026-12-09, con el script del árbol y con el de `HEAD` (07c21a4), en un repositorio
temporal y con el JSON por stdin:

| prompt | código | salida |
|---|---|---|
| 0,9 MB | 0 | el JSON con `additionalContext` |
| 1,1 MB | 126 | nada; `python3: Argument list too long` en la salida de error |
| 2 MB | 126 | nada; el mismo error |

Esa tabla se midió con la entrada desde un fichero. Por tubería, que es como llega la de Claude Code,
la ventana del fallo es más estrecha (medido el 2026-12-10): de ~1 MiB a ~2,5 MiB. Por encima, el
tope de un segundo de la lectura corta antes del final, el hook la trata como si no hubiera
recibido nada, e inyecta el acuerdo declarando `UserPromptSubmit`.

Nunca se ha visto en una sesión real: es un hallazgo de la revisión de
`las-reglas-se-comprueban-al-escribir`, que tenía el mismo fallo en su hook y lo arregló pasando el
JSON por stdin.

## What Changes

- `scripts/inyecta-contexto.sh`: el JSON de entrada llega a python por stdin, no en
  `ENTRADA_HOOK`. El programa pasa a ir en `python3 -c`, porque hoy ocupa el stdin como heredoc. El
  digest sigue yendo en `DIGESTO`: lo compone el propio script y ronda el millar de caracteres.
- Nada más cambia en el hook: lo que inyecta, cómo decide el evento y la lectura con tope de un
  segundo siguen igual.

## Capabilities

### New Capabilities

Ninguna.

### Modified Capabilities

- `contexto-inyectado`: un requisito nuevo, «el acuerdo se inyecta con una entrada de cualquier
  tamaño». Ningún requisito de hoy cambia.

## Fuera de alcance

- Cualquier otro cambio en el hook: qué inyecta, cuándo, o cómo lee su entrada.
- Otro script que pase datos grandes por el entorno. Se buscaron con
  `grep -n '="\$ENTRADA"' scripts/*.sh`: tras `las-reglas-se-comprueban-al-escribir`, solo queda
  este.
- Medirlo en una sesión real con un prompt de más de 1 MiB. Ver «Decisiones del owner», 2.

## Criterios de aceptación

- [ ] Con un JSON de `UserPromptSubmit` de más de 1 MiB por stdin, `inyecta-contexto.sh` sale con 0
      y emite el JSON con `hookEventName` `UserPromptSubmit` y su `additionalContext`. Antes del
      arreglo, la misma entrada sale con 126 y sin salida. Las dos medidas, anotadas en `tasks.md`.
- [ ] Con un JSON de `SessionStart` de más de 1 MiB, emite `SessionStart`.

      Decisión del owner (2026-12-10): con una entrada que quepa en lo que se lee en el segundo,
      unos 2,5 MiB por tubería. Por encima declara `UserPromptSubmit` (ver el requisito).
- [ ] Con un JSON de 6 MiB por tubería, que no cabe en el segundo, sale con 0 y emite
      `UserPromptSubmit` con su `additionalContext`.
- [ ] `bash scripts/verifica-contexto.sh` en verde, sin casos nuevos.
- [ ] `bash scripts/verifica.sh` del kit en verde.

## Cómo se prueba en el kit

- **Sin caso de banco nuevo.** La regla del repositorio es que un caso nace de un fallo que llegó a
  un proyecto real, y este no ha llegado. Se reproduce a mano, antes y después, con las entradas de
  la tabla de arriba, y queda anotado en `tasks.md`.
- **El banco de hoy, `scripts/verifica-contexto.sh`,** cubre lo que no debe cambiar: el evento que
  se declara, el digest y el caso «no se cuelga», que es la lectura con tope.
- **Sin eval**: el hook no tiene juicio.

## Decisiones del owner

Decisión del owner (2026-12-10): sí a las dos propuestas de abajo, tal como están escritas. Se
aplica después de archivar y commitear `las-reglas-se-comprueban-al-escribir`.

Decisión del owner (2026-12-10), sobre el texto del requisito: corregirlo a lo que da el arreglo, en
vez de rediseñar la lectura —la recomendación (a), contestada con «adelante, continúa»—. La
revisión de `las-reglas-se-comprueban-al-escribir` midió que la lectura de la entrada no pasa de
unos 2,5 MiB en su segundo. El acuerdo se inyecta con cualquier tamaño; el evento se declara
mientras la entrada quepa en ese segundo, y por encima se declara `UserPromptSubmit`, como ya manda
`contexto-inyectado` sin señal del evento.

1. **¿Merece un cambio un fallo que nunca se ha visto?** Propuesta: sí. Son unas pocas líneas, el
   arreglo ya está probado en `reglas.sh --al-escribir`, y cuando pasa no avisa a nadie: el turno
   sale sin acuerdo y en silencio.
2. **¿Medirlo en una sesión real?** No se sabe si Claude Code entrega al hook un prompt de más de
   1 MiB: puede que lo corte antes, o que no quepa en el contexto del modelo. Medirlo cuesta unos
   300 000 tokens de entrada por intento. Propuesta: no medirlo, y escribir en `docs/PIEZAS.md`,
   en la sección del hook, que el arreglo se probó con el script y no en una sesión.

## Impact

- `scripts/inyecta-contexto.sh`: la llamada final a python.
- `docs/PIEZAS.md`: una línea en la sección de `inyecta-contexto.sh`, si el owner acepta la
  propuesta 2.
- `openspec/specs/contexto-inyectado/spec.md`: un requisito nuevo al archivar.

- Aprobado por el owner: 2026-12-10
