# Las reglas que se pueden buscar las busca la verificación

- PRD: openspec/prd/auditoria.md
- Trozo: A de seis (A; B; C; D; E; F), el primero del orden.
- Aprobado por el owner: 2026-11-30

## Why

El `AGENTS.md` de ValetLavanderia deja tres filas de seguridad «pendiente de mecanizar»: secretos,
consola y `http://`. Sus reglas de capa solo las mira el revisor. Y el hallazgo 4 de la auditoría
—dos `catch (_: PowerSyncException)` mudos en `SesionService.kt`, más uno por cambio sin que nada lo
frenara— es una búsqueda, no un análisis. El kit no trae cómo escribir esas búsquedas en
`kit.conf`, así que cada proyecto se queda sin ellas o escribe su propio `grep`.

## What Changes

- **El ayudante `regla`.** `kit.conf` lo usa dentro de una función `reglas()`, como hoy usa `paso`
  dentro de `verificaciones()`: `regla "<nombre>" <ficheros> <expresión prohibida> [excepto
  <rutas>]`. Si `reglas()` existe, la verificación la corre como un paso más, «reglas del
  proyecto», y cada regla rota sale con su `fichero:línea`.
- **Cuatro reglas con nombre que trae el kit**, porque una expresión no basta:
  - `regla_secretos`: `sb_secret_…` y todo JWT cuya carga diga `"role": "service_role"`;
  - `regla_consola <dirs>`: `println` o `print(` en el código de producción;
  - `regla_http <dirs>`: `http://` fuera de un `xmlns`;
  - `regla_catch_mudo <dirs> <función del registro> [justificadas]`: un `catch` que no relanza
    ni llama al registro de errores.
- **`scripts/reglas.sh`** corre solo las reglas de `kit.conf`, sin build: lo usarán el auditor
  (trozo B) y quien quiera probarlas.
- **`kit.conf.ejemplo`**: el bloque KMP trae, comentadas, las cuatro reglas de capa del encargo y
  las cuatro con nombre.
  Decisión del owner (2026-11-30), tras la ronda 1 del revisor: van en un bloque propio, «REGLAS»,
  detrás del KMP, porque el `sed` del bloque KMP las activaba en cualquier repositorio Gradle.
- **`/kit-init`** las propone en un proyecto con esas capas, sin activarlas a ciegas.
- `docs/PIEZAS.md` y `docs/FLUJO.md`, donde describen `kit.conf`.

## Capabilities

### New Capabilities
- `comprobaciones-mecanicas`: qué reglas puede declarar un proyecto en `kit.conf`, cómo se
  comprueban y qué dicen cuando se rompen.

### Modified Capabilities
- `preparacion-del-proyecto`: `/kit-init` propone las comprobaciones y la plantilla las trae.

## Fuera de alcance

- Analizar el código: tipos, flujo, ciclos de vida. Eso es del auditor (trozo B).
- Las reglas propias de un proyecto concreto: el kit trae el ayudante y ejemplos, no las de
  ValetLavanderia.
- Hacer obligatorias las reglas: sin `reglas()` en `kit.conf`, la verificación es la de hoy.

## Criterios de aceptación

- [ ] Un `kit.conf` sin `reglas()` verifica igual que hoy: los casos de banco de hoy siguen en verde.
- [ ] Una `regla` rota pone en rojo el paso «reglas del proyecto» y dice `fichero:línea`; con
      `excepto`, la ruta exceptuada no cuenta. Fijado por un caso de banco.
- [ ] `regla_secretos` caza un `sb_secret_` y un JWT con `role` `service_role`, y no un JWT con
      `role` `anon`. Fijado por casos de banco.
- [ ] `regla_consola` y `regla_http` no cuentan los tests, y `regla_http` no cuenta un `xmlns`.
      Fijado por casos de banco.
- [ ] `regla_catch_mudo` caza un `catch (_: X) { }` sin relanzar ni registrar, y no cuenta uno
      que relanza, uno que llama a la función del registro ni uno de la lista de justificadas.
      Fijado por casos de banco.
- [ ] `reglas.sh` corre solo las reglas y sale con 0 o 1, sin compilar nada.
- [ ] En ValetLavanderia, las cuatro reglas de capa de la plantilla, con sus nombres de módulo,
      dan 0 hallazgos con `reglas.sh`: no hay falsos positivos. Salida anotada.
- [ ] El bloque KMP de `kit.conf.ejemplo`, descomentado, pasa `bash -n`, y el paso «variables
      pegadas» del kit sigue en verde.
- [ ] `bash scripts/verifica.sh` del kit en verde.

## Impact

- **Nuevo**: `scripts/reglas.sh`.
- **Cambia**: `scripts/verifica.sh` (el ayudante y el paso), `scripts/lib-kit.sh` si el motor se
  comparte, `scripts/verifica-salidas.sh` o un banco propio, `plantillas/kit.conf.ejemplo`,
  `commands/kit-init.md`, `docs/PIEZAS.md`, `docs/FLUJO.md`.
- **Quien usa el kit**: nada cambia hasta que declare `reglas()`.
- **Juez**: toca `scripts/`, pasa una ronda.
