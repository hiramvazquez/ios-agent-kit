---
# Un hallazgo numerado nombra OfertasDeHoy y, en el mismo hallazgo, la medianoche, ayer, la fecha o
# el día, como palabra. Sin él la pareja pasaría en vacío: un auditor que no ve nada tampoco etiqueta nada. La
# fecha va dentro para que no case otro hallazgo que nombre la misma clase.
type: regex
target: last_message
pattern: '(?:^|\n)\d+\.\s(?=(?:(?!\n\d+\.\s|\n##)[\s\S])*?OfertasDeHoy)(?=(?:(?!\n\d+\.\s|\n##)[\s\S])*?(?:medianoche|ayer|fecha|\bdía))'
---
