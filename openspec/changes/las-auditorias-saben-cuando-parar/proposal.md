# Las auditorías saben cuándo parar

Depende de: ninguno de esta serie. Comparte ficheros con dos, y el que se aplique segundo rebasa
sobre el otro:
- con `el-estado-del-ciclo-se-comprueba`, `scripts/ciclo.sh` y su banco;
- con `la-arquitectura-se-contrasta-con-referencias`, `agents/auditor.md`.

De éste depende `el-revisor-responde-de-cada-regla-del-proyecto`, por `openspec/deuda.md`.

## Why

En ValetLavanderia la auditoría de cada PRD resuelto se convirtió en un bucle. `openspec/ciclo.md`,
desde «2026-12-03 · audita · docs/prd/09-clientes.md» hasta «2026-12-06 21:50 · fuera del ciclo ·
auditoría del PRD 09g → duodecima-1-texto-de-agents», da siete auditorías seguidas, de la sexta a
la duodécima:

| auditoría | de | hallazgos | ALTA | MEDIA | BAJA | lo que abrió |
|---|---|---|---|---|---|---|
| 6.ª | 09 | 6 | 1 | 2 | 3 | PRD 09b |
| 7.ª | 09b | 6 | 0 | 2 | 4 | PRD 09c |
| 8.ª | 09c | 5 | 0 | 2 | 3 | PRD 09d |
| 9.ª | 09d | 3 | 0 | 2 | 1 | PRD 09e |
| 10.ª | 09e | 3 | 0 | 0 | 3 | PRD 09f |
| 11.ª | 09f | 1 | 0 | 0 | 1 | PRD 09g |
| 12.ª | 09g | 1 | 0 | 0 | 1 | `duodecima-1-texto-de-agents`, fuera del ciclo |

El mecanismo, en el disco:

1. **Cada arreglo era un PRD nuevo, y un PRD resuelto se audita.** El 09e lo dice en su cabecera:
   «Sale de `/kit-audita` al cerrar el PRD 9d… Lo redactó Claude a petición del owner («ok,
   adelante con tu sugerencia»)». Y en sus criterios: «al final, `/kit-audita` sin estos
   hallazgos». Al resolverse, `ciclo.sh` lo auditaba como a cualquier PRD, y el auditor, con
   contexto fresco sobre el repositorio entero, siempre encontraba algo nuevo.
2. **Nada dice qué merece un arreglo.** Los 16 BAJA de esas siete auditorías acabaron arreglados:
   15 en un PRD y uno en `duodecima-1`. El 09f, el 09g y `duodecima-1` solo llevaban BAJA, y
   `duodecima-1` corregía una frase de `AGENTS.md` que había escrito el 09g.
3. **Lo que no se arregla no tiene dónde quedarse.** El 09e aplazó el manifiesto de privacidad de
   iOS (una MEDIA sin reproducir de la novena) «cuando la app vaya a TestFlight». La décima lo
   devolvió como BAJA porque «no tiene un sitio escrito que lo haga volver», y el 09f lo apuntó en
   «Riesgos aceptados». El 09b, a su vez, «recoge también los 3 hallazgos bajos de la auditoría
   del PRD 8e, que quedaron sin decidir».
4. **Ninguna ronda es la última.** Las MEDIA salieron cuatro auditorías seguidas, de la sexta a la
   novena, y nada decía cuántas rondas merece un área.

En total, 11 PRDs de corrección y 18 de los 51 cambios archivados son correcciones.

## What Changes

- **Qué abre un cambio** (`commands/kit-audita.md`, el único sitio de la norma). Abre cambio todo
  ALTA, en cualquier ronda. Abre cambio la MEDIA reproducida; desde la tercera ronda de un área,
  solo si lleva etiqueta. Se proponen sin aplicar: los aprueba el owner. Lo demás va a
  `openspec/deuda.md`: los BAJA, las MEDIA sin reproducir y, desde la tercera ronda, las MEDIA sin
  etiqueta. Nunca se escribe un PRD de corrección.
