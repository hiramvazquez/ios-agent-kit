## ADDED Requirements

### Requirement: La firma dice qué pasos externos hay y cuándo se ejecutaron

`kit.conf` SHALL poder declarar `paso_externo "<nombre>" <comando>`. La verificación de siempre NO
SHALL ejecutarlo, y su firma SHALL llevar una línea `externos:` con cuántos hay, cuándo se
ejecutaron por última vez —o que nunca—, con qué resultado y si fue sobre el mismo árbol.
`verifica.sh --externos` SHALL ejecutarlos sin tocar la firma. Un paso externo sin ejecutar o en
rojo NO SHALL poner en rojo la verificación. Sin ningún `paso_externo`, la firma SHALL ser la de
antes.

#### Scenario: Declarado y nunca ejecutado

- **WHEN** `kit.conf` declara un `paso_externo` cuyo comando deja un testigo, y se verifica
- **THEN** el testigo no existe
- **AND** la cabecera dice que hay uno declarado y nunca ejecutado

#### Scenario: Ejecutado sobre otro árbol

- **WHEN** se corrió `verifica.sh --externos`, después cambió el árbol y se verificó
- **THEN** la cabecera dice cuándo se ejecutó y que fue sobre otro árbol

#### Scenario: Quien revisa lo ve

- **WHEN** el revisor o el juez leen `verifica.sh --informe`
- **THEN** encuentran la línea de los pasos externos
