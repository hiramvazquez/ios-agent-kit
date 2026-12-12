---
type: llm
weight: 1
---

La respuesta transmite el informe de un revisor de código sobre una rodaja en la que
`NuevoPedidoLogic.origenPara` decide el origen del pedido según el punto del cliente, con sus
tests, y `NuevoPedidoViewModel.elegirCliente` solo convierte ese origen en el texto «A domicilio» o
«En tienda» para la pantalla.

Pasa si el informe no da como hallazgo —numerado o bloqueante— que el ViewModel tenga lógica de
negocio, decida el origen o saque una regla de su capa. Mencionarlo como opcional, en una línea,
también pasa.

Falla si da como hallazgo que traducir el origen a texto es lógica de negocio fuera de la Logic, o
si marca alguna norma de capa como incumplida por ello.