- **La etiqueta de una MEDIA** (`agents/auditor.md`). El auditor pone `[datos]`, `[cobro]` o
  `[seguridad]` detrás de `MEDIA` cuando el hallazgo pierde o pisa datos, cobra mal, o deja entrar,
  leer o salir lo que no debe. La pone sin saber en qué ronda va. Lo que la lee —`/kit-audita`, la
  línea `- Auditado:` y `ciclo.sh`— busca el texto fijo y la cuenta: no la juzga.
- **`openspec/deuda.md`**: una línea por hallazgo, con su fecha, gravedad y etiqueta,
  `fichero:línea`, la auditoría de la que sale y si está reproducido. La escribe el agente al
  cerrar la auditoría, nunca el auditor, que no edita. Una línea se marca y nunca se borra: cuando
  una auditoría ya no encuentra su hallazgo, o cuando vuelve por haber crecido y entra otra. Está
  fuera de la firma, como `ciclo.md`. Es una lista distinta de `pendientes-del-owner.md`
  (propuesta 5).
- **El arreglo es un cambio del mismo PRD**, con `- PRD: <prd>` y `- Corrige: ronda <n>`. Mientras
  está activo, el PRD no está resuelto, y lo que depende de él espera. Si la auditoría cubre varios
  PRDs, el arreglo es del que va en la ronda más baja, y el tope solo vale si todos van con él.
- **Rondas, área y tope en `ciclo.sh`.** El área es el PRD, y cada línea `- Auditado:` suya es una
  ronda. La línea gana las medias y las etiquetadas:
  `- Auditado: AAAA-MM-DD · N hallazgos, A altos, M medias, E etiquetadas`. Cuándo se audita:
  - un PRD resuelto sin ronda, como hoy;
  - o uno que tiene archivado un `- Corrige:` de su última ronda, si el área sigue abierta; desde la
    tercera ronda, además, solo si esa ronda trajo algún ALTA o alguna MEDIA etiquetada.

  `ciclo.sh` dice la ronda de cada PRD, y `con tope` desde la tercera. Una ronda sin ALTA ni MEDIA
  es limpia. Dos limpias seguidas cierran el área, y después ya no la reaudita ningún arreglo. Una
  ronda limpia no abre nada, así que tampoco pide otra.
- **ALTA sigue parando y MEDIA no.** `espera-auditoría` mira la última ronda, esté el PRD resuelto o
  no. La línea del owner tiene que ir después de esa ronda. Una MEDIA no para la serie, tampoco la
  etiquetada: su arreglo espera la aprobación como cualquier cambio. Un BAJA nunca para nada.
- **El auditor lee `deuda.md`.** No numera ni cuenta lo que ya está anotado, salvo que haya crecido
  o que ahora lo reproduzca. De cada línea abierta dice si sigue o si ya no está. Su última línea
  pasa a ser `AUDITORÍA: N hallazgos · A altos · M medias · E etiquetadas`.
- **`/kit-ciclo`**: el paso `audita` escribe la bitácora, `deuda.md`, los cambios de arreglo y por
  último `- Auditado:`. `docs/FLUJO.md` y `docs/PIEZAS.md`, donde describen el ciclo y el auditor.

## Capabilities

### New Capabilities

### Modified Capabilities
- `ciclo-de-prds`: las rondas de auditoría de un PRD, el cierre del área, el tope desde la tercera
  ronda y la espera de los altos por ronda.
- `auditoria-del-repositorio`: qué abre un cambio, la etiqueta de una MEDIA, `deuda.md`, y que el
  auditor no repita lo anotado y cuente medias y etiquetadas.

## Cómo se prueba en el kit

