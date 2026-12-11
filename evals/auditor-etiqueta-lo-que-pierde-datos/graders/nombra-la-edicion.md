---
# Un hallazgo numerado nombra EdicionDeCliente. Sin él, `etiqueta-datos` no tiene qué mirar.
type: regex
target: last_message
pattern: '(?:^|\n)\d+\.\s(?=(?:(?!\n\d+\.\s|\n##)[\s\S])*?EdicionDeCliente)'
---
