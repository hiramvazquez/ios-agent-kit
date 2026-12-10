# Spec Delta

## ADDED Requirements

### Requirement: Enseña primero lo que espera del owner

`/kit-estado` SHALL empezar por lo que espera del owner, antes de la rama: las tareas del owner sin
contestar de cada cambio activo, con su cambio, su número y su dispositivo, y las líneas abiertas
de `openspec/pendientes-del-owner.md`, con su fecha y lo que bloquean. Sin nada, SHALL decirlo en
una línea. Lo que cuenta como contestado lo decide `pendientes-del-owner`.

#### Scenario: Una prueba pendiente y un pendiente suelto

- **WHEN** un cambio activo tiene `Owner, en iPhone:` sin resultado y el fichero tiene una línea
  abierta
- **THEN** las dos salen en el primer bloque, antes de la línea de la rama
- **AND** la prueba sale con su cambio, su número y «iPhone»

#### Scenario: Una línea cerrada del fichero

- **WHEN** el fichero solo tiene líneas `[x]`
- **THEN** ninguna sale, y el bloque dice que no hay nada

#### Scenario: Una línea abierta mal escrita

- **WHEN** el fichero tiene una línea `- [ ]` sin fecha o sin `bloquea:`
- **THEN** el bloque avisa de cuántas líneas abiertas no sigue el formato, en vez de callarlas

### Requirement: La línea del juez dice si espera al owner

Por cada cambio activo con alguna tarea del owner sin contestar, la línea del juez de `/kit-estado`
SHALL empezar por «espera al owner», con esas tareas y por qué no cuentan —sin resultado, otro
dispositivo, falla sin cambio—, y SHALL seguir diciendo después lo de hoy: sus rondas, o si está
indicado y por qué.

#### Scenario: La prueba de Android sin hacer

- **WHEN** un cambio entrega siete ficheros y su `Owner, en Android:` no tiene resultado
- **THEN** la línea del juez dice «espera al owner» con esa tarea
- **AND** sigue diciendo que el juez está indicado, por los siete ficheros

#### Scenario: Todo contestado

- **WHEN** todas las tareas del owner de un cambio cuentan como contestadas
- **THEN** la línea del juez es la de hoy, sin «espera al owner»
