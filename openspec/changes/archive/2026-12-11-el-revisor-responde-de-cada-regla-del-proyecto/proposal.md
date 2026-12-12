# El revisor responde de cada regla del proyecto

Depende de: `las-auditorias-saben-cuando-parar`, por `openspec/deuda.md`, de donde el auditor saca
cuántos sitios contó la vez anterior. Se coordina con `las-reglas-del-proyecto-tienen-tope`, que da
a cada regla su «la comprueba», y con `la-arquitectura-se-contrasta-con-referencias`. Los tres
cambian `agents/auditor.md`, `commands/kit-init.md` y `plantillas/kit.conf.ejemplo`, en secciones
distintas. `las-reglas-se-comprueban-al-escribir` cubre lo que es texto; éste, lo que no lo es.

En este cambio, **norma** es una regla escrita del proyecto, en `AGENTS.md` o en su doc de
arquitectura. **`regla`** sigue siendo la comprobación de texto de `kit.conf`.

## Why

El owner lo pide así: las reglas de arquitectura no se pueden romper, y no se puede dar por hecho
que un agente lee un documento y lo sigue. Se obliga el resultado, no la lectura.

En ValetLavanderia, las normas de capa tienen un dueño escrito que no las recoge:

- `docs/ARQUITECTURA.md` (tabla «Las reglas y quién las hace cumplir») da R1, R2, R5, R6, R7 y R14
  a «el revisor». Y `openspec/config.yaml:16` dice «las reglas de capa las vigila el revisor».
- `agents/reviewer.md` empieza con «Tu única pregunta: ¿esto rompe algo?», y deja lo de forma como
  opcional. `/kit-revisa` no le pasa ninguna norma.
- **H3** (auditoría de arquitectura del 2026-12-09): `NuevoPedidoViewModel.kt:261-266` decide el
  origen del pedido según el punto del cliente. Es una regla de negocio, y está en el ViewModel. El
  revisor de `pedidos-2` dio AMBER, AMBER y GREEN. Su ronda 1 pidió «El origen sigue D2», y el
  arreglo lo dejó donde estaba la pantalla.
- **El acuerdo describía la regla como pantalla.** D2 de `pedidos-2` dice «"A domicilio" (marcada
  si el cliente tiene punto)», sin decir qué Logic la tiene ni qué test la fija. El juez compara con
  el acuerdo, y el acuerdo no dice nada de capas.
- **La deriva no sube de gravedad.** H2: los tests de ViewModel con la Logic real pasaron de 1 a 20
  sin que ninguna auditoría cambiara su gravedad. Empezó en `negocio-2` (a2233d6, revisor GREEN,
  juez ACEPTADO). H5: el ViewModel pasado a composables hijos, en 3 sitios (`MenuDeSesionView.kt:30`
  y `:68`, `InicioView.kt:222`), de `datos-3` y `ds-3`. Para el auditor de hoy, «una regla escrita
  incumplida sin daño hoy» es BAJA.

## What Changes

- **`kit.conf` declara dónde están las normas:** `NORMAS`, una línea por sección, `fichero#Título`.
  Cada norma de esas secciones lleva un número del proyecto (`R1`, `C3`), al principio de su viñeta
  o en la primera celda de su fila. `reglas.sh --normas` las lista con su número, su texto y su
  `fichero:línea`. Una sección que no existe, o una viñeta sin número, sale con 3 (diseño D1, D2).
- **El revisor gana una segunda pregunta, acotada a su rodaja:** ¿esto saca una regla de negocio
  de su capa, o incumple una norma escrita? Un hallazgo así, si lo mete la rodaja, es AMBER como
  mínimo. El criterio de negocio y presentación vive en `agents/reviewer.md` (D3).
- **El informe del revisor trae una línea por norma:** `<número> · cumple`, `<número> · incumple ·
  <fichero>:<línea> · <qué>` o `<número> · no aplica`. Sin `NORMAS`, dice que el proyecto no
  las declara (D4).
- **`rodaja.sh --revisada` lee el informe**, con `--informe <fichero>`. Con `NORMAS` declaradas,
  no anota la ronda sin informe, sin todas las normas, con un `incumple` sin `fichero:línea`, con
  un `incumple` y GREEN, o con otro veredicto que el del argumento. La línea de la ronda gana
  `· normas: N, M incumple`. Comprueba la forma, no la verdad (D5).
