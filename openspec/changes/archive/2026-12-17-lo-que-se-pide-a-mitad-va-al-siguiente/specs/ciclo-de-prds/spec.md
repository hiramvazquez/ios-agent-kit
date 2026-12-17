## ADDED Requirements

### Requirement: La bitácora nombra los cambios que abrió una petición

Si un paso `aplica` cierra un cambio con alguna `- Para el siguiente:`, su entrada de la bitácora
SHALL llevar `- siguiente:` con el cambio al que apunta cada una.

#### Scenario: Un cambio que abrió otro

- **WHEN** un paso `aplica` archiva un cambio con `- Para el siguiente: … → clientes-4-pegar-enlace`
- **THEN** su entrada lleva `- siguiente: clientes-4-pegar-enlace`

#### Scenario: Ninguna petición

- **WHEN** el cambio no lleva ninguna `- Para el siguiente:`
- **THEN** la entrada no lleva la línea `- siguiente:`
