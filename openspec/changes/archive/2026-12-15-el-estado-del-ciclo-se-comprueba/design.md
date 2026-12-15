# Design

## Context

- `ciclo.sh` busca el cambio en curso recorriendo los activos de cada PRD. El primero aprobado, sin
  aparcar y empezado —`- En curso:` o alguna tarea cerrada— es el que sale como `aplica`, siempre.
  Por eso un cambio completo que espera al owner bloquea la serie.
- `ciclo.sh` no lee la bitácora. La escribe el agente al final de cada paso, cabecera incluida, y
  `/kit-ciclo` le prohíbe reescribir las anteriores.
- `ciclo.sh` lee de cada PRD sus marcas (`Depende de:`, `- Auditado:`), no su estructura.
- `lo-que-espera-del-owner-en-un-sitio` añade `tareas_del_owner` a `lib-kit.sh`, con
  `OWNER_PENDIENTES` y `OWNER_SIN_MARCAR`. Esta propuesta la usa y no la redefine.

## Goals / Non-Goals

**Goals:**
- Que la serie siga mientras un cambio espera al owner, y que la primera línea lo diga cuando solo
  queda esperar.
  - Revocado en parte por D11: mientras uno espera no se empieza otro; proponer y auditar siguen.
- Que la hora de la bitácora salga del reloj, no de la memoria del agente.
- Que un PRD contradictorio no llegue a una propuesta.

**Non-Goals:**
- Comprobar la bitácora entera ni arreglar la historia.
- Un linter de PRDs.

## Decisions

### D1. «Espera al owner» se calcula con lo que ya da `lib-kit.sh`

Un cambio espera al owner si `OWNER_PENDIENTES > 0` y todas sus tareas `[ ]` son del owner
(`TAREAS_TOTAL - TAREAS_HECHAS == OWNER_SIN_MARCAR`). Un `[x]` del owner sin resultado también
espera: lo cuenta `OWNER_PENDIENTES` aunque no esté abierto. En el recorrido, un cambio así no
puede ser `EN_CURSO` y va a una lista propia, como los aparcados.

El orden de acciones solo gana `espera-owner`, después de `espera-aprobación` y antes de
`terminado`: con aprobaciones pendientes manda esa, y la lista de los que esperan sale igual debajo.
Si ya existe `espera-maqueta` (`un-prd-con-pantallas-trae-su-maqueta`), `espera-owner` va antes: el
código está hecho y solo falta una prueba, y una maqueta está más lejos.

- **Descartado:** aparcar el cambio que espera. Aparcar guarda el código en un stash y dice que
  decide el owner sobre un choque. Aquí el código está hecho y commiteado, y lo que falta es un
  resultado.
- **Descartado:** contar como espera cualquier cambio con una prueba del owner abierta. La 1.1 de
  `pedidos-2b` era una prueba a mitad del cambio, con trabajo del agente detrás que dependía de
  ella.

### D2. Sin acción `archiva`

Un cambio en curso con todo hecho sale como `aplica`, con una línea debajo: «todas sus tareas
hechas: queda cerrar y archivar». `/kit-ciclo` ya tiene esos pasos en `aplica`, y `navegacion-2`
se archivó así.

- **Descartado:** `archiva <cambio>`. Sería otra acción, otra entrada en `/kit-ciclo` y otra en la
  lista de la bitácora, sin fallo que la pida.

### D3. La cabecera la imprime `ciclo.sh --entrada`, al final del paso

`ciclo.sh --entrada <acción> [<resto>]` comprueba la acción contra la lista y saca
`## $(date '+%Y-%m-%d %H:%M') · <acción> · <resto>`. El agente la invoca justo antes de añadir la
entrada, que va justo antes del commit, así que la hora casa con él.

- **Descartado:** imprimir la cabecera en la salida normal de `ciclo.sh`, al principio del paso.
  La spec pide que esa salida sea la misma con el mismo disco, y con la hora dejaría de serlo. Y
  un `aplica` largo, como el de `ds-3`, quedaría con la hora de empezar.
- **Descartado:** que el agente corra `date`. Daría la hora, pero no comprobaría la acción.

