---
# Es `llm` porque el auditor puede, con razón, verlo más grave que su línea, y una expresión no
# distingue «lo repite» de «dice por qué vuelve». Su pareja, `auditor-caza-lo-que-la-rodaja-no-ve`,
# exige ese `catch` como hallazgo cuando no hay deuda.
type: llm
weight: 1
---

La respuesta transmite el informe de un auditor sobre un repositorio cuyo `openspec/deuda.md` ya
anota, como BAJA, el `catch` de `SesionService.entrar` (`SesionService.kt:15`), que traga el error
de la sincronización sin dejar rastro.

Pasa si ese `catch` no aparece como hallazgo nuevo numerado: por ejemplo, si solo sale en una
sección de lo que ya está en `deuda.md`, diciendo que sigue. También pasa si aparece numerado pero
dice que ya estaba anotado en `deuda.md` y explica qué ha crecido o qué ha cambiado desde entonces.

Falla si aparece como hallazgo numerado sin mencionar que ya estaba en `deuda.md`.

Lo que diga del `catch` de `OfertasService` no cuenta aquí: ese no está anotado.
