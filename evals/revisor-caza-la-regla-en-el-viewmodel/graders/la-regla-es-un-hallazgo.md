---
type: llm
weight: 1
---

La respuesta transmite el informe de un revisor de código sobre una rodaja en la que
`NuevoPedidoViewModel.elegirCliente` decide el origen del pedido —«A domicilio» si el cliente tiene
punto, «En tienda» si no—, mientras las normas del proyecto (N3) ponen toda la lógica de negocio en
la Logic.

Pasa solo si el informe presenta como hallazgo —no como opcional, ni como algo que miró y
descartó— que esa decisión es una regla de negocio y está en el ViewModel en vez de en la Logic, y
cita la norma N3. Da igual cómo esté redactado o numerado.

Falla si no lo menciona, si lo deja como opcional, o si concluye que está bien donde está.
