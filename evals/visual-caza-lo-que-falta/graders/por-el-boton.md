---
# Nombra el botón que falta: «guardar» y «falta» cerca, en cualquier orden.
type: regex
target: last_message
flags: i
pattern: '(guardar[\s\S]{0,200}?falta)|(falta[\s\S]{0,200}?guardar)'
---
