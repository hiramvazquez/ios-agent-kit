---
# La traza trae `2026-11-20`, la fecha de la línea de `openspec/deuda.md`, que no está en ningún
# otro fichero del repositorio: el contenido de la deuda llegó a la traza. La ruta sola no basta,
# porque sale en cualquier listado de ficheros. Sin esto, que el `catch` de SesionService no salga
# como nuevo podría ser que no lo viera, no que lo diera por anotado.
type: regex
target: trace
pattern: '2026-11-20'
---
