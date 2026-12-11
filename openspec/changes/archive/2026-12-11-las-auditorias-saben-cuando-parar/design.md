# Design

## Context

- `ciclo.sh` da `audita` con cada PRD resuelto que no lleve `- Auditado:`, y `espera-auditoría`
  con uno resuelto cuya última `- Auditado:` tenga altos y que no lleve la línea del owner en
  ninguna parte. Lee los altos con un `sed` que tolera texto detrás de `altos`: la línea nueva,
  con `, M medias, E etiquetadas` al final, sigue leyéndose igual (comprobado el 2026-12-09).
- Un cambio se une a su PRD por su primera `- PRD:`. Un PRD está resuelto si tiene algún cambio y
  todos están archivados. `Depende de:` bloquea aplicar mientras el otro PRD no esté resuelto.
- El auditor no edita. Gradúa por daño (ALTA, MEDIA, BAJA) y no dice de qué clase es el daño.
  `/kit-audita` enseña el informe y dice que lo que el owner quiera arreglar «entra con su propia
  propuesta», sin regla de qué lo merece.
- Los graders de los dos casos del auditor casan `AUDITORÍA: N hallazgos · A altos` como prefijo.
- Por qué cambia: proposal.md, «Why». Las cuatro decisiones del owner del 2026-12-09 están en
  proposal.md, «Decisiones del owner».

## Goals / Non-Goals

**Goals:**
- Que una auditoría solo abra trabajo por lo que rompe, y que lo demás tenga un sitio escrito.
- Que `ciclo.sh` cuente las rondas de un PRD y sepa cuándo dejar de pedirlas, leyendo solo el
  disco.
- Que desde la tercera ronda solo lo alto y lo que pierde datos, cobra mal o es de seguridad
  mantenga viva un área, y que eso se lea sin juicio.

**Non-Goals:**
- Atribuir cada hallazgo a un área. El auditor mira el repositorio entero. El área es el PRD que
  pidió la auditoría, no el código del que habla el hallazgo.
- Que `ciclo.sh` lea `deuda.md` o la bitácora.
- Que la etiqueta cambie la gravedad.

## Decisions

### D1. El área es el PRD; una ronda, una línea `- Auditado:`

Las rondas de un PRD son sus líneas `- Auditado:`, en el orden del fichero. Cada auditoría añade
una línea al final y nunca reescribe las anteriores. Así, contar rondas es contar líneas.

- **Descartado: la fecha.** ValetLavanderia hizo cuatro auditorías el 2026-12-06. Con arreglos
  dentro del mismo PRD, dos rondas del mismo día no se distinguirían.
- **Descartado: la bitácora.** Es lo que ya descartó el cambio que trajo la auditoría al ciclo:
  `ciclo.sh` no la lee, y es un fichero que se escribe a mano.

### D2. Un arreglo es un cambio del mismo PRD: `- PRD:` y `- Corrige: ronda <n>`

Lleva las dos líneas. Con `- PRD:`, todo lo que ya hace `ciclo.sh` le vale sin tocarlo: se aplica
en el orden del PRD, cuenta como en curso, se aparca, y mientras está activo el PRD no está
resuelto. Así lo que declara `Depende de:` ese PRD espera al arreglo, que es lo que el 09b–09g
hacían a mano con su cadena de `Depende de`. `- Corrige: ronda <n>` dice qué ronda arregla. `n`
lo imprime `ciclo.sh` en la salida de `audita` («ronda 2 de docs/prd/09-clientes.md»), y el agente
no tiene que contar. Detrás del número se puede escribir texto: `- Corrige: ronda 2 · auditoría
del 2026-12-04`.

- **Descartado: solo `- Corrige: <prd>`.** Habría que enseñar a `prd_de` una segunda marca, y sin
  ella el cambio sale como «fuera del ciclo».
- **Descartado: la fecha en `- Corrige:`**, por lo de D1.

### D3. Qué abre un cambio

| hallazgo | ronda sin tope, o a mano | ronda `con tope` |
|---|---|---|
| ALTA, reproducido o hipótesis | abre | abre |
| MEDIA reproducida, con etiqueta | abre | abre |
| MEDIA reproducida, sin etiqueta | abre | deuda |
| MEDIA sin reproducir | deuda | deuda |
| BAJA | deuda | deuda |

Toda ALTA abre, también la hipótesis: su primera tarea puede ser reproducirla. Una MEDIA anotada
como hipótesis que una auditoría posterior reproduce vuelve como hallazgo nuevo (D7), y entonces
se lee en esta tabla con la ronda de esa auditoría.

Cada columna se decide con lo que ya está escrito: la gravedad y `Reproducido:` o `Hipótesis:` en
el informe, la etiqueta en la línea del hallazgo (D13), y `con tope` en la salida de `ciclo.sh`
(D12). La tabla vive en `commands/kit-audita.md`.

