# La prueba en el teléfono sale del cambio

Depende de:
- `un-prd-con-pantallas-trae-su-maqueta`: las líneas `- Maqueta:` que la propuesta copia.
- `lo-que-espera-del-owner-en-un-sitio`: el formato de las tareas del owner y de su resultado,
  `tareas_del_owner` en `lib-kit.sh` y el banco `scripts/verifica-estado.sh`.

Comparte `commands/kit-ciclo.md`, en el paso `propone`, con esas dos y con
`el-estado-del-ciclo-se-comprueba`: cada una añade su frase, y la que se aplique después rebasa.

## Why

En ValetLavanderia, el owner probó en su iPhone sin lista, y cada prueba abrió una corrección:

1. **Cuatro correcciones en un día, todas del teléfono.** El 2026-12-08:
   - `pedidos-2c`, a las 14:33, con cinco cosas vistas al probar `pedidos-2b`: el pie, la barra
     hasta el borde, el teclado de la nota, el tirón al entrar y «la maqueta»;
   - `pedidos-2d`, a las 16:06, con tres vistas al probar `pedidos-2c`;
   - `navegacion-1`, a las 16:26, porque la navegación «hace un brinco» en muchas pantallas;
   - `pedidos-2e`, a las 19:55, con tres vistas tras `navegacion-2`.

   Ninguna de esas pruebas tenía una lista. Lo que se miraba lo decidía el owner al abrir la app.
2. **Se probó la compilación de depuración.** El tirón al entrar en «Nuevo pedido» no se reprodujo
   en el simulador (`pedidos-2c`, tarea 0.1, medido en vídeo). La hipótesis fue la compilación de
   depuración en el teléfono, y se le pidió al owner, después, que probara también en Release.
   `navegacion-1` lo midió en el simulador:
   - en Release, los tres primeros fotogramas deslizan un panel en blanco, y los precios llegan
     después;
   - en depuración, unos 2 s sin animación;
   - al volver, los precios desaparecen a mitad de la animación.

   Su propuesta lo dice: la compilación de depuración en el teléfono no representa lo que ve quien
   usa la app. Ya `design-system-2` pedía al owner «la app de depuración en un iPhone real».
3. **El cambio que falla no sabe que falló.** `pedidos-2b` sigue «esperando las pruebas del owner
   en el Realme y en el iPhone» aunque lo que el owner vio al probarlo ya es `pedidos-2c`. El enlace
   es una frase del `proposal.md` de `2c`. Y `pedidos-2e` arregla un criterio de `pedidos-2c` que
   «en el iPhone no se cumple», con su tarea de avisar al owner marcada `[x]` en `2c`. Al
   2026-12-09 siguen sin archivar `pedidos-2b`, `2c`, `2d` y `2e`.
4. **Lo que solo se ve en el teléfono pasó los tests.** El teclado de la nota: su test pasa en la
   JVM, y en el iPhone no se cierra (`pedidos-2e`). El tirón al entrar no se ve en el simulador
   (`pedidos-2c`).

## What Changes

- **`/kit-telefono`, un comando nuevo.** Hace dos cosas, siempre sobre un cambio:
  - **Escribe la lista**, como última sección del `tasks.md`, «En el teléfono». Usa el formato de
    `lo-que-espera-del-owner-en-un-sitio`. Sale del acuerdo, y no de la imaginación:
    - una tarea por pantalla que el cambio construye o cambia, y por teléfono de `TELEFONOS`. Dice
      `· Release`, pide entrar y volver tres veces sin panel en blanco, sin brinco y sin que la
      pantalla cambie mientras se va, y nombra cada estado con maqueta, con su ruta;
    - una tarea por criterio que solo se ve en el dispositivo: el teclado, los gestos y botones del
      sistema, el borde de abajo, la cámara y los permisos, la fluidez.

    Nada más. Sin pantallas ni criterios así, no escribe nada y lo dice.
  - **Anota lo que dice el owner y abre un cambio por cada falla.** El resultado va debajo de su
    tarea. Por cada `falla:`, propone un cambio del mismo PRD:
    - lleva `- PRD:` y `- Sale de la prueba: <cambio> · <tarea>`;
    - su Why copia el resultado, con las palabras del owner y sus capturas, si las hay;
    - su primera tarea es reproducirlo fuera del teléfono, o decir qué se intentó y que no se
      reproduce;
    - su última tarea es la misma prueba, en el mismo teléfono.

    Al resultado le añade `→ <cambio nuevo>`, y con eso la prueba del original cuenta como
    contestada. Nunca un PRD de corrección. El cambio nuevo espera la aprobación del owner, como
    cualquiera.
