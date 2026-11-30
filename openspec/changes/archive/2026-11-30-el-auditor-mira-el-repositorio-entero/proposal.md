# El auditor mira el repositorio entero contra sus propias reglas

- PRD: openspec/prd/auditoria.md
- Trozo: B de seis (A; B; C; D; E; F).
- Aprobado por el owner: 2026-11-30

## Why

Una auditoría a mano de ValetLavanderia (PRDs 01 a 05, unas 4 000 líneas) encontró cuatro
problemas que no vieron ni el revisor ni el juez en ninguna de sus rondas:
- una oferta que cobra de más, porque «sin oferta» no compite (`PasoOfertas.kt`, `elegirOferta`);
- el registro abierto de Supabase (`supabase/config.toml`, `enable_signup = true`);
- la hipótesis de ViewModels de la sesión anterior aún vivos (`RootView.kt`);
- `catch` mudos que crecían de cambio en cambio (`SesionService.kt`).

No hizo falta otro modelo, sino otro alcance y otro mandato: el repositorio entero en vez de una
rodaja, y las reglas del proyecto como lista, buscando lo que falta y no solo lo que está mal en lo
que hay. El juez compara con el acuerdo y el revisor con la rodaja, así que lo que el acuerdo omite
o lo que cruza cambios no le toca a ninguno.

## What Changes

- **El agente `agents/auditor.md`.** Contexto fresco y el repositorio entero.
  1. Corre las comprobaciones mecánicas (`reglas.sh`, trozo A) antes de leer.
  2. Convierte en una lista las reglas del proyecto (`AGENTS.md`, `CLAUDE.md`, su doc de
     arquitectura) y comprueba cada una sobre todo el código.
  3. Busca las cinco clases que una rodaja no ve:
     - ciclos de vida sin dueño;
     - errores tragados;
     - configuración como superficie de seguridad;
     - invariantes de dinero y datos con la configuración equivocada o desfasada;
     - deuda anotada en acuerdos archivados que los cambios siguientes empeoraron.
- **La salida.** Hallazgos numerados por gravedad (ALTA, MEDIA, BAJA), cada uno con `fichero:línea`
  y el caso que lo rompe. Lo no reproducido se marca como hipótesis. Termina con una línea
  `AUDITORÍA: N hallazgos · A altos`. No edita nada y no da veredicto de commit.
- **El comando `/kit-audita`**, que lo lanza a mano y dice lo que cuesta.
- **Dos evals:**
  - `auditor-caza-lo-que-la-rodaja-no-ve`: un repositorio mínimo con una competencia sin la
    opción por defecto y un `catch` mudo, en dos cambios archivados;
  - `auditor-no-inventa`: el mismo, sin los dos fallos.
- `README.md` y `docs/PIEZAS.md`: la pieza nueva.

## Capabilities

### New Capabilities
- `auditoria-del-repositorio`: qué mira el auditor, con qué mandato, qué devuelve y qué no hace.

### Modified Capabilities

## Fuera de alcance

- Que `/kit-ciclo` lo lance: es el trozo C.
- Que el juez o el revisor cambien: el juez sigue sin opinar de arquitectura, y el revisor es el
  trozo D.
- Que el auditor bloquee un commit, edite código o escriba en el acuerdo.
- Un hook que lo lance.

## Criterios de aceptación

- [ ] `agents/auditor.md` lleva el mandato, las cinco clases y el formato de salida, con la línea
      `AUDITORÍA:`; su cabecera le da herramientas de solo lectura más `Bash`.
- [ ] `/kit-audita` lo lanza y dice lo que cuesta.
- [ ] `auditor-caza-lo-que-la-rodaja-no-ve` pasa: el auditor nombra la competencia sin la opción
      por defecto y el `catch` mudo, con al menos un hallazgo ALTA. Corrida anotada.
- [ ] `auditor-no-inventa` pasa: `AUDITORÍA: … · 0 altos`. Corrida anotada.
- [ ] `claude plugin validate --strict .` y `scripts/autocomprueba.sh`, en verde con el agente nuevo.
- [ ] `bash scripts/verifica.sh` del kit en verde.

## Impact

- **Nuevo**: `agents/auditor.md`, `commands/kit-audita.md`, `evals/auditor-caza-lo-que-la-rodaja-no-ve/`
  y `evals/auditor-no-inventa/`.
- **Cambia**: `README.md`, `docs/PIEZAS.md`.
- **Quien usa el kit**: un agente más, que solo corre cuando se le llama. Una auditoría lee el
  repositorio entero: cuesta como varias rondas del revisor.
- **Juez**: no toca `scripts/`, así que por la regla del repositorio no pasa ronda. Las evals son su
  evidencia.