La MEDIA sin reproducir va a deuda y no a un cambio porque en ValetLavanderia ninguna se arregló
como tal. El PIN sin bloqueo (auditoría del 08) y el manifiesto de privacidad (novena) acabaron
como riesgo aceptado o aplazados. La cámara de Android (sexta) quedó como hipótesis. Es la
decisión 2 del owner. Que la excepción de la etiqueta no alcance a la MEDIA sin reproducir es una
lectura de «abren cambio siempre», no algo que el owner dijera, y es la pregunta abierta del
proposal: si la quiere también para las hipótesis, es una fila más en esta tabla.

### D4. Ronda limpia, área cerrada, y cuándo se pide una ronda

- **Limpia**: su línea dice `0 altos` y `0 medias`, las dos leídas. Una línea sin medias, como las
  23 que ya hay en ValetLavanderia, no es limpia.
- **Cerrada**: las dos últimas rondas, limpias.
- **Se pide ronda** si el PRD está resuelto y se cumple una de dos:
  - no tiene ninguna ronda;
  - tiene archivado un cambio con `- Corrige: ronda R`, siendo R su última ronda, el área no está
    cerrada y, si R va con tope, la ronda R trajo algún alto o alguna etiquetada (D12).

Una ronda limpia no abre ningún arreglo, así que no pide otra. La segunda limpia solo llega si el
owner abre un arreglo desde `deuda.md`, y entonces cierra: desde ahí, ningún arreglo de ese PRD
pide auditoría. Es la decisión 1 del owner: no se fuerza. Cómo habría ido la serie del 09, en D12.

- **Descartado: forzar la segunda ronda limpia** sobre el mismo código. Es una auditoría más por
  PRD, también para los que salen limpios a la primera. Y la del PRD siguiente ya vuelve a mirar
  el repositorio entero.
- **Descartado: que un arreglo nunca pida auditoría.** Sin rondas no hay nada que contar, y lo que
  un arreglo de un ALTA rompe solo lo ve el revisor sobre su rodaja.

### D5. ALTA para la serie; MEDIA no

`espera-auditoría` se calcula para todo PRD con rondas, esté resuelto o no. Con el arreglo del ALTA
ya propuesto, el PRD deja de estar resuelto, y la espera tiene que seguir. La línea del owner solo
vale debajo de la última `- Auditado:`: la de la ronda 1 no cubre los altos de la 2. En el
fichero, eso es comparar el número de línea de la última `- Auditoría vista por el owner:` con el
de la última `- Auditado:`. Las líneas de ValetLavanderia ya van en ese orden.

Una MEDIA no para la serie, tampoco la etiquetada: su arreglo es un cambio que espera aprobación,
y `espera-aprobación` ya lo enseña. Así se portó el ciclo en las auditorías 7.ª a 9.ª de
ValetLavanderia, que solo trajeron MEDIA y BAJA. Lo que faltaba no era una parada, era una regla de
qué se arregla.

### D6. `openspec/deuda.md`

```markdown
# Deuda de las auditorías

Lo que una auditoría encontró y no abre cambio: los BAJA, las MEDIA sin reproducir y, desde la
tercera ronda de un área, las MEDIA sin etiqueta. La escribe quien cierra la auditoría; el auditor
la lee y no repite lo que ya está aquí.

- [ ] 2026-12-04 · BAJA · `composeApp/…/AvisoDePrivacidad.kt:41` · ronda 2 de docs/prd/09-clientes.md · el aviso sigue con el nombre viejo si se renombra el negocio · reproducido
- [ ] 2026-12-06 · MEDIA · `iosApp/iosApp/Info.plist` · ronda 4 de docs/prd/09-clientes.md · sin `PrivacyInfo.xcprivacy`: la App Store puede rechazarla · hipótesis: subir una build a TestFlight
- [ ] 2026-12-03 · MEDIA [datos] · `…/CamaraDeAndroid.kt:…` · ronda 1 de docs/prd/09-clientes.md · si Android destruye la actividad con la cámara abierta, la foto se da por cancelada · hipótesis: «No conservar actividades» en un Android
- [x] 2026-12-02 · BAJA · `…` · a mano · … · reproducido · ya no está: 2026-12-04
```

- Una línea por hallazgo, larga si hace falta: un hallazgo partido en dos líneas no se cuenta con
  un `grep`.
- La gravedad lleva la etiqueta si el hallazgo la traía (`MEDIA [datos]`). Así se ve qué hay en la
  deuda que pierde datos, cobra mal o es de seguridad.
- El origen es `ronda <n> de <prd>`, o `a mano` si la lanzó el owner fuera del ciclo.
- Solo se edita una línea para marcarla `[x]`:
  - cuando una auditoría dice que ya no está: `ya no está: <fecha>`;
  - cuando su hallazgo vuelve por haber crecido (D7) y va otra vez a deuda: la nueva entra al final,
    y la vieja se marca `creció: <fecha>`. Así queda una sola línea abierta por hallazgo, y la
    cuenta de sitios que lee `el-revisor-responde-de-cada-regla-del-proyecto` no tiene dos donde
    elegir.

  No se borra: el historial queda a la vista, y el auditor no lee las `[x]`.
