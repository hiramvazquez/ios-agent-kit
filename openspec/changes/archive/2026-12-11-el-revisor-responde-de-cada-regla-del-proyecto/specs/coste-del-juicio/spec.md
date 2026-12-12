## ADDED Requirements

### Requirement: Con normas declaradas, la ronda se anota con el informe del revisor

Con `NORMAS` en `kit.conf`, `rodaja.sh --revisada` SHALL exigir `--informe <fichero>` con el
informe del revisor. NO SHALL anotar la ronda ni mover la marca, y SHALL decir por qué, si falta,
si su `VERDICT:` es otro, si le falta una norma, si un `incumple` no trae `fichero:línea` o si hay
`incumple` con GREEN. La ronda anotada SHALL acabar en `· normas: N, M incumple`.

**Límite declarado.** Comprueba la forma, no la verdad, ni que el informe se copiara tal cual.

#### Scenario: Sin informe

- **WHEN** el proyecto declara `NORMAS` y se marca una ronda sin `--informe`
- **THEN** sale con error, sin anotar la ronda ni mover la marca, y dice cómo invocarlo

#### Scenario: Le falta una norma

- **WHEN** el informe no trae la línea de `R5`
- **THEN** no se anota la ronda y la salida nombra `R5`

#### Scenario: Un incumple con GREEN

- **WHEN** el informe dice `R1 · incumple · A.kt:3 · …` y el veredicto es GREEN
- **THEN** no se anota la ronda

#### Scenario: Un informe completo

- **WHEN** el informe trae las 12 normas, una con `incumple` y su `fichero:línea`, y el veredicto
  es AMBER
- **THEN** la línea de la ronda acaba en `· normas: 12, 1 incumple`

#### Scenario: Un proyecto sin NORMAS

- **WHEN** `kit.conf` no declara `NORMAS` y se marca una ronda sin `--informe`
- **THEN** se anota como antes
