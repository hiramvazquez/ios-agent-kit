## Context

Ver `proposal.md`, «Why». Lo que condiciona el cómo:

- **La marca es una por repositorio.** Es un objeto de `git stash create` en
  `.agent-kit/.ultima-revision`, más una copia de la lista de tareas. La pone `--revisada` con
  GREEN o AMBER.
- **El suelo de la rodaja.** La rodaja de un cambio empieza en la marca o en su principio
  (`principio_cambio`), lo que sea posterior. Sin propuesta commiteada, el principio no se conoce
  y manda la marca, por vieja que sea. Hoy un escenario de la spec lo exige: un archivado entre la
  marca y el cambio siguiente sigue entrando en su rodaja, «para que no lo deje de ver nadie».
- **Cómo cerraron las cuatro veces.** Arreglos de prosa o de pruebas sin otra pasada, o un archivo
  sin segunda ronda decidido por el owner. El commit llevaba juntos código y archivado. El cambio
  siguiente venía de `/kit-ciclo`, con la propuesta sin commitear.

## Goals / Non-Goals

**Goals:** que lo archivado sin revisar quede escrito en el acuerdo de su cambio, con sus
números, y que la rodaja del cambio siguiente sea solo suya.

**Non-Goals:** obligar a una pasada que la regla de hoy no pide; saber si un arreglo movió el
comportamiento.

## Decisions

### 1. Al cerrar se declara, no se obliga a una ronda

- **Elegido:** `rodaja.sh --cierra <cambio>` cuenta lo que queda desde la marca y lo escribe en el
  acuerdo, junto a las rondas: `- Sin revisar al cerrar: 23 líneas · skills/x/SKILL.md, README.md`.
  Después pone la marca.
- **Descartado:** una ronda de cierre obligatoria con algo pendiente. La regla del repositorio da
  una ronda por cambio y deja lo demás al owner, y para prosa o pruebas la regla del kit ya dice
  que no hace falta. Obligarla contradiría las dos.
- **Descartado:** escribir y no mover la marca. La rodaja siguiente volvería a traer esas líneas,
  que es justo el segundo síntoma.

### 2. La misma rodaja, otra salida

`--cierra` calcula lo pendiente igual que la rodaja de ese cambio: mismo suelo y misma frontera,
la de la firma (fuera `openspec/` y `.agent-kit/`). Solo cambia lo que hace con el resultado: en
vez de volcar el diff, lo cuenta y lo anota. Así no hay dos definiciones de «lo que queda sin
revisar». Las líneas se cuentan con `git diff --numstat`, que suma también las viñetas y las
vacías.

*(2026-11-28, tras la ronda 1 del revisor, RED: decía «los mismos ficheros nuevos sin trackear», y
la marca, que es un `git stash create`, no los guarda; con uno sin stagear, el cambio siguiente
volvía a avisar. Ahora `--cierra` se niega, nombra el fichero y pide stagearlo, como ya pide
`/kit-verifica` antes de firmar. Y la frontera había salido más ancha que la de la firma —también
fuera `.claude/`—, así que un permiso nuevo en un `.claude/settings.json` en git no llegaba al
revisor; vuelve a ser la de la firma.)*

### 3. La rodaja no cruza un archivado

- **Elegido:** con cambio en curso, sin principio conocido y una marca, se buscan en `<marca>..HEAD`
  los commits que añaden un `openspec/changes/archive/*/proposal.md`. Si hay alguno, la rodaja
  empieza en el último.
- **El aviso:** lo que hay entre la marca y ese commit, fuera de `openspec/`, es lo que quedó sin
  revisar. La rodaja dice cuántas líneas, los cambios archivados en ese tramo y los ficheros. Salta
  por ficheros y no por líneas, porque un cambio de modo no tiene ninguna. Sin ningún fichero,
  porque se cerró con `--cierra`, no dice nada.
- **Por el commit y no por la bitácora:** la bitácora solo existe en `/kit-ciclo`, y un archivado
  a mano también deja ese commit.
- **Descartado:** que `/kit-ciclo` commitee la propuesta al proponerla. Se conocería el principio
  y la marca vieja dejaría de usarse, pero lo arrastrado desaparecería sin quedar escrito.
- **Descartado:** una marca por cambio. Cambia el formato de `.agent-kit/` y todo lo que lo lee,
  para resolver lo mismo.

### 4. La línea nueva no es una ronda

Una sola expresión en `lib-kit.sh`, junto a las de ronda y presupuesto. `huella_acuerdo` la
excluye como excluye aquellas: sin lista de tareas, la línea va al final de `proposal.md`, y si
contara movería la huella. Eso dispararía el «juez indicado» por algo que no es acuerdo.
`rondas_cambio` no la lee.

### 5. La norma vive en el paso de archivar

`docs/FLUJO.md`, en «Archivar»: antes de archivar, `--cierra`, y qué significa lo que escribe.
`commands/kit-ciclo.md` (paso 6) y `commands/kit-revisa.md` remiten a ella.

## Risks / Trade-offs

- **[Nadie corre `--cierra`]** → Lo pendiente no queda en el acuerdo de su cambio. Si el cambio
  siguiente aún no ha commiteado su propuesta, su rodaja lo nombra con sus números en vez de
  arrastrarlo; si la commiteó aparte, no se ve en ningún sitio. Queda declarado en la spec.
- **[Pasar al revisor después de cerrar]** → `--cierra` ya movió la marca y la rodaja sale vacía.
  Por eso la pasada que haga falta va antes, y lo dicen la salida de `--cierra`, la spec y FLUJO.
- **[Un commit del cambio en curso, anterior a un archivado posterior a la marca]** → Se cuenta como
  del archivado y no entra en la rodaja. Con `/kit-ciclo` no pasa, porque el código de un cambio
  se commitea al archivarlo. Declarado en la spec.
- **[Un fichero nuevo sin stagear al marcar con `--revisada`]** → `git stash create` no lo guarda,
  así que cuenta como sin revisar aunque el revisor lo viera: en el aviso de un archivado y en
  `--cierra`, cuando después se stagea. Con dos cambios activos, el aviso puede atribuir al
  archivado una línea del otro. Exagera, pero nunca calla. *(2026-11-28, tras la ronda 2 del
  revisor: antes decía que con `--cierra` no pasaba, y pasa.)*
- **[Lo arrastrado deja de revisarse]** → Hoy lo veía, por accidente y sin su acuerdo, el revisor
  del cambio siguiente. Con esto queda escrito y no lo revisa nadie, salvo que quien cierra decida
  pasarlo. Es el precio de que cada rodaja sea de su cambio, y la decisión sigue donde estaba.

## Migration Plan

Nada que migrar. Las marcas y las líneas de ronda de hoy siguen valiendo. La primera rodaja tras
instalar, si cruza un archivado, avisará de lo que quedó sin revisar desde la marca.
