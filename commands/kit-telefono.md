---
description: La prueba en el teléfono de un cambio — escribe qué mira el owner, en Release y sacado del acuerdo; con lo que vio, anota sus resultados y abre un cambio ligado por cada falla.
argument-hint: <cambio> [lo que vio el owner]
---

Siempre sobre un cambio, `openspec/changes/<cambio>/`. Si no lo nombran y hay uno solo activo
(`openspec list`), es ese; si hay varios, pregunta cuál. Cómo se escriben la tarea del owner y su
resultado, y cuándo cuenta una como contestada, está en `${CLAUDE_PLUGIN_ROOT}/docs/FLUJO.md`, «Lo
que espera del owner»: síguelo tal cual.

## La lista

Sale del acuerdo del cambio —su `proposal.md`, `design.md`, `specs/` y `tasks.md`—, y de nada más:
ni del código, ni del PRD, ni de lo que suele fallar en otras apps. Dos clases de tarea, y solo dos:

1. **Por cada pantalla que el acuerdo construye o cambia, y por cada teléfono**, una tarea:
   `Owner, en <teléfono> · Release: «<pantalla>»: entra y vuelve tres veces, sin panel en blanco, sin
   brinco y sin que la pantalla cambie mientras se va; y cada estado junto a su maqueta: <estado>
   (<ruta>), …`. Las pantallas salen de las `- Maqueta:` del `proposal.md` o, si no las hay, de las
   que nombran sus criterios. Los estados, los que tienen ruta; los de «no aplica» no se nombran.
2. **Por cada criterio que solo se ve en el dispositivo, y por cada teléfono**, una tarea con ese
   criterio en sus palabras: el teclado, los gestos y botones del sistema, el borde de abajo y la
   zona segura, la cámara y los permisos, la fluidez.

Todas llevan `· Release` en el dispositivo: la compilación de depuración en el teléfono no enseña
lo que ve quien usa la app, y un resultado sin «Release» no contesta la tarea. Lo que ya prueban
los tests, o una pantalla o un criterio que el acuerdo no nombra, no entra.

**Los teléfonos** salen de la línea `TELEFONOS=` del `kit.conf` del proyecto, separados por comas
(`TELEFONOS="iPhone, Realme"`), escritos como el owner los escribe en sus resultados. Sin ella no
escribas la lista: di que falta y cómo se declara. Adivinar el teléfono es inventar.

**Dónde:** como última sección del `tasks.md`, `## N. En el teléfono`, numerada detrás de la
última. Si ya existe, añade solo las tareas que falten. Sin pantallas ni criterios así, no escribas
nada y dilo: que no hay nada que probar en el teléfono, y por qué.

## Lo que vio el owner

Cuando el owner cuente lo que vio, anota cada resultado debajo de su tarea, con sus palabras, y
marca la tarea `[x]`; sin resultado no se marca nunca. Si no dice en qué teléfono o en qué
compilación lo probó, pregúntaselo: no lo completes tú. Si todo salió bien, anota y termina.

**Por cada `falla:` sin un `→` a otro cambio que existe**, activo o archivado, **propone un cambio
ligado**, con el flujo de `openspec-propose`. Antes, busca uno activo con su
`- Sale de la prueba: <cambio> · <tarea>`: si lo hay, se propuso en una vuelta que se cortó, y solo
falta su `→`. El ligado lleva:

- en su `proposal.md`, `- PRD:` con el del cambio que falló, si lo lleva, y
  `- Sale de la prueba: <cambio> · <número de la tarea>`;
- su Why copia la línea de resultado entera y las palabras del owner; sus capturas, si las hay,
  van en `capturas/` del cambio nuevo, citadas por su ruta;
- su primera tarea reproduce la falla fuera del teléfono —simulador, emulador o un test—, o anota
  qué se intentó y que no se reproduce. No bloquea el arreglo, pero sin captura ni reproducción el
  arreglo es una hipótesis, y se dice;
- su última tarea es la misma prueba, en el mismo teléfono, con el mismo texto.

Después añade ` → <cambio nuevo>` al final del resultado —manda la última flecha—: con eso la
prueba del cambio que falló cuenta como contestada, y lo que falta lo arregla el ligado, que no se
archiva sin repetirla.

## Lo que no hace nunca

- Escribir un PRD de corrección, ni nada en la carpeta de PRDs.
- Aprobar ni aplicar el cambio ligado: espera al owner, como cualquiera.
- Arreglar la falla dentro del cambio que falló: su acuerdo ya está aprobado.
- Copiar la prueba en `openspec/pendientes-del-owner.md`: la de un cambio es su tarea.
- Marcar `[x]` una tarea del owner sin su resultado.
