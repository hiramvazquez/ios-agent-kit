# Design

## Context

- `lo-que-espera-del-owner-en-un-sitio` fija la tarea del owner (`Owner, en <dispositivo>: <qué>`),
  su resultado y cuándo cuenta como contestada. Un resultado `falla: … → <cambio>` cuenta si el
  cambio existe. La lectura vive en `tareas_del_owner` (`lib-kit.sh`), y su banco es
  `scripts/verifica-estado.sh`.
- `un-prd-con-pantallas-trae-su-maqueta` hace que la propuesta copie las líneas
  `- Maqueta: <pantalla> · <estado> · <ruta>` de las pantallas que construye.
- `ciclo.sh` ya sabe de qué PRD es un cambio por su primera línea `- PRD:`. Un cambio activo de un
  PRD hace que el PRD no esté resuelto.
- `las-auditorias-saben-cuando-parar` marca los arreglos de una auditoría con `- Corrige: ronda
  <n>`. Un `- Corrige:` archivado pide otra ronda de auditoría.
- Ningún comando del kit tiene eval hoy (`LIMITES` de `kit.conf`). Los de los agentes son casos de
  `claude plugin eval` con graders sobre la traza.

## Goals / Non-Goals

**Goals:**
- Una lista corta, del acuerdo, que el owner pueda seguir con el teléfono en la mano.
- Que la fluidez se pruebe en la compilación que verá quien use la app.
- Que una falla en el teléfono deje enlazados el cambio que falló y el que lo arregla, en los dos
  sentidos.

**Non-Goals:**
- Compilar, instalar o medir en el teléfono.
- Una lista por PRD o por versión.

## Decisions

### D1. La genera un comando: `/kit-telefono`

Un solo sitio para las reglas de la lista y de la falla. `/kit-ciclo`, en `propone`, remite a él.
El owner o el agente lo invocan sobre cualquier cambio, también los que no salen del ciclo.

- **Descartado:** solo en `/kit-ciclo propone`. Los cambios de fuera del ciclo no tendrían lista, y
  esa sección ya la tocan otras tres propuestas.
- **Descartado:** un script que la saque de las `- Maqueta:`. Daría las pantallas, pero no los
  criterios que solo se ven en el teléfono, como el teclado de `pedidos-2e`. Eso pide leer prosa.

### D2. Vive en el `tasks.md` del cambio, como su última sección

Son tareas del owner, con el formato de `lo-que-espera-del-owner-en-un-sitio`. Las ve
`/kit-estado`, y `ciclo.sh` sabe que el cambio espera al owner si
`el-estado-del-ciclo-se-comprueba` está aplicado.

- **Descartado:** un fichero aparte por cambio. Sería un segundo sitio para la misma prueba.
- **Descartado:** copiarla en `pendientes-del-owner.md`. Es la pregunta 4: la decisión común lo
  pedía, y lo que es de un cambio ya sale en el mismo bloque.

### D3. Qué entra en la lista

1. Por pantalla que el acuerdo construye o cambia, y por teléfono: entrar y volver tres veces, en
   Release, y cada estado con maqueta, con su ruta. Las pantallas salen de las `- Maqueta:` del
   `proposal.md`, o de las que nombran sus criterios si no las hay.
2. Por criterio que solo se ve en el dispositivo, y por teléfono: el teclado, los gestos y botones
   del sistema, el borde de abajo y la zona segura, la cámara y los permisos, la fluidez.

Sin tope de tareas: la regla las limita. Se descartó «una por estado» (pregunta 2).

Cada lista de ValetLavanderia sale de un fallo medido el 2026-12-08:
- el teclado, de `pedidos-2c` y `pedidos-2e`;
- el borde de abajo, de la franja blanca de `pedidos-2e`;
- entrar y volver, del brinco de `navegacion-1`;
- el atrás del sistema, de la 1.2 de `navegacion-2`.

### D4. Release, en el dispositivo de la tarea

`· Release` va en la parte del dispositivo (`Owner, en iPhone · Release:`). Con la comparación por
palabras de la propuesta 5, un resultado sin «Release» no la contesta. No hace falta otra regla ni
otro código.

### D5. Los teléfonos, en `TELEFONOS`

