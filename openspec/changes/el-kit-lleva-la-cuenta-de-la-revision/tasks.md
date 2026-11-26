## 1. Un solo principio del cambio, y la rodaja sin `openspec/`

- [x] 1.1 Llevar el cálculo de «el principio del cambio» de `rodaja.sh` a `lib-kit.sh`
      (`principio_cambio`), sin cambiar su definición, y que `rodaja.sh` lo use. Verificación:
      `bash scripts/verifica-rodaja.sh` pasa entero sin tocar ninguna aserción.
- [x] 1.2 Excluir `openspec/` entero de la rodaja, en el `git diff` y en el filtro de ficheros
      nuevos; `--entregado` no cambia. Caso de banco nuevo: marca, commit de archivado con
      `openspec/specs/x/spec.md` y código, cambio siguiente con la propuesta sin commitear → la
      rodaja no trae la spec y sí el código. Verificación: el caso sale rojo con
      `ROD_BAJO_PRUEBA` apuntando a una copia de la 2.4.1, y verde con la nueva.
      *(2026-11-26: contra la 2.4.1, `🔴 1 de 22 caso(s) en rojo`, solo el nuevo; con la nueva,
      `✅ rodaja.sh cumple los 22 casos.` Su `--revisada` va sin veredicto hasta la 2.2, para
      que la preparación funcione en las dos versiones.)*
- [x] 1.3 Reescribir lo que dice la frontera: la cabecera de `rodaja.sh` y la sección
      `rodaja.sh` de `docs/PIEZAS.md` dicen `openspec/`, no `openspec/changes/`.

## 2. El kit cuenta las rondas del revisor

- [x] 2.1 En `lib-kit.sh`: `huella_acuerdo` (sha256 de `proposal.md`, `design.md` y
      `specs/**/*.md`, en orden de ruta, 8 caracteres) y `rondas_cambio` (rondas y último
      veredicto del revisor, huella de su ronda 1, presupuesto, y rondas y último veredicto del
      juez), con una sola expresión por tipo de línea.
- [x] 2.2 `rodaja.sh --revisada [<ruta>] <VEREDICTO>`: resuelve el cambio antes que el
      veredicto; sin veredicto falla sin escribir nada; anota `- Ronda N del revisor:
      <VEREDICTO> · acuerdo <huella>` en `tasks.md`, o al final de `proposal.md`; con RED no
      mueve la marca; dice «ronda N de M», «presupuesto agotado — decide el owner» o «sin
      presupuesto declarado». Las cuatro invocaciones de `--revisada` que ya hay en el banco
      reciben `GREEN`, sin tocar sus aserciones. Casos nuevos: sin veredicto; AMBER y luego
      GREEN dejan las rondas 1 y 2; RED no mueve la marca; presupuesto 1 agotado; un cambio sin
      presupuesto. Verificación: el banco entero en verde.
      *(2026-11-26: `✅ rodaja.sh cumple los 27 casos.` Contra la 2.4.1 salen rojos los cinco
      nuevos y, por su preparación, los tres de marca que ahora pasan `GREEN`: la 2.4.1 lo lee
      como una ruta y no marca.)*
- [x] 2.3 Prosa que cambia con el comportamiento: `commands/kit-revisa.md` (declarar el
      presupuesto con su línea, marcar con el veredicto, fuera «no las cuenta el kit»),
      `docs/FLUJO.md` (el paso del marcado y «Qué hacer cuando se agote»), `docs/PIEZAS.md`
      (`--revisada` con veredicto), el aviso de rodaja gorda de `rodaja.sh` y la frase de
      `agents/reviewer.md` que cita `--revisada`. Verificación: `grep -rn "no las cuenta el kit"`
      no devuelve nada fuera de `openspec/`.

## 3. El kit dice cuándo está indicado el juez

- [x] 3.1 En `lib-kit.sh`: `ficheros_entregados` (desde `principio_cambio`, o `HEAD`, más los
      nuevos sin trackear; fuera `openspec/` y `.claude/`) y `juez_indicado` (más de cinco
      ficheros, o una huella del acuerdo distinta de la de la ronda 1; deja el motivo con su
      medida). Casos de banco cargando la lib: seis ficheros → indicado; dos con el acuerdo
      intacto → no; dos con el acuerdo cambiado tras la ronda 1 → indicado. Verificación: los
      tres en verde.
      *(2026-11-26: los tres en verde; `✅ rodaja.sh cumple los 30 casos.`, también con
      `/bin/bash` 3.2.)*
- [x] 3.2 `commands/kit-acepta.md`: el criterio dice «más de cinco ficheros», sin «unos», y que
      `/kit-estado` lo mide. Sigue siendo el único sitio donde vive la norma.

## 4. `/kit-estado` lo enseña

- [x] 4.1 `estado.sh`: por cada cambio activo, una línea con las rondas del revisor (o «sin
      rondas», o sin presupuesto), otra con las del juez o con si está indicado y por qué. Solo
      formatea lo que dan las funciones de `lib-kit.sh`. Verificación a mano en un repositorio
      temporal con un cambio de seis ficheros y una ronda anotada: salen las dos líneas, y
      `git status --porcelain` es el mismo antes y después.
      *(2026-11-26: con dos cambios activos sale «revisor: ronda 1 de 1, presupuesto agotado ·
      última AMBER» / «juez: indicado — 6 ficheros fuera de openspec/, más de cinco» en uno, y
      «revisor: sin rondas» / «juez: 1 ronda(s) · última DEVUELTO» en el otro; `git status
      --porcelain` igual antes y después.)*
