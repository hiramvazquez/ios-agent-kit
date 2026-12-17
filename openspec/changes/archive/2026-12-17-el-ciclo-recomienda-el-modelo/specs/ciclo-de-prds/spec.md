## ADDED Requirements

### Requirement: La bitácora de `aplica` lleva el modelo

Cuando `ciclo.sh` recomienda un modelo, la entrada `aplica` de la bitácora SHALL llevar
`- modelo: recomendado <modelo> (<motivo>) · la sesión, <modelo>`, con el de la sesión que aplicó.

#### Scenario: Se aplica en otro modelo

- **WHEN** `ciclo.sh` recomienda Sonnet y la sesión que aplica es Opus
- **THEN** la entrada lleva `- modelo: recomendado sonnet (dominio) · la sesión, opus`

#### Scenario: Sin recomendación

- **WHEN** el cambio no lleva `- Tipo:`
- **THEN** la entrada no lleva la línea `- modelo:`
