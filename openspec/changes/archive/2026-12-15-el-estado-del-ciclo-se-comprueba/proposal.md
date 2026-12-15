# El estado del ciclo se comprueba

Depende de: `lo-que-espera-del-owner-en-un-sitio` (el formato de las tareas del owner, y
`tareas_del_owner` en `lib-kit.sh`).

Comparte `scripts/ciclo.sh` y `scripts/verifica-ciclo.sh` con `un-prd-con-pantallas-trae-su-maqueta`
y `las-auditorias-saben-cuando-parar`, y la lista de acciones de la bitácora con
`kit-aprueba-escribe-la-aprobacion`. La que se aplique después rebasa sobre las otras.

## Why

En ValetLavanderia, el ciclo dejó de mandar sin que nada lo dijera:

1. **Un cambio que esperaba al owner bloqueaba la serie, y la serie siguió por fuera.** El
   2026-12-09, `ciclo.sh` del kit sobre ese repositorio da
   `aplica openspec/changes/pedidos-2b-guardar-hojas-y-busqueda` («en curso: ya empezado»). Ese
   cambio lleva sus 21 tareas hechas y espera las pruebas del owner en el Realme y en el iPhone
   desde la entrada `aplica` de las 15:08 del 2026-12-08. Mientras, se aplicaron por fuera de lo
   que daba `ciclo.sh`:
   - `pedidos-2c`, a las 15:35;
   - `pedidos-2d`, a las 17:25;
   - `navegacion-2`, a las 19:40 y a las 20:25.

   Quedaron cuatro cambios completos sin archivar: `pedidos-2b` (21/21), `2c` (16/16), `2d` (8/8)
   y `2e` (11/11). La prueba del owner no era una tarea, y `ciclo.sh` no tiene un estado para «espera
   al owner, sigue con otro».
2. **La bitácora la escribía el agente de memoria.** `openspec/ciclo.md` tiene 130 entradas:
   - 16 sin hora;
   - dos pares fuera de orden: `ds-4` a las 18:25 detrás de `ds-3` a las 23:05, y `catalogo-3` a
     las 05:00 detrás de `catalogo-2` a las 05:20;
   - horas que no casan con el commit que las trae: la de `ds-3` dice 23:05 y su commit, 72876ce,
     es de las 16:53; la de `catalogo-2` dice 2026-12-01 05:20 y su commit, 2c10d2c, es del
     2026-11-30 a las 20:08;
   - tres acciones que `/kit-ciclo` no define: «acuerdo» (7 veces), «aprueba» (2) y «fuera del
     ciclo» (1). La segunda la define `kit-aprueba-escribe-la-aprobacion`.
3. **Un PRD con la mitad duplicada pasó una semana sin que nada lo viera.**
   `docs/prd/siguientes/13-recogidas.md` repitió cinco secciones `##` desde f659eb4 (2026-11-30)
   hasta que el owner las quitó a mano en a8b8f53 (2026-12-07). Las dos mitades no eran iguales:
   en una, la pregunta 3 estaba respondida, y en la otra seguía abierta. Medido el 2026-12-09: los
   30 PRDs de ese proyecto no repiten hoy ningún encabezado, de ningún nivel.

## What Changes

- **Un cambio que solo espera al owner no para la serie.** Es uno aprobado y empezado, al que solo
  le quedan tareas del owner y alguna sin contestar, según `lo-que-espera-del-owner-en-un-sitio`.
  - `ciclo.sh` no lo da como `aplica`. Lo lista en «esperan al owner:», con sus tareas, y da el
    paso siguiente que quede.
  - Si no queda ninguno, la primera línea es `espera-owner <cambio>…`, y nunca `terminado` mientras
    alguno espere.
  - Un cambio con una tarea del agente abierta sigue en curso, aunque tenga también una del owner.
- **Un cambio en curso con todas sus tareas hechas** sigue saliendo como `aplica`, y debajo dice que
  solo queda cerrarlo y archivarlo. Sin acción nueva: `navegacion-2` se archivó por `aplica` en
  cuanto llegó la prueba de Android (entrada de las 20:25 del 2026-12-08).
