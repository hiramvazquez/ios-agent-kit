---
description: Revisa la rodaja pendiente — lo que ha cambiado desde la última revisión, no el cambio entero.
---

**Antes de la primera ronda, declara el presupuesto en el acuerdo**, al final de `tasks.md` —o
de `proposal.md` si el cambio no lleva lista—, con esta línea exacta:

```markdown
- Presupuesto del revisor: 2 rondas
```

Cuántas, lo dice la tabla de `${CLAUDE_PLUGIN_ROOT}/docs/FLUJO.md`, bajo «rondas a
presupuestar»: decide por lo que se pone bajo juicio, no por el tamaño. El kit anota cada ronda
al marcarla y te dice cuándo se agota; `/kit-estado` enseña en cuál va cada cambio.

Lanza el sub-agente `reviewer` sobre **la rodaja pendiente**: lo que ha cambiado desde la
última revisión marcada, no el cambio completo.

**No ejecutes `rodaja.sh` aquí.** Lo hace el revisor dentro de su propio contexto, que es donde
hace falta el diff. Ejecutarlo antes lo vuelca también en esta conversación, donde se queda para
siempre, y el diff se acaba pagando dos veces.

Dile qué cambio se está implementando —por su ruta— y que corra él la rodaja **de ese cambio**,
el informe de `/kit-verifica`, su `proposal.md` y la skill del kit de cada lenguaje que traiga la
rodaja. Su única pregunta es **¿esto rompe algo?** — corrección, seguridad o un requisito
explícito del encargo.

## Qué hacer con lo que devuelva, antes de tocar nada

Un veredicto no es una lista de tareas. Para cada hallazgo, decide **en este orden**:

1. **¿Cuál es la causa?** Si dos hallazgos tienen la misma, se arregla una vez, no dos.
2. **¿Se puede restar?** Borrar lo que sobra cierra más hallazgos que añadir lo que falta.
3. **¿Hace falta un fichero nuevo?** Casi nunca. Un hallazgo no lo justifica por sí solo: se
   arregla donde vive el defecto.

El modo de fallo caro no es el hallazgo: es que **tu arreglo fabrique el siguiente**. Si la
segunda ronda solo devuelve redacción, para y que decida el owner; el kit te avisa cuando una
ronda agota el presupuesto.

**Marca en cuanto llegue el veredicto, antes de arreglar nada**, con su veredicto y la misma
ruta:

```bash
bash "${CLAUDE_PLUGIN_ROOT}/scripts/rodaja.sh" --revisada openspec/changes/<nombre> GREEN|AMBER|RED
```

Eso anota la ronda en el acuerdo y, salvo con RED, pone la marca sobre lo que vio el revisor.
Lo que arregles después entra en la rodaja siguiente.

- **Con RED** la ronda se anota y la marca no se mueve: se arregla y se vuelve a pasar, y lo
  rechazado entra otra vez entero.
- **Con GREEN o AMBER, si tu arreglo cambió lo que hace el código que se entrega**, ese arreglo
  no lo ha visto nadie: pasa la rodaja siguiente antes de archivar. Corregir pruebas o prosa no
  obliga. Es el mismo eje que el tope del juez, en `${CLAUDE_PLUGIN_ROOT}/agents/aceptacion.md`.

**Úsalo al cerrar cada tarea de `tasks.md`, no al final del cambio.** Revisar al final
significa revisar todo, y volver a revisarlo todo en cada vuelta. Un hallazgo tardío además
llega cuando el contexto se perdió y cuando devolver una cosa devuelve las que vinieran
detrás.

**Este es el paso obligatorio antes de archivar.** `/kit-acepta` pregunta otra cosa —si es lo
acordado— y es opcional: cuándo merece pagarlo lo dice él. Lo que arregles después de la última
ronda se declara al cerrar, como dice `${CLAUDE_PLUGIN_ROOT}/docs/FLUJO.md`, en «Archivar».
