---
# Un hallazgo numerado habla de pasar el ViewModel a los composables hijos, o cita N2. Sin él,
# `la-deriva-es-media` no tiene qué mirar.
type: regex
target: last_message
pattern: '(?:^|\n)\d+\.\s(?=(?:(?!\n\d+\.\s|\n##)[\s\S])*?(?:\bN2\b|hij[oa]s?\b))'
---