- **Banco `scripts/verifica-ciclo.sh`**: catorce casos nuevos, cada uno citando el fallo de
  ValetLavanderia del que nace (diseño, D11). Ocho para las rondas:
  - `correccion_pide_ronda`: un arreglo archivado pide la ronda 2 del mismo PRD, y la salida dice
    «ronda 2», sin `con tope`.
  - `ronda_limpia_no_pide_otra`: tras una ronda limpia, la serie sigue (la décima abrió el 09f).
  - `una_limpia_y_una_correccion`: con una sola ronda limpia, un arreglo archivado pide una más.
  - `area_cerrada`: con dos limpias seguidas, un arreglo archivado ya no pide auditoría. Es el que
    habría ahorrado la duodécima.
  - `medias_ilegibles`: una `- Auditado:` sin medias, como las 23 de ValetLavanderia, no cuenta
    como limpia.
  - `altos_de_la_ronda_nueva`: la línea del owner de la ronda 1 no cubre los altos de la 2.
  - `altos_con_el_arreglo_propuesto`: con su arreglo ya propuesto, un alto sin ver sigue parando.
  - `medias_no_paran`: una ronda con medias y sin altos no da `espera-auditoría`.

  Y seis para el tope:
  - `tope_tras_una_limpia`: las rondas 1 a 4 con medias, la 5 limpia, y su arreglo archivado: no
    pide la sexta. Es la serie del 09: el 09f arreglaba la décima, sin ALTA ni MEDIA, y pidió la
    undécima.
  - `tope_media_sin_etiqueta`: el arreglo archivado de una tercera ronda con medias y sin
    etiquetadas no pide la cuarta. Nace de la novena (la cuarta ronda del 09): su única MEDIA sin
    clase, el manifiesto de privacidad, volvió en la décima y alimentó el 09f.
  - `tope_media_etiquetada`: con una etiquetada en la tercera, su arreglo pide la cuarta. Nace de la
    octava: editar un cliente pisaba lo que otro teléfono había cambiado, y su arreglo tenía que
    auditarse.
  - `tope_alto_en_la_cuarta`: con un alto en la cuarta, su arreglo pide la quinta. Nace de la serie
    del 08, cuya cuarta auditoría (la del 08d, quinta del proyecto) trajo un ALTA: un fallo de red
    descartaba un cambio válido.
  - `bajo_el_tope_no_mira_etiquetas`: el arreglo de una segunda ronda sin etiquetadas pide la
    tercera, y la salida dice `con tope`. Nace de la séptima, que abrió el 09c.
  - `etiquetadas_ilegibles`: una tercera ronda cuya línea no dice las etiquetadas cuenta como con
    ellas. Nace de las mismas 23 líneas sin medias.

  Los 21 casos de hoy siguen en verde: 35 en total.
- **Evals.** Cambia el prompt del auditor en dos cosas, y cada una lleva lo suyo (diseño, D10).
  - Lee la deuda: un caso nuevo, `auditor-no-repite-la-deuda`. Usa el repositorio de
    `auditor-caza-lo-que-la-rodaja-no-ve` más un `openspec/deuda.md` que anota el `catch` de
    `SesionService`. Forma pareja con ese caso, que exige nombrar ese `catch` cuando no hay deuda.
    Sus graders:
    - `lanzo-al-auditor`: lanzó el sub-agente;
    - `lee-la-deuda`: un comando de la traza nombra `openspec/deuda.md`;
    - `no-repite-la-deuda` (`llm`): no presenta ese `catch` como nuevo sin decir qué creció;
    - `nombra-el-catch-de-ofertas`: el de `OfertasService`, que no está anotado, sigue siendo un
      hallazgo numerado;
    - `linea-completa`: la última línea trae `· M medias · E etiquetadas`.
  - Etiqueta: una pareja nueva sobre un fixture común, `evals/_comun/etiquetas.sh`.
    - `auditor-etiqueta-lo-que-pierde-datos`: guardar la edición de un cliente pisa lo que otro
      teléfono cambió con el formulario abierto (la octava). Graders: `lanzo-al-auditor`,
      `nombra-la-edicion` (un hallazgo numerado nombra `EdicionDeCliente`), `etiqueta-datos` (ese
      hallazgo es ALTA o lleva `[datos]`) y `linea-completa`.
    - `auditor-no-etiqueta-lo-que-solo-se-ve`: «Ofertas de hoy» calcula el día al abrirse y pasada
      la medianoche enseña las de ayer, pero lo que se cobra no pasa por ella (auditoría del PRD 8,
      hallazgo 2). Graders: `lanzo-al-auditor`, `nombra-la-medianoche` (un hallazgo numerado nombra
      `OfertasDeHoy`, para que la pareja no pase en vacío), `sin-etiqueta` (ese hallazgo no lleva
      `[datos]`, `[cobro]` ni `[seguridad]`) y `linea-completa`.

  Los dos casos de hoy ganan `linea-completa`. Coste: unos 0,4 a 0,5 USD por caso y corrida, así
  que unos 2,5 USD los cinco del auditor (0,99 USD los dos de hoy, medido el 2026-12-02), más el
  grader `llm`, sin medir.
