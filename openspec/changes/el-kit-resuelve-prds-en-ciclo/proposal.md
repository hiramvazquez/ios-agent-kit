# El kit resuelve PRDs en ciclo

## Why

Hoy cada PRD entra a mano. El owner pasa la ruta al `propose`, aprueba, pide aplicar, verificar,
revisar y archivar, y repite con el siguiente. Con una carpeta de PRDs (`PRD1`, `PRD2`, `PRD3`…)
el owner quiere dejarlos en cola y que el agente los resuelva uno a uno sin él. Y quiere que quede
escrito qué pasó entre uno y otro.

El kit ya tiene casi todas las piezas: el flujo de un cambio, la firma, la revisión con rondas
contadas y el juez medido (2.5.0). También deja el rastro de cada cambio en su acuerdo archivado.
Le faltan tres cosas:

- **Quien conduzca la serie:** qué PRD toca y en qué paso está.
- **Una política para los puntos donde decide un humano**, para que el ciclo pare ahí sin
  saltárselos y sin bloquear la serie entera.
- **La historia de la serie**, más allá de la de cada cambio.

Sin esto, «autónomo» significa una sesión larga que recuerda dónde iba. Al compactarse el contexto
lo olvida, y nada impide que el agente apruebe por su cuenta lo que el kit reserva al owner.

## What Changes

- **`/kit-ciclo` da UN paso por invocación** y termina. Lo que lo repite es `/loop /kit-ciclo`,
  que trae Claude Code, o el owner a mano. Cada paso empieza leyendo el estado del disco, no del
  contexto, así que sobrevive a una compactación o a una sesión nueva.
- **`scripts/ciclo.sh` decide el paso siguiente**: qué PRD y qué acción. Es determinista, con banco,
  y solo lee. Las acciones son:
  - `propone <prd>`: hay un PRD sin cambio;
  - `espera-aprobación`: hay cambios propuestos sin aprobar, y no hay ninguno aprobado que aplicar;
  - `aplica <cambio>`: el primero aprobado y no aparcado, en el orden de los PRDs;
  - `revisa-árbol`: hay código sin commitear y ningún cambio en curso; no se empieza nada encima
    *(añadido tras el revisor, el 2026-11-26)*;
  - `terminado`: no queda nada.

  Nunca hay dos cambios en curso a la vez.
- **Dos fases, sin mezclar.**
  - Fase 1: el ciclo propone todos los PRDs pendientes y para.
  - El owner aprueba los acuerdos con una línea en cada `proposal.md`,
    `- Aprobado por el owner: AAAA-MM-DD`. La escribe el owner, o el agente cuando el owner se lo
    dice en el chat. El ciclo nunca la escribe por su cuenta.
  - Fase 2: el ciclo aplica uno a uno los aprobados: aplicar, verificar, revisar contra su
    presupuesto, juez si está indicado, archivar y commit por la puerta.
- **Aparcar en vez de parar la serie.** Cuando un cambio choca con algo que decide el owner, el
  ciclo lo aparca con una línea `- Aparcado: <motivo>` en su acuerdo y pasa al siguiente que no
  dependa de él. Los choques son:
  - una verificación que no se pone en verde;
  - un RED que no se resuelve dentro del presupuesto;
  - un presupuesto agotado con un arreglo sin revisar;
  - un DEVUELTO del producto o un ACUERDO-ROTO;
  - un cambio de alcance;
  - un duplicado nuevo.

  El código hecho va a un stash con nombre, para que el siguiente no herede código a medias; el
  acuerdo, el estado del kit y de Claude Code y los PRDs se quedan *(añadido al implementar, el
  2026-11-26; los PRDs, tras el revisor, el 2026-11-28)*. Un PRD que declara `Depende de: <otro PRD>` no
  se aplica mientras el otro no esté archivado.
- **La bitácora de la serie**, en `openspec/ciclo.md`: una entrada por paso, con el PRD, el
  cambio, la acción, el resultado y, si los hay, las rondas y el motivo del aparcado. Va en el
  commit del paso, sin su sha *(corregido tras el revisor, ronda 3, el 2026-11-28)*. Está en
  `openspec/`, así que escribirla no invalida la firma.
- **El push y la versión no entran en el ciclo**: siguen siendo del owner.
- `kit.conf` gana `PRDS` (por defecto `docs/prd`). `docs/FLUJO.md` y `docs/PIEZAS.md` describen
  el ciclo.

## Capabilities

### New Capabilities

- `ciclo-de-prds`: resolver una carpeta de PRDs paso a paso, decidiendo el paso siguiente desde
  el disco, con aprobación del owner antes de aplicar, aparcando lo que exige un humano, y con
  bitácora de la serie.

### Modified Capabilities

Ninguna. El flujo de cada cambio y sus reglas siguen igual; el ciclo los usa.

## Fuera de alcance

- **Aplicar sin aprobación del owner.** Un modo sin la fase 1, con el juez obligatorio para
  compensar, se puede añadir después. Esta versión no lo trae.
- **Push, versiones y PRs**, dentro del ciclo.
- **Lanzar el ciclo sin sesión** (`claude -p` desde un script o un cron): los permisos sin
  supervisión son otra decisión. Se documenta solo `/loop`.
- **Partir un PRD largo en varios cambios automáticamente.** El paso `propone` sigue la regla de
  `FLUJO.md`: si el PRD es largo, propone por trozos y lo dice en la bitácora. Elegir los trozos
  no se automatiza.
- **Paralelizar**: un cambio en curso cada vez.

## Criterios de aceptación

- [ ] `ciclo.sh` da `propone <prd>` para el primer PRD, en orden natural de nombre, que no
      tenga cambio que lo cite. Fijado por un caso de banco.
- [ ] Con todos los PRDs propuestos y ninguno aprobado, da `espera-aprobación` y lista los que
      esperan. Fijado por un caso de banco.
- [ ] Con uno aprobado, da `aplica <cambio>`. Si hay un cambio aprobado a medias, da ese y no
      otro. Fijado por casos de banco.
- [ ] Un cambio aparcado no sale como `aplica`, y un PRD que depende de él tampoco, mientras el
      primero no esté archivado. Fijado por casos de banco.
- [ ] Sin nada pendiente, da `terminado`. Fijado por un caso de banco.
- [ ] `ciclo.sh` no escribe nada: `git status --porcelain` no cambia. Fijado por un caso de banco.
- [ ] `/kit-ciclo` dice qué hace en cada acción, cuándo aparcar y qué escribir en la bitácora, y
      nunca escribe la línea de aprobación ni hace push.
- [ ] `docs/FLUJO.md` tiene la sección del ciclo, y `docs/PIEZAS.md` la de `ciclo.sh` y su límite.
- [ ] El banco nuevo entra en el `kit.conf` del kit, y `/kit-verifica` sale en verde.

## Impact

- **Nuevo**: `scripts/ciclo.sh`, `scripts/verifica-ciclo.sh` (banco), `commands/kit-ciclo.md`.
- **Cambia**: `kit.conf` (paso del banco nuevo), `plantillas/kit.conf.ejemplo` (`PRDS`),
  `docs/FLUJO.md`, `docs/PIEZAS.md`, `README.md` (la lista de comandos).
- **Quien usa el kit**: nada cambia si no invoca `/kit-ciclo`. Saldría como versión MINOR.
- **Riesgo**: el ciclo actúa sin supervisión entre la aprobación y el aparcado. Lo acotan:
  - la aprobación previa;
  - la firma y la puerta, que siguen en cada commit;
  - el presupuesto de rondas, que el kit ya cuenta;
  - y que el ciclo nunca empuja.