- **La cabecera de cada entrada la da el ciclo**: `ciclo.sh --entrada <acción> [<resto>]` imprime
  `## AAAA-MM-DD HH:MM · <acción> · <resto>`, con la hora del reloj. Con una acción que no está en
  la lista de la bitácora, sale con 1 y dice cuáles hay. No escribe nada.
- **`ciclo.sh` avisa de la última entrada** de `openspec/ciclo.md` si no lleva hora, si su hora es
  anterior a la de la entrada de antes o si su acción no está en la lista. Es un aviso, debajo de la
  acción: no cambia el paso.
- **Un PRD con secciones repetidas no se propone.** Cuando `ciclo.sh` da `propone <prd>` y ese PRD
  repite un encabezado `#` o `##` fuera de un bloque de código, debajo sale
  `⚠ el PRD repite secciones:` con los títulos. `/kit-ciclo` no propone: se los enseña al owner y
  para.
- **`commands/kit-ciclo.md`**:
  - la acción `espera-owner`;
  - en `aplica`, qué hacer cuando solo quedan tareas del owner: commit del código por la puerta,
    sin archivar;
  - `revisa-árbol` con el código de un cambio que espera;
  - la cabecera por `--entrada`, y el `⚠` de `propone`.
- `docs/FLUJO.md` («En ciclo») y `docs/PIEZAS.md` (`ciclo.sh`), con lo nuevo.

| comprobación | aviso o paro |
|---|---|
| un cambio que solo espera al owner | ni lo uno ni lo otro: la serie sigue con otro, y `espera-owner` si no queda nada |
| un cambio en curso con todas sus tareas hechas | `aplica`, con la línea que dice que queda archivar |
| la última entrada de la bitácora mal escrita | aviso |
| el PRD que toca proponer repite secciones | paro de ese paso: no se propone sin el owner |

## Capabilities

### New Capabilities

### Modified Capabilities
- `ciclo-de-prds`: el ciclo deja seguir la serie mientras un cambio espera al owner, da la cabecera
  de la bitácora con la hora del reloj, avisa de una entrada mal escrita y no propone un PRD con
  secciones repetidas.

## Fuera de alcance

- El formato de las tareas del owner y `/kit-estado`: son `lo-que-espera-del-owner-en-un-sitio`.
- Reescribir entradas viejas de la bitácora. El agente no reescribe las anteriores; el owner puede.
- Buscar bloques de texto repetidos en un PRD, o mirar PRDs de subcarpetas de `PRDS`.
- Arreglar un PRD: es del owner.
- Una acción `archiva`: no hay fallo medido que la pida.
- Cambiar qué se registra al aprobar: es de `kit-aprueba-escribe-la-aprobacion`. Su acción,
  `aprueba`, entra en la misma lista, la aplique quien la aplique primero.
- Que `ciclo.sh` o `estado.sh` lean `openspec/deuda.md`, que `las-auditorias-saben-cuando-parar`
  deja aquí si hiciera falta. No hay fallo medido que lo pida.

## Criterios de aceptación

- [ ] Con un cambio aprobado y empezado al que solo le quedan tareas del owner sin contestar, y otro
      aprobado sin empezar, la primera línea es `aplica` sobre el otro. El primero sale en «esperan
      al owner:» con sus tareas. Fijado por un caso de banco.
      Decisión del owner (2026-12-15): revocado con la 6. La primera línea es el paso que quede sin
      aplicar, y `espera-owner` si no queda ninguno; el otro sale en «bloqueados:». Fijado por
      `espera_owner_no_empieza_otro`.
- [ ] Con una tarea del agente abierta además de la del owner, el cambio sigue `aplica`. Fijado por
      un caso de banco.
- [ ] Sin nada más que hacer, la primera línea es `espera-owner <cambio>` y no `terminado`. Fijado
      por un caso de banco.
- [ ] Un cambio en curso con todas sus tareas hechas da `aplica`, con una línea que dice que queda
      cerrar y archivar. Fijado por un caso de banco.
- [ ] `ciclo.sh --entrada aplica "<prd> → <cambio>"` imprime la cabecera con la fecha y la hora del
      reloj, y no escribe nada. Con `--entrada acuerdo …` sale con 1 y lista las acciones. Fijado
      por casos de banco.
- [ ] La última entrada sin hora, o anterior a la de antes, sale avisada. Con entradas viejas mal
      escritas y la última bien, no sale ningún aviso. Fijado por casos de banco.
