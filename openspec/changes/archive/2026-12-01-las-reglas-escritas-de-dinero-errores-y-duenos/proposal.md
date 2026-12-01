# Lo que se escribe antes del código: la configuración mal, los errores y los dueños

- PRD: openspec/prd/auditoria.md
- Trozo: F de seis (A; B; C; D; E; F), el último del orden.
- Aprobado por el owner: 2026-12-01

## Why

Dos de los hallazgos de la auditoría de ValetLavanderia se habrían evitado antes de escribir
código:
- **La oferta que cobra de más.** El PRD no tenía el caso de un precio normal por debajo del
  especial, y la propuesta tampoco lo añadió. El juez no podía echarlo de menos, porque solo
  compara con lo escrito.
- **Los `catch` mudos y los ViewModels que sobreviven a la sesión.** Son dos reglas de cómo se
  escribe Kotlin en el proyecto que no estaban en ningún sitio que el agente lea al escribir.

## What Changes

- **`plantillas/openspec-config.yaml.ejemplo`**, en las reglas de la propuesta: una que toca dinero,
  permisos o borrado de datos incluye al menos un escenario con la configuración equivocada o
  desfasada.
- **`skills/kotlin-compose/SKILL.md`**: una sección «Del kit», con dos reglas que no salen de una
  guía oficial sino de un fallo real, que cada una cita:
  - un `catch` que no relanza deja rastro en el registro de errores del proyecto, o, si aún no lo
    tiene, en un punto único que lo recibirá después, nunca en silencio;
  - todo ámbito, almacén de ViewModels, conexión o suscripción tiene un dueño que lo crea y lo
    destruye, escrito en la doc de arquitectura del proyecto; no vale «lo destruye Compose al salir
    de la composición» si el dueño real vive más.
- **La spec `skills-de-lenguaje`**: una regla cita su guía oficial o, en «Del kit», el fallo real
  que la motiva.
- `docs/PIEZAS.md`, en la sección de la skill.

## Capabilities

### New Capabilities

### Modified Capabilities
- `skills-de-lenguaje`: una regla puede citar un fallo real en vez de una guía, en su sección
  aparte.
- `preparacion-del-proyecto`: la plantilla de OpenSpec pide escenarios con la configuración mal.

## Fuera de alcance

- Cambiar las reglas de propuesta de este repositorio, que no tiene dinero ni permisos de usuario.
- Que el juez exija esos escenarios: la regla vive en la plantilla del proyecto, y el juez ya marca
  como NO VERIFICABLE lo que no se puede comprobar.
- Reglas de Swift: este trozo es de `kotlin-compose`.

## Criterios de aceptación

- [ ] La plantilla de OpenSpec lleva la regla en `rules.proposal`, y el fichero sigue siendo YAML
      válido: `python3 -c 'import yaml…'` o `openspec validate` en un proyecto de prueba.
- [ ] `kotlin-compose` lleva la sección «Del kit» con las dos reglas, y cada una cita el hallazgo de
      la auditoría que la motiva: `grep`.
- [ ] Las reglas de antes siguen con su enlace a una guía oficial.
- [ ] `claude plugin validate --strict .` y `scripts/autocomprueba.sh`, en verde.

## Impact

- **Cambia**: `plantillas/openspec-config.yaml.ejemplo`, `skills/kotlin-compose/SKILL.md`,
  `docs/PIEZAS.md`.
- **Quien usa el kit**: un proyecto nuevo trae la regla; uno de antes la copia a su
  `openspec/config.yaml` si la quiere. La skill, dos reglas más al escribir Kotlin.
- **Juez**: no toca `scripts/`, así que no pasa ronda.
