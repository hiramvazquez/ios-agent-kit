# peticiones-a-mitad Specification

## Purpose

Que lo que pide el owner mientras se aplica un cambio, si no es un fallo de ese cambio, vaya a un
cambio propio, con su propuesta, su tipo y su presupuesto, en vez de ampliar el que está en curso; y
que no se pierda por el camino. El owner puede meterlo igualmente, nombrándolo.

Lo que **no** pretende: decidir qué es un fallo y qué es alcance. Lo decide quien aplica, y en la
duda el owner; el kit solo lee líneas.

## Requirements

### Requirement: Lo que pide el owner a mitad se anota para el siguiente

Mientras se aplica un cambio, lo que pide el owner y no es un fallo de ese cambio NO SHALL entrar en
él: SHALL anotarse al final de su `tasks.md`, o del `proposal.md` si no lleva lista, como
`- Para el siguiente: AAAA-MM-DD · <lo que pidió>`. Un fallo es lo que su acuerdo ya pedía y no
hace, o lo que el cambio rompió, y se arregla dentro. En la duda, el agente SHALL preguntar al owner
con las dos salidas.

#### Scenario: Una petición nueva en la prueba del owner

- **WHEN** probando un cambio, el owner pide «Pegar enlace de mapas», que su acuerdo no pedía
- **THEN** el cambio gana `- Para el siguiente: <fecha> · Pegar enlace de mapas`
- **AND** sigue con lo acordado, sin ronda del revisor por esa petición

#### Scenario: Un fallo del propio cambio

- **WHEN** el owner ve que un criterio del acuerdo no se cumple
- **THEN** se arregla dentro del cambio, como hoy, y no se anota para el siguiente

### Requirement: El owner puede meterlo nombrándolo

Si el owner nombra la petición para el cambio en curso, SHALL entrar en él con la enmienda por
escrito de siempre, con `- Decisión del owner (AAAA-MM-DD): …`, y NO SHALL anotarse para el
siguiente.

#### Scenario: «Dentro de este cambio»

- **WHEN** el owner contesta «dentro de pedidos-2e» a la pregunta del agente
- **THEN** la petición entra en `pedidos-2e` con su decisión fechada
- **AND** no hay `- Para el siguiente:` por ella

### Requirement: No se cierra con una petición sin proponer

Antes de cerrar, cada `- Para el siguiente:` SHALL proponerse como cambio nuevo, con
`- Pedido a mitad de: <cambio> · <fecha>` y la `- PRD:` del cambio de origen si la lleva, que espera
la aprobación del owner; y la línea SHALL ganar `→ <cambio nuevo>`. `rodaja.sh --cierra` SHALL salir
con error, nombrando la línea y sin escribir nada, mientras quede una sin flecha o con flecha a un
cambio que no existe, activo o archivado.

#### Scenario: Una sin proponer

- **WHEN** un cambio lleva `- Para el siguiente: <fecha> · Pegar enlace de mapas` sin flecha
- **THEN** `rodaja.sh --cierra` sale con error y nombra esa línea
- **AND** el acuerdo queda como estaba

#### Scenario: Propuesta y con su flecha

- **WHEN** la línea lleva `→ clientes-4-pegar-enlace` y ese cambio existe
- **THEN** `rodaja.sh --cierra` cierra como siempre

#### Scenario: Una flecha a un cambio que no existe

- **WHEN** la flecha nombra un cambio que no está ni activo ni archivado
- **THEN** `rodaja.sh --cierra` sale con error y nombra la línea

### Requirement: La línea no cambia lo acordado

`- Para el siguiente:` NO SHALL mover la huella del acuerdo ni contar como ronda del revisor ni en
la medida del juez.

#### Scenario: En un cambio sin lista de tareas

- **WHEN** un cambio sin `tasks.md` gana en su `proposal.md` una `- Para el siguiente:`
- **THEN** la huella del acuerdo y el número de rondas del revisor son los de antes

### Requirement: La regla viaja en cada turno

La regla inyectada en cada turno SHALL decir que lo que pide el owner a mitad, si no es un fallo del
cambio, va al siguiente salvo que lo nombre para este.

#### Scenario: Un turno cualquiera

- **WHEN** el hook inyecta el acuerdo en un repositorio con el kit
- **THEN** la lista de reglas que ningún linter comprueba nombra lo que pide el owner a mitad
