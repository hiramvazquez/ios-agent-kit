## ADDED Requirements

### Requirement: Una norma incumplida en tres sitios o en los tests es MEDIA como mínimo

Una norma escrita del proyecto incumplida en tres sitios o más, o en el código de los tests, SHALL
ser MEDIA como mínimo, aunque no haga daño hoy. Incumplida en uno o dos sitios de producción y sin
daño, SHALL seguir siendo BAJA.

#### Scenario: Tres Views pasan el ViewModel a sus hijos

- **WHEN** `AGENTS.md` dice que la View no pasa el ViewModel a sus composables hijos y tres Views lo
  hacen
- **THEN** el hallazgo es MEDIA

#### Scenario: Una sola View

- **WHEN** solo una View lo hace y no hay daño
- **THEN** el hallazgo es BAJA

#### Scenario: En los tests

- **WHEN** `AGENTS.md` pide probar el ViewModel con un doble de su Logic y un test lo prueba con la
  Logic real
- **THEN** el hallazgo es MEDIA como mínimo

### Requirement: El auditor cuenta la deriva de cada norma declarada

De cada norma de `NORMAS`, el auditor SHALL decir en su lista de reglas en cuántos sitios se incumple
hoy y, si `openspec/deuda.md` tiene una línea de esa norma, cuántos decía. Una norma que el proyecto
asigna al revisor y no está en `NORMAS` SHALL salir como que no la comprueba nadie.

#### Scenario: Una deriva que crece

- **WHEN** `deuda.md` anota la norma `T2` con 1 sitio y hoy se incumple en 20
- **THEN** la lista dice `T2` con 20 sitios y 1 en la anterior

#### Scenario: Una fila «el revisor» sin declarar

- **WHEN** la doc de arquitectura dice que el revisor hace cumplir `R5` y `NORMAS` no trae su
  sección
- **THEN** la lista dice que `R5` no la comprueba nadie
