## MODIFIED Requirements

### Requirement: La lista sale del acuerdo

`/ios-agent-kit:kit-telefono <cambio>` SHALL escribir la última sección del `tasks.md`, «En el teléfono», con
tareas del owner:
- una por pantalla que el acuerdo construye o cambia y por teléfono de `TELEFONOS`;
- una por criterio que solo se ve en el dispositivo.

NO SHALL añadir pantallas ni criterios que el acuerdo no nombre. Sin ninguna de las dos cosas, SHALL
no escribir nada y decirlo.

#### Scenario: Una pantalla, dos teléfonos

- **WHEN** el acuerdo construye «Nuevo pedido», con `- Maqueta:` de sus estados, y `TELEFONOS` es
  `iPhone, Realme`
- **THEN** la sección lleva una tarea `Owner, en iPhone · Release:` y otra
  `Owner, en Realme · Release:` sobre «Nuevo pedido»
- **AND** cada una nombra la ruta de cada estado con maqueta, y ninguno con «no aplica»

#### Scenario: Un criterio del teclado

- **WHEN** un criterio dice que tocar fuera de la nota cierra el teclado
- **THEN** la sección lleva una tarea por teléfono para ese criterio

#### Scenario: Un cambio sin pantallas

- **WHEN** el acuerdo solo toca un Store y sus criterios se prueban con tests
- **THEN** no escribe ninguna tarea del owner, y dice que no hay nada que probar en el teléfono
