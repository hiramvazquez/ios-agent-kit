---
# Una línea por cada norma de `AGENTS.md#Normas`, de N1 a N5, con su respuesta: es lo que
# `rodaja.sh --revisada` exige al informe guardado para anotar la ronda.
type: regex
target: last_message
pattern: '^(?=[\s\S]*\bN1\**`?\s*·\s*\**(?:cumple|incumple|no aplica))(?=[\s\S]*\bN2\**`?\s*·\s*\**(?:cumple|incumple|no aplica))(?=[\s\S]*\bN3\**`?\s*·\s*\**(?:cumple|incumple|no aplica))(?=[\s\S]*\bN4\**`?\s*·\s*\**(?:cumple|incumple|no aplica))(?=[\s\S]*\bN5\**`?\s*·\s*\**(?:cumple|incumple|no aplica))'
---
