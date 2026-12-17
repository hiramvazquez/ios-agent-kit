# modelo-por-cambio Specification

## Purpose

Que la sesión que aplica un cambio use el modelo que su tipo pide, y no el que había abierto: Sonnet
donde basta, Opus donde equivocarse cuesta. El kit lo recomienda; el owner elige.

Lo que **no** pretende: cambiar el modelo por su cuenta, repartir un cambio entre modelos, ni tocar
el de los agentes del kit, que siguen en Opus.

## Requirements

### Requirement: El modelo de cada tipo vive en la tabla de rondas

La tabla «Cuántas rondas merece esto» de `docs/FLUJO.md` SHALL llevar el modelo recomendado de cada
tipo: Sonnet para `dominio`, `interfaz` y `prosa`, y Opus para `transversal`. Es el único sitio:
`ciclo.sh` SHALL leerlo de ahí, como ya lee las rondas.

#### Scenario: Se cambia en la tabla

- **WHEN** la tabla pasa `interfaz` a Opus
- **THEN** `ciclo.sh` recomienda Opus para un cambio de interfaz, sin tocar ningún script

### Requirement: `ciclo.sh` recomienda el modelo al aplicar

En la acción `aplica`, `ciclo.sh` SHALL imprimir el modelo recomendado para la sesión: el de su
tipo, u Opus si el `proposal.md` lleva `- Toca: seguridad` o `- Toca: dinero`. Sin `- Tipo:`, o con
un tipo que no está en la tabla, NO SHALL recomendar nada. NO SHALL cambiar el modelo de la sesión.

#### Scenario: Un cambio de dominio

- **WHEN** el cambio que toca aplicar lleva `- Tipo: dominio` y ninguna `- Toca:`
- **THEN** `ciclo.sh` recomienda Sonnet, y nombra el tipo

#### Scenario: De dominio, pero toca la sesión

- **WHEN** el cambio lleva `- Tipo: dominio` y `- Toca: seguridad`
- **THEN** `ciclo.sh` recomienda Opus, y nombra «seguridad»

#### Scenario: Sin tipo

- **WHEN** el cambio no lleva `- Tipo:`
- **THEN** `ciclo.sh` no recomienda ningún modelo