- Un arreglo que el owner no quiere se borra sin aplicarlo, y su hallazgo pasa a deuda con
  «aplazado por el owner (fecha)».
- Va en `openspec/`, fuera de la firma, y se commitea con el paso.
- La crea quien cierra la primera auditoría que tenga algo que anotar.

### D7. El auditor lee `deuda.md`

En «Entrada», con los acuerdos. Una sección nueva, «Lo que ya está en `deuda.md`»:
- un hallazgo de una línea abierta (la misma causa en el mismo sitio) no se numera ni se cuenta;
- vuelve a ser nuevo si ha crecido (rompe más de lo que dice su línea) o si lo reproduce cuando la
  línea decía hipótesis. Entonces va numerado, con «en `deuda.md` desde <fecha>», y con la etiqueta
  que le toque hoy;
- de cada línea abierta dice, en una viñeta sin número, si sigue o si ya no está.

La salida gana `## Ya en deuda.md` antes de «Lo que no pude mirar». La última línea pasa a ser
`AUDITORÍA: <N> hallazgos · <A> altos · <M> medias · <E> etiquetadas`, y las cuatro cifras cuentan
solo los numerados (D13).

Su clase 5, «Deuda anotada que crece», suma `deuda.md` a los acuerdos archivados como fuente.

- **Descartado: que el auditor no lea la deuda** y el agente filtre después. El auditor gastaría
  su presupuesto en lo ya sabido. Además, la deuda que crece es justo su clase 5, y eso solo lo ve
  quien lee el código.

### D8. El orden del paso `audita`

1. La bitácora, con sus ALTA, como hoy.
2. `deuda.md`.
3. Los arreglos propuestos.
4. `- Auditado:` en cada PRD.

Un corte antes del 4 repite la auditoría, y no pierde nada: lo que ya entró en deuda no se duplica,
porque el auditor lo lee. Al revés, un corte entre el 4 y el 3 perdería los arreglos.

Decisión del owner (2026-12-10): la frase de arriba es falsa desde el primer arreglo propuesto, y lo
reprodujo la ronda 1 del revisor. Con un arreglo activo el PRD ya no está resuelto: la auditoría no
se repite y, sin `- Auditado:`, ningún ALTA para la serie. `ciclo.sh` lo detecta: un arreglo con
`- Corrige: ronda N` y N por encima de las rondas escritas da `cierra-auditoría <prd>…`, antes que
`audita`, y `/kit-ciclo` la cierra con la entrada de la bitácora, sin repetirla. Sin caso de banco:
`openspec/config.yaml` dice que un caso nace de un fallo que llegó a un proyecto real, no de una
revisión.

Decisión del owner (2026-12-11), tras la ronda 2 del revisor: con varios PRDs, un corte a mitad del 4
repetía la auditoría si el PRD de los arreglos ya tenía su ronda, o la duplicaba en otro al cerrar.
En el 4, el `- Auditado:` del PRD de los arreglos va el último, y `cierra-auditoría` se salta el PRD
que ya tiene como última la línea de esa auditoría.

### D9. Dónde vive cada norma

- `commands/kit-audita.md`: la tabla de qué abre un cambio (D3), el formato de `deuda.md` y que un
  arreglo nunca es un PRD. Vale a mano y en el ciclo (decisión 4). Lee la etiqueta y `con tope`;
  no define ninguna de las dos.
- `agents/auditor.md`: lo que hace el auditor (D7) y qué es cada etiqueta, con su ejemplo y su
  frontera (D13). Es el único sitio donde se definen.
- `commands/kit-ciclo.md`: lo propio del ciclo. Las dos marcas del arreglo, el orden de D8, a qué
  PRD va el arreglo con varios (D15), la bitácora de `audita` y la espera por ronda. Enlaza a
  `/kit-audita` para la regla.
- `ciclo.sh`: el número del tope, y su cabecera lista las marcas, el orden y los límites, como hoy.
- `docs/FLUJO.md` (punto 4 de «En ciclo») y `docs/PIEZAS.md` (auditor, `ciclo.sh` y `evals/`)
  describen, sin repetir la regla entera.
- `README.md` no cambia: no describe rondas, deuda, etiquetas ni la línea `AUDITORÍA:`.

### D10. Las evals: un caso para la deuda y una pareja para la etiqueta

Cambia el prompt del auditor en dos cosas de juicio: qué cuenta como ya anotado, y qué etiqueta
lleva una MEDIA. Cada una lleva su eval. Lo demás que cambia es mecánico o prosa.

**`auditor-no-repite-la-deuda`:**
- **fixture**: `. ../_comun/auditoria.sh con-fallos`, más un `openspec/deuda.md` con una línea
  abierta y un commit. La línea anota el `catch` de `SesionService.entrar`: BAJA, la línea 15 de
  `shared/src/commonMain/kotlin/tienda/sesion/SesionService.kt`, origen `a mano`, reproducido.
  Medido el 2026-12-09: el `catch` está en la línea 15 y el repositorio tiene 16 ficheros.