- [x] 4.2 `commands/kit-estado.md` y la cabecera de `estado.sh` dicen qué enseña ahora y su
      límite: una línea mal escrita no se cuenta.

## 5. Acuerdo y cierre

- [x] 5.1 El `## Purpose` de `openspec/specs/coste-del-juicio/spec.md` deja de decir que no hay
      contador de rondas; sigue diciendo que no lo hay de tokens.
- [x] 5.2 `openspec/config.yaml`: la regla del juez pasa a «un cambio que toca scripts con banco
      pasa una ronda de juez, ceñida a los criterios con evidencia ejecutable; uno de solo prosa,
      ninguna», con su porqué en dos líneas. Las otras dos reglas no cambian.
- [x] 5.3 `/kit-verifica` del kit en verde, con el `kit.conf` del propio repositorio.
      *(2026-11-26: `verificado: 2026-11-26T15:59:01Z`, `diff: d7a320a0…`, `resultado: verde`,
      11/11 pasos. El pipeline manual de duplicación en bash de `kit.conf` solo devuelve líneas
      anteriores a este cambio.)*
- [x] 5.4 `/kit-revisa`, una ronda, que decide el owner (regla del repositorio). Se marca con el
      `--revisada` nuevo, así que la ronda queda anotada por el propio kit.
      *(2026-11-26: **AMBER**, marcada al recibirlo con el `--revisada` nuevo, que anotó la ronda
      y avisó «ronda 1 de 1: presupuesto agotado». Un hallazgo de producto, reproducido: sin
      `tasks.md`, la propia línea de ronda va a `proposal.md` y movía la huella, así que el juez
      salía indicado con el acuerdo intacto. Arreglado en su causa: la huella no cuenta las
      líneas de ronda ni de presupuesto y pasa cada fichero por `grep`, que iguala el salto final.
      Comprobado a mano, con un `proposal.md` sin salto final: «no indicado — 2 fichero(s) ·
      acuerdo sin cambios desde la ronda 1», e «indicado» al tocar el acuerdo. Sin caso de banco
      nuevo: la regla del repositorio no los admite por una ronda de revisión. Opcionales
      atendidos: el prompt del juez cuenta solo sus líneas `del juez`; dos límites declarados en
      la spec (recuento inflado con varios cambios activos o tras traer `main`, y un reintento de
      `--revisada` cuenta dos); un comentario inexacto fuera. Las tres mutaciones que el banco no
      ve quedan sin caso, por la misma regla. El arreglo cambia comportamiento: según la regla
      nueva, la rodaja siguiente se pasa antes de archivar, y con el presupuesto agotado lo
      decide el owner. Firma tras el arreglo: `verificado: 2026-11-26T16:09:02Z`, verde.)*
- [x] 5.5 `/kit-acepta`, una ronda (regla nueva), ceñida a los criterios con evidencia de banco o
      de comando. La línea de la ronda va en este `tasks.md`, escrita por quien invoca.
      *(2026-11-26: **ACEPTADO**, los once criterios con evidencia ejecutable y mutaciones. Notas
      sin efecto en el veredicto, que quedan como deuda escrita: `estado.sh` decide él mismo si
      el presupuesto está agotado —igual que `rodaja.sh`— en vez de leerlo de `lib-kit.sh`, y el
      rojo del caso del archivado contra la 2.4.1 en el banco actual es de preparación; el fallo
      lo fija la mutación y su reproducción.)*

## Workflow follow-up

- Commit por la puerta. El push y la versión los decide el owner: se para y se pregunta.
- Release `ios-agent-kit 2.5.0`: solo `.claude-plugin/plugin.json`, como la 2.4.1.
- Archivar: el delta modifica `coste-del-juicio`, `juicio-de-aceptacion` y `estado-del-kit`.
- Actualizar el plugin en AppStarter y spm-pro, y que el siguiente cambio de cualquiera de los
  dos use `--revisada` con veredicto.
- Presupuesto del revisor: 1 ronda
- Ronda 1 del revisor: AMBER · acuerdo e86bd30e
- Presupuesto del revisor: 2 rondas · decisión del owner, 2026-11-26: el arreglo de la ronda 1 cambia código
- Ronda 1 del juez: ACEPTADO · comportamiento: no
- Ronda 2 del revisor: GREEN · acuerdo 1e05c22d
- Ronda 2 del revisor, GREEN, sobre los arreglos de la ronda 1 (15 líneas). Opcional atendido, solo
  prosa: la spec, el diseño y `docs/PIEZAS.md` dicen que la huella también deja fuera las líneas de
  ronda y de presupuesto. Deuda que queda escrita: ningún caso de banco protege ese arreglo (regla
  del repositorio), y sin `specs/` la huella sale con 1 por `pipefail`, de antes de este cambio y
  sin llamador con `set -e`.