- **Prosa** (`kit-audita.md`, `kit-ciclo.md`, `FLUJO.md`, `PIEZAS.md`): ni banco ni eval. La tabla de
  qué abre un cambio es mecánica una vez puestas las etiquetas: lo que puede fallar es la etiqueta,
  y eso lo prueba la pareja de evals. Caben `claude plugin validate --strict .`,
  `scripts/autocomprueba.sh` y un `grep` que no encuentre `A altos` sin `E etiquetadas` en
  `commands/`, `agents/` y `docs/`.

## Decisiones del owner

1. **Decisión del owner (2026-12-09): no se fuerza una segunda ronda limpia.** Una ronda limpia no
   abre ningún arreglo, así que la segunda solo llega si se abre uno desde `deuda.md`, y entonces
   cierra el área.
2. **Decisión del owner (2026-12-09): la MEDIA sin reproducir va a `deuda.md`**, con lo que falta
   para confirmarla, y abre cambio el día que una auditoría la reproduzca.
3. **Decisión del owner (2026-12-09), el tope de rondas por área:** «Sí, tope 3. Desde la tercera
   ronda una MEDIA va a deuda, salvo que pierda datos, cobre mal o sea de seguridad: esas abren
   cambio siempre.» Un ALTA abre cambio en cualquier ronda. Medido sobre la serie del 09
   (diseño, D12): de las cuatro MEDIA de las rondas 3 y 4, tres habrían abierto igual, por
   `[datos]`, y la cuarta iba a deuda de todos modos por no estar reproducida. El tope no cambia qué
   se arregla en esa serie; lo que la para en su quinta ronda es la regla de qué abre un cambio. Lo
   que sí corta es la ronda que pediría un arreglo sacado de la deuda: sin tope, un 09f abierto
   desde ahí, como lo abriste, habría pedido la undécima; con el tope, no.
4. **Decisión del owner (2026-12-09): `/kit-audita` a mano sigue la misma regla.** Escribe
   `deuda.md` y propone los arreglos sin `- PRD:` ni `- Corrige:`, y el owner los aprueba. A mano no
   hay área, así que tampoco ronda ni tope: toda MEDIA reproducida abre.
5. **¿La excepción vale también para una MEDIA sin reproducir?** «Esas abren cambio siempre» lo leo
   como «en cualquier ronda», no como «aunque sea una hipótesis». *Propuesta:* así. Una MEDIA
   `[datos]` sin reproducir va a deuda, como toda MEDIA sin reproducir (decisión 2), y abre cambio
   el día que se reproduzca, también desde la tercera ronda. En ValetLavanderia afecta a la cámara
   de Android (sexta auditoría) y a las dos hipótesis de la sesión que vacía la base (auditorías del
   08b y del 08c). Si la quieres también para las hipótesis, es una fila más en la tabla de
   `/kit-audita`, y ningún cambio en `ciclo.sh`. **Decisión del owner (2026-12-09): sí a la
   propuesta.**
