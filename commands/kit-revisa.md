---
description: Revisa la rodaja pendiente — lo que ha cambiado desde la última revisión, no el cambio entero.
---

**Antes de la primera ronda, declara el presupuesto en el acuerdo**, al final de `tasks.md` —o
de `proposal.md` si el cambio no lleva lista—, con esta línea exacta:

```markdown
- Presupuesto del revisor: 2 rondas
```

Cuántas, las que da a su tipo la tabla de `${CLAUDE_PLUGIN_ROOT}/docs/FLUJO.md`, «Cuántas
rondas merece esto». El tipo es la línea `- Tipo:` del `proposal.md`, que el owner aprobó con el
resto; otra cifra, solo si la decide él. **Si el `proposal.md` no la lleva**, decide el tipo con
el criterio de esa tabla, escribe la línea en el `proposal.md` y díselo al owner antes de la
primera ronda. No bloquea. Si ya hubo alguna, no la añadas por tu cuenta: el kit lee el
`proposal.md` tocado después de la ronda 1 como un acuerdo que cambió, y da el juez por indicado.
Díselo al owner.

El kit anota cada ronda al marcarla, te dice cuándo se agota y, sin presupuesto, cuántas da su
tipo; `/kit-estado` enseña en cuál va cada cambio y su tipo.

Lanza el sub-agente `reviewer` sobre **la rodaja pendiente**: lo que ha cambiado desde la
última revisión marcada, no el cambio completo.

**No ejecutes `rodaja.sh` aquí.** Lo hace el revisor dentro de su propio contexto, que es donde
hace falta el diff. Ejecutarlo antes lo vuelca también en esta conversación, donde se queda para
siempre, y el diff se acaba pagando dos veces.

Dile qué cambio se está implementando —por su ruta— y que corra él la rodaja **de ese cambio**,
el informe de `/kit-verifica`, su `proposal.md`, la skill del kit de cada lenguaje que traiga la
rodaja, las normas del proyecto con `reglas.sh --normas` y las líneas `Contraste:` de su `design.md`,
cada una contra el fichero de la referencia que cita, que está donde dice `doc-paquetes.sh`. Su pregunta es **¿esto rompe algo?** —
corrección, seguridad o un requisito explícito del encargo—, y la segunda, acotada a su rodaja, si
saca una regla de negocio de su capa o incumple una norma escrita. El criterio y el bloque `NORMAS:`
de su informe están en `${CLAUDE_PLUGIN_ROOT}/agents/reviewer.md`.

## Qué hacer con lo que devuelva, antes de tocar nada

Un veredicto no es una lista de tareas. Para cada hallazgo, decide **en este orden**:

1. **¿Cuál es la causa?** Si dos hallazgos tienen la misma, se arregla una vez, no dos.
2. **¿Se puede restar?** Borrar lo que sobra cierra más hallazgos que añadir lo que falta.
3. **¿Hace falta un fichero nuevo?** Casi nunca. Un hallazgo no lo justifica por sí solo: se
   arregla donde vive el defecto.

El modo de fallo caro no es el hallazgo: es que **tu arreglo fabrique el siguiente**. Si la
segunda ronda solo devuelve redacción, para y que decida el owner; el kit te avisa cuando una
ronda agota el presupuesto.

**Marca en cuanto llegue el veredicto, antes de arreglar nada**, con su veredicto y la misma ruta:

```bash
bash "${CLAUDE_PLUGIN_ROOT}/scripts/rodaja.sh" --revisada openspec/changes/<nombre> GREEN|AMBER|RED
```

Eso anota la ronda en el acuerdo y, salvo con RED, pone la marca sobre lo que vio el revisor.
Lo que arregles después entra en la rodaja siguiente. El informe no lo copias tú: lo guarda un hook
en `.agent-kit/revisor.txt` al terminar el revisor, y no te deja escribirlo. `--revisada` lo lee de
ahí, y no anota ni marca si falta, si su veredicto no es el que le das o si ya lo usó otra ronda.
El hook lo guarda en el repositorio donde se abrió la sesión: para revisar un cambio de otro, abre
la sesión allí. Si el proyecto declara `NORMAS` y el informe no responde de cada una, tampoco
anota, y dice qué falta. No lo completes tú: pide al mismo revisor que repita su informe entero, no
solo lo que faltaba, porque el hook guarda su último mensaje.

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
