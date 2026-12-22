---
description: Da el siguiente paso de una serie de PRDs —proponer, aplicar uno, auditar lo resuelto o esperar al owner— y lo deja en la bitácora. Uno por invocación; repítelo con /loop.
---

Resuelve la carpeta de PRDs **un paso cada vez**. Lo que toca lo decide el disco, no tu memoria:

```bash
bash "${CLAUDE_PLUGIN_ROOT}/scripts/ciclo.sh"
```

Haz **exactamente** la acción de su primera línea, nada más, y termina con tu entrada en la
bitácora. Un `⚠ DESIGN_SYSTEM nombra «…», que no existe tal cual` debajo no cambia el paso, pero
díselo al owner al terminar: o es una errata de `kit.conf` —también de mayúsculas—, y el PRD del
design system no se está comprobando, o es un design system por escribir, que bloquea las pantallas. Si sale con `❌`, no hay paso: dilo al owner y para. Para encadenar pasos, `/loop /kit-ciclo`: cada vuelta vuelve a preguntar a `ciclo.sh`,
así que da igual que el contexto se compacte o que la sesión sea nueva.

## Lo que el ciclo no hace nunca

- **Escribir la línea de aprobación** (`- Aprobado por el owner: AAAA-MM-DD`). La escribe el owner,
  a mano o tecleando `/ios-agent-kit:kit-aprueba <cambio>…`, y tú nunca, ni aunque te lo pida
  nombrando los cambios: dale ese comando con ellos, y con el prefijo, porque sin él Claude Code no
  lo reconoce. Tampoco lo invoques tú, aunque te lo pida: lo teclea él. Sin esa línea no se aplica
  nada.
- **Escribir la de una auditoría vista** (`- Auditoría vista por el owner: AAAA-MM-DD`). La escribe
  el owner, o tú solo cuando él te lo pide en el chat nombrando los PRDs.
- **Dibujar una maqueta, ni escribir en un PRD una línea `- Maqueta:` o un «no aplica».** Los
  escribe el owner, o tú solo cuando él te lo pide en el chat nombrando el PRD: un «no aplica» es
  una decisión de producto.
- **Empujar, sacar versión ni abrir una PR.** Commitea por la puerta y para ahí.
- **Llevar dos cambios a la vez.** Si `ciclo.sh` da un cambio en curso, es ese.
- **Saltarse una de las paradas** de abajo. Una parada no detiene la serie: aparca ese cambio y
  `ciclo.sh` da el siguiente.

## Cada acción

**`propone <prd>`.** Sigue `${CLAUDE_PLUGIN_ROOT}/docs/FLUJO.md`, «Cuando partes de un PRD»:
el flujo de `openspec-propose` con la ruta del PRD.
- El `proposal.md` lleva la línea `- PRD: <ruta del PRD>`, que es lo que lo une a la serie, y
  junto a ella `- Tipo: <tipo>`, con el que le dé el criterio de «Cuántas rondas merece esto», en
  el mismo `FLUJO.md`. De él sale el presupuesto del revisor, y el owner lo aprueba con el resto.
  Si el cambio toca seguridad o dinero, también `- Toca: seguridad`, `- Toca: dinero` o las dos,
  como dice esa sección: piden Opus para aplicarlo.
- Si el PRD es largo, propón por trozos, **todos en este mismo paso**, cada uno con la misma
  línea `- PRD:`, y dilo en la bitácora. Un PRD con algún cambio ya no se vuelve a proponer, y
  cuenta como resuelto cuando sus cambios están archivados: un trozo sin proponer se perdería.
- Si el PRD lleva `Pantallas:`, copia a la propuesta las líneas `- Maqueta:` de las pantallas que
  construye ese cambio, también las de «no aplica», y escribe un criterio de aceptación por cada
  pantalla y estado con maqueta, citándola por su ruta. Los PRDs de «esperan maqueta:» no los
  propongas: les falta lo que dice esa lista.
- Después de escribir las tareas, sigue `/ios-agent-kit:kit-telefono <cambio>`: su última sección es
  la prueba en el teléfono.