`TELEFONOS="iPhone, Realme"`, en el `kit.conf` del proyecto, con los nombres que el owner usa en sus
resultados. Sin la variable, no hay lista, y el comando lo dice.

- **Descartado:** deducirlos de pruebas viejas o preguntar en cada propuesta. Lo primero adivina,
  y lo segundo para el `/loop` de `/kit-ciclo` en cada `propone`.

### D6. Una falla es un cambio del mismo PRD, con su marca propia

`/kit-telefono`, al anotar una `falla:`, propone un cambio:
- `- PRD:`: el del cambio que falló. Así el PRD no se resuelve hasta archivar el arreglo, sin
  tocar `ciclo.sh`;
- `- Sale de la prueba: <cambio> · <tarea>`: de dónde viene;
- en el Why, la línea de resultado entera, las palabras del owner y las rutas de sus capturas. Las
  capturas van en `capturas/` del cambio nuevo, como las de ValetLavanderia;
- primera tarea: reproducirlo fuera del teléfono, o anotar qué se intentó y que no se reproduce.
  No bloquea el arreglo, porque el tirón de `pedidos-2c` no se reproducía en el simulador;
- última tarea: la misma prueba, en el mismo teléfono, para que el arreglo no se archive sin ella.

Después añade `→ <cambio nuevo>` al resultado, y la prueba del original cuenta como contestada.

- **Descartado:** `- Corrige:`. Su archivo pide otra ronda de auditoría
  (`las-auditorias-saben-cuando-parar`), y una falla en el teléfono no es un hallazgo del auditor.
- **Descartado:** un PRD de corrección. Lo descarta la serie entera.
- **Descartado:** arreglarlo dentro del cambio que falló. Su prueba ya se hizo y su acuerdo está
  aprobado: un arreglo nuevo es un acuerdo nuevo, que el owner aprueba.

### D7. `/kit-estado` avisa de lo que no tiene prueba

En `lib-kit.sh`, `maquetas_del_cambio <cambio>` cuenta las `- Maqueta:` del `proposal.md` sin «no
aplica», en `MAQUETAS_N`. `estado.sh` avisa si `MAQUETAS_N > 0` y `tareas_del_owner` no da ninguna
tarea con dispositivo. Se prueba en `verifica-estado.sh`.

### D8. Una pareja de evals para la lista, y la falla con `grep`

La lista es juicio: qué criterio solo se ve en el dispositivo, qué pantalla cambia el acuerdo. La
pareja fija lo que tiene que salir y lo que no puede inventar. Los graders son expresiones sobre
la traza, porque lo que escribe el comando pasa por `Write` o `Edit`. Hay uno `llm` para «lo dice».

Decisión del owner (2026-12-16), al aplicar: el comando cargado en la traza ya contiene las palabras
que buscan los graders, así que los de la lista miran el `tasks.md` que queda, y no la traza.

El repositorio de juguete lleva `kit.conf` con `TELEFONOS`, un `- PRD:`, un PRD y el cambio. No
lleva código: el comando no lo lee.

## Risks / Trade-offs

- **[El comando no es invocable desde el eval]** → No se ha comprobado que `claude plugin eval`
  expanda un comando del plugin en el prompt. Si no, el prompt pide seguir
  `${CLAUDE_PLUGIN_ROOT}/commands/kit-telefono.md`, y el límite se declara.
- **[Un criterio de dispositivo que el comando no reconoce]** → Se queda fuera de la lista. La lista
  de D3 es la de los fallos medidos, y crece con el siguiente.
- **[El original se archiva con su prueba fallada]** → Es la pregunta 5. Lo que falla queda en un
  cambio activo, que no se archiva sin repetir la prueba.
- **[El owner no da capturas]** → El Why lleva sus palabras, y la primera tarea intenta
  reproducirlo. Sin captura ni reproducción, el arreglo es una hipótesis y se dice.

## Migration Plan

- Sin `TELEFONOS`, nada cambia salvo el aviso de `/kit-estado` en los cambios con `- Maqueta:`, que
  solo existen tras `un-prd-con-pantallas-trae-su-maqueta`.
- En ValetLavanderia, declarar `TELEFONOS` y, si el owner quiere, correr `/kit-telefono` sobre los
  cambios activos con pantallas. Es del proyecto.