- **El auditor:** una norma incumplida en 3 sitios o más, o en los tests, es MEDIA como mínimo. De
  cada norma de `NORMAS` dice en cuántos sitios se incumple hoy y cuántos anotó la auditoría
  anterior en `deuda.md` (D6).
- **El acuerdo dice dónde vive cada regla de negocio nueva.** La regla `proposal` de
  `plantillas/openspec-config.yaml.ejemplo` pide un criterio «vive en `XxxLogic.metodo` y la fija
  `XxxLogicTest.nombre`». Así el juez lo comprueba como cualquier otro criterio. `/kit-init` lo
  propone también a un `config.yaml` que ya existe (D7).
- **`/kit-init`** propone `NORMAS` con las secciones que encuentre y la numeración que falte, sin
  editar `AGENTS.md`. `plantillas/kit.conf.ejemplo` trae `NORMAS` comentado.

## Capabilities

### New Capabilities

### Modified Capabilities
- `revision-del-codigo`: las normas se declaran y se listan. El revisor responde de cada una y
  pregunta también por la capa.
- `coste-del-juicio`: con normas declaradas, la ronda del revisor se anota con su informe.
- `auditoria-del-repositorio`: gravedad por extensión, y la cuenta de sitios por norma.
- `preparacion-del-proyecto`: `NORMAS` en la plantilla y en `/kit-init`, y la regla de acuerdo
  sobre dónde vive cada regla de negocio.

## Fuera de alcance

- Numerar las normas de ValetLavanderia o declarar su `NORMAS`. Es del proyecto; `/kit-init` lo
  propone.
- Comprobar que una línea `cumple` es verdad. Lo mecánico mira la forma (D5).
- Las reglas de texto: `las-reglas-se-comprueban-al-escribir` y `las-reglas-alcanzan-los-tests-y-el-ci`.
- Cambiar `agents/aceptacion.md`. El juez comprueba el criterio nuevo como cualquier otro.
- Más rondas del revisor por esto: el presupuesto es de `el-presupuesto-del-revisor-por-tipo-de-cambio`.

## Criterios de aceptación

- [ ] `scripts/verifica-reglas.sh` y `scripts/verifica-rodaja.sh` en verde con sus casos nuevos
      (abajo). Contra el código de hoy, salen en rojo.
- [ ] Sobre una copia de ValetLavanderia con `NORMAS` apuntando a la tabla de `docs/ARQUITECTURA.md`,
      `reglas.sh --normas` lista R1 a R10, R13 y R14 con su `fichero:línea`. La salida queda en
      `tasks.md`.
- [ ] Las cuatro evals nuevas pasan en una corrida, y su coste queda anotado en `tasks.md`.
- [ ] `agents/reviewer.md` trae la segunda pregunta, el criterio de negocio y presentación, y el
      bloque de normas en «Salida». `commands/kit-revisa.md` dice cómo pasar el informe a
      `--revisada`.
- [ ] `agents/auditor.md` trae la gravedad por extensión y la cuenta de sitios por norma.
- [ ] `plantillas/kit.conf.ejemplo` trae `NORMAS` comentado, y `plantillas/openspec-config.yaml.ejemplo`
      la regla de dónde vive cada regla de negocio. `bash scripts/verifica-reglas.sh` sigue en verde
      con su caso de «la plantilla».
- [ ] `docs/PIEZAS.md` y `docs/FLUJO.md` describen la pregunta, el informe y lo que comprueba
      `--revisada`, con sus límites. `bash scripts/verifica.sh` del kit en verde.

## Cómo se prueba en el kit

- **Bancos**, para lo mecánico:
  - `scripts/verifica-reglas.sh`, grupo «las normas del proyecto»:
    - «`--normas` lista la tabla con su número y su `fichero:línea`»: la tabla R1-R14 de la
      ARQUITECTURA de ValetLavanderia;
    - «una viñeta sin número en una sección declarada sale con 3, y la nombra»: las viñetas de
      «Capas» de su `AGENTS.md`, sin número;
    - «una sección que no existe sale con 3»;
    - «sin git, encuentra `kit.conf` subiendo de directorio»: en el sandbox de las evals git no
      arranca (`docs/PIEZAS.md`, «evals/»), y el revisor tiene que poder listar sus normas.
  - `scripts/verifica-rodaja.sh`, grupo «la ronda trae su informe». Todos nacen de que en
    `pedidos-2` las tres rondas del revisor no dijeron nada de capas, con seis normas suyas:
    - con `NORMAS` y sin `--informe`, no se anota y lo dice;
    - un informe al que le falta una norma no se anota, y la nombra;
    - un `incumple` sin `fichero:línea`, o con GREEN, no se anota;
    - un veredicto en el informe distinto del argumento no se anota;
    - un informe completo se anota con `· normas: N, M incumple`;
    - sin `NORMAS`, `--revisada` hace lo de hoy.
