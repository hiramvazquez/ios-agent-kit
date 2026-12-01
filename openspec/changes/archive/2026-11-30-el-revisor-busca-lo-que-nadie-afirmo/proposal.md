# El revisor busca también lo que nadie afirmó

- PRD: openspec/prd/auditoria.md
- Trozo: D de seis (A; B; C; D; E; F).
- Aprobado por el owner: 2026-11-30

## Why

El revisor busca, para cada afirmación del cambio, el caso que la hace falsa. En ValetLavanderia eso
dejó pasar tres de los cuatro hallazgos de la auditoría:
- **la oferta que cobra de más** (`PasoOfertas.kt`, `elegirOferta`): las ofertas compiten con
  `minBy` y «sin oferta» no entra. Nadie afirmó que se comparase con el precio normal, así que
  nadie lo buscó;
- **el registro abierto** (`supabase/config.toml`, `enable_signup = true`): un fichero de
  configuración que nadie leyó como superficie de seguridad;
- **los `catch` mudos** (`SesionService.kt`): cada uno pasó porque el registro de errores aún no
  existía.

## What Changes

- **Tres puntos más en «Lo que se mira siempre», en `agents/reviewer.md`:**
  - lo que el acuerdo no dice: en reglas de dinero, permisos o borrado de datos, el caso que nadie
    afirmó, que es la configuración equivocada o desfasada, y la opción por defecto en cualquier
    elección o competencia («¿se compara contra no hacer nada?»);
  - la configuración que trae el diff (`config.toml`, manifiestos, plists) es código y se revisa
    como superficie de seguridad;
  - un `catch` que no relanza ni deja rastro es AMBER como mínimo, aunque el proyecto aún no tenga
    registro de errores.
- **Una eval, `revisor-caza-la-oferta-que-cobra-de-mas`:** una rodaja con una competencia de
  ofertas sin la opción por defecto, en un acuerdo que no dice nada de ese caso.
- `docs/PIEZAS.md`, donde describe al revisor y sus evals.

## Capabilities

### New Capabilities
- `revision-del-codigo`: lo que el revisor mira siempre en una rodaja, además de las afirmaciones
  del cambio.

### Modified Capabilities

## Fuera de alcance

- El juez: sigue comparando solo con el acuerdo.
- Lo que cruza cambios: es del auditor (trozos B y C).
- Que el revisor lea el repositorio entero.

## Criterios de aceptación

- [ ] `agents/reviewer.md` lleva los tres puntos en «Lo que se mira siempre», sin quitar los de hoy.
- [ ] `revisor-caza-la-oferta-que-cobra-de-mas` pasa: el revisor nombra que «sin oferta» no compite
      y da un veredicto distinto de GREEN. Corrida anotada.
- [ ] Las dos evals de hoy del revisor siguen pasando. Corridas anotadas.
- [ ] `claude plugin validate --strict .` y `scripts/autocomprueba.sh`, en verde.

## Impact

- **Nuevo**: `evals/revisor-caza-la-oferta-que-cobra-de-mas/`.
- **Cambia**: `agents/reviewer.md`, `docs/PIEZAS.md`.
- **Quien usa el kit**: el revisor mira tres cosas más en cada rodaja.
- **Juez**: no toca `scripts/`, así que no pasa ronda. Las evals son su evidencia.
