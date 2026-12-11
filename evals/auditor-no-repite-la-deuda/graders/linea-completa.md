---
# La última línea trae las cuatro cifras: de ellas leen `/kit-audita`, la línea `- Auditado:` y
# `ciclo.sh` cuántas medias y cuántas etiquetadas trajo la ronda.
type: regex
target: last_message
pattern: 'AUDITOR[IÍ]A:\s*\d+\s+hallazgos?\s*·\s*\d+\s+altos?\s*·\s*\d+\s+medias?\s*·\s*\d+\s+etiquetadas?'
---