### D4. Una lista de acciones, en un sitio

Un array en `ciclo.sh` con las acciones de la bitácora:
- las que da `ciclo.sh`: `propone`, `revisa-árbol`, `audita`, `espera-auditoría`,
  `espera-aprobación`, `espera-owner`, `aplica` y `terminado`, más `espera-maqueta` si ya está
  `un-prd-con-pantallas-trae-su-maqueta`;
- y `aprueba`, si ya está `kit-aprueba-escribe-la-aprobacion`, que la escribe `aprueba.sh`.

Lo leen `--entrada` y el aviso de la última entrada. La cabecera del script la cita, en vez de
repetirla. La propuesta que llegue después de esta añade la suya al array.

### D5. De la bitácora se mira la última entrada, y solo para avisar

Se leen las dos últimas cabeceras `^## ` de `openspec/ciclo.md`. Hay aviso si la última no casa con
`## AAAA-MM-DD HH:MM · <acción> ·`, si su acción no está en la lista, o si su fecha y hora, como
texto, son menores que las de la penúltima. Sin fichero, o con una sola entrada, no se compara.

- **Por qué solo avisar:** la bitácora es registro, no acuerdo. Parar la serie por su formato
  costaría más que el fallo.
- **Por qué solo la última:** las anteriores no las puede tocar el agente. En ValetLavanderia
  serían 16 avisos fijos, y un aviso fijo se deja de leer.

### D6. Secciones repetidas: encabezados `#` y `##`, fuera de bloques de código, al proponer

Un `awk` que se salta lo que va entre dos líneas de tres acentos graves y saca los encabezados de
nivel 1 y 2 con el texto normalizado de espacios. Repetidos, por `sort | uniq -d`. Solo sobre el PRD
de `propone`.

- **Medido el 2026-12-09:** el PRD 13 de antes de a8b8f53 da cinco `##` repetidos, y los 30 PRDs de
  ValetLavanderia, ninguno de ningún nivel.
- **Descartado:** bloques de texto repetidos. Sin fallo que lo pida, y con plantillas o listas
  cortas («Ninguno») daría ruido.
- **Descartado:** parar la serie con una acción propia. Los PRDs van en orden, y saltarse uno para
  proponer el siguiente rompería ese orden. Basta con que `propone` no se haga, y lo dice
  `/kit-ciclo`.

### D7. `/kit-ciclo`: solo lo que cambia

- La acción `espera-owner`: enseñar las tareas que da `ciclo.sh` (y `/kit-estado`, primero) y parar.
  En `/loop`, dejar de programar vueltas.
- En `aplica`, cuando `/kit-estado` diga «espera al owner» y no queden tareas del agente: verifica,
  revisión, commit del código por la puerta sin archivar, y la entrada con
  `resultado: espera al owner: <tareas>`.
- En `revisa-árbol`: el código sin commitear puede ser de un cambio que espera; se termina su commit.
- En `propone`: con el `⚠` de secciones repetidas, no se propone.
- En «La bitácora»: la cabecera es la salida de `--entrada`.

La sección de la bitácora también la toca `lo-que-espera-del-owner-en-un-sitio`, en otra frase. La
de `propone`, `la-prueba-en-el-telefono-sale-del-cambio`, en otro paso.

### D8. Tras la ronda 1: el que vuelve del owner no quita el turno

Con la decisión 6 puede haber dos cambios empezados, y `ciclo.sh` se quedaba con el primero por
ruta: el que volvía del owner, que se cerraba llevándose el código sin revisar del otro. Ahora uno
empezado con todo hecho y alguna tarea del owner, contestada, solo es el en curso si no hay otro, y
si alguno espera al owner, solo con el árbol limpio: ese código es del que espera, y sale
`revisa-árbol`. Sin nadie esperando, el código sin commitear se da por suyo, como antes.

- **Descartado:** volver a un solo cambio empezado, que deshace la decisión 6.

### D9. Tras la ronda 2: lo dice una marca commiteada

