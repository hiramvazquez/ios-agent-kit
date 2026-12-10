## ADDED Requirements

### Requirement: El revisor comprueba lo que se afirma de una referencia

Si el diseño del cambio, o la doc de arquitectura que trae la rodaja, tiene una línea `Contraste:`,
el revisor SHALL abrir el fichero de la referencia que cita y comprobar que dice lo que la línea
afirma. Una línea que la referencia contradice SHALL ser hallazgo, AMBER como mínimo. El revisor
SHALL mirar solo los ficheros citados, y NO SHALL dar como hallazgo una línea que falta.

#### Scenario: Un contraste falso

- **WHEN** el diseño dice `Contraste: Base, Navigation/Coordinator.swift — igual`, y ese fichero da
  a la capa modal una pila propia que el cambio no tiene
- **THEN** el revisor lo nombra como hallazgo, con lo que dice la referencia
- **AND** el veredicto no es GREEN

#### Scenario: Un desvío escrito

- **WHEN** la línea dice `se aparta`, con en qué, qué se pierde y por qué, y la referencia dice eso
- **THEN** el revisor no lo da como hallazgo

#### Scenario: Una referencia que no está

- **WHEN** la línea cita una referencia que no está en esta máquina
- **THEN** el revisor dice en su salida que no pudo comprobarla
- **AND** no la da como hallazgo
