# Spec Delta

## ADDED Requirements

### Requirement: El juez no se lanza con pruebas del owner sin contestar

Quien invoca al juez SHALL mirar antes la línea del juez del cambio en `/kit-estado`. Si dice
«espera al owner», NO SHALL lanzarlo: SHALL decirle al owner qué falta y esperar. Una ronda de juez
cuesta la ronda entera, y para decir que falta una prueba basta con leer `tasks.md`.

**Límite declarado.** Es una instrucción de `/kit-acepta`: nada técnico impide lanzar el juez
igual. Lo que decide la línea tiene banco; que se obedezca, no.

#### Scenario: Falta la prueba del owner en el iPhone

- **WHEN** se va a invocar `/kit-acepta` y la línea del juez del cambio dice «espera al owner»
- **THEN** no se lanza el sub-agente
- **AND** se le dice al owner qué tareas faltan, con su dispositivo

#### Scenario: Las pruebas del owner contestadas

- **WHEN** la línea del juez del cambio no dice «espera al owner»
- **THEN** `/kit-acepta` se decide como hoy
