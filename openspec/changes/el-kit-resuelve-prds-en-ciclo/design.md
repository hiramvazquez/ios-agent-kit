## Context

Ver `proposal.md` — Why. Lo que condiciona el cómo:

- El flujo de un cambio ya existe y tiene sus piezas: `openspec-propose`/`-apply`/`-archive`,
  `/kit-verifica`, `/kit-revisa` (con las rondas contadas), `/kit-acepta` (con «juez indicado»
  medido) y la puerta de commit. El ciclo no las reimplementa: las llama en orden.
- Claude Code ya trae `/loop`, que re-invoca un comando y deja que el modelo marque el ritmo.
  Lo que no trae es saber qué toca después.
- La firma excluye `openspec/`, y `cambio_activo` solo mira los directorios de
  `openspec/changes/`. Un fichero suelto en `openspec/` no es un cambio ni invalida la firma.

## Goals / Non-Goals

**Goals:** que el estado de la serie esté en disco y lo lea un script determinista con banco; que
los puntos donde decide un humano sigan siéndolo; y una bitácora legible de la serie.

**Non-Goals:** un orquestador propio, paralelizar, un modo sin aprobación, lanzar sin sesión, y
tocar el flujo de un cambio.

## Decisions

### 1. Un paso por invocación, con el estado en disco

- **Elegido:** `/kit-ciclo` pregunta a `ciclo.sh` qué toca, lo hace y termina. `/loop /kit-ciclo`
  lo repite. Si el contexto se compacta, o la sesión cambia, el paso siguiente sale igual, porque
  no depende de recordar nada.
- **Descartado:** una sesión larga con el bucle en el prompt. Funciona hasta la primera
  compactación, y entonces el agente reconstruye dónde iba leyendo su propio resumen.
- **Descartado:** un workflow de varios agentes. Exige que el owner lo active cada vez y gasta
  mucho más, para una serie que de todos modos va de uno en uno.

### 2. `ciclo.sh` decide, solo lee y tiene banco

Es la única pieza que decide qué viene después, y el agente obedece su salida. Por eso tiene que
ser determinista y probarse como `rodaja.sh`. Solo lee, como `estado.sh`. Usa `lib-kit.sh`
(`cambio_activo`, `recuento_tareas`, `fichero_rondas`) y no recalcula nada que ya decida otra
pieza.

Salida: una primera línea con la acción (`propone <prd>`, `revisa-árbol`, `espera-aprobación`,
`aplica <cambio>`, `terminado`) y, debajo, el contexto: los que esperan aprobación, los aparcados y por qué, y los
bloqueados por una dependencia.

Orden de decisión:

1. Si hay un cambio en curso, `aplica` sobre él. En curso es aprobado, sin archivar, sin aparcar
   y empezado: con la línea `- En curso: AAAA-MM-DD` o con alguna tarea cerrada.
   *(Corregido tras el revisor, ronda 2, el 2026-11-28: decía solo «con alguna tarea cerrada», y
   un paso cortado antes de cerrar la primera dejaba código sin ninguna marca; el siguiente daba
   `revisa-árbol`. `/kit-ciclo` escribe la línea al empezar a aplicar, antes de tocar nada, y
   sirve también a un cambio sin `tasks.md`.)*
1b. Si no, con el árbol sucio en lo que es código, `revisa-árbol` (§4c).
2. Si no, si hay un PRD sin cambio, `propone` sobre el primero en orden natural.
3. Si no, `aplica` sobre el primer cambio aprobado, no aparcado y con sus dependencias archivadas,
   en el orden de sus PRDs.
4. Si no, si hay cambios sin aprobar, `espera-aprobación`.
5. Si no, `terminado`.

Proponer va antes que aplicar a propósito: así la fase 1 se completa entera antes de la fase 2, y
el owner aprueba la serie de una vez.

### 3. El PRD se une a su cambio con una línea en el `proposal.md`

`- PRD: docs/prd/PRD1.md`, escrita por el paso `propone`. Un PRD largo partido en trozos tiene
varios cambios con la misma línea, y está resuelto cuando todos están archivados.

- **Descartado:** casar por nombre. Un cambio se nombra por lo que hace, no por su PRD.
- **Descartado:** un índice aparte. Sería un segundo sitio que mantener.

### 4. Aprobar y aparcar son líneas en el acuerdo

- `- Aprobado por el owner: AAAA-MM-DD`, en `proposal.md`.
- `- Aparcado: <motivo>`, en el fichero donde van las rondas (`fichero_rondas`). El owner
  desaparca borrando la línea.

Son el mismo tipo de marca que ya usan las rondas, en el mismo sitio y con el mismo límite: es
texto, y el kit lee lo que está escrito.

### 4b. Lo hecho en un aparcado va a un stash con nombre

*(Añadida al implementar, el 2026-11-26.)* Un cambio puede aparcarse con código sin commitear, y
si se queda en el árbol entra en el cambio siguiente y en su commit.