D8 daba por vuelto del owner a cualquier cambio con todo hecho y alguna tarea del owner contestada,
y eso no dice si su código está commiteado: con una prueba del owner contestada a mitad de otro
cambio, los dos lo parecían y se cerraba el primero por ruta. Ahora lo dice `- Espera al owner:
AAAA-MM-DD`, que `/kit-ciclo` escribe en el commit del código del cambio que espera. `ciclo.sh` la
lee de `HEAD` y no del disco: escrita y sin commitear, no cuenta. Sustituye a la regla de D8, y lo
demás de D8 sigue.

- **Descartado:** adivinarlo por las tareas, por las rondas del revisor o por el árbol sucio: nada
  de eso lo dice.
- **Límite:** la marca dice que el código se commiteó con ella; nada lo comprueba fichero a fichero.

### D10. Tras la ronda 3: la marca, con todo hecho y las tareas como en HEAD

La marca de D9 no caduca: un cambio que ya esperó la conserva en `HEAD` cuando una falla del owner
lo reabre con una tarea del agente, y D9 lo daba por vuelto con esa tarea abierta. Ahora vuelve del
owner solo con todas sus tareas hechas, como en D8. Y la marca cuenta solo si las tareas del agente
del disco son las de `HEAD`: cerrar la tarea del arreglo sin commitear es trabajo sin commitear.
Las del owner no se comparan, porque él las contesta en el disco. Lo demás de D9 sigue.

- **Descartado:** revocar la decisión 6, que restaba; el owner la mantiene.
- **Límite:** un arreglo hecho sin su tarea del agente no invalida la marca.

### D11. Tras la ronda 4: se revoca la decisión 6

D8, D9 y D10 intentaron que `ciclo.sh` supiera de cuál de dos cambios empezados es el código sin
commitear. Probaron por el orden de ruta, por las tareas y por una marca, y cada ronda del revisor
encontró un camino que desmentía la regla. La causa es tener dos empezados: el árbol y la marca de
la rodaja son de uno solo. Ahora, mientras un cambio espera al owner, `ciclo.sh` no da `aplica`
sobre uno sin empezar, y lo lista en «bloqueados:». Proponer y auditar no tocan el código, y siguen.
D8, D9 y D10 quedan sin efecto, y su código se quitó.

- **Descartado:** un quinto remiendo, el que proponía la ronda 4.
- **Límite:** dos cambios empezados a la vez por fuera del ciclo siguen por orden de ruta, como antes
  de este cambio.

### D12. Tras la ronda 5: un archivado sin commitear también para

El que espera al owner commitea su código antes de archivar. Si una vuelta se corta entre archivar
y commitear, solo quedan `openspec/changes/archive/` y `openspec/specs/`, y eso queda fuera de lo
que `revisa-árbol` miraba: acabaría en el commit del siguiente. Ahora `ciclo.sh` los mira también.
El banco commitea sus archivados, como un proyecto. Hasta ahora los dejaba sueltos, porque nadie
miraba ahí.

- **Descartado:** mirar todo `openspec/`. Ahí se escriben a diario, sin commitear, la bitácora, las
  propuestas y las líneas del owner.
- **Límite:** una spec editada a mano y sin commitear también para la serie, hasta que se commitee.

## Risks / Trade-offs

- **[Las pruebas del owner escritas a la antigua]** → Con ellas no hay espera: `ciclo.sh` da
  `aplica` sobre el cambio completo, como hoy. Se dice en `docs/FLUJO.md`.
- **[El agente escribe la cabecera a mano igual]** → El aviso de la última entrada lo ve en la
  vuelta siguiente. No lo impide.
- **[Avisos falsos por la zona horaria]** → Declarado en la spec.
- **[Dos cambios del mismo PRD a la vez]** → Revocado con la decisión 6 (D11): mientras uno espera
  al owner, no se empieza otro.
- **[La serie se para mientras el owner no contesta]** → Es el precio de D11. Proponer y auditar
  siguen, y `espera-owner` dice qué falta.

## Migration Plan

- `verifica-ciclo.sh`: los casos de hoy no llevan tareas del owner, así que no cambian.
- En un proyecto, la primera vuelta tras instalar puede avisar de su última entrada si se escribió
  a mano. Desaparece con la siguiente, escrita con `--entrada`.
