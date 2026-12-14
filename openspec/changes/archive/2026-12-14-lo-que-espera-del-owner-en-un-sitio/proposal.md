# Lo que espera del owner, en un sitio

Depende de: ninguno de esta serie. Dependen de este `el-estado-del-ciclo-se-comprueba` y
`la-prueba-en-el-telefono-sale-del-cambio`, que usan su formato y `tareas_del_owner`. Comparte
`scripts/estado.sh` con `el-presupuesto-del-revisor-por-tipo-de-cambio`, en líneas distintas, y
`commands/kit-ciclo.md` con las dos que dependen de este, en secciones distintas.

## Why

En ValetLavanderia, lo que esperaba del owner vivía en notas sueltas, y el juez se pagaba para
descubrirlo:

1. **El juez devolvía cambios por una prueba del owner que faltaba.** De los 25 cambios con
   alguna ronda de juez DEVUELTO o ACUERDO-ROTO, 22 lo fueron solo con «comportamiento: no»: el
   arreglo no tocó el código. Leídos uno a uno en sus `tasks.md`, al menos 8 de esos 22 fueron
   por una prueba del owner:
   - sin hacer: `ofertas-1` (la 5.1), `ds-4` (el arranque en el iPhone), `navegacion-2` (su
     ronda 3: «solo falta Android»), `pedidos-2b` y `pedidos-2e`;
   - hecha en otro dispositivo: `modulos-y-reglas-de-dependencia` (en el simulador, no en el
     iPhone);
   - vaga: `catalogo-2` («la lista se ve bien», sin decir qué se comparó);
   - anterior al último cambio de código: `design-system-2`.
2. **La prueba se daba por hecha al pedirla.** Tareas como «Capturas en el simulador…; avisar al
   owner para el iPhone» (`pedidos-2c`, 4.1) se marcaban al avisar, no al tener el resultado.
3. **Lo que no era de ningún cambio no estaba en ninguna lista.** La bitácora lleva 8 notas
   «Pendiente(s) del owner», del 29 nov al 8 dic: subir las reglas de PowerSync, desplegar
   `sync-config`, los precios de solo secado y el suavizante de las toallas (entrada `terminado`
   del 2026-12-01), y cinco pruebas en el iPhone. El logo definitivo vivía en las notas de `ds-1`
   y `ds-4`. Para saber qué faltaba había que leer la bitácora entera.

## What Changes

- **Una prueba del owner es una tarea de `tasks.md`**, con un formato que un script lee:
  - la tarea: `- [ ] 6.1 Owner, en iPhone · Release: <qué hace y qué tiene que ver>`;
  - si es otra cosa del owner (desplegar, cargar datos, dar un fichero), sin dispositivo:
    `- [ ] 1.3 Owner: <qué>`;
  - el resultado, en una línea debajo de la tarea:
    `- Resultado: 2026-12-08 · iPhone 15 Pro · Release · bien`. También puede ser
    `· falla: <qué vio>`, `· falla: <qué vio> → <cambio que lo arregla>`, o `· hecho` en una
    tarea sin dispositivo.

  La tarea se marca `[x]` solo junto con su resultado. El formato vive en `docs/FLUJO.md`, en una
  sección nueva, «Lo que espera del owner».
- **`openspec/pendientes-del-owner.md`**, para lo que no es de ningún cambio. Una línea por
  pendiente: `- [ ] AAAA-MM-DD · <qué> · bloquea: <qué, o nada>`. Lo escribe el agente cuando
  algo espera al owner fuera de un cambio, o el owner. Lo que es de un cambio NO se copia aquí:
  es su tarea.
- **`/kit-estado` enseña primero lo que espera del owner**: las líneas abiertas del fichero y
  las tareas del owner sin contestar de los cambios activos, cada una con su cambio y su
  dispositivo. Después, lo de siempre.
- **La comprobación previa al juez.** Una tarea del owner no está contestada si no tiene
  resultado, si está marcada sin él, si se hizo en otro dispositivo o si falló sin un cambio que
  lo arregle. Con alguna así, la línea del juez de `/kit-estado` dice «espera al owner» y cuáles,
  antes de decir si está indicado. `/kit-acepta` no se lanza entonces: se le pide al owner lo que
  falta.
