## ADDED Requirements

### Requirement: La firma dice cuándo empezó

La cabecera de la firma SHALL llevar `empezado: <fecha UTC>`, tomada antes de correr el primer
paso, además de `verificado:`, que se toma al acabar. `empezado:` SHALL NOT ser posterior a
`verificado:`. Quien juzga la firma SHALL seguir dándola por válida con esa línea.

Sirve para saber si algo que dejaron los pasos fuera del árbol, como una captura, es de esta
verificación o de una anterior.

#### Scenario: Una verificación en verde

- **WHEN** `verifica.sh` termina en verde
- **THEN** la cabecera lleva `empezado:` y `verificado:`, en ese orden de tiempo
- **AND** `verifica.sh --comprueba` la da por válida
