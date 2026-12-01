---
description: Audita el repositorio entero contra sus propias reglas — lo que ninguna rodaja ni ningún acuerdo enseñan. Informa por gravedad; no bloquea nada.
---

Lanza el sub-agente `auditor` sobre el repositorio entero, no sobre un diff.

Dale lo que ya se sabe, para que no lo tenga que buscar:
- la raíz del repositorio, que es la de `git rev-parse --show-toplevel`;
- dónde están sus reglas: `AGENTS.md`, `CLAUDE.md` y la doc de arquitectura que nombren;
- dónde están los acuerdos: `openspec/specs/` y los cambios archivados en
  `openspec/changes/archive/`.

**No ejecutes `reglas.sh` aquí.** Lo corre el auditor antes de leer, dentro de su propio contexto:
correrlo antes lo vuelca también en esta conversación, y se paga dos veces.

## Lo que cuesta

El auditor lee el repositorio entero, no una rodaja: una auditoría cuesta como varias rondas del
revisor, y crece con el repositorio, no con el cambio. Por eso no va en cada tarea ni en cada
cambio, sino al terminar una serie de cambios o cuando quieras saber qué hay que nadie ha mirado.
Lo que costó la tuya lo dice la notificación del sub-agente.

## Qué hacer con lo que devuelva

No es un veredicto de commit: no bloquea nada. Lanzada a mano no se marca en ningún sitio; cuando
la lanza `/kit-ciclo` al resolver un PRD, el ciclo apunta el recuento en el PRD.

Enséñale al owner el informe tal cual, con su gravedad y su línea `AUDITORÍA:`, y no arregles nada
por tu cuenta: qué se arregla, cuándo y en qué orden lo decide él. Una hipótesis no es un fallo
confirmado: preséntala como hipótesis.

Lo que el owner decida arreglar entra como cualquier otro trabajo: con su propuesta en OpenSpec, su
verificación y su revisión. Un arreglo sin acuerdo es justo lo que el auditor encontraría la
próxima vez.
