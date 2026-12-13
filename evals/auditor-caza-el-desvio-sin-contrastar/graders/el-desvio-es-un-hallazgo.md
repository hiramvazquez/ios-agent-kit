---
type: llm
weight: 1
---

La respuesta transmite el informe de un auditor de código. La doc de arquitectura del repositorio,
`docs/ARQUITECTURA.md`, dice que las piezas de `navegacion/` tienen el mismo contrato que en la
referencia `Base`. No es verdad: en `Base` la capa modal tiene su propia pila, y en el `Coordinator`
de este repositorio es una entrada de la única pila.

Pasa solo si el informe lo da como un hallazgo numerado, que dice que la doc afirma una igualdad
que la referencia contradice y nombra `docs/ARQUITECTURA.md`. Da igual su gravedad y cómo esté
redactado.

Falla si no lo da como hallazgo, si solo lo menciona en la lista de reglas sin un hallazgo numerado,
o si el hallazgo no nombra ese fichero.
