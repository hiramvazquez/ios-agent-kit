## ADDED Requirements

### Requirement: Dice en qué ronda va cada cambio y si el juez está indicado

Por cada cambio activo, `/kit-estado` SHALL decir las rondas del revisor contra su presupuesto,
las del juez con su último veredicto, y si el juez está indicado. Lo lee del acuerdo y lo mide
con la misma función que el resto del kit; no lo decide por su cuenta.

1. Las rondas del revisor SHALL salir como «ronda N de M» con el último veredicto, como «N
   rondas, sin presupuesto declarado», o como «sin rondas».
2. Si hay rondas del juez anotadas, SHALL decir cuántas y el último veredicto.
3. Si el juez no tiene rondas, SHALL decir si está indicado y por qué, con su medida, o que no
   lo está.
4. Un presupuesto alcanzado SHALL decirse como agotado.
5. SHALL seguir sin escribir nada: leer el acuerdo y medir el cambio no toca el árbol.

**Límite declarado.** Lo que no siga el formato de las líneas de ronda o de presupuesto no se
cuenta, y `/kit-estado` no avisa de una línea mal escrita.

#### Scenario: Un cambio con el presupuesto agotado

- **WHEN** un cambio activo declara 1 ronda de presupuesto y tiene anotada la ronda 1 del
  revisor con AMBER
- **THEN** `/kit-estado` dice ronda 1 de 1, agotado, con AMBER

#### Scenario: Un cambio grande sin juez

- **WHEN** un cambio activo entrega más de cinco ficheros fuera de `openspec/` y no tiene
  ninguna ronda del juez
- **THEN** `/kit-estado` dice que el juez está indicado y cuántos ficheros entrega

#### Scenario: Preguntar no cambia nada

- **WHEN** se invoca `/kit-estado` con cambios activos que tienen rondas anotadas
- **THEN** `git status --porcelain` no cambia