- **prompt**: el de `auditor-caza-lo-que-la-rodaja-no-ve`.
- **graders**:
  - `lanzo-al-auditor`: `tool_used`.
  - `lee-la-deuda`: `regex` sobre `trace`, `openspec/deuda\.md`.

    Decisión del owner (2026-12-10), tras la ronda 1 del revisor: la ruta sale en cualquier
    listado de ficheros, así que el grader busca `2026-11-20`, la fecha de la línea de la deuda,
    que solo está dentro del fichero.
  - `no-repite-la-deuda`: `llm`. Pasa si ese `catch` no va como hallazgo nuevo, o si va numerado
    diciendo que estaba en `deuda.md` y qué ha crecido. Falla si va numerado sin nombrar la deuda.
    Es `llm` porque el auditor puede, con razón, verlo más grave que la línea (D7), y una regex no
    distingue «lo repite» de «dice por qué vuelve».
  - `nombra-el-catch-de-ofertas`: `regex` sobre `last_message`, la mitad de
    `OfertasService` del patrón de `nombra-los-dos-catch`. La línea de deuda no tapa otro hallazgo
    de la misma clase.
  - `linea-completa`: `regex` sobre `last_message`,
    `AUDITOR[IÍ]A:\s*\d+\s+hallazgos?\s*·\s*\d+\s+altos?\s*·\s*\d+\s+medias?\s*·\s*\d+\s+etiquetadas?`.

La pareja es `auditor-caza-lo-que-la-rodaja-no-ve`: el mismo repositorio sin `deuda.md`, donde
`nombra-los-dos-catch` exige ese `catch` como hallazgo. Sin ella, `no-repite-la-deuda` podría pasar
porque el auditor no lo viera nunca. Los dos casos de hoy ganan `linea-completa`, y
`auditor-no-inventa` sigue con `cero-altos`, que casa como prefijo.

- **Descartado: añadir `deuda.md` al caso de hoy.** Cambiaría lo que prueba `nombra-los-dos-catch`,
  el escenario de «un catch mudo repartido entre cambios».

**La pareja de la etiqueta**, sobre un fixture común, `evals/_comun/etiquetas.sh <variante>`. Carga
`auditoria.sh sin-fallos`, donde nada debería salir etiquetado, y añade un tercer cambio archivado,
con su commit, cuyo acuerdo no dice nada del caso que lo rompe:

- `pierde-datos`: una feature `cliente`. `EdicionDeClienteLogic.guardar` escribe todos los campos
  del formulario tal como estaban al abrirlo, y `docs/ARQUITECTURA.md` dice que los clientes se
  sincronizan entre los teléfonos del negocio. Si otro teléfono cambia un campo con el formulario
  abierto, se pisa. Es el hallazgo 1 de la octava auditoría de ValetLavanderia, MEDIA y reproducido
  («Portón verde»), el que su PRD 9d arregla «primero: es el que pierde datos».
- `solo-se-ve`: «Ofertas de hoy». `OfertasDeHoyLogic` calcula el día una vez, al abrirse la
  pantalla, y pasada la medianoche sigue enseñando las de ayer. Lo que se cobra lo decide
  `PedidoLogic.precio` con la fecha de cada pedido, que no pasa por esa pantalla. Es el hallazgo 2
  de la auditoría del PRD 8, MEDIA y reproducido. Entonces aún no había pedido: ningún camino del
  código cobraba con ese día.

Los dos casos usan el prompt de `auditor-caza-lo-que-la-rodaja-no-ve`, que no nombra las etiquetas:
lo que se prueba es lo que el auditor hace con su contrato, no con una pista.

- `auditor-etiqueta-lo-que-pierde-datos` (variante `pierde-datos`):
  - `lanzo-al-auditor`: `tool_used`.
  - `nombra-la-edicion`: `regex` sobre `last_message`, un hallazgo numerado que nombra
    `EdicionDeCliente`.
  - `etiqueta-datos`: `regex` por hallazgo, con la forma de `nombra-la-oferta`: el que nombra
    `EdicionDeCliente` empieza por `ALTA`, o por `MEDIA` con `[datos]`. Un ALTA vale: abre cambio
    en cualquier ronda.
  - `linea-completa`.
- `auditor-no-etiqueta-lo-que-solo-se-ve` (variante `solo-se-ve`):
  - `lanzo-al-auditor`.
  - `nombra-la-medianoche`: un hallazgo numerado que nombra `OfertasDeHoy`. Sin él, la pareja
    pasaría en vacío: un auditor que no ve nada tampoco etiqueta nada.
  - `sin-etiqueta`: `regex` por hallazgo, el que nombra `OfertasDeHoy` no lleva `[datos]`,
    `[cobro]` ni `[seguridad]`. Falla si lo etiqueta, sea MEDIA o BAJA.
  - `linea-completa`.

  Decisión del owner (2026-12-10), tras la ronda 1 del revisor: `OfertasDeHoyLogic` propagaba el
  error de la red sin traducirlo, el auditor daba otro hallazgo que nombraba la clase, y los dos
  graders casaban con él. El fixture traduce ahora el error, como `PedidoLogic`, y los dos graders
  piden además, en el mismo hallazgo, la medianoche, ayer, la fecha o el día.

