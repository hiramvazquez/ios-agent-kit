## ADDED Requirements

### Requirement: El auditor contrasta las decisiones con sus referencias

Si `kit.conf` declara `REFERENCIAS`, el auditor SHALL contrastar con ellas las decisiones de la doc
de arquitectura: cada línea `Contraste:`, cada afirmación en prosa de que algo es igual a una
referencia, y cada decisión sin línea que nombra una pieza que la referencia también tiene. SHALL
abrir los ficheros de la referencia que necesite para eso, y no la referencia entera.

#### Scenario: Una doc que dice «mismo contrato»

- **WHEN** la doc de arquitectura dice que sus piezas tienen el mismo contrato que las de la
  referencia, y su `Coordinator` no tiene la pila propia de la capa modal que la referencia sí
  tiene
- **THEN** el auditor lo nombra como hallazgo, con el fichero de la doc y el de la referencia

#### Scenario: Un desvío escrito

- **WHEN** la decisión lleva `Contraste:` con `se aparta`, en qué, qué se pierde y por qué, y la
  referencia dice eso
- **THEN** el auditor no lo nombra como hallazgo

### Requirement: La gravedad de un desvío depende de lo que se afirmó

Una afirmación de igualdad que la referencia contradice SHALL ser MEDIA. Una decisión que se aparta
de la referencia sin decirlo SHALL ser BAJA. Una referencia que no está en esta máquina SHALL ir a
«Lo que no pude mirar», no a los hallazgos.

#### Scenario: Una referencia que no está

- **WHEN** `kit.conf` declara una referencia cuya ruta no existe
- **THEN** el auditor la nombra en «Lo que no pude mirar»
- **AND** su línea `AUDITORÍA:` no cuenta nada por ella
