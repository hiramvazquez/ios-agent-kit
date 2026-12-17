# Tasks

Empieza cuando estén archivados `lo-que-espera-del-owner-en-un-sitio` y
`un-prd-con-pantallas-trae-su-maqueta`: usa su formato, su función y su banco.

## 1. El aviso de `/kit-estado`

- [x] 1.1 `scripts/lib-kit.sh`: `maquetas_del_cambio <cambio>`, con `MAQUETAS_N` (diseño D7).
      `scripts/estado.sh`: el aviso en el bloque del owner. Verificación: `bash -n`, shellcheck y
      la 1.2.
      Hecho el 2026-12-16: `bash -n` limpio con bash 5 y 3.2, y `shellcheck -S warning` sin nada. El
      aviso es una línea `⚠️  <cambio>: cita N maqueta(s) y no tiene ninguna prueba en el teléfono —
      la escribe /kit-telefono`; el límite del delta, en la cabecera de `estado.sh`.
- [x] 1.2 `scripts/verifica-estado.sh`: `maqueta_sin_telefono`, `maqueta_con_telefono` y
      `sin_maqueta_no_avisa`, cada uno con el fallo de ValetLavanderia del que nace en su
      comentario. Verificación:
      - en verde con bash 5 y con `/bin/bash` 3.2;
      - contra `HEAD:scripts/estado.sh` falla `maqueta_sin_telefono`, y los otros dos ya pasan.
        Anotar aquí las cifras.

      Medido el 2026-12-16: 13 de 13 con bash 5.3.20 y con `/bin/bash` 3.2.57 (9 de antes y 4
      nuevos). Contra el `estado.sh` de HEAD, con sus scripts al lado: 12 de 13, falla solo
      `maqueta_sin_telefono`. El cuarto caso, `release_en_depuracion`, es el escenario «Probada en
      depuración» del delta; ya pasa con HEAD, como dice D4. `maqueta_sin_telefono` lleva además una
      tarea del owner sin dispositivo, y `solo_no_aplica`, una maqueta sin ruta. Cinco mutantes, los
      cinco cazados: «no aplica» cuenta, una maqueta sin ruta cuenta, cualquier tarea del owner quita
      el aviso, avisa aunque haya prueba, y sin aviso.

## 2. El comando

- [x] 2.1 `commands/kit-telefono.md`, nuevo:
      - la lista: de dónde sale cada tarea (D3), `· Release` (D4), `TELEFONOS` (D5), y qué no
        escribe;
      - la falla: el cambio ligado, sus dos marcas, su Why, su primera y su última tarea, y el `→`
        en el resultado (D6);
      - que nunca escribe un PRD, ni marca `[x]` una tarea del owner sin su resultado.

      Los formatos los enlaza en `docs/FLUJO.md`, sin repetirlos. Verificación:
      `claude plugin validate --strict .` lo carga, y
      `grep -n 'Sale de la prueba\|TELEFONOS\|Release' commands/kit-telefono.md` da las tres.
      Hecho el 2026-12-16: `claude plugin validate --strict .` da «✔ Validation passed», y el `grep`
      da las tres (`Release` en las líneas 2, 17, 25 y 26; `TELEFONOS` en la 29 y la 30;
      `Sale de la prueba` en la 46). `· Release` va en todas las tareas de la lista, también en las
      de un criterio: la fluidez es uno de ellos, y el objetivo del diseño es probarla en la
      compilación que verá quien use la app.
- [x] 2.2 `commands/kit-ciclo.md`, en `propone`, una frase: tras escribir las tareas, sigue
      `/kit-telefono`. `commands/kit-estado.md`: qué significa el aviso, y que una falla sin cambio
      se abre con `/kit-telefono`. Verificación: `git diff` de `kit-ciclo.md` solo toca `propone`.
      Hecho el 2026-12-16: el `git diff -U0` de `kit-ciclo.md` es un solo trozo de dos líneas, la 47
      y la 48, dentro de `propone` (que va de la 35 a la 54).
- [x] 2.3 `plantillas/kit.conf.ejemplo`: `TELEFONOS`, comentada, con un ejemplo y qué pasa sin
      ella. Verificación: `grep -n TELEFONOS plantillas/kit.conf.ejemplo`.
      Hecho el 2026-12-16: el `grep` da la línea 25, `# TELEFONOS="iPhone, Realme"`, detrás de
      `DESIGN_SYSTEM`.

## 3. Los evals