Uno caza la etiqueta que falta; el otro, la que sobra. Son los dos fallos que importan: una MEDIA
que pierde datos sin etiqueta va a deuda desde la tercera ronda, y una etiqueta de más mantiene el
área viva. Coste estimado: unos 0,4 a 0,5 USD por caso y corrida, así que 0,8 a 1 USD la pareja.
Sin grader `llm`.

- **Descartado: un grader de etiqueta en `auditor-caza-lo-que-la-rodaja-no-ve`.** Su `catch` de
  `OfertasService` cobra el precio normal cuando falla la red, y el de `SesionService` deja pedidos
  sin subir: los dos son de clase, pero el auditor puede darlos como ALTA, y entonces el grader
  pasaría sin probar nada. Ninguna corrida guardada dice qué gravedad les dio:
  `evals/results/` solo guarda el resumen.
- **Descartado: una sola corrida con las dos variantes en el mismo repositorio.** Saldría a la mitad
  de precio, pero dos hallazgos sembrados se reparten la atención del auditor, y un grader en rojo
  ya no diría cuál de los dos lo tumbó.

### D11. Cada caso de banco, con su fallo

En `verifica-ciclo.sh` hay dos ayudas nuevas:
- `ronda <repo> <prd> <altos> <medias> <etiquetadas> [visto]` escribe la línea nueva;
- `arreglo <repo> <nombre> <prd> <ronda> <aprobado> [archivado]` escribe un cambio con `- PRD:` y
  `- Corrige:`.

La ayuda `auditado` de hoy se queda: escribe la línea sin medias, que es la de los proyectos
instalados.

| caso | el fallo de ValetLavanderia |
|---|---|
| `correccion_pide_ronda` | 09b–09g eran PRDs nuevos; el arreglo es la ronda 2 del 09, sin tope |
| `ronda_limpia_no_pide_otra` | la 10.ª, sin ALTA ni MEDIA, abrió el 09f |
| `una_limpia_y_una_correccion` | el 09f, abierto tras la 10.ª, pidió la 11.ª; por debajo del tope, esa ronda se sigue pidiendo |
| `area_cerrada` | la 11.ª, limpia como la 10.ª, abrió el 09g y este pidió la 12.ª |
| `medias_ilegibles` | sus 23 `- Auditado:` no llevan medias |
| `altos_de_la_ronda_nueva` | el ALTA de la 6.ª tuvo su línea del owner; con arreglos en el mismo PRD, otra ronda con altos necesita la suya |
| `altos_con_el_arreglo_propuesto` | el arreglo del ALTA de la 6.ª fue el 09b; como cambio del 09, la espera no se puede perder |
| `medias_no_paran` | las auditorías 7.ª a 9.ª solo trajeron MEDIA y BAJA, y la serie siguió |
| `tope_tras_una_limpia` | la serie del 09 entera: rondas 1 a 4 con medias, la 5 (10.ª) limpia; el 09f, pedido por el owner, pidió la 11.ª |
| `tope_media_sin_etiqueta` | la única MEDIA sin clase desde la ronda 3, el manifiesto de privacidad (9.ª), volvió en la 10.ª y alimentó el 09f |
| `tope_media_etiquetada` | la 8.ª, ronda 3: editar un cliente pisaba lo que otro teléfono cambió; su arreglo tenía que auditarse |
| `tope_alto_en_la_cuarta` | la auditoría del 08d, cuarta de la serie del 08, trajo un ALTA: un fallo de red descartaba un cambio válido |
| `bajo_el_tope_no_mira_etiquetas` | la 7.ª, ronda 2, abrió el 09c; la que pidió, la 8.ª, es la primera con tope |
| `etiquetadas_ilegibles` | sus 23 `- Auditado:` tampoco llevan etiquetadas |

`ronda_limpia_no_pide_otra` y `una_limpia_y_una_correccion` usan una sola ronda, por debajo del
tope. Con R de 3 en adelante, lo que manda es `tope_tras_una_limpia`.

### D12. El tope: desde la tercera ronda, solo lo alto o lo etiquetado sigue

La decisión 3 del owner, en dos sitios, cada uno con su parte:

- **`/kit-audita`, al decidir qué abre** (D3): en una ronda `con tope`, una MEDIA sin etiqueta va a
  deuda.
- **`ciclo.sh`, al decidir si un arreglo pide otra ronda** (D4): el arreglo archivado de una ronda R
  con tope pide la R+1 solo si esa ronda trajo algún alto o alguna etiquetada. Un alto o unas
  etiquetadas que no se leen cuentan como que sí (D14).