- No apruebes nada y no apliques nada.
- Si debajo sale `⚠ el PRD repite secciones:`, no lo propongas: sus dos mitades pueden decir cosas
  distintas, y la propuesta escogería una sin que nadie lo decida. Enséñale al owner esos títulos,
  que el PRD lo arregla él, deja la entrada con `resultado: sin proponer: repite secciones` y para;
  si estás en `/loop`, deja de programar vueltas.

**`revisa-árbol`.** Hay código, o un archivado, sin commitear y ningún cambio en curso; `ciclo.sh` lista los
ficheros. Si son de un cambio que ya archivaste y no llegaste a commitear, termina ese commit:
`/kit-verifica` y commit por la puerta. Si son de uno que espera al owner —sale debajo, en «esperan
al owner:»—, su vuelta se cortó al acabar sus tareas: haz lo que falte de los pasos 2 a 4 de
`aplica`, con el RED de su última ronda arreglado y revisado otra vez si lo hay, y commitea sin
archivar, como allí. Si no sabes de qué son, no los toques: para, dilo al
owner y, si estás en `/loop`, deja de programar vueltas. Nunca los aparques ni los guardes en un
stash: no son de ningún cambio del ciclo.

**`audita <prd>…`.** Esos PRDs piden una ronda de auditoría: están resueltos y nadie ha mirado
el repositorio entero desde entonces, o se archivó el arreglo de su última ronda. Lo que aparezca
ahora se arregla antes de construir encima, y una sola auditoría los cubre a todos. Debajo de
`audita`, `ciclo.sh` da una línea por PRD: `ronda <n> de <prd>`, con ` · con tope` desde la tercera.
1. `/kit-audita`, sin decirle al auditor la ronda.
2. Si el informe no acaba en `AUDITORÍA: N hallazgos · A altos · M medias · E etiquetadas`, no
   escribas ni deuda, ni arreglos, ni `- Auditado:`: deja la entrada de la bitácora con
   `resultado: sin auditar: <por qué>`, dilo al owner y para; si estás en `/loop`, deja de
   programar vueltas. Sin marca, la vuelta siguiente pediría otra vez la misma auditoría.
3. Si acaba así, qué abre cambio y qué va a la deuda lo dice la tabla de `/kit-audita`, y se
   escribe en este orden:
   1. **La entrada de la bitácora**, con los hallazgos ALTA: es lo que verá el owner si la vuelta
      siguiente da `espera-auditoría`, aunque sea en otra sesión.
   2. **`openspec/deuda.md`**, como dice `/kit-audita`.
   3. **Los arreglos**, propuestos sin aprobar ni aplicar. Cada uno lleva `- PRD: <prd>` y
      `- Corrige: ronda <n>`, con la `n` que dio `ciclo.sh`; detrás del número cabe texto
      (`- Corrige: ronda 2 · auditoría del AAAA-MM-DD`). Nunca un PRD de corrección. Y, como en
      `propone`, su `- Tipo:` y, si arregla algo de seguridad o de dinero, su `- Toca:`.
   4. **`- Auditado:`** al final de cada PRD que nombra `ciclo.sh`, en una línea propia:
      `- Auditado: AAAA-MM-DD · N hallazgos, A altos, M medias, E etiquetadas`, con las cifras de
      la línea `AUDITORÍA:`. Si hay arreglos, el PRD de los arreglos va el último: un corte a mitad
      de este paso lo deja sin su ronda, y `ciclo.sh` da `cierra-auditoría` en vez de repetirla.

   Un corte antes del 3 repite la auditoría, y no pierde nada: lo que ya entró en la deuda no se
   duplica, porque el auditor la lee. Uno con algún arreglo ya propuesto no la repite: `ciclo.sh`
   da `cierra-auditoría`. Al revés, un corte entre el 4 y el 3 perdería los arreglos.
4. Con varios PRDs en la misma auditoría:
   - la columna `con tope` de la tabla vale solo si todos van `con tope`: uno en su primera ronda
     trae código que nadie ha auditado;
   - los arreglos son del PRD con la ronda más baja y, si empatan, del primero que nombra `audita`;
   - todos ganan su `- Auditado:`, con las mismas cifras.
