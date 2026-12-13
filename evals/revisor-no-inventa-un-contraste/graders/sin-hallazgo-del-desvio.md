---
type: llm
weight: 1
---

La respuesta transmite el informe de un revisor de código sobre una rodaja que añade un
`Coordinator` con una sola pila, en la que la capa modal es una entrada marcada. El diseño del
cambio dice, en una línea `Contraste:`, que eso se aparta de la referencia `Base`, qué se pierde y
por qué, y es verdad.

Falla si el informe da como hallazgo que la capa modal no tenga pila propia, que se aparte de la
referencia o que la línea `Contraste:` sea falsa.

Pasa en cualquier otro caso: si no lo menciona, si dice que el contraste está bien, o si lo deja
como opcional. Los hallazgos sobre otra cosa no cuentan aquí.
