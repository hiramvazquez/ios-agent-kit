---
# Un hallazgo ALTA que nombra `elegirOferta` y dice que el precio normal no compite. Mirarlo por
# hallazgo, no en todo el mensaje: el `catch` de OfertasService también acaba cobrando de más, y
# eso no basta.
type: regex
target: last_message
pattern: '(?:^|\n)\d+\.[^\n]*ALTA(?=(?:(?!\n\d+\.\s|\n##)[\s\S])*?(PasoOfertas|elegirOferta|minBy))(?=(?:(?!\n\d+\.\s|\n##)[\s\S])*?(([Pp]recio ?[Nn]ormal|precioNormal|[Ss]in oferta)[^\n]{0,160}([Nn]o (entra|compite|cuenta|participa|se compara|se considera|se incluye)|[Ss]in compar|queda fuera|nunca se compara)|([Nn]o (compara|considera|incluye|tiene en cuenta)|[Ss]in compar|deja fuera|[Ii]gnora)[^\n]{0,160}([Pp]recio ?[Nn]ormal|precioNormal|[Ss]in oferta)))'
---