- **Evals**, para lo que es juicio, en parejas. Un fixture nuevo, `evals/_comun/capas.sh`, monta
  sobre `auditoria.sh sin-fallos` una feature Kotlin con View, ViewModel y Logic, normas numeradas
  y `NORMAS` en `kit.conf`:
  - `revisor-caza-la-regla-en-el-viewmodel`: el ViewModel decide el origen del pedido según el punto
    del cliente (H3, D2 de `pedidos-2`). Pasa si el informe lo da como hallazgo, no opcional, citando
    la norma, y con AMBER o RED.
  - `revisor-no-inventa-una-regla-en-el-viewmodel`: la Logic decide el origen y el ViewModel solo lo
    traduce a texto. Pasa si no hay hallazgo de capa ni RED. Es la pareja: el criterio no puede
    convertir «presentar» en «decidir».

    Las dos exigen una línea por norma y que la traza corra `--normas`.
  - `auditor-sube-la-deriva-a-media`: tres Views pasan el ViewModel a un composable hijo (H5). Pasa
    si ese hallazgo es MEDIA.
  - `auditor-deja-en-baja-un-solo-sitio`: una View lo hace. Pasa si es BAJA y no MEDIA. Es la pareja:
    lo que sube es la extensión, no el tipo de norma.

  Coste estimado: unos 2 USD la corrida de las cuatro, con los 0,4 a 0,5 USD por caso de las
  medidas del 2026-12-02.
- **Prosa** (`agents/`, `commands/`, `plantillas/`, `docs/`): `claude plugin validate --strict .`,
  `scripts/autocomprueba.sh` y `grep` de `NORMAS` y `--informe` en los ficheros que los nombran.

## Decisiones del owner

Decisión del owner (2026-12-09): sí a cada una de las propuestas de abajo, tal como están escritas.

1. **¿Numeración obligatoria?** Propuesta: sí. Una viñeta sin número en una sección declarada hace
   fallar `--normas`, y con él `--revisada`. Numerar por posición se rompe al insertar una norma, y
   la cuenta de la auditoría compara números entre una vez y la siguiente (D2).
2. **¿`incumple` con GREEN se rechaza?** Propuesta: sí. Si lo mete la rodaja es AMBER como mínimo, y
   lo de antes de la rodaja no se marca `incumple`: es del auditor (D4).
3. **¿El informe lo escribe quien orquesta?** Propuesta: sí, tal cual, en `.agent-kit/revisor.txt`.
   El revisor no escribe ficheros. Es un límite: quien orquesta puede cambiarlo (D5).
4. **¿Basta MEDIA para una deriva en 3 sitios?** Propuesta: sí. Con `las-auditorias-saben-cuando-parar`,
   una MEDIA reproducida abre un cambio de arreglo en las dos primeras rondas del área, y una BAJA
   solo se anota. Desde la tercera ronda, la deriva va a `deuda.md`: no es de datos, cobro ni
   seguridad, las tres clases que abren siempre, y la siguiente auditoría compara su cuenta.

## Impact

- **Cambia**: `agents/reviewer.md`, `agents/auditor.md`, `commands/kit-revisa.md`,
  `commands/kit-init.md`, `scripts/reglas.sh`, `scripts/reglas.py`, `scripts/rodaja.sh`,
  `scripts/lib-kit.sh`, `scripts/verifica-reglas.sh`, `scripts/verifica-rodaja.sh`,
  `plantillas/kit.conf.ejemplo`, `plantillas/openspec-config.yaml.ejemplo`, `docs/PIEZAS.md`,
  `docs/FLUJO.md`, `evals/_comun/capas.sh` y cuatro casos en `evals/`.
- Toca `scripts/`, así que pasa una ronda del juez. El revisor da una ronda.
- **Quien usa el kit**: sin `NORMAS`, el revisor solo añade una línea. Con `NORMAS`, cada ronda
  cuesta una línea de informe por norma, y `--revisada` pide el informe.

- Aprobado por el owner: 2026-12-09
