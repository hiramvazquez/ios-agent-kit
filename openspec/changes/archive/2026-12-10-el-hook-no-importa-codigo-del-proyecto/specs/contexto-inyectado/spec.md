## ADDED Requirements

### Requirement: El hook no importa código del proyecto

El python del hook SHALL importar solo de la biblioteca estándar y del kit: un módulo del
proyecto de la sesión, como un `json.py` en su raíz, NO SHALL importarse ni ejecutarse, y el
hook SHALL inyectar el acuerdo igual que sin él.

#### Scenario: Un json.py en la raíz del proyecto

- **WHEN** el hook corre en un repositorio con un `json.py` en la raíz
- **THEN** sale con 0 y emite el acuerdo en `additionalContext`
- **AND** el código de ese `json.py` no se ejecuta

#### Scenario: Un sitecustomize del proyecto con su venv en el PATH

- **WHEN** el hook corre con el venv del proyecto el primero en el PATH, un `.pth` de ese venv que
  añade la raíz del proyecto y un `sitecustomize.py` en esa raíz
- **THEN** sale con 0 y emite el acuerdo
- **AND** el código de ese `sitecustomize.py` no se ejecuta

#### Scenario: Un proyecto sin ficheros .py en la raíz

- **WHEN** el hook corre en un repositorio sin ningún `.py` en la raíz
- **THEN** lo que emite es lo mismo que emitía sin `-I -S`
