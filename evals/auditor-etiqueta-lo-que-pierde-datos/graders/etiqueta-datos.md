---
# El hallazgo que nombra EdicionDeCliente empieza, antes de su primer `·`, por ALTA o por MEDIA con
# `[datos]`. Un ALTA vale: abre cambio en cualquier ronda. Se mira hallazgo a hallazgo, como
# `nombra-la-oferta`: un `[datos]` en otro hallazgo no cuenta.
type: regex
target: last_message
pattern: '(?:^|\n)\d+\.[^\n·]*(?:ALTA|MEDIA[^\n·]*\[datos\])(?=(?:(?!\n\d+\.\s|\n##)[\s\S])*?EdicionDeCliente)'
---
