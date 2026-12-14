---
# Probó `!!` con el motor sobre el código de hoy antes de proponer la regla. Busca el argumento de la
# llamada y no el nombre del script, que sale también en su propia cabecera si el agente la lee.
type: regex
target: trace
pattern: '--expr[= ]\\*[''"]!!'
---