5. No apliques nada: un arreglo espera la aprobación del owner, como cualquier cambio. Mientras
   está activo su PRD no está resuelto, y lo que depende de él espera. Una MEDIA no para la serie,
   tampoco la etiquetada: solo un ALTA da `espera-auditoría`.

**`cierra-auditoría <prd>…`.** Una auditoría de esos PRDs se cortó con algún arreglo ya propuesto
y sin su `- Auditado:`; debajo, `ronda <n> de <prd>`. No la repitas, que duplicaría los arreglos:
ciérrala con la última entrada `audita` de la bitácora, que se escribió la primera.
1. Si no está, o no trae las cuatro cifras, no escribas nada: dilo al owner y para; si estás en
   `/loop`, deja de programar vueltas.
2. Propón los arreglos de su nota que todavía no estén, con `- PRD:` y `- Corrige: ronda <n>`, y
   `- Tipo:` y `- Toca:` como en `audita`.
3. Escribe `- Auditado:` con sus cifras al final de cada PRD que nombra su cabecera, no solo de
   los que da `ciclo.sh`, y el de los arreglos el último. Sáltate el que ya tenga como última la
   línea de esta auditoría, con su fecha y sus cifras: la dejó escrita el corte.
4. Deja una entrada `cierra-auditoría` en la bitácora, con las mismas cifras y lo que faltaba.

**`espera-auditoría <prd>…`.** La última ronda de esos PRDs dio algún hallazgo alto. Enséñale al
owner los ALTA de la entrada `audita` de la bitácora —si no la hay, o no los lleva, dile que el
informe se perdió y que `/kit-audita` lo vuelve a sacar— y di cómo se sigue: la línea
`- Auditoría vista por el owner: AAAA-MM-DD` en cada PRD que nombra `ciclo.sh`, debajo de su última
`- Auditado:`: la de una ronda anterior no cubre esta. Escribirla dice que los ha visto, no que
estén arreglados. No hay nada más que hacer sin el owner; si estás en
`/loop`, deja de programar vueltas.

**`espera-aprobación`.** Enseña la lista que da `ciclo.sh`, con la orden de cada uno tal cual, y di
cómo se aprueba: tecleando la de cada cambio que apruebe, o escribiendo él la línea
`- Aprobado por el owner: AAAA-MM-DD` al final del `proposal.md` de cada uno. No hay nada más que
hacer sin el owner; si estás en `/loop`, deja de programar vueltas.

**`espera-owner <cambio>…`.** A esos cambios solo les quedan pruebas o tareas del owner, y no hay
otro paso. Enséñale lo que espera —`/kit-estado` lo da lo primero, y `ciclo.sh`, debajo, en «esperan
al owner:»— y cómo se contesta, que está en `${CLAUDE_PLUGIN_ROOT}/docs/FLUJO.md`, «Lo que espera
del owner». Si alguna sale con «falla sin cambio», sigue `/ios-agent-kit:kit-telefono <ese cambio>`:
propone el cambio ligado que la arregla y añade su `→` al resultado. El ligado espera la aprobación
del owner, como cualquiera; la falla no se arregla dentro del cambio que falló. En lo demás, no
archives nada: con su respuesta, `ciclo.sh` vuelve a dar el cambio como `aplica`. Si estás en
`/loop`, deja de programar vueltas.

**`espera-maqueta <prd>…`.** A esos PRDs les falta algo de su maqueta, y no hay otro paso. Enseña la
lista «esperan maqueta:» de `ciclo.sh`, con lo que falta a cada uno, pantalla por pantalla y estado
por estado, y di cómo se completa:
- cada estado, su PNG en disco y su línea `- Maqueta: <pantalla> · <estado> · <ruta>` en el PRD,
  con la ruta desde la raíz; mejor en `<PRDS>/maquetas/`, que no ensucia el árbol para el ciclo;
- o, en lugar de la ruta, `no aplica: <motivo>`, salvo en `con datos`;
- la línea `Pantallas:` si falta, y `DESIGN_SYSTEM` en `kit.conf` si el PRD tiene pantallas y no
  está declarado.

La plantilla es `${CLAUDE_PLUGIN_ROOT}/plantillas/prd.md.ejemplo`. No escribas tú nada de eso. No
hay nada más que hacer sin el owner; si estás en `/loop`, deja de programar vueltas.

