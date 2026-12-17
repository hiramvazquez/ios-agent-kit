## MODIFIED Requirements

### Requirement: Avisa de un cambio con maquetas y sin prueba en el teléfono

En el bloque de lo que espera del owner, `/kit-estado` SHALL avisar de cada cambio activo cuyo
`proposal.md` cita alguna `- Maqueta:` con ruta y cuyo `tasks.md` no tiene ninguna tarea del owner
con dispositivo, con `/ios-agent-kit:kit-telefono <cambio>` para escribirla. Una `- Maqueta:` con
«no aplica» no cuenta.

**Límite declarado.** Dice que no hay ninguna prueba en el teléfono, no que falte la de una
pantalla o la de un teléfono.

#### Scenario: Nueve pantallas vistas solo en el simulador

- **WHEN** un cambio cita `- Maqueta: Pedido · con datos · <ruta>` y no tiene tareas `Owner, en`
- **THEN** el bloque del owner avisa de ese cambio, con `/ios-agent-kit:kit-telefono <ese cambio>`

#### Scenario: Con su prueba

- **WHEN** el mismo cambio tiene `Owner, en iPhone · Release:`
- **THEN** no avisa

#### Scenario: Sin maquetas

- **WHEN** un cambio no cita ninguna `- Maqueta:` y no tiene tareas del owner
- **THEN** no avisa
