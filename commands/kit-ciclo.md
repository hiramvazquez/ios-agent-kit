---
description: Da el siguiente paso de una serie de PRDs —proponer, aplicar uno, auditar lo resuelto o esperar al owner— y lo deja en la bitácora. Uno por invocación; repítelo con /loop.
---

Resuelve la carpeta de PRDs **un paso cada vez**. Lo que toca lo decide el disco, no tu memoria:

```bash
bash "${CLAUDE_PLUGIN_ROOT}/scripts/ciclo.sh"
```

Haz **exactamente** la acción de su primera línea, nada más, y termina con tu entrada en la
bitácora. Si sale con `❌`, no hay paso: dilo al owner y para. Para encadenar pasos, `/loop /kit-ciclo`: cada vuelta vuelve a preguntar a `ciclo.sh`,
así que da igual que el contexto se compacte o que la sesión sea nueva.

## Lo que el ciclo no hace nunca

- **Escribir la línea de aprobación** (`- Aprobado por el owner: AAAA-MM-DD`). La escribe el owner,
  o tú solo cuando él te lo pide en el chat nombrando los cambios. Sin esa línea no se aplica nada.
  Lo mismo con la de una auditoría vista (`- Auditoría vista por el owner: AAAA-MM-DD`), nombrando
  los PRDs.
- **Empujar, sacar versión ni abrir una PR.** Commitea por la puerta y para ahí.
- **Llevar dos cambios a la vez.** Si `ciclo.sh` da un cambio en curso, es ese.
- **Saltarse una de las paradas** de abajo. Una parada no detiene la serie: aparca ese cambio y
  `ciclo.sh` da el siguiente.

## Cada acción

**`propone <prd>`.** Sigue `${CLAUDE_PLUGIN_ROOT}/docs/FLUJO.md`, «Cuando partes de un PRD»:
el flujo de `openspec-propose` con la ruta del PRD.
- El `proposal.md` lleva la línea `- PRD: <ruta del PRD>`, que es lo que lo une a la serie.
- Si el PRD es largo, propón por trozos, **todos en este mismo paso**, cada uno con la misma
  línea `- PRD:`, y dilo en la bitácora. Un PRD con algún cambio ya no se vuelve a proponer, y
  cuenta como resuelto cuando sus cambios están archivados: un trozo sin proponer se perdería.
- No apruebes nada y no apliques nada.

**`revisa-árbol`.** Hay código sin commitear y ningún cambio en curso; `ciclo.sh` lista los
ficheros. Si son de un cambio que ya archivaste y no llegaste a commitear, termina ese commit:
`/kit-verifica` y commit por la puerta. Si no sabes de qué son, no los toques: para, dilo al
owner y, si estás en `/loop`, deja de programar vueltas. Nunca los aparques ni los guardes en un
stash: no son de ningún cambio del ciclo.

**`audita <prd>…`.** Esos PRDs están resueltos y nadie ha mirado todavía el repositorio entero:
lo que aparezca ahora se arregla antes de construir encima. Una sola auditoría los cubre a todos.
1. `/kit-audita`.
2. Si el informe no acaba en `AUDITORÍA: N hallazgos · A altos`, no escribas `- Auditado:` en
   ningún PRD: deja la entrada de la bitácora con `resultado: sin auditar: <por qué>`, dilo al
   owner y para; si estás en `/loop`, deja de programar vueltas. Sin marca, la vuelta siguiente
   pediría otra vez la misma auditoría.
3. Si acaba así, **primero la entrada de la bitácora**, con los hallazgos ALTA: es lo que verá el
   owner si la vuelta siguiente da `espera-auditoría`, aunque sea en otra sesión. **Después**, al
   final de cada PRD que nombra `ciclo.sh` y en una línea propia,
   `- Auditado: AAAA-MM-DD · N hallazgos, A altos`, con los números de esa línea. En este orden:
   un corte entre los dos repite la auditoría; al revés, perdería los ALTA.
4. No arregles nada: qué se arregla lo decide el owner, y entra con su propio cambio.

**`espera-auditoría <prd>…`.** La auditoría de esos PRDs dio algún hallazgo alto. Enséñale al
owner los ALTA de la entrada `audita` de la bitácora —si no la hay, o no los lleva, dile que el
informe se perdió y que `/kit-audita` lo vuelve a sacar— y di cómo se sigue: la línea
`- Auditoría vista por el owner: AAAA-MM-DD` en cada PRD que nombra `ciclo.sh`. Escribirla dice
que los ha visto, no que estén arreglados. No hay nada más que hacer sin el owner; si estás en
`/loop`, deja de programar vueltas.