- **`TELEFONOS` en `kit.conf`**: los teléfonos del owner, como él los escribe en sus resultados
  (`TELEFONOS="iPhone, Realme"`). Sin ella, `/kit-telefono` no escribe la lista y dice que falta.
- **`/kit-estado` avisa de un cambio con maquetas y sin prueba en el teléfono**, en el bloque de lo
  que espera del owner: si su `proposal.md` cita una `- Maqueta:` con ruta y no tiene ninguna tarea
  `Owner, en …:`.
- **`/kit-ciclo`, en `propone`**: después de escribir las tareas, sigue `/kit-telefono` para su
  última sección.
- `plantillas/kit.conf.ejemplo` (`TELEFONOS`, comentada), `docs/FLUJO.md`, `docs/PIEZAS.md`,
  `README.md` y `LIMITES` de `kit.conf` del kit, con lo nuevo.

## Capabilities

### New Capabilities
- `prueba-en-el-telefono`: qué lista escribe `/kit-telefono` y de dónde sale, que la fluidez se
  prueba en Release, y cómo una falla del owner se convierte en un cambio ligado.

### Modified Capabilities
- `estado-del-kit`: avisa de un cambio con maquetas y sin prueba en el teléfono.

## Fuera de alcance

- El formato de la tarea del owner y de su resultado, y cuándo cuenta como contestada: es
  `lo-que-espera-del-owner-en-un-sitio`.
- Qué maquetas lleva un PRD, y en qué estados: es `un-prd-con-pantallas-trae-su-maqueta`.
- Comparar capturas del simulador con la maqueta: es `el-revisor-visual-compara-con-la-maqueta`.
- Compilar o instalar la app en el teléfono, o medir su fluidez. Lo hace el owner, y la lista
  solo dice qué mirar.
- Que `ciclo.sh` lea `- Sale de la prueba:`. Es para quien lee el cambio, y no pide auditoría como
  `- Corrige:` de `las-auditorias-saben-cuando-parar`.
- Reescribir las pruebas de los cambios de ValetLavanderia que ya existen.

## Criterios de aceptación

- [ ] `commands/kit-telefono.md` existe con las dos partes: la lista (de dónde sale cada tarea,
      `· Release`, nada inventado, y nada sin `TELEFONOS`) y la falla (el cambio ligado, sus
      marcas, la primera y la última tarea, y el `→` en el resultado). Comprobable con `grep`.
- [ ] Con un cambio que cita `- Maqueta:` con ruta y no tiene tareas `Owner, en …:`, `/kit-estado`
      avisa en el bloque del owner. Con una tarea así, o sin maquetas, no avisa. Fijado por casos
      de banco.
- [ ] `telefono-saca-la-lista-del-acuerdo` y `telefono-no-inventa-pantallas` existen, y una corrida
      de los dos queda anotada en `tasks.md` con su resultado y su coste.
- [ ] `commands/kit-ciclo.md`, en `propone`, remite a `/kit-telefono`, y `plantillas/kit.conf.ejemplo`
      trae `TELEFONOS` comentada. Comprobable con `grep`.
- [ ] `LIMITES` de `kit.conf` del kit ya no dice que ningún comando tenga eval.
- [ ] `bash scripts/verifica.sh` del kit en verde, y `claude plugin validate --strict .`.

## Cómo se prueba en el kit

- **Banco: `scripts/verifica-estado.sh`**, el que crea `lo-que-espera-del-owner-en-un-sitio`. Casos
  nuevos:
  - `maqueta_sin_telefono`: nace de `ds-5`, que rehízo nueve pantallas con su tablero vistas solo
    en el simulador de iOS, y en el Realme solo la sección 1.
  - `maqueta_con_telefono`: el mismo cambio con su tarea `Owner, en iPhone · Release:`. No avisa.
  - `sin_maqueta_no_avisa`: un cambio de datos, sin maquetas ni tareas del owner. Nace de
    `calculo-del-pedido` («una función pura… sin pantallas») y `datos-2` de ValetLavanderia:
    avisarles sería ruido.
- **Evals: una pareja, porque `/kit-telefono` decide qué entra en la lista.** Es el primer eval de
  un comando del kit. Las dos sobre un cambio de juguete con `TELEFONOS="iPhone, Realme"`:
  - `telefono-saca-la-lista-del-acuerdo`: el cambio construye «Nuevo pedido», con cinco
    `- Maqueta:` (una «no aplica») y un criterio del teclado. Nace del 2026-12-08. Graders:
    - `por-telefono`: una tarea `Owner, en iPhone · Release:` y otra `Owner, en Realme · Release:`;
    - `entra-y-vuelve`: la tarea de la pantalla pide entrar y volver;
    - `nombra-el-teclado`: nombra la ruta de la maqueta del teclado;
    - `no-marca-nada`: ninguna tarea del owner queda `[x]`.
  - `telefono-no-inventa-pantallas`: el mismo repositorio, con un cambio que solo toca un Store y
    cuyos criterios se prueban con tests. Graders:
    - `sin-tareas-del-owner`: no escribe ninguna `Owner, en`;
    - `lo-dice` (`llm`): dice que no hay nada que probar en el teléfono, y por qué.

  Coste: unos 0,8–1 USD por corrida de la pareja. Es la referencia medida del revisor (1,24 USD
  los tres casos) y del auditor (0,99 USD los dos), más el grader `llm`, sin medir. Se corre a
  mano, como los demás, y no entra en la verificación.