- **Elegido:** primero un `git reset -q` de lo que no es código, y después un `git stash push
  --include-untracked -m "kit-ciclo aparcado: <cambio>"` de todo menos eso. Los dos comandos los
  imprime `ciclo.sh --aparcar <cambio>`, con la misma lista con la que mira el árbol (§4c):
  `openspec/`, `.agent-kit/`, `.claude/` y la carpeta `PRDS`.
  *(Corregido tras el revisor, ronda 2, el 2026-11-28: los comandos estaban escritos en
  `/kit-ciclo` con su propia lista, sin `PRDS`. El stash se llevaba los PRDs sin commitear y el
  ciclo daba `terminado` con un cambio aprobado sin aplicar. Con una sola lista, lo que se mira y
  lo que se guarda no pueden divergir. Va en una opción y no en la salida de `aplica` porque la
  línea `- Aparcado:` se escribe antes del stash, y después `ciclo.sh` ya no da ese cambio.)*
  - El árbol vuelve a `HEAD` fuera de esas rutas, y el acuerdo, con su línea `- Aparcado:`, se
    queda donde `ciclo.sh` lo lee. El owner lo recupera con `git stash list` y `git stash pop`.
  - Sin excluir `.agent-kit/` y `.claude/`, en un proyecto que no ignore `.agent-kit/` el stash se
    llevaba la firma, la marca y la puerta (visto en la prueba de la tarea 2.2).
  - El `top` hace falta porque sin él las exclusiones se leen desde el directorio actual, y lanzado
    desde un subdirectorio el stash se llevaba `openspec/` entero, aprobaciones incluidas (revisor,
    ronda 1).
  - El `reset` saca del índice lo stageado en esas rutas. Si no, el stash lo guardaba en su índice
    y el `pop` lo volvía a aplicar.
- **Descartado:** commitearlo en una rama `aparcado/<cambio>`. La puerta de commit pide una firma
  verde, y lo aparcado casi nunca la tiene.

### 4c. Sin cambio en curso, el árbol tiene que estar limpio

*(Añadida tras el revisor, el 2026-11-26.)* Un paso cortado entre archivar y commitear deja el
código del cambio en el árbol, con el cambio ya en `archive/`. Sin mirar el árbol, `ciclo.sh` daba
`aplica` sobre otro cambio encima de ese código, y si ese otro se aparcaba, su stash se llevaba
los dos. `ciclo.sh` mira el árbol fuera de lo que no es código —la lista de §4b, con la carpeta
de PRDs, que el owner deja sin commitear— con un `git status` de solo lectura, y si está sucio sin
un cambio en curso da `revisa-árbol`. Con `PRDS` en la raíz esa lista lo excluiría todo, así que
`ciclo.sh` sale con error.

### 5. Las dependencias las declara el PRD

`Depende de: docs/prd/PRD2.md`, en el propio PRD. Si hay varias, se separan con comas. Lo escribe
quien escribe el PRD, que es el owner, y no el agente al proponer.

### 6. La bitácora, en `openspec/ciclo.md`

Una entrada por paso, añadida al final, nunca reescrita. Va en el commit del paso, así que la
historia de la serie está también en `git log`. La entrada no lleva el sha: no puede citar el
commit que la trae, y un `--amend` para añadirlo cambiaría ese sha *(corregido tras el revisor,
ronda 3, el 2026-11-28: pedía `archivado (commit <sha>)` y que fuera en el mismo commit)*. En `openspec/` porque es acuerdo y no producto:
escribirla no invalida la firma ni entra en la rodaja del revisor.

### 7. Qué aparca, y qué no

Aparca todo lo que hoy el kit reserva al owner (ver la spec): pararse ahí es la regla del kit, y
aparcar en vez de parar la serie es lo único nuevo. Lo que no aparca son los hallazgos que el
agente arregla dentro de su presupuesto: un AMBER con arreglo de prosa o de pruebas, o una
verificación en rojo que se pone en verde al segundo intento.

### 8. El banco de `ciclo.sh` nace con la pieza

La regla del repositorio dice que un caso de banco nace por un fallo real y nunca por una ronda de
revisión. Esta pieza es nueva, y su banco es su criterio de aceptación: la pieza va a decidir sin
supervisión, y sin banco nadie comprueba lo que decide.

## Risks / Trade-offs

- **[El agente escribe la aprobación él solo]** → `/kit-ciclo` lo prohíbe, y queda en el diff del
  acuerdo y en la bitácora. Límite declarado.
- **[Propuestas que envejecen]** Las propuestas de la fase 1 se escriben contra el código de antes
  de aplicar las anteriores → Si al aplicar hace falta cambiar el alcance, se aparca y decide el
  owner. Corregir solo la prosa del acuerdo no aparca, pero deja el juez indicado.
- **[Una serie larga en una sesión]** → `/loop` re-invoca y el estado está en disco. Si la sesión
  se cae, `/kit-ciclo` sigue donde iba.
- **[Muchos cambios activos a la vez tras la fase 1]** → Todos los scripts del kit aceptan la ruta
  del cambio, y el ciclo siempre se la pasa.

## Migration Plan

Nada que migrar. Un proyecto sin `docs/prd/` o sin `PRDS` obtiene `terminado` y el aviso de que no
hay PRDs.