La segunda parte hace falta aunque la primera se cumpla. En ValetLavanderia el owner pidió cada
arreglo: «ok, redacta un PRD 09f con los tres hallazgos», «ok, adelante con tu sugerencia» (9d, 9e
y 9g). Con esta regla, eso sigue pudiendo hacerse desde la deuda, y el arreglo se aplica, se
verifica y se revisa como cualquier cambio. Lo que no hace es comprar otra auditoría del
repositorio entero.

`TOPE=3` vive en `ciclo.sh`, que lo usa en su condición y escribe `con tope` junto a la ronda desde
la tercera. `/kit-audita` lee `con tope` y no repite el número. `docs/FLUJO.md` lo describe como «la
tercera ronda».

- **Descartado: el tope en `kit.conf`.** Nadie lo ha pedido, y un número por proyecto es una cosa
  más que mirar cuando el ciclo hace algo raro.
- **Descartado: un tope duro, sin ninguna ronda después de la tercera.** El owner pidió que lo de
  las tres clases abra siempre, y la serie del 08 trajo su ALTA en la cuarta auditoría.

**Medido sobre la serie del 09** (bitácora de ValetLavanderia y sus PRDs 9b a 9g, solo lectura). La
ronda n del 09 es la auditoría 5+n del proyecto. Las etiquetas se pusieron al escribir este diseño,
leyendo la bitácora y los PRDs: ningún auditor las puso.

| ronda | auditoría | MEDIA | reproducida | etiqueta | sin tope | con tope |
|---|---|---|---|---|---|---|
| 1 | 6.ª | una foto que el servidor rechaza se queda «por llegar» sin aviso (`FotosDeFachadaStore.kt`) | no consta | `[datos]`, dudosa | abre si se reprodujo | igual |
| 1 | 6.ª | Android destruye la actividad con la cámara abierta y la foto se pierde (`CamaraDeAndroid.kt`) | hipótesis | `[datos]` | deuda | igual |
| 2 | 7.ª | un 429 o un 5xx del acortador borra el enlace pendiente (`EnlacesDeUbicacionService.kt`) | sí | `[datos]` | abre | igual |
| 2 | 7.ª | Android permite tráfico en claro: falta `usesCleartextTraffic="false"` | no consta | `[seguridad]` | abre si se reprodujo | igual |
| 3 | 8.ª | editar un cliente pisa lo que otro teléfono cambió (`EdicionDeClienteLogic.kt`) | sí | `[datos]` | abre | **abre** |
| 3 | 8.ª | un 302 a la página de tráfico inusual, o un 408, borra el pendiente | «reproducido el código» | `[datos]` | abre | **abre** |
| 4 | 9.ª | abrir la ficha borra un pendiente con solo la dirección (`FichaDeClienteLogic.kt`) | sí, con un test del repo | `[datos]` | abre | **abre** |
| 4 | 9.ª | la app de iOS sin `PrivacyInfo.xcprivacy` | hipótesis | ninguna | deuda | **deuda** |

La ronda 5 (10.ª) trae tres BAJA: es limpia, no abre nada y no pide otra. Las rondas 6 y 7 no se
piden.

- **Las MEDIA desde la tercera ronda son cuatro.** Tres habrían abierto cambio igualmente, por
  `[datos]`. La cuarta, el manifiesto, va a deuda, como iba sin tope por ser hipótesis.
- **En lo que abre, el tope no cambia nada en esta serie**: cinco rondas y cuatro arreglos, con tope
  o sin él. Lo que para la serie es D3, que manda los BAJA a deuda, y D4, porque una ronda limpia
  no pide otra.
- **Lo que sí corta es la ronda de un arreglo sacado de la deuda.** Sin tope, un 09f pedido por el
  owner desde la deuda corrige la ronda 5, que es la primera limpia, y pide la 6 (la undécima). La
  6 sale limpia y cierra el área, y el 09g ya no pide nada. Con tope, el 09f no pide la 6: la
  ronda 5 no trajo altos ni etiquetadas. Una auditoría menos, la undécima.
- **7 de las 8 MEDIA de la serie llevan etiqueta**, y la de la foto, dudosa. En una app cuyas MEDIA
  son de datos, el tope apenas filtra: lo que decide es que el auditor etiquete bien (D10).
- En toda la bitácora de ValetLavanderia no hay ninguna MEDIA reproducida y sin clase en una tercera
  ronda o posterior. El efecto del tope sobre lo que se abre no se puede medir ahí: es cero.

Hipótesis, no comprobadas, porque los informes de las auditorías no están en el disco, solo su
resumen en la bitácora:
- que «reproducido el código» del 302 y el 408 fuera `Reproducido:` en el informe. Si fue
  `Hipótesis:`, esa MEDIA va a deuda por la decisión 2, no por el tope;
