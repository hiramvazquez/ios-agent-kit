# Lo que queda sin revisar al cerrar un cambio se declara, y el siguiente no lo arrastra

- Aprobado por el owner: 2026-11-28, con «declarar» (no una ronda de cierre obligatoria)

## Why

El 2026-11-28 se archivaron cuatro cambios con líneas que nadie había revisado. En los cuatro se
supo por casualidad: la rodaja del cambio siguiente las arrastró.

| cambio archivado | lo que quedó sin revisar | dónde apareció |
|---|---|---|
| `el-kit-resuelve-prds-en-ciclo` | 49 líneas, `867e1f9..446f0a1`, revisadas después aparte (AMBER) | en la rodaja de A, y su marca pasó por encima |
| `el-detector-de-duplicados-lee-kotlin` (A) | unas 15 líneas de `177b12e`, escritas tras su ronda 3 GREEN y tras el juez | en la de C |
| `kit-doc-calla-en-un-repo-gradle` (C) | una línea de banco, escrita tras el DEVUELTO del juez | en la de F |
| `skill-kotlin-compose-y-el-kit-dice-kmp` (F) | unas 20 líneas de la skill, escritas tras su AMBER | en la de B |

Ninguna de las cuatro rompió la regla. Eran arreglos de prosa o de pruebas, o un archivo sin otra
ronda por decisión del owner, y para eso la regla no pide otra pasada. Lo que falla está en dos
sitios:

1. **El acuerdo archivado no dice que algo quedó sin ver.** Lo sabe quien arregló, y nadie más.
2. **La rodaja del cambio siguiente empieza en la marca vieja.** Pasa cuando su propuesta no está
   commiteada, que en `/kit-ciclo` es siempre. Sin propuesta commiteada, `rodaja.sh` no conoce el
   principio del cambio. Por eso el revisor siguiente recibe líneas de otro cambio sin su
   acuerdo, y su marca les pasa por encima.

## What Changes

- **`rodaja.sh --cierra <cambio>`**, para usarlo al cerrar un cambio, antes de archivarlo.
  - Cuenta lo que ha cambiado fuera de `openspec/` desde la última marca.
  - Sin nada, lo dice y no escribe nada.
  - Con algo, escribe en el acuerdo `- Sin revisar al cerrar: N líneas · <ficheros>` y pone la
    marca en ese punto.
  - No decide si faltaba otra pasada. Eso sigue siendo la regla de hoy: un arreglo que cambia lo
    que hace el código se revisa antes de archivar.
- **La rodaja normal no cruza un archivado.** Hay cambio en curso y desde la última marca se
  archivó otro: la rodaja empieza en ese archivado y avisa así: «N líneas de `<cambio>`,
  archivado después de la última revisión, quedaron sin revisar: `<ficheros>`». Así no las
  recibe el revisor siguiente, ni se pierden en silencio si nadie corrió `--cierra`.
- **`huella_acuerdo`** no cuenta la línea nueva, igual que hoy no cuenta las de ronda. Sin lista
  de tareas, va al final de `proposal.md`, y movería la huella.
- **La norma**, en un solo sitio: `docs/FLUJO.md`, en el paso de archivar.
  - El paso 6 de `commands/kit-ciclo.md` y `commands/kit-revisa.md` remiten a ella.
  - La sección de `rodaja.sh` en `docs/PIEZAS.md` describe el modo nuevo.

## Capabilities

### New Capabilities

### Modified Capabilities
- `coste-del-juicio`: tres requisitos.
  - La marca puede moverse sin revisión, con `--cierra`, solo dejando escrito qué quedó sin ver.
  - Al archivar hay ya un script que dice lo que quedó sin revisar, aunque no decide si hacía
    falta otra pasada.
  - La rodaja de un cambio no empieza antes del último archivado posterior a la marca.

## Fuera de alcance

- Decidir si lo que quedó sin revisar necesitaba otra pasada. Sigue siendo de quien arregló, con
  el disparador de hoy.
- Un hook en el archivado. `hooks/hooks.json` exige el fallo que lo motiva, y este se arregla sin
  hook.
- Una marca por cambio, en vez de una por repositorio.
- Que `/kit-estado` cuente las líneas sin revisar.
- Que `/kit-ciclo` commitee la propuesta al proponerla. Así se conocería el principio del cambio,
  pero lo arrastrado dejaría de verse sin quedar escrito en ningún sitio.
- La rodaja sin ningún cambio en curso, que sigue yendo desde la marca.

## Criterios de aceptación

- [ ] `--cierra` sin nada fuera de `openspec/` desde la marca lo dice, no escribe en el acuerdo y
      sale con 0. Fijado por un caso de banco.
- [ ] `--cierra` con líneas desde la marca escribe `- Sin revisar al cerrar: N líneas · <ficheros>`
      en `tasks.md`, o en `proposal.md` si no hay lista. Pone la marca, y la rodaja siguiente sale
      vacía. Fijado por un caso de banco.
- [ ] Lo cambiado en `openspec/` no cuenta para `--cierra`. Fijado por un caso de banco.
- [ ] La línea de `--cierra` no es una ronda: `/kit-estado` da las mismas rondas antes y después,
      y la huella del acuerdo no se mueve. Fijado por un caso de banco.
- [ ] Una rodaja con cambio en curso, sin propuesta commiteada y con otro cambio archivado después
      de la marca cumple tres cosas. Fijado por un caso de banco.
      - No trae las líneas del archivado.
      - Dice cuántas quedaron sin revisar, de qué cambio y en qué ficheros.
      - Trae entero lo del cambio en curso.
- [ ] Un archivado cerrado con `--cierra` no genera aviso en la rodaja siguiente. Fijado por un
      caso de banco.
- [ ] Los casos de banco de hoy siguen en verde. Contra la versión anterior fallan los de este
      cambio, y solo esos.
- [ ] `docs/FLUJO.md` lleva la norma en el paso de archivar. `kit-ciclo.md` y `kit-revisa.md`
      remiten a ella y no la repiten: `grep`.
- [ ] `bash scripts/verifica.sh` del kit en verde.

## Impact

- **Cambia**:
  - `scripts/rodaja.sh`: el modo `--cierra` y el suelo en el último archivado.
  - `scripts/lib-kit.sh`: la expresión de la línea nueva, y `huella_acuerdo`.
  - `scripts/verifica-rodaja.sh`: casos nuevos.
  - `docs/FLUJO.md`, `docs/PIEZAS.md`, `commands/kit-ciclo.md` y `commands/kit-revisa.md`.
- **Quien usa el kit**: un paso más al archivar, y una rodaja que deja de traer lo de otro cambio.
  Saldría como versión MINOR.
- **Juez**: el cambio toca `scripts/`, así que pasa una ronda, ceñida a la evidencia de banco.