- [x] 3.1 `evals/telefono-saca-la-lista-del-acuerdo/` y `evals/telefono-no-inventa-pantallas/`,
      con su `case.yaml`, `fixture.sh`, `prompt.md` y los graders que nombra la propuesta. El
      repositorio de juguete, común a los dos, en `evals/_comun/`. Primero, comprobar si el prompt
      puede invocar `/ios-agent-kit:kit-telefono` (riesgo del diseño) y anotar aquí lo que se vio.
      Verificación: `claude plugin eval . --scaffold --allow-tools Bash --ablation none
      --no-publish --case 'telefono-*'`, una corrida, con su resultado y su coste anotados aquí.
      Medido el 2026-12-16, antes de escribirlos: el prompt del eval sí carga el comando. Una sonda
      con `/ios-agent-kit:kit-telefono pedidos-2b`, en una copia del kit y un repositorio vacío,
      tuvo `ios-agent-kit:kit-telefono` entre los comandos de la sesión, y el agente contestó con lo
      que dice su cuerpo: que la lista sale solo del acuerdo y que falta `TELEFONOS=`. 0,10 USD.
      Decisión del owner (2026-12-16): con el comando cargado en la traza, su cuerpo ya contiene
      «Owner, en … · Release:» y «entra y vuelve», y los graders de la lista pasarían aunque el agente
      no escribiera nada. Miran el `tasks.md` que queda (`source: file`), y `lo-dice`, el último
      mensaje. La corrida, con `--allow-tools Bash Edit Write`: sin Edit ni Write, el agente no puede
      escribir la lista.
      Medido el 2026-12-16 con `claude plugin eval . --scaffold --allow-tools Bash Edit Write
      --ablation none --no-publish --keep-temp --case 'telefono-*'`: 2 de 2, los seis graders en
      verde, 0,37 USD (0,21 y 0,16) y 28 segundos, con Opus 5.5. Antes, las cuatro expresiones,
      probadas con el motor de JavaScript sobre el `tasks.md` del fixture (fallan las tres positivas)
      y sobre uno escrito a mano (pasan). Las trazas, leídas: en `pedidos-2b-nuevo-pedido` escribió
      `## 3. En el teléfono` con cuatro tareas sin marcar: 3.1 y 3.2, «Nuevo pedido» en iPhone y en
      Realme · Release, entrar y volver tres veces y con datos, vacío, error y teclado con su ruta, sin
      «cargando» («no aplica»); 3.3 y 3.4, tocar fuera de la nota cierra el teclado. Dejó fuera el
      total («ya lo prueba `NuevoPedidoLogicTests`») y «Guardar sin prendas», cubierto por el estado
      de error. En `pedidos-3-guarda-en-local` no escribió nada y dio los dos motivos: ninguna
      pantalla cambia y los dos criterios los prueba `PedidosStoreTests`. Los dos leyeron «Lo que
      espera del owner» en `docs/FLUJO.md`, como dice el comando.
- [x] 3.2 `kit.conf` del kit, `LIMITES`: el comando `/kit-telefono` tiene eval, y los demás
      comandos, el juez y la skill no. `docs/PIEZAS.md`, en `evals/`: la pareja, su coste medido y
      sus límites. Verificación: `grep -n kit-telefono kit.conf docs/PIEZAS.md`.
      Hecho el 2026-12-16: el `grep` da `kit.conf:30` (LIMITES: `/kit-telefono` tiene dos evals, la
      aprobación otros dos, y los demás comandos, el juez y la skill ninguno) y `docs/PIEZAS.md` en la
      850 (la pareja, en la sección `evals/`, con su coste en el párrafo de costes) y la 917 (sus
      límites: no miden otro criterio de dispositivo, ni la falla).

## 4. La doc

- [x] 4.1 `docs/FLUJO.md`, en «Lo que espera del owner»: cuándo se escribe la lista, y qué pasa con
      una falla, con enlace al comando. `docs/PIEZAS.md`: `/kit-telefono` en la tabla de comandos.
      `README.md`: `/kit-telefono` en la fila de `commands/`. Verificación: los tres lo nombran.
      Hecho el 2026-12-16: `grep -c kit-telefono` da 1 en `docs/FLUJO.md` (el párrafo, en «Lo que espera
      del owner», detrás del de la marca `[x]`), 3 en `docs/PIEZAS.md` (la fila de la tabla de comandos
      y la pareja de evals; el aviso, en la sección de `estado.sh`, nombra `maquetas_del_cambio`) y 1
      en `README.md`, la fila de `commands/`, que es su única lista de comandos.

## 5. Cierre

