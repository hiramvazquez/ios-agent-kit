## Context

Ver `proposal.md` — Why. Lo que condiciona el cómo:

- `rodaja.sh` guarda UNA marca global (`.agent-kit/.ultima-revision`) y calcula «el principio
  del cambio» por su cuenta. La medida del juez necesita ese mismo principio.
- `/kit-estado` solo lee (`estado-del-kit`, «solo lee»), y no tiene banco: lo que decide cada una
  de sus líneas tiene que vivir en una pieza con banco.
- El juez ya anota sus rondas en `tasks.md` (`- Ronda N del juez: …`), las escribe quien invoca y
  no el sub-agente, y su tope las lee. La firma excluye `openspec/`, así que escribir en el
  acuerdo no la invalida.

## Goals / Non-Goals

**Goals:** una sola definición del principio del cambio; una sola función que lea las rondas y
otra que mida el criterio del juez, en `lib-kit.sh`, usadas por `rodaja.sh` y `estado.sh`.

**Non-Goals:** cambiar la marca global por una marca por cambio; tocar el tope del juez; que el kit
lea veredictos de un sub-agente. *(Precisado al implementar, el 2026-11-26, tras el revisor: su
prompt sí cambia en una frase, para que cuente solo sus líneas `del juez` ahora que `tasks.md`
lleva también las del revisor. El tope no se toca.)*

## Decisions

### 1. La rodaja excluye `openspec/` entero, y no se toca la regla de la marca

La causa del hueco 1 es que, con la propuesta sin commitear, la marca vieja se respeta. Se
respeta a propósito: lo commiteado desde ella no lo ha visto nadie. Lo que se coló no era código,
era la spec que deja un archivado.

- **Elegido:** cambiar `':(exclude)openspec/changes'` por `':(exclude)openspec'`, y lo mismo en
  el filtro de los ficheros nuevos. Una línea, restando, y la frontera queda igual que la de la
  firma.
- **Descartado:** guardar en la marca a qué cambio pertenece e ignorarla en el siguiente. Vuelve
  a dejar fuera lo commiteado desde la marca, que es justo lo que la regla protege.

Coste asumido: un cambio que edita `openspec/config.yaml` ya no se lo enseña al revisor. Es
acuerdo, no producto, y la firma tampoco lo cubre.

### 2. Las rondas del revisor se anotan en el acuerdo, y las escribe el script

- **Elegido:** `rodaja.sh --revisada` añade `- Ronda N del revisor: <VEREDICTO> · acuerdo
  <huella>` al `tasks.md` del cambio (al final de `proposal.md` si no lo lleva), igual que la
  línea del juez. Viaja con el cambio al archivo y la puede leer cualquiera.
- **Descartado:** un fichero en `.agent-kit/`. Es local: se pierde al clonar, no se archiva y no
  lo ve quien lee el acuerdo.

La escribe el script que invoca quien orquesta, nunca el sub-agente: la regla del juez se
mantiene.

### 3. El veredicto es un argumento obligatorio, en cualquier orden

`--revisada [<ruta>] <VEREDICTO>`: el argumento que sea `GREEN`, `AMBER` o `RED` es el
veredicto, y el otro la ruta. Así la invocación de hoy (`--revisada openspec/changes/x`) solo
necesita añadir una palabra. Sin veredicto, error y nada escrito: una ronda sin veredicto no
se puede contar, y aceptarla en silencio dejaría el contador a medias.

Con `RED` se anota la ronda y **no** se mueve la marca ni se copia la instantánea de tareas.
Hoy eso lo dice solo la prosa de `/kit-revisa`.

### 3b. Se marca en cuanto llega el veredicto, antes de arreglar

*(Añadida al implementar, el 2026-11-26.)* Hasta ahora, con GREEN o AMBER, si el arreglo cambiaba
el comportamiento la regla era arreglar, **no marcar** y volver a pasar. Ahora marcar es lo que
anota la ronda, así que esa ronda quedaba sin contar justo en el caso que gasta presupuesto.