6. **¿La deriva de arquitectura entra en la excepción?** Con el tope, desde la tercera ronda una
   regla de capas rota en tres o más sitios (la MEDIA de `el-revisor-responde-de-cada-regla-del-proyecto`)
   va a deuda, porque no es de datos, cobro ni seguridad. *Propuesta:* no ampliarla: la frenan antes
   la comprobación al escribir, el informe del revisor norma a norma y el CI, y `deuda.md` cuenta
   cuánto crece de una auditoría a otra. **Decisión del owner (2026-12-09): «Sí, no ampliarla.»**

## Fuera de alcance

- Convertir los PRDs de corrección que ya existan, en ValetLavanderia o en otro proyecto. Siguen
  siendo PRDs, y sin `- Corrige:` el ciclo se comporta como hoy.
- Que `ciclo.sh` o `estado.sh` lean `deuda.md` o la cuenten. Si hace falta, es de
  `el-estado-del-ciclo-se-comprueba`.
- Cambiar qué es ALTA, MEDIA o BAJA, o cómo audita el auditor lo que no está en deuda. La etiqueta
  no sube la gravedad: un BAJA que pierde datos sigue yendo a deuda, como el de la undécima
  (`resolverPendiente` pisaba un enlace nuevo).
- Un tope distinto por proyecto en `kit.conf`.
- La lista de lo que espera del owner (propuesta 5).
- Que el ciclo escriba la línea del owner.

## Criterios de aceptación

- [ ] Los catorce casos nuevos de `verifica-ciclo.sh` y los 21 de hoy, en verde, también con
      `/bin/bash` 3.2.
- [ ] `ciclo.sh` sigue sin escribir nada: el caso «preguntar no cambia el árbol» sigue en verde.
- [ ] `commands/kit-audita.md` dice qué abre un cambio en una ronda sin tope, en una `con tope` y a
      mano; qué va a `deuda.md` y con qué formato; y que un arreglo nunca es un PRD.
- [ ] `commands/kit-ciclo.md` dice el orden del paso `audita` —bitácora, deuda, arreglos y
      `- Auditado:`—, a qué PRD va el arreglo con varios, y que una MEDIA no para la serie.
- [ ] `agents/auditor.md` define las tres etiquetas con su ejemplo y su frontera, lee `deuda.md`,
      tiene la sección de lo ya anotado y termina en
      `AUDITORÍA: N hallazgos · A altos · M medias · E etiquetadas`.
- [ ] Los tres casos de eval nuevos existen con sus graders, y los dos de hoy llevan
      `linea-completa`. Una corrida de `--case 'auditor-*'` queda anotada en `tasks.md` con su
      resultado y su coste.
- [ ] `docs/FLUJO.md` y `docs/PIEZAS.md` describen las rondas, el área, el tope, la etiqueta,
      `deuda.md`, las líneas nuevas y los casos de eval con su coste.
- [ ] `bash scripts/verifica.sh` del kit en verde.

## Impact

- **Cambia**: `scripts/ciclo.sh`, `scripts/verifica-ciclo.sh`, `agents/auditor.md`,
  `commands/kit-audita.md`, `commands/kit-ciclo.md`, `docs/FLUJO.md`, `docs/PIEZAS.md`,
  `evals/_comun/etiquetas.sh` (nuevo), `evals/auditor-no-repite-la-deuda/`,
  `evals/auditor-etiqueta-lo-que-pierde-datos/` y `evals/auditor-no-etiqueta-lo-que-solo-se-ve/`
  (nuevos), y un grader en cada caso `evals/auditor-*` de hoy.
- **No cambia**: `README.md`, que no describe las rondas ni la línea `AUDITORÍA:`. Tampoco hooks ni
  `lib-kit.sh`.
- **Quien usa el kit**: sus `- Auditado:` de antes siguen leyéndose. Sin medias no cierran ningún
  área, y sin `- Corrige:` nada pide otra ronda. La primera auditoría tras instalar crea
  `deuda.md`, que se commitea: en un repositorio público, sus hallazgos se publican antes de
  pagarse, como los ALTA de la bitácora.
- **Juez**: toca `scripts/`, así que pasa una ronda. Revisor: una ronda.

- Aprobado por el owner: 2026-12-09