- **`lib-kit.sh`** gana la lectura de las tareas del owner, en un solo sitio: la usan `estado.sh`
  y la propuesta `el-estado-del-ciclo-se-comprueba`.
- **`/kit-ciclo`**, en su bitácora: un pendiente del owner no va en la `nota:`. Va en su tarea o
  en `pendientes-del-owner.md`, y la nota lo nombra.
- **Un banco nuevo, `scripts/verifica-estado.sh`**, para `estado.sh`, que hoy declara no tener
  ninguno.
- `README.md` y `docs/PIEZAS.md`, donde describen `/kit-estado` y lo que queda en el proyecto.

## Capabilities

### New Capabilities
- `pendientes-del-owner`: cómo se escribe lo que espera del owner, dentro de un cambio y fuera, y
  cuándo una prueba suya cuenta como contestada.

### Modified Capabilities
- `estado-del-kit`: `/kit-estado` enseña primero lo que espera del owner, y la línea del juez
  dice si espera al owner.
- `juicio-de-aceptacion`: el juez no se lanza con pruebas del owner sin contestar.

## Fuera de alcance

- Generar las pruebas del owner a partir de los criterios: es
  `la-prueba-en-el-telefono-sale-del-cambio`.
- Que `ciclo.sh` deje seguir la serie mientras un cambio espera al owner: es
  `el-estado-del-ciclo-se-comprueba`.
- Comprobar que una prueba se hizo de verdad, o que su resultado no es vago. El kit lee texto:
  que esté, con fecha y dispositivo, y que el dispositivo sea el pedido.
- Invalidar un resultado cuando el código cambia después de la prueba (el caso de
  `design-system-2`). Se declara como límite.
- Que el digest de cada turno o el juez traten distinto una tarea del owner. El digest ya la
  enseña como pendiente, y el juez ya lee la línea de resultado como evidencia.
- Reescribir las pruebas pendientes de los cambios activos de ValetLavanderia. Es del proyecto,
  y sale en la migración del diseño.

## Criterios de aceptación

- [ ] Con una tarea `Owner, en iPhone:` sin resultado en un cambio activo, `/kit-estado` la
      enseña antes de la línea de la rama, con su cambio y su dispositivo. Fijado por un caso de
      banco.
- [ ] Una línea abierta de `pendientes-del-owner.md` sale en ese mismo bloque, con su fecha y lo
      que bloquea, y una cerrada no. Una línea abierta con otro formato no se pierde: se avisa.
      Fijado por casos de banco.
- [ ] La línea del juez de ese cambio dice «espera al owner» y la tarea, en cada uno de estos
      casos, fijado cada uno por un caso de banco:
      - sin resultado;
      - marcada `[x]` sin resultado;
      - con el resultado en el simulador para una prueba en iPhone;
      - con `falla` sin cambio que la arregle.
- [ ] Con `bien` en el dispositivo pedido, o con `falla → <cambio>` y ese cambio existiendo, la
      línea del juez no espera al owner. Fijado por casos de banco.
- [ ] `/kit-acepta` dice que no se lanza mientras la línea del juez diga «espera al owner».
      Comprobable con `grep -n 'espera al owner' commands/kit-acepta.md`.
- [ ] `docs/FLUJO.md` trae «Lo que espera del owner», con los tres formatos. `/kit-acepta`,
      `/kit-estado` y `/kit-ciclo` enlazan ahí y no los repiten. Comprobable con `grep`.
- [ ] La cabecera de `estado.sh` ya no dice que no tenga banco, y `kit.conf` del kit corre
      `verifica-estado.sh`.
- [ ] `bash scripts/verifica.sh` del kit en verde.

## Cómo se prueba en el kit