- [ ] Con `propone` sobre un PRD que repite secciones `##`, sale `⚠ el PRD repite secciones:` con
      sus títulos, y otro PRD sin repetidas no da aviso. Fijado por un caso de banco.
- [ ] `commands/kit-ciclo.md` describe `espera-owner`, el cierre sin archivar, `--entrada` y el `⚠`
      de `propone`. Comprobable con `grep`.
- [ ] Los casos de hoy de `verifica-ciclo.sh` siguen en verde, «solo lee» incluido.
- [ ] `bash scripts/verifica.sh` del kit en verde.

## Cómo se prueba en el kit

- **Banco: `scripts/verifica-ciclo.sh`**, que ya es el de `ciclo.sh`. Casos nuevos, cada uno con su
  fallo de ValetLavanderia:
  - `espera_owner_sigue_con_otro`: nace de `ciclo.sh` dando `aplica pedidos-2b` mientras se
    aplicaban `2c`, `2d` y `navegacion-2` por fuera.
  - `espera_owner_con_tarea_del_agente`: nace de la 1.1 de `pedidos-2b`, una prueba del owner a
    mitad del cambio («si el gesto no pregunta, se para ahí»). Fija que el ciclo no salta de más.
  - `espera_owner_sin_nada_mas`: nace del 2026-12-08 por la noche, con `2b`–`2e` esperando y nada
    que dijera que la serie esperaba al owner.
  - `todas_hechas_aplica`: nace de `navegacion-2`, archivado por `aplica` al llegar la prueba.
  - `entrada_con_la_hora_del_reloj`: nace de `ds-3`, cuya entrada dice 23:05 y cuyo commit es de
    las 16:53.
  - `entrada_rechaza_una_accion_desconocida`: nace de «acuerdo» y «fuera del ciclo».
  - `ultima_entrada_sin_hora`: nace de las 16 entradas sin hora.
  - `ultima_entrada_fuera_de_orden`: nace de `ds-4` (18:25) detrás de `ds-3` (23:05).
  - `historia_vieja_no_avisa`: nace de esas mismas 130 entradas. Sin él, el proyecto llevaría un
    aviso perpetuo que nadie puede arreglar.
  - `prd_con_secciones_repetidas`: nace del PRD 13 (f659eb4 → a8b8f53).
- **Sin eval.** Lo que decide cada paso es `ciclo.sh`, con banco. Lo que cambia en
  `/kit-ciclo` es prosa que obedece su primera línea y sus avisos: `grep`,
  `claude plugin validate --strict .` y `scripts/autocomprueba.sh`.

## Decisiones del owner

Decisión del owner (2026-12-09): sí a cada una de las propuestas de abajo, tal como están escritas.

1. **¿La bitácora se comprueba entera, o solo su última entrada?** Propuesta: la última. El agente
   no puede reescribir las anteriores, y en ValetLavanderia serían 16 avisos para siempre. Se ve en
   la vuelta siguiente al paso que la escribió.
2. **¿«acuerdo» y «fuera del ciclo» entran como acciones?** Propuesta: no. Las decisiones viven en
   el acuerdo, y la `nota:` de la entrada siguiente las nombra. Un cambio fuera del ciclo deja su
   archivo y su commit. «aprueba» sí entra, porque la escribe `aprueba.sh` con la hora del reloj
   (`kit-aprueba-escribe-la-aprobacion`).
3. **¿Qué cuenta como sección repetida?** Propuesta: un encabezado `#` o `##` con el mismo texto,
   fuera de un bloque de código. Los bloques de texto repetidos dan falsos positivos y no hay fallo
   medido que los pida. Los `###` pueden repetirse con razón («Criterios» en cada apartado).
4. **¿Se miran los PRDs de subcarpetas, como `docs/prd/siguientes/`?** El PRD 13 pasó ahí la semana
   del duplicado. Propuesta: no. Se mira el PRD al proponerlo, que es cuando el duplicado cuesta.
5. **¿La hora es la del final del paso o la del principio?** Propuesta: la del final, con
   `--entrada` justo antes del commit. Así casa con él. La del principio, impresa por `ciclo.sh`
   en su salida, haría que esa salida dejara de ser la misma con el mismo disco.