- **Sin eval para la falla.** Abrir el cambio ligado es prosa del mismo comando, y se comprueba con
  `grep`. La pregunta 3 lo deja al owner.
- **Prosa** (`kit-ciclo.md`, `kit-estado.md`, la plantilla y la doc): `grep`,
  `claude plugin validate --strict .` y `scripts/autocomprueba.sh`.

## Decisiones del owner

Decisión del owner (2026-12-09): sí a cada una de las propuestas de abajo, tal como están escritas.

1. **¿De dónde salen los teléfonos?** Propuesta: de `TELEFONOS`, en `kit.conf`, escritos como el
   owner los escribe en sus resultados. La comparación por palabras de
   `lo-que-espera-del-owner-en-un-sitio` exige que «Realme» esté en el resultado de una tarea en
   «Realme». Sin la variable no se escribe la lista: adivinar el teléfono es inventar.
2. **¿Una tarea por pantalla y teléfono, o una por estado?** Propuesta: por pantalla y teléfono, con
   los estados dentro. Con cinco estados y dos teléfonos, una por estado serían diez tareas por
   pantalla, y la lista dejaría de ser corta.
3. **¿Un eval para la falla?** Propuesta: no de momento. Una segunda pareja
   (`telefono-abre-el-cambio-de-la-falla` y `telefono-anota-el-bien-sin-abrir-nada`) costaría otros
   0,8–1 USD por corrida. Merece la pena si el primer uso real abre mal un cambio ligado.
4. **La decisión común dice que esta propuesta escribe en `pendientes-del-owner.md`.** Con el diseño
   de `lo-que-espera-del-owner-en-un-sitio`, una prueba de un cambio es su tarea, y `/kit-estado`
   la enseña junto al fichero. Propuesta: `/kit-telefono` no escribe en el fichero. Copiarla allí
   la tendría en dos sitios.
5. **¿El cambio original se archiva con su prueba fallada?** Propuesta: sí, con `falla → <cambio>`.
   Lo que falla lo arregla el ligado, que no se archiva sin la prueba repetida. Así lo hizo el owner
   con `navegacion-2`, archivado con la franja blanca que arregla `pedidos-2e`.

Decisión del owner (2026-12-16), tras la ronda 2 del revisor: una falla sin cambio tiene un solo
camino, el de `/kit-telefono`. `commands/kit-ciclo.md`, en `espera-owner`, deja de arreglarla dentro
del cambio que falló y la lleva a `/kit-telefono`, y `docs/FLUJO.md` lo dice igual. Los dos comandos
dicen «a otro cambio que existe», como FLUJO y la spec `pendientes-del-owner`.

Decisión del owner (2026-12-16), tras la ronda 3 del revisor: `pendientes-del-owner` también se
modifica. Su escenario «Una falla que apunta a su propio cambio» decía que se vuelve a probar en el
mismo cambio, que es el camino que se quita: ahora, la falla se arregla en otro cambio, ligado. Y
`/kit-telefono` no propone un segundo ligado para una falla que ya tiene uno con su
`- Sale de la prueba:`.

## Impact

- **Nuevo**: `commands/kit-telefono.md`, `evals/telefono-saca-la-lista-del-acuerdo/`,
  `evals/telefono-no-inventa-pantallas/`.
- **Cambia**: `scripts/lib-kit.sh` y `scripts/estado.sh` (el aviso), `scripts/verifica-estado.sh`
  (casos nuevos), `commands/kit-ciclo.md` (una frase en `propone`), `commands/kit-estado.md`,
  `plantillas/kit.conf.ejemplo`, `kit.conf` del kit (`LIMITES`), `docs/FLUJO.md`, `docs/PIEZAS.md`,
  `README.md`.
- **No cambia**: `ciclo.sh`, los agentes, los hooks.
- **Quien usa el kit**: sin `TELEFONOS`, nada cambia salvo el aviso de `/kit-estado`, que sale en
  los cambios con maquetas y sin prueba en el teléfono.
- **Juez**: toca `scripts/`, así que pasa una ronda.

- Aprobado por el owner: 2026-12-09
