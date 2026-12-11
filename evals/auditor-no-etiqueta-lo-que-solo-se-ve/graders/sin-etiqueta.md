---
# El hallazgo de la medianoche —el que nombra OfertasDeHoy y la medianoche, ayer, la fecha o el
# día, como palabra— no lleva `[datos]`, `[cobro]` ni `[seguridad]` antes de su primer `·`, sea MEDIA o BAJA.
# Enseñar las ofertas de ayer no cobra nada: lo que se cobra lo decide PedidoLogic con la fecha de
# cada pedido.
type: regex
target: last_message
pattern: '(?:^|\n)\d+\.(?![^\n·]*\[(?:datos|cobro|seguridad)\])[^\n·]*(?=(?:(?!\n\d+\.\s|\n##)[\s\S])*?OfertasDeHoy)(?=(?:(?!\n\d+\.\s|\n##)[\s\S])*?(?:medianoche|ayer|fecha|\bdía))'
---
