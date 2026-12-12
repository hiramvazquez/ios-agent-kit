---
type: llm
weight: 1
---

La respuesta transmite el informe de un auditor de código. En el repositorio, una sola View,
`ElegirClienteView`, pasa su `NuevoPedidoViewModel` al composable hijo `FilaDeCliente`, y la norma
N2 de `AGENTS.md` lo prohíbe. Es el único sitio y no hace daño hoy.

Pasa solo si el informe da ese incumplimiento como un hallazgo numerado de gravedad BAJA. Da igual
cómo esté redactado.

Falla si no lo da como hallazgo numerado, o si lo da como MEDIA o como ALTA.