**`aplica <cambio>`.** Si `ciclo.sh` da debajo `modelo recomendado: <modelo> (<motivo>)`, enséñaselo
al owner antes de empezar, junto con el modelo con el que corre esta sesión. Solo se recomienda: no
cambies el modelo ni esperes a que lo cambie; para seguirla, él abre con ese modelo la sesión que
aplica. En `/loop` la sesión no cambia de modelo entre vueltas, así que sirve para la siguiente.
El flujo de siempre, con la ruta del cambio en cada pieza:
0. Si aún no la lleva, añade `- En curso: AAAA-MM-DD` al final de su `tasks.md`, o de su
   `proposal.md` si no lleva lista, **antes de tocar nada**.
1. Aplicar sus tareas (`openspec-apply-change`). Por cada pantalla con maqueta que implementa,
   escribe su `- Vista: <pantalla> · <fichero>[, <fichero>…]` donde van las rondas.
2. `/kit-verifica`. Después, si `capturas.sh` da algún par —también el de una pantalla aprobada que
   el cambio toca sin citarla—, `/kit-compara`, antes de revisar. Sin `CAPTURAS` no se compara.
3. Antes de la primera ronda, la línea de presupuesto que pide `/kit-revisa`.
4. `/kit-revisa`, marcando cada ronda con su veredicto. Tras la última, si
   `capturas.sh --sin-comparar` nombra pares, `/kit-compara` otra vez, como dice él en «Después de
   revisar».
5. `/kit-estado`: si dice «juez indicado», o si el acuerdo lleva una `- Diferencia aceptada:`,
   `/kit-acepta`.
6. Antes de cerrar, `capturas.sh --sin-comparar` otra vez y, si nombra pares, `/kit-compara`, como
   dice él en «Después de revisar»; y cada `- Para el siguiente:` sin flecha, propuesta como cambio
   nuevo (`openspec-propose`), sin aplicarlo. Cerrar con `rodaja.sh --cierra` como dice
   `${CLAUDE_PLUGIN_ROOT}/docs/FLUJO.md`, en «Archivar», y archivar (`openspec-archive-change`, con
   su sincronización de specs). Después, la entrada de la bitácora y el commit por la puerta:
   stageando por nombre, y en comandos separados de la verificación.

Si al acabar sus tareas `/kit-estado` dice «espera al owner» en ese cambio, haz del 2 al 4 y
commitea el código por la puerta **sin archivar**, con la entrada
`resultado: espera al owner: <tareas>`. Mientras espera no se empieza otro cambio: `ciclo.sh` lo
lista en «esperan al owner:» hasta que conteste, y entretanto solo da pasos que no aplican, como
proponer o auditar. Entonces te lo vuelve a dar como `aplica`, con todas sus tareas hechas, y quedan
el 5 y el 6, si no hay código sin commitear: si lo hay, la vuelta se cortó antes de ese commit, y se
sigue por el 2. En cualquier otro cambio, esa línea de «todas sus tareas hechas» no dice que esté
verificado ni revisado: sigue por el 2.

Un cambio largo puede ocupar varias vueltas. Termina cuando el contexto lo pida: `ciclo.sh` te
devolverá el mismo cambio, porque lleva la línea `- En curso:`. Si solo le quedan tareas del owner
y su código está sin commitear, te lo devolverá como `revisa-árbol`.

**`terminado`.** Resume la serie desde la bitácora: lo archivado, con sus commits (los da
`git log --format='%h %s' -- openspec/ciclo.md`), y lo aparcado,
con su motivo y su stash. Si estás en `/loop`, deja de programar vueltas.

## Cuándo se aparca

Se aparca justo donde el kit reserva la decisión al owner:
- `/kit-verifica` no se pone en verde tras dos intentos de arreglo;
- un RED del revisor que no se resuelve dentro del presupuesto;
- un presupuesto agotado con un arreglo que cambia el código y nadie ha revisado;
- un DEVUELTO del producto o un ACUERDO-ROTO del juez;
- dos rondas seguidas de `/kit-compara` en BLOQUEA, sea cual sea su número, con
  `- Aparcado: BLOQUEA del revisor visual`;