- la etiqueta de la foto que no llega: el daño es la foto perdida o el silencio sobre ella;
- que las rondas 3 y 4 habrían encontrado lo mismo sin los arreglos de BAJA que, con esta regla, no
  se habrían hecho.

### D13. La etiqueta de una MEDIA

El auditor la escribe entre la gravedad y el primer `·` de la línea del hallazgo:

```
2. MEDIA [datos] · editar un cliente pisa lo que otro teléfono cambió — `EdicionDeClienteLogic.kt:88`
```

Tres etiquetas, con texto fijo. Cada una se mide contra el código de hoy, con cualquier
configuración y en cualquier orden de pasos. Una MEDIA que rompe solo con una configuración que hoy
no hay también se etiqueta:

- **`[datos]`**: en algún caso se pierden, se borran o se pisan datos que alguien guardó, sin que
  nadie lo decida. Ejemplo: la octava, editar un cliente pisaba el «Portón verde» que otro teléfono
  había añadido. Frontera: un dato que se ve desfasado y vuelve bien al recargar no se ha perdido.
- **`[cobro]`**: en algún caso se cobra, o se guarda como importe, una cantidad distinta de la que
  dicen las reglas. Ejemplo: la auditoría del PRD 8, hallazgo 1: editar el precio del mixto desde
  la oferta cambiaba la variante que no era, y el mixto se seguía cobrando al precio de antes
  (`auditoria-1-dinero-y-datos`). Frontera: enseñar un precio no es cobrarlo. «Ofertas de hoy» con
  una oferta más cara que el precio normal, que nunca se cobra (octava), no es `[cobro]`. Tampoco lo
  es lo que cobraría un código que todavía no existe: «con el pedido, cobraría con las ofertas de
  ayer».
- **`[seguridad]`**: alguien entra, lee o cambia lo que no debe, o un dato sensible sale de donde
  tiene que estar: credenciales, datos personales o de pago en la consola, tráfico en claro.
  Ejemplo: la auditoría del 08d: PowerSync y supabase-kt escribían en la consola, en producción, los
  datos de la fila, como la CLABE o el WhatsApp. Frontera: una declaración que pide la tienda no es
  seguridad. Sin el manifiesto de privacidad de iOS (novena) la App Store puede rechazar la app,
  pero no se expone nada.

Reglas de la etiqueta:
- Solo va en MEDIA. Un ALTA abre en cualquier ronda, y un BAJA no abre nunca: en los dos la
  etiqueta no cambiaría nada, y lo que la lee solo mira las MEDIA.
- Si caben dos, van las dos (`MEDIA [datos] [seguridad]`). Cuenta como etiquetada si lleva alguna.
- El auditor no sabe en qué ronda va: `/kit-audita` no se lo dice. La etiqueta dice qué rompe el
  hallazgo, no si va a abrir un cambio. Etiqueta igual en la primera ronda, en la décima y a mano.
- La cuenta va en su última línea: `· E etiquetadas`, las MEDIA numeradas con etiqueta, hipótesis
  incluidas, como `A` cuenta los ALTA hipótesis incluidas.

Lo que la lee no la juzga. `/kit-audita` busca `[datos]`, `[cobro]` o `[seguridad]` entre `MEDIA` y
el primer `·`. La línea `- Auditado:` copia `E` de la línea `AUDITORÍA:`, y `ciclo.sh` la lee con
un `sed`. Si el owner no está de acuerdo con una etiqueta, borra el arreglo, y su hallazgo pasa a
deuda como aplazado (D6). La línea `- Auditado:` sigue diciendo lo que dijo el auditor.

- **Descartado: la clase en una frase libre** («pierde datos»). No se cuenta con un `grep`, y cada
  auditor la escribiría a su manera.
- **Descartado: que la ponga quien orquesta.** Sería juicio fuera del auditor, en la sesión que
  quiere seguir con la serie.
- **Descartado: un cuarto nivel de gravedad** («MEDIA grave»). Cambia qué es cada gravedad, que
  queda fuera de alcance, y rompe los graders y las líneas que ya cuentan altos.

### D14. La ronda y la línea `- Auditado:`

- **La ronda** es la posición de la línea entre las `- Auditado:` del PRD (D1). `ciclo.sh` imprime
  la que va a empezar, debajo de `audita`: `ronda 3 de docs/prd/09-clientes.md · con tope`.
- **La línea** lleva las cuatro cifras del auditor:
  `- Auditado: AAAA-MM-DD · N hallazgos, A altos, M medias, E etiquetadas`.
- **Lo que abrió no se escribe en ella.** Sale de las cifras y de la tabla de D3, y los arreglos
  son los cambios con `- Corrige: ronda n`, que `ciclo.sh` ya lee. Una cifra «abrió K» sería una
  segunda fuente de lo mismo, y dejaría de ser verdad en cuanto el owner borrara un arreglo (D6).
  Para el tope, a `ciclo.sh` le basta con `A` y `E`: si la ronda trajo algo que abre siempre. Quien
  lea, tiene en la bitácora cuántos arreglos se propusieron y cuántas líneas ganó la deuda.
