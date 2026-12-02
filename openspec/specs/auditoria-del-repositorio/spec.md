# auditoria-del-repositorio Specification

## Purpose

Que alguien mire el repositorio entero contra sus propias reglas, buscando lo que una rodaja o un
acuerdo no pueden enseñar, y lo diga sin decidir por el owner.

## Requirements

### Requirement: El auditor mira el repositorio entero contra sus reglas

El auditor SHALL trabajar con contexto fresco sobre el repositorio entero, no sobre un diff. SHALL
correr las comprobaciones mecánicas del proyecto antes de leer, y SHALL convertir sus reglas
escritas (`AGENTS.md`, `CLAUDE.md` y su doc de arquitectura) en una lista que comprueba sobre todo
el código.

#### Scenario: Una regla del proyecto rota en un cambio ya archivado

- **WHEN** una regla de `AGENTS.md` se incumple en código que ya pasó su revisión
- **THEN** el auditor la nombra con su `fichero:línea`

### Requirement: El auditor busca lo que una rodaja no ve

El auditor SHALL buscar ciclos de vida sin dueño, errores tragados, configuración como superficie
de seguridad, invariantes de dinero y de datos con la configuración equivocada o desfasada, y deuda
anotada en acuerdos archivados que los cambios siguientes empeoraron.

#### Scenario: Una competencia sin la opción por defecto

- **WHEN** un precio se elige como el mínimo entre ofertas y «sin oferta» no entra en la comparación
- **THEN** el auditor lo nombra como hallazgo, con el caso que cobra de más

#### Scenario: Un catch mudo repartido entre cambios

- **WHEN** dos cambios archivados añadieron cada uno un `catch` que no relanza ni deja rastro
- **THEN** el auditor los nombra, aunque ninguna rodaja los contuviera juntos

### Requirement: El auditor informa y no decide

El auditor SHALL devolver hallazgos numerados por gravedad —ALTA, MEDIA o BAJA—, cada uno con
`fichero:línea` y el caso que lo rompe, y SHALL marcar como hipótesis lo que no haya reproducido.
SHALL terminar con `AUDITORÍA: N hallazgos · A altos`. NO SHALL editar código, escribir en el
acuerdo ni dar un veredicto de commit.

#### Scenario: Un repositorio sin problemas

- **WHEN** el auditor no encuentra nada que rompa
- **THEN** su última línea dice `AUDITORÍA: 0 hallazgos · 0 altos`, o los opcionales que haya con
  `0 altos`

### Requirement: Las reglas del lenguaje entran en la lista del auditor

El auditor SHALL leer la skill del kit de cada lenguaje del repositorio —`kotlin-compose` si hay
`.kt`, `swift-swiftui` si hay `.swift`— y SHALL meter sus reglas en su lista de reglas, por debajo
de las del proyecto: donde discrepen, SHALL ganar las del proyecto. Las de nombres y forma NO SHALL
ser hallazgos.

#### Scenario: Una app KMP con su app de iOS en Swift

- **WHEN** el repositorio tiene `.kt` y `.swift`
- **THEN** el auditor lee las dos skills y comprueba sus reglas sobre el código de cada lenguaje

#### Scenario: Una regla del proyecto que discrepa

- **WHEN** el `AGENTS.md` del proyecto permite algo que la skill desaconseja
- **THEN** el auditor no lo da como hallazgo
