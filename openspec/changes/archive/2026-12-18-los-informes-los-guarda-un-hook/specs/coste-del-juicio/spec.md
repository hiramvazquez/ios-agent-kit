## ADDED Requirements

### Requirement: La ronda del revisor se anota con su informe guardado

En todo proyecto, `rodaja.sh --revisada` SHALL leer `.agent-kit/revisor.txt`, que guarda el hook
(`informes-de-los-agentes`). NO SHALL anotar ni marcar, y SHALL decir por qué, si falta, si su
sha256 no es el de su cabecera, si su `VERDICT:` no es el del argumento o si otra ronda del cambio
ya lo citó. La ronda SHALL acabar en `· informe <huella>`. `--informe` SHALL rechazarse.

**Límite declarado.** El informe no dice de qué cambio es.

#### Scenario: Sin informe guardado

- **WHEN** se marca una ronda y no existe `.agent-kit/revisor.txt`
- **THEN** sale con error, sin anotar la ronda ni mover la marca, y dice que lo guarda el hook

#### Scenario: Un informe tocado después

- **WHEN** el cuerpo de `revisor.txt` ya no da el sha256 de su cabecera
- **THEN** no se anota la ronda

#### Scenario: Otro veredicto

- **WHEN** el informe dice `VERDICT: AMBER` y se marca GREEN
- **THEN** no se anota la ronda, y la salida dice los dos

#### Scenario: El mismo informe dos veces

- **WHEN** la ronda 1 citó `· informe 3fa9c1d2` y se marca la 2 con el mismo `revisor.txt`
- **THEN** no se anota la ronda 2, y dice que ese informe ya se usó

#### Scenario: Un informe bueno en un proyecto sin NORMAS

- **WHEN** `kit.conf` no declara `NORMAS` y `revisor.txt` trae `VERDICT: GREEN`
- **THEN** la ronda se anota con GREEN y acaba en `· informe <huella>`

#### Scenario: Con --informe

- **WHEN** se marca con `--informe .agent-kit/revisor.txt`
- **THEN** sale con error, sin anotar, y dice que el informe lo guarda el hook

## MODIFIED Requirements

### Requirement: Con normas declaradas, la ronda se anota con el informe del revisor

Con `NORMAS` en `kit.conf`, `rodaja.sh --revisada` SHALL comprobar además que el informe guardado
responde de cada norma. NO SHALL anotar la ronda ni mover la marca, y SHALL decir por qué, si le
falta una norma, si un `incumple` no trae `fichero:línea` o si hay `incumple` con GREEN. La ronda
anotada SHALL llevar `· normas: N, M incumple`.

**Límite declarado.** Comprueba la forma, no la verdad.

#### Scenario: Sin informe

- **WHEN** el proyecto declara `NORMAS` y no hay informe guardado
- **THEN** sale con error, sin anotar la ronda ni mover la marca, como en cualquier proyecto

#### Scenario: Le falta una norma

- **WHEN** el informe guardado no trae la línea de `R5`
- **THEN** no se anota la ronda y la salida nombra `R5`

#### Scenario: Un incumple con GREEN

- **WHEN** el informe dice `R1 · incumple · A.kt:3 · …` y el veredicto es GREEN
- **THEN** no se anota la ronda

#### Scenario: Un informe completo

- **WHEN** el informe trae las 12 normas, una con `incumple` y su `fichero:línea`, y el veredicto
  es AMBER
- **THEN** la línea de la ronda lleva `· normas: 12, 1 incumple`

#### Scenario: Un proyecto sin NORMAS

- **WHEN** `kit.conf` no declara `NORMAS`
- **THEN** las normas no se comprueban y la ronda no lleva `· normas:`