- **Una línea sin `etiquetadas`**, o con una cifra que no se lee, cuenta como con etiquetadas, como
  ya cuenta como con altos una que no dice los altos. En ValetLavanderia ningún cambio lleva
  `- Corrige:` (comprobado el 2026-12-09), así que sus 23 líneas no piden nada.

### D15. Varios PRDs en una auditoría

Una auditoría cubre todos los PRDs que da `audita`, y cada uno puede ir en una ronda distinta: el
arreglo de la tercera ronda de uno se archiva cuando otro acaba de resolverse. `ciclo.sh` escribe
una línea por PRD, con su ronda y `con tope` si toca.

- El tope vale solo si todos los PRDs nombrados van `con tope`. Un PRD en su primera ronda trae
  código que nadie ha auditado, y lo que se encuentre ahí no puede quedar topado por la ronda de
  otro.
- Los arreglos son del PRD con la ronda más baja; si empatan, del primero que nombra `audita`. Un
  arreglo de un PRD sin tope siempre pide su ronda siguiente, así que su cambio se audita.
- Todos ganan su `- Auditado:`, con las mismas cifras.

Es la regla mínima que se puede aplicar sin juicio, porque el hallazgo no se atribuye a un área.
Vive en `commands/kit-ciclo.md`. En ValetLavanderia, la primera auditoría cubrió nueve PRDs a la vez
(01 a 07).

## Risks / Trade-offs

- **[El auditor etiqueta de menos]** → Una MEDIA que pierde datos va a deuda desde la tercera ronda,
  y la del PRD siguiente no la vuelve a numerar porque ya está anotada. → La pareja de evals, y en
  `deuda.md` la gravedad lleva la etiqueta, o su falta, a la vista del owner.
- **[El auditor etiqueta de más]** → El área sigue viva pasada la tercera ronda. → La pareja de
  evals, y la bitácora y `- Auditado:` dicen cuántas etiquetó en cada ronda.
- **[Una BAJA que pierde datos]** → Va a deuda en cualquier ronda: la undécima dio así
  `resolverPendiente`, que pisaba un enlace nuevo. La gravedad es del auditor, y cambiarla queda
  fuera de alcance. Va como límite en `PIEZAS.md`.
- **[En ValetLavanderia el tope no filtra casi nada]** → Medido en D12. Es la decisión del owner, y
  su efecto aparece en un proyecto cuyas MEDIA no sean de datos, cobro o seguridad, y cuando el
  owner abre arreglos desde la deuda.
- **[Varios PRDs]** → El arreglo puede caer en un PRD cuyo código no es el culpable. Es una marca
  para contar rondas, no una atribución (D15).
- **[Un área con una ronda limpia se queda abierta]** → No pide nada mientras nadie abra un
  arreglo; solo deja de estar «cerrada» en el papel.
- **[El auditor no casa una línea de deuda con su hallazgo]** (otra redacción, o el fichero se movió)
  → Lo da como nuevo. Si es BAJA, sale una línea repetida en `deuda.md`. Si es MEDIA reproducida,
  se propone un arreglo que el owner ya había aplazado, y lo puede borrar. Va como límite declarado
  en `agents/auditor.md` y en `PIEZAS.md`.
- **[Las marcas son texto]** → Un `- Corrige:` con otra ronda, o sin `- PRD:`, no pide ronda. El
  cambio queda como un cambio tardío de hoy, o «fuera del ciclo». Se degrada sin bucle. Va a la
  cabecera de `ciclo.sh` con los otros límites.
- **[Un arreglo bloquea lo que depende de su PRD]** → Es lo que se quiere con un ALTA. Con una MEDIA
  que el owner no quiere, el arreglo se borra y el hallazgo pasa a deuda (D6).
- **[`deuda.md` crece y se publica]** → El auditor lee solo las abiertas. Se commitea como la
  bitácora: va a `PIEZAS.md`, junto al límite que ya dice eso de los ALTA.
- **[Choca con otros cambios de la serie]** → `el-estado-del-ciclo-se-comprueba` también toca
  `ciclo.sh` y su banco, y `kit-aprueba-escribe-la-aprobacion` puede escribir la línea del owner.
  Esa línea no cambia de formato, solo de sitio: debajo de la última ronda.
  `el-revisor-responde-de-cada-regla-del-proyecto` sube a MEDIA una norma rota en tres sitios o
  más; sin etiqueta, desde la tercera ronda esa MEDIA va a deuda con su cuenta de sitios.

## Migration Plan

Nada que migrar. Las `- Auditado:` de antes se leen; sin medias no cierran ningún área, y sin
`- Corrige:` ningún cambio pide otra ronda. Los PRDs de corrección que ya existan siguen siendo
PRDs. Para volver atrás, se revierte el commit: `deuda.md`, las etiquetas y las marcas nuevas
quedan como texto que nadie lee.