- **Banco nuevo, `scripts/verifica-estado.sh`**, sobre repositorios de juguete con
  `openspec/changes/`. Cada caso cita el fallo de ValetLavanderia del que nace:
  - `owner_primero`: lo del owner sale antes que la rama. Nace de las 8 notas «Pendiente del
    owner» repartidas por la bitácora.
  - `pendiente_a_mano`: una línea abierta del fichero sale con su fecha y lo que bloquea; una
    cerrada, no. Nace de los precios de solo secado, que solo estaban en la entrada `terminado`
    del 2026-12-01.
  - `pendiente_mal_escrito`: una línea abierta con otro formato se avisa. Nace de lo mismo: un
    pendiente que no se ve es el fallo que el fichero existe para evitar.
  - `juez_espera_sin_resultado`: nace de `ofertas-1` (la 5.1 sin hacer: DEVUELTO).
  - `juez_espera_marcada_sin_resultado`: nace de `pedidos-2c`, 4.1, marcada al avisar al owner.
  - `juez_espera_otro_dispositivo`: nace de `modulos-y-reglas-de-dependencia` (simulador en vez
    de iPhone: DEVUELTO).
  - `juez_espera_falla_suelta` y `juez_no_espera_falla_ligada`: nacen de `pedidos-2b`, cuyas
    correcciones tras probar en el iPhone salieron como `pedidos-2c`.
  - `juez_no_espera_contestada`: el par que impide bloquear de más. Nace de `ds-4`, cuya prueba,
    ya anotada, el juez dio por buena en la segunda ronda.
- **Sin eval.** `/kit-acepta` cambia en una frase: no se lanza si una línea lo dice. Lo que decide
  esa línea es una función con banco. Un eval que pruebe que el orquestador obedece costaría unos
  0,4–0,5 USD por caso y corrida, y por parejas. Queda como pregunta abierta.
- **Prosa** (`docs/FLUJO.md`, los comandos): `grep` de lo que cada criterio nombra,
  `claude plugin validate --strict .` y `scripts/autocomprueba.sh`.

## Decisiones del owner

Decisión del owner (2026-12-09): sí a cada una de las propuestas de abajo, tal como están escritas.

1. **¿El fichero lleva también las tareas del owner de los cambios, copiadas?** Propuesta: no.
   Dos copias se desincronizan, y la primera que lo haga es la que miente. `/kit-estado` las junta
   al leer: el sitio único para mirar es su primer bloque, y el fichero es el sitio único para
   escribir lo que no es de un cambio. La decisión común decía que la propuesta 7 escribe en el
   fichero; con esto, la 7 escribe tareas y salen en el mismo bloque.
2. **¿El dispositivo se compara por palabras?** Propuesta: sí. Cada palabra del dispositivo de la
   tarea tiene que estar en el del resultado, y un resultado con «simulador» o «emulador» no vale
   para una tarea que no los nombra. Es texto: «iPhone» dentro de «simulador de iPhone» lo para la
   segunda regla, no la primera.
3. **¿Una prueba del owner bloquea también archivar sin juez?** Propuesta: no se añade nada. Una
   tarea `[ ]` ya la frena `openspec archive`, que pide las tareas cerradas. Una marcada sin
   resultado no la frena nadie si no se pasa por el juez: se declara.
4. **¿Un par de evals para `/kit-acepta`** (no se lanza con la prueba abierta / sí con la prueba
   contestada)? Propuesta: no ahora, por lo dicho arriba. Si se quiere, cuesta alrededor de 1 USD
   por corrida del par, más el juez que lanza el segundo caso.

## Impact

- **Cambia**: `scripts/lib-kit.sh`, `scripts/estado.sh`, `scripts/verifica-estado.sh` (nuevo),
  `kit.conf` (un paso más), `commands/kit-estado.md`, `commands/kit-acepta.md`,
  `commands/kit-ciclo.md` (solo la sección de la bitácora), `docs/FLUJO.md`, `docs/PIEZAS.md`,
  `README.md`.
- **No cambia**: `agents/`, `hooks/`, `ciclo.sh`, `rodaja.sh`, `juez_indicado`.
- **Quien usa el kit**: `/kit-estado` empieza por un bloque nuevo. Las pruebas del owner escritas
  con otro formato no se leen; hasta reescribirlas, el cambio parece completo como hoy.
- **Coordinación**: no modifica el requisito de rondas de `estado-del-kit`, que toca
  `el-presupuesto-del-revisor-por-tipo-de-cambio`. Lo suyo va en requisitos añadidos.
- **Juez**: toca `scripts/`, así que pasa una ronda.

Decisión del owner (2026-12-14), tras la ronda 1 del revisor: una falla solo cuenta como contestada
con OTRO cambio que exista; donde arriba dice «un cambio que lo arregle», no vale el propio. La spec lo
recoge, y el revisor da una ronda más, para los arreglos de esta.

- Aprobado por el owner: 2026-12-09