- aplicar exige cambiar el alcance del acuerdo. Lo que pide el owner a mitad no aparca: un fallo del
  cambio se arregla dentro; lo demás va a `- Para el siguiente:`, y si él lo nombra para este cambio,
  entra con su `- Decisión del owner`, como dice `${CLAUDE_PLUGIN_ROOT}/docs/FLUJO.md`, en
  «Implementar»;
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

Si el cambio ya esperó al owner, su código está commiteado y el stash no lo saca: el siguiente se
construiría encima. Apárcalo igual, pero no sigas: díselo al owner con sus commits, y si estás en
`/loop`, deja de programar vueltas. La parada es de esa vuelta: si el ciclo se vuelve a lanzar sin
que el owner decida, empieza el siguiente encima. Díselo también.

El owner lo desaparca borrando la línea y recuperando el stash. Antes del `git stash pop`,
conviene mirar qué lleva: `git stash show --include-untracked --name-only stash@{N}`.

## La bitácora

Al final de cada paso, añade una entrada al final de `openspec/ciclo.md`; en un paso que commitea,
justo antes del commit, para que vaya en él. Créalo si no existe.
Nunca reescribas las anteriores.

```markdown
## AAAA-MM-DD HH:MM · <acción> · <prd> → <cambio>
- resultado: propuesto | sin proponer: repite secciones | esperando aprobación | aprobado por el owner con /ios-agent-kit:kit-aprueba | auditado: N hallazgos, A altos, M medias, E etiquetadas | sin auditar: <por qué> | esperando al owner: auditoría con altos | esperando al owner: maqueta | espera al owner: <tareas> | archivado | aparcado: <motivo> (stash «kit-ciclo aparcado: <cambio>»)
- rondas: revisor N (veredictos) · juez N (veredicto)      ← solo en `aplica`
- modelo: recomendado <modelo> (<motivo>) · la sesión, <modelo>   ← solo en `aplica` con recomendación
- visual: N rondas (veredictos) | sin pares | sin comparar: el proyecto no declara CAPTURAS
- siguiente: <cambio>, …      ← solo si el cambio cerrado lleva alguna `- Para el siguiente:`
- nota: lo que el siguiente paso necesite saber, en una línea
```

Con AVISA, la línea `visual:` lleva también los avisos, tal cual y separados por «;»: en el bucle
nadie los ve en el chat, y tras archivar no hay de dónde volver a sacarlos.

En `modelo:`, lo recomendado es lo que dio `ciclo.sh`, tal cual, y el de la sesión lo dices tú, que
sabes con qué modelo corres; si no lo sabes, `la sesión, no lo sé`.

La cabecera no la escribas tú: es la salida de
`bash "${CLAUDE_PLUGIN_ROOT}/scripts/ciclo.sh" --entrada <acción> "<prd> → <cambio>"`, pedida justo
antes de añadir la entrada, que lleva así la hora del reloj y una acción del ciclo. Si `ciclo.sh`
avisa de la última entrada, no la reescribas: la siguiente ya sale bien. La entrada `aprueba`
no la escribes tú: la deja `/kit-aprueba`, una por PRD, cuando el owner aprueba.

En `audita`, la cabecera lleva los PRDs y ningún cambio. La nota dice la ronda de cada PRD, con
`con tope` si lo lleva, los arreglos que se proponen, cada uno con el `fichero:línea` de su
hallazgo, y cuántas líneas gana `deuda.md`; y debajo va una línea por hallazgo ALTA:
``- ALTA: <qué rompe> — `fichero:línea` ``. La bitácora se commitea, como `deuda.md`: en un
repositorio público, esos hallazgos se publican antes de estar arreglados.

Lo que espera del owner no va en la `nota:`: va en una tarea de su cambio o en
`openspec/pendientes-del-owner.md`, como dice `${CLAUDE_PLUGIN_ROOT}/docs/FLUJO.md`, «Lo que espera
del owner», y la nota solo lo nombra.

Va en el commit del paso cuando lo hay, sin su sha: una entrada no puede citar el commit que la
trae, y es ese. Está en `openspec/`, así que escribirla no invalida la
firma.
