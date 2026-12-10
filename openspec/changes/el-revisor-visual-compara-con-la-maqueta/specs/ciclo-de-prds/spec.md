## MODIFIED Requirements

### Requirement: Lo que decide un humano se aparca, no se salta

Cuando un cambio en curso choca con algo que el kit reserva al owner, `/kit-ciclo` SHALL
aparcarlo con `- Aparcado: <motivo>` en su acuerdo, y `ciclo.sh` SHALL NOT darlo como `aplica`
mientras la lleve. Aparcan:

- una verificación que no se pone en verde;
- un RED del revisor sin resolver dentro del presupuesto;
- un BLOQUEA visual tras su segunda ronda;
- un presupuesto agotado con un arreglo sin revisar;
- un DEVUELTO del producto o un ACUERDO-ROTO del juez;
- un cambio de alcance;
- un duplicado nuevo que toca el cambio.

#### Scenario: Un cambio aparcado

- **WHEN** el único cambio aprobado lleva `- Aparcado: RED del revisor`
- **THEN** `ciclo.sh` no lo da como `aplica`
- **AND** da el siguiente paso que quede, o `terminado` con los aparcados listados

#### Scenario: Un BLOQUEA visual que no se resuelve

- **WHEN** la segunda ronda del visual de un cambio da `BLOQUEA` dentro de `/kit-ciclo`
- **THEN** el cambio queda con `- Aparcado: BLOQUEA del revisor visual`
- **AND** `ciclo.sh` no lo vuelve a dar como `aplica`