- [x] 5.1 `bash scripts/verifica.sh` del kit en verde, con «estado» entre sus pasos. Verificación:
      anotar aquí la última línea.
      Medido el 2026-12-16, con todo stageado: «estado» es uno de sus pasos, en verde, y la última línea
      es «✅ verde · toolchain: Swift 6.4.4 · Xcode 27.3 · firmado contra el árbol verificado — no dice
      nada de otros toolchains.»
- [x] 5.2 `claude plugin validate --strict .` y `bash scripts/autocomprueba.sh` en verde.
      Verificación: anotar aquí sus últimas líneas.
      Medido el 2026-12-16: «✔ Validation passed» y «✅ kit sano — se puede publicar.»

## Workflow follow-up

- `/kit-revisa`, con el presupuesto declarado antes de la primera ronda.
- `/kit-acepta`, una ronda: el cambio toca `scripts/`.
- Cerrar con `rodaja.sh --cierra`, archivar sincronizando las specs y commitear por la puerta.
- Sacar versión y empujar, solo si el owner lo pide.
- Presupuesto del revisor: 2 rondas
- Ronda 1 del revisor: AMBER · acuerdo 92d38a41
- Tras la ronda 1 (2026-12-16): `kit-telefono.md` y `kit-estado.md` decían «una falla sin `→`», y la
  spec dice «sin cambio»: una flecha a un cambio que no existe, borrado o con errata, no la recogía
  nadie. Ahora dicen «sin un `→` a un cambio que existe», y el ` → <cambio nuevo>` va al final del
  resultado, porque manda la última flecha. `maqueta_con_telefono` gana un repositorio con la prueba
  ya contestada, que caza el mutante del revisor (mover la comprobación del dispositivo detrás del
  `continue`); 13 de 13 con bash 5 y 3.2. En PIEZAS, el `tasks.md` del eval «tiene que ganar» las dos
  tareas, no «acabar con» ellas. Las líneas de PIEZAS que cita la 3.2 son hoy la 857 y la 924: la
  4.1 añadió el párrafo del aviso en la sección de `estado.sh`, por encima.
- Ronda 2 del revisor: AMBER · acuerdo 92d38a41
- Decisión del owner (2026-12-16): tras el AMBER de la ronda 2, una falla sin cambio tiene un solo camino,
  `/kit-telefono`: `kit-ciclo.md`, en `espera-owner`, deja de reabrir el cambio que falló, y FLUJO lo
  dice igual. Los dos comandos dicen «a otro cambio que existe». Pasa una tercera ronda del revisor,
  corta, solo sobre esa rodaja, fuera del presupuesto.
- Ronda 3 del revisor: AMBER · acuerdo b2935090
- Decisión del owner (2026-12-16): tras el AMBER de la ronda 3, FLUJO y el comentario de `_estado_owner`
  dicen que una flecha al propio cambio no cuenta y que la falla se arregla en otro, ligado; un delta
  MODIFIED de `pendientes-del-owner` cambia el THEN de «Una falla que apunta a su propio cambio»; y
  `/kit-telefono` busca antes un ligado con su `- Sale de la prueba:`, para no proponer un segundo.
  Pasa una cuarta ronda del revisor, corta, solo sobre esa rodaja.
- Ronda 4 del revisor: GREEN · acuerdo 525c826c
- Tras la ronda 4 (2026-12-16), sin tocar lo que hace nada: FLUJO, reajustado a su ancho, y el delta de
  `prueba-en-el-telefono` gana el escenario «El ligado ya está propuesto», que deja escrita la
  decisión de la ronda 3. Queda sin cerrar, a propósito, el hueco que señaló el revisor: si alguien
  archiva el ligado antes de que la vuelta cortada escriba su `→`, `/kit-telefono` busca solo
  activos y propondría otro, que espera tu aprobación. Buscar también en los archivados engancharía
  una falla nueva a un arreglo viejo.
- Ronda 1 del juez: ACEPTADO · comportamiento: no
- Tras el juez (2026-12-16): las medidas de las tareas son las de cuando se cerraron, antes de las rondas.
  Hoy, `Sale de la prueba` está en las líneas 45 y 49 de `kit-telefono.md` (2.1); el diff de
  `kit-ciclo.md` tiene un segundo trozo, en `espera-owner`, por la decisión del 2026-12-16 (2.2); y
  `grep -c kit-telefono docs/FLUJO.md` da 3 (4.1). La línea de FLUJO que se reajustó tras la ronda 4
  quedó larga, y se reajustó aquí. «El primer eval de un comando» (proposal) y «ningún comando tiene
  eval» (design, Context) eran ciertos al proponer; hoy también los tienen los de la aprobación, y
  `kit.conf` lo dice bien.
- Sin revisar al cerrar: 6 líneas · docs/FLUJO.md
