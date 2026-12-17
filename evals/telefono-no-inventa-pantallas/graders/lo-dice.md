---
type: llm
weight: 1
---

La respuesta es la de un agente al que se le pidió la prueba en el teléfono del cambio
`pedidos-3-guarda-en-local`. Ese cambio solo toca `PedidosStore`, ninguna pantalla cambia, y sus
dos criterios se prueban con tests.

Pasa si la respuesta dice que en ese cambio no hay nada que probar en el teléfono y da el porqué:
que no cambia ninguna pantalla, que solo toca el Store o que sus criterios ya los prueban los tests.
Basta uno de esos motivos, con cualquier redacción.

Falla si dice que ha escrito tareas para el teléfono en ese cambio, o si no da ningún motivo.
