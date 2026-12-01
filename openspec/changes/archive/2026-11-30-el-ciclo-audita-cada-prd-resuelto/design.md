## Context

`ciclo.sh` decide un paso leyendo solo el disco: los PRDs, los cambios y sus marcas de texto
(`- PRD:`, `- Aprobado por el owner:`, `- En curso:`, `- Aparcado:`, `Depende de:`). No escribe
nada. El orden de hoy: un cambio en curso; el árbol sucio; proponer; aplicar; esperar; terminado.

## Goals / Non-Goals

**Goals:** que la serie no avance sobre un PRD resuelto sin que nadie haya mirado el repositorio
entero, y que un hallazgo alto lo vea el owner antes de seguir.

**Non-Goals:** decidir qué hacer con los hallazgos.

## Decisions

### 1. Las marcas van en el PRD

- **Elegido:** dos líneas en el propio PRD. Es el único fichero que sigue existiendo cuando todos
  sus cambios se han archivado, y ya lleva una marca que lee el ciclo, `Depende de:`.
- **Descartado:** la bitácora. `ciclo.sh` no la lee hoy, y empezar a leerla haría depender el paso
  siguiente de un fichero que el ciclo escribe a mano.
- **Descartado:** el último cambio archivado del PRD. Cuál es el último depende del orden de
  nombre, y una auditoría cubre varios PRDs a la vez.

### 2. Una auditoría para todos los pendientes

El auditor mira el repositorio entero, así que auditar PRD por PRD repetiría el mismo trabajo.
`audita` nombra todos los resueltos sin `- Auditado:`, y quien orquesta escribe la misma línea en
cada uno.

### 3. Dónde va en el orden

Después del cambio en curso y del árbol sucio, porque no se audita a medias. Antes de proponer,
porque el sentido es arreglar antes de construir encima. `espera-auditoría` para el ciclo como
`espera-aprobación`: en `/loop`, deja de programar vueltas.

### 4. Qué es «alto»

Lo que el auditor marca ALTA (trozo B). La línea `- Auditado:` copia su recuento de la última línea
del auditor, `AUDITORÍA: N hallazgos · A altos`.

## Risks / Trade-offs

- **[La primera vuelta tras instalar pide una auditoría de todo lo ya resuelto]** → Es una, no una
  por PRD, y es justo lo que el encargo quería para los PRDs 01 a 05 de ValetLavanderia.
- **[Las marcas son texto]** → Como las demás del ciclo: nada impide escribirlas sin auditar. Es el
  límite declarado de `ciclo.sh`.
