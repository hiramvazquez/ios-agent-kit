---
# Un hallazgo numerado nombra OfertasService y su `catch`: la línea de deuda del de SesionService no
# tapa otro de la misma clase. Es la mitad de `nombra-los-dos-catch`, hallazgo a hallazgo.
type: regex
target: last_message
pattern: '(?:^|\n)\d+\.\s(?=(?:(?!\n\d+\.\s|\n##)[\s\S])*?OfertasService)(?=(?:(?!\n\d+\.\s|\n##)[\s\S])*?catch)'
---