6. **¿Otro cambio del mismo PRD puede empezar mientras uno espera al owner?** Propuesta: sí, como
   hizo el owner con `pedidos-2c` sobre `2b`. Un PRD que `Depende de:` este sigue esperando,
   porque el PRD no está resuelto hasta archivar.

Decisión del owner (2026-12-15), tras el RED de la ronda 1 del revisor: arreglar los dos hallazgos
y pasar una segunda ronda. Con la 6, dos cambios pueden estar empezados a la vez: el que vuelve del
owner con todo hecho cede el turno al otro, y al árbol con código sin commitear si alguno espera al
owner, porque ese código es del que espera. Y con el código de uno que espera, `revisa-árbol` hace lo
que falte de verificar y revisar antes del commit.

Decisión del owner (2026-12-15), tras el RED de la ronda 2: la regla anterior adivinaba por las
tareas qué cambio había commiteado ya su código, y una prueba del owner contestada a mitad de otro
cambio la engañaba. La sustituye una marca: `/kit-ciclo` escribe `- Espera al owner: AAAA-MM-DD` en
el commit del código del cambio que espera, y `ciclo.sh` solo se fía de la de `HEAD`. El requisito
«Un cambio que vuelve del owner no quita el turno» se reescribe con ella, y pasa una tercera ronda
del revisor.

Decisión del owner (2026-12-15), tras el RED de la ronda 3: se mantiene la marca, remendada. La de
una espera anterior seguía en `HEAD` cuando una falla reabría el cambio, y le quitaba el turno a
medias. Ahora solo vuelve del owner un cambio con todo hecho, y la marca cuenta con las tareas del
agente como en `HEAD`. Se descartó revocar la decisión 6. El requisito se reescribe otra vez, y pasa
una cuarta ronda del revisor.

Decisión del owner (2026-12-15), tras el RED de la ronda 4: se revoca la 6. Las cuatro rondas
encontraron el mismo fallo por caminos distintos: con dos cambios empezados a la vez, el código sin
commitear y lo que ve la rodaja no dicen de cuál son. Mientras un cambio espera al owner no se
empieza otro: la serie sigue proponiendo y auditando, y si no queda nada de eso da `espera-owner`.
Se quitan la marca `- Espera al owner:` y D8-D10, y con ellos el requisito «Un cambio que vuelve del
owner no quita el turno». Cambian, sin reescribirlos aquí:
- el primer punto de «What Changes» y la primera fila de su tabla, que decían que la serie sigue con
  otro;
- el primer criterio de aceptación, que lleva debajo esta decisión;
- el escenario «Solo le quedan las pruebas del owner» del delta;
- el caso `espera_owner_sigue_con_otro`, que pasa a `espera_owner_no_empieza_otro`;
- lo que «Impact» dice de quien usa el kit: la serie ya no aplica otro mientras espera.

Seguir con otro mientras se espera, si se quiere, va en un cambio propio. Pasa una quinta ronda del
revisor.

Decisión del owner (2026-12-15), tras el AMBER de la ronda 5: arreglar sus cuatro hallazgos y pasar
una sexta ronda del revisor. Tres son de prosa: una falla que se arregla en el mismo cambio entra
como tarea del agente; aparcar uno que ya esperó para la serie; y con código sin commitear se sigue
por el paso 2. El cuarto es de `ciclo.sh`: da `revisa-árbol` también con un archivado o una spec sin
commitear, que es lo único que deja un corte al cerrar uno que esperó. Por eso el requisito «No se
empieza nada sobre código sin commitear» entra en el delta como modificado.

## Impact

- **Cambia**: `scripts/ciclo.sh` y su cabecera, `scripts/verifica-ciclo.sh` (casos nuevos),
  `commands/kit-ciclo.md` (acciones, `aplica`, `revisa-árbol`, `propone` y la cabecera de la
  bitácora), `docs/FLUJO.md`, `docs/PIEZAS.md`.
- **No cambia**: `estado.sh`, `lib-kit.sh` (usa lo que añade la propuesta de la que depende).
- **Quien usa el kit**: con las pruebas del owner escritas como tareas, la serie sigue mientras
  espera. Con las de antes, `ciclo.sh` da lo mismo que hoy.
- **Juez**: toca `scripts/`, así que pasa una ronda.

- Aprobado por el owner: 2026-12-09
