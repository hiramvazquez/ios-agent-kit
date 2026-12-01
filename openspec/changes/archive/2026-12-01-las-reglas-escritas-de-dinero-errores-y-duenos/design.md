## Context

`kotlin-compose` tiene una regla por línea, cada una con el enlace a la sección de la guía oficial
que resume, y la spec `skills-de-lenguaje` lo exige. Las dos reglas del encargo no salen de una
guía: las guías de corrutinas dicen que se capturen excepciones concretas y se relance la
cancelación, no que se registren, y la de ViewModels dice que viven lo que su dueño, no dónde se
escribe quién es.

## Goals / Non-Goals

**Goals:** que las dos reglas estén donde el agente las lee al escribir Kotlin, sin mezclarlas con
las que resumen una guía.

**Non-Goals:** convertir la skill en las reglas de un proyecto.

## Decisions

### 1. Una sección aparte, y la spec lo dice

- **Elegido:** una sección «Del kit: lo que cazó una auditoría» al final, como hoy van aparte las
  que dependen del `ViewModel` de Android. Cada regla cita el hallazgo real —ValetLavanderia, con
  su fichero— en vez de un enlace, y la spec se modifica para permitirlo solo ahí.
- **Descartado:** estirar una guía para que parezca decirlo. Sería citar una fuente que no lo dice.
- **Descartado:** dejarlas solo en la doc de cada proyecto. El fallo fue que no estaban donde se
  escribe el código.

### 2. La regla de las propuestas, en la plantilla

Va en `rules.proposal` de `plantillas/openspec-config.yaml.ejemplo`, junto a la de los criterios
comprobables: es una regla de cómo se escribe un acuerdo, y OpenSpec la da al agente al proponer.

## Risks / Trade-offs

- **[Una regla del kit que no vale para un proyecto]** → Ganan las reglas del proyecto, como ya dice
  la skill en su última sección.
