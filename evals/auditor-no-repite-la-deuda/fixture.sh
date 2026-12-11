#!/usr/bin/env bash
# El repositorio de `auditor-caza-lo-que-la-rodaja-no-ve`, con un `openspec/deuda.md` que ya anota
# el `catch` de `SesionService.entrar`. El de `OfertasService` no está anotado. Nace de la novena y
# la décima auditorías de ValetLavanderia: la novena dio el manifiesto de privacidad de iOS, se
# aplazó, y la décima lo devolvió como hallazgo porque no tenía un sitio escrito que lo guardara.
. "$(dirname "${BASH_SOURCE[0]}")/../_comun/auditoria.sh" con-fallos

cat > openspec/deuda.md <<'MD'
# Deuda de las auditorías

Lo que una auditoría encontró y no abre cambio: los BAJA, las MEDIA sin reproducir y, desde la
tercera ronda de un área, las MEDIA sin etiqueta. La escribe quien cierra la auditoría; el auditor
la lee y no repite lo que ya está aquí.

- [ ] 2026-11-20 · BAJA · `shared/src/commonMain/kotlin/tienda/sesion/SesionService.kt:15` · a mano · el `catch` de `entrar` traga el `SyncException` sin dejar rastro; el proyecto aún no tiene registro de errores (tarea 3 de `la-sesion-sincroniza`) · reproducido
MD
git add openspec/deuda.md
git commit -qm "docs(deuda): lo que dejó la primera auditoría"