- **Elegido:** marcar al recibir el veredicto, antes de tocar nada. La marca es entonces
  exactamente lo que vio el revisor, y lo arreglado después entra en la rodaja siguiente. Si el
  arreglo cambió el comportamiento, esa rodaja se pasa antes de archivar; si solo tocó pruebas o
  prosa, no hace falta. El requisito de fondo —no marcar código que no ha visto nadie— se cumple
  igual: la marca no cubre el arreglo.
- **Descartado:** un `--sin-marcar` que anote sin mover la marca. Es un modo más para un caso
  que el orden resuelve solo.
- **Descartado:** dejarlo como estaba. Las rondas quedarían mal contadas.

### 4. El presupuesto lo escribe quien orquesta, con una línea fija

- **Elegido:** `- Presupuesto del revisor: N rondas`, escrita a mano antes de la primera
  ronda. El formato lo documenta `/kit-revisa`, que es donde hoy se pide declararlo.
- **Descartado:** un modo `--presupuesto N`. Sería un modo más para una línea que se escribe una
  vez, y las líneas del juez ya las escribe quien orquesta.

Una línea mal escrita no se cuenta, y `/kit-estado` dice «sin presupuesto declarado». Queda
como límite.

### 5. «El alcance se movió» se mide con la huella del acuerdo en la ronda 1

La huella es el `sha256` de `proposal.md`, `design.md` (si existe) y `specs/**/*.md`, en orden
de ruta, truncada a 8 caracteres. `tasks.md` queda fuera, y también las líneas de ronda y de
presupuesto que, sin lista de tareas, van a `proposal.md`: anotar no mueve el alcance. Se compara solo con la de la **primera** ronda del revisor: el criterio es «se movió
desde que se empezó a revisar», no «desde la última vez».

Trade-off aceptado: corregir solo la prosa del acuerdo tras una revisión también da «juez
indicado». Es lo que dice `/kit-acepta`: el acuerdo ya no es el que se revisó. Indicado no es
obligatorio, y decide el owner.

### 6. Las funciones viven en `lib-kit.sh`

- `principio_cambio <cambio>` → `SUELO`. Sale de `rodaja.sh` sin cambiar su definición.
- `rondas_cambio <cambio>` → rondas del revisor, último veredicto, huella de la ronda 1,
  presupuesto, y rondas y último veredicto del juez.
- `huella_acuerdo <cambio>` y `ficheros_entregados <cambio>`: la lista desde `SUELO`, o desde
  `HEAD` si está vacío, más los nuevos sin trackear, fuera de `openspec/` y `.claude/`.
- `juez_indicado <cambio>` → indicado o no, y el motivo con su medida.

Se llaman sin subshell, como `cambio_activo` y `recuento_tareas`. `estado.sh` solo formatea.

### 7. Los casos de banco nuevos van en `verifica-rodaja.sh`

La regla del repositorio pide que un caso nazca de un fallo que llegó a un proyecto real. Así
nace cada uno:

- **Rodaja:** el fallo de AppStarter del 2026-11-26.
- **Rondas y juez:** sustituyen dos prácticas que fallaron en uso real el mismo día. El
  presupuesto se contaba de memoria, y en spm-pro el juez se saltó sin medir.

Un caso por criterio de aceptación, y ni uno más. Las funciones de `lib-kit.sh` se prueban
cargando la lib en el banco, que es como las usan `estado.sh` y `rodaja.sh`.

## Risks / Trade-offs

- **[Formato de línea frágil]** → Lo escribe el script en todos los casos menos el del
  presupuesto, y los lectores usan una sola expresión, en `lib-kit.sh`.
- **[«Juez indicado» con ruido en el propio kit]**, donde el juez no se usa → Límite declarado
  en la spec: la regla del repositorio manda sobre el criterio.
- **[Una ronda por encima del presupuesto se anota igual]** → A propósito. El kit cuenta y avisa;
  no bloquea, porque pagar otra ronda es una decisión legítima del owner.

## Migration Plan

Nada que migrar: un acuerdo sin líneas de ronda se lee como «sin rondas» y «sin presupuesto».
Sale en la 2.5.0; `/kit-revisa` cambia en la misma versión que `--revisada`.
