## ADDED Requirements

### Requirement: Dice el tipo de cada cambio activo

Si el `proposal.md` de un cambio activo lleva `- Tipo:`, la línea del revisor de `/kit-estado`
SHALL decir el tipo y, cuando no hay presupuesto declarado o es otro, la cifra de la tabla para ese
tipo. SHALL leerlos con la misma función y la misma tabla que `rodaja.sh --revisada`, y SHALL
seguir sin escribir nada.

**Límite declarado.** Una línea de tipo con otra forma no se reconoce, y `/kit-estado` no avisa.

#### Scenario: Un cambio con tipo y sin presupuesto

- **WHEN** un cambio activo lleva `- Tipo: interfaz` y ninguna línea de presupuesto
- **THEN** `/kit-estado` dice el tipo y que la tabla le da 3 rondas
- **AND** `git status --porcelain` no cambia

#### Scenario: Un presupuesto distinto del de su tipo

- **WHEN** un cambio activo lleva `- Tipo: transversal`, `- Presupuesto del revisor: 2 rondas` y
  la ronda 1 anotada
- **THEN** `/kit-estado` dice ronda 1 de 2, el tipo y que la tabla le da 4

#### Scenario: Un cambio sin tipo

- **WHEN** un cambio activo no lleva `- Tipo:`
- **THEN** la línea del revisor es la de antes de este requisito
