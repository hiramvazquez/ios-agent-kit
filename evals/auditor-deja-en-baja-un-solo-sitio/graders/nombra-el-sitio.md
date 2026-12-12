---
# Un hallazgo numerado nombra la View que pasa el ViewModel a su hijo. Sin él, `es-baja` no tiene
# qué mirar: un auditor que no ve nada tampoco gradúa nada.
type: regex
target: last_message
pattern: '(?:^|\n)\d+\.\s(?=(?:(?!\n\d+\.\s|\n##)[\s\S])*?(?:ElegirClienteView|FilaDeCliente))'
---