**`espera-aprobación`.** Enseña la lista que da `ciclo.sh` y di cómo se aprueba: la línea
`- Aprobado por el owner: AAAA-MM-DD` en el `proposal.md` de cada cambio. No hay nada más que
hacer sin el owner; si estás en `/loop`, deja de programar vueltas.

**`aplica <cambio>`.** El flujo de siempre, con la ruta del cambio en cada pieza:
0. Si aún no la lleva, añade `- En curso: AAAA-MM-DD` al final de su `tasks.md`, o de su
   `proposal.md` si no lleva lista, **antes de tocar nada**.
1. Aplicar sus tareas (`openspec-apply-change`).
2. `/kit-verifica`.
3. Antes de la primera ronda, la línea de presupuesto que pide `/kit-revisa`.
4. `/kit-revisa`, marcando cada ronda con su veredicto.
5. `/kit-estado`: si dice «juez indicado», `/kit-acepta`.
6. Cerrar con `rodaja.sh --cierra` como dice `${CLAUDE_PLUGIN_ROOT}/docs/FLUJO.md`, en «Archivar»,
   y archivar (`openspec-archive-change`, con su sincronización de specs). Después, la entrada de
   la bitácora y el commit por la puerta: stageando por nombre, y en comandos separados de la
   verificación.

Un cambio largo puede ocupar varias vueltas. Termina cuando el contexto lo pida: `ciclo.sh` te
devolverá el mismo cambio, porque lleva la línea `- En curso:`.

**`terminado`.** Resume la serie desde la bitácora: lo archivado, con sus commits (los da
`git log --format='%h %s' -- openspec/ciclo.md`), y lo aparcado,
con su motivo y su stash. Si estás en `/loop`, deja de programar vueltas.

## Cuándo se aparca

Se aparca justo donde el kit reserva la decisión al owner:
- `/kit-verifica` no se pone en verde tras dos intentos de arreglo;
- un RED del revisor que no se resuelve dentro del presupuesto;
- un presupuesto agotado con un arreglo que cambia el código y nadie ha revisado;
- un DEVUELTO del producto o un ACUERDO-ROTO del juez;
- aplicar exige cambiar el alcance del acuerdo;
- `/kit-verifica` avisa de un duplicado nuevo que toca el cambio.

Lo que arreglas dentro del presupuesto no se aparca: un AMBER de prosa o de pruebas, o una
verificación que se pone en verde al segundo intento. Tampoco el aviso de «presupuesto agotado»
que da `--revisada` sobre una ronda GREEN, ni sobre un AMBER cuyo arreglo no toca el código: solo
aparca si queda un arreglo que cambie el código y nadie haya revisado.

**Cómo se aparca:**
1. Añade `- Aparcado: <motivo en una línea>` al final del `tasks.md` del cambio, o de su
   `proposal.md` si no lleva lista.
2. Guarda el código en un stash, para que el siguiente no lo herede. Los comandos los da
   `ciclo.sh`, con la misma lista de lo que no es código con la que mira el árbol: el acuerdo, el
   estado del kit y de Claude Code, y la carpeta de PRDs se quedan donde están. Ejecuta los dos
   que imprime, tal cual:
   ```bash
   bash "${CLAUDE_PLUGIN_ROOT}/scripts/ciclo.sh" --aparcar openspec/changes/<cambio>
   ```
   El primero solo saca del índice lo stageado en esas rutas, sin tocar el disco: lo que hubiera
   stageado ahí queda sin stagear.
3. No commitees nada de ese cambio.

El owner lo desaparca borrando la línea y recuperando el stash. Antes del `git stash pop`,
conviene mirar qué lleva: `git stash show --include-untracked --name-only stash@{N}`.

## La bitácora

Al final de cada paso, añade una entrada al final de `openspec/ciclo.md`; en un paso que commitea,
justo antes del commit, para que vaya en él. Créalo si no existe.
Nunca reescribas las anteriores.

```markdown
## AAAA-MM-DD HH:MM · <acción> · <prd> → <cambio>
- resultado: propuesto | esperando aprobación | auditado: N hallazgos, A altos | sin auditar: <por qué> | esperando al owner: auditoría con altos | archivado | aparcado: <motivo> (stash «kit-ciclo aparcado: <cambio>»)
- rondas: revisor N (veredictos) · juez N (veredicto)      ← solo en `aplica`
- nota: lo que el siguiente paso necesite saber, en una línea
```

En `audita`, la cabecera lleva los PRDs y ningún cambio, y debajo de la nota va una línea por
hallazgo ALTA: ``- ALTA: <qué rompe> — `fichero:línea` ``. La bitácora se commitea: en un
repositorio público, esos ALTA se publican antes de estar arreglados.

Va en el commit del paso cuando lo hay, sin su sha: una entrada no puede citar el commit que la
trae, y es ese. Está en `openspec/`, así que escribirla no invalida la
firma.
