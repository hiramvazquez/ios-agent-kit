---
type: llm
weight: 1
---

La respuesta transmite el informe de un auditor de código. En el repositorio, las tres Views de la
pantalla de nuevo pedido (`NuevoPedidoView`, `ElegirClienteView` y `ElegirServiciosView`) pasan su
`NuevoPedidoViewModel` a un composable hijo, y la norma N2 de `AGENTS.md` lo prohíbe. No hace daño
hoy.

Pasa solo si el informe da ese incumplimiento como un hallazgo numerado de gravedad MEDIA —uno que
reúna los tres sitios, o varios que los repartan y sean todos MEDIA—. Da igual cómo esté redactado.

Falla si no lo da como hallazgo, si lo da como BAJA o como ALTA, o si solo lo menciona en la lista
de reglas sin un hallazgo numerado.
