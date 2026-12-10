# El kit sabe qué pantallas comparar

Depende de: `un-prd-con-pantallas-trae-su-maqueta`, que fija la línea `- Maqueta:`. Lo usa
`el-revisor-visual-compara-con-la-maqueta`, que va después. Comparte `scripts/lib-kit.sh`,
`rodaja.sh`, `estado.sh` y `verifica.sh` con otros cambios de la serie
(`el-presupuesto-del-revisor-por-tipo-de-cambio`, `lo-que-espera-del-owner-en-un-sitio`,
`la-prueba-en-el-telefono-sale-del-cambio`): el que se aplique después rebasa sobre los otros.

Es la parte mecánica de la antigua propuesta 8, partida por decisión del owner (2026-12-09): qué
pares hay que comparar y si se compararon. El juicio sobre cada par es de
`el-revisor-visual-compara-con-la-maqueta`.

## Why

En ValetLavanderia, las pantallas ya aprobadas cambiaron en cambios que no eran suyos, y nadie las
comparó con su maqueta:

- **Un componente compartido rompió otra pantalla.** `pedidos-2c` (PRD 10, el pedido; commit
  `b73fc55`, 2026-12-08) tocó `ContenidoApilado`, en `designsystem/Cabecera.kt`, para que la barra
  del pedido llegara al borde. Desde entonces, toda pantalla apilada se aparta del borde de abajo.
  En «Cliente nuevo» quedó una franja blanca bajo el pie. La vista de «Cliente nuevo»
  (`EdicionDeClienteView.kt`) nombra `CabeceraDePantalla`, que vive en ese mismo fichero. El
  revisor dio GREEN en la ronda 1; el owner lo vio en el iPhone, y lo arregla `pedidos-2e`.
- **El arreglo, repasado a mano.** `pedidos-2e` cambia `BottomActionBar` y su propuesta dice: «Se
  repasan, en el simulador, las pantallas que llevan `BottomActionBar`». Hoy son seis vistas, y
  la lista la escribió quien leyó el código.
- **Una pantalla de otro PRD, tocada de paso.** `pedidos-2e` también amplía el destino «Clientes»
  (2026-12-09), cuyo tablero se aprobó en `ds-5`.
- **Los tokens llegan a todas por debajo.** `03b 1/5` (`1741975`) y `pedidos-2b` (`3b837e2`) tocaron
  `Tokens.kt`. Ninguna de las seis vistas que usan `BottomActionBar` nombra un símbolo de
  `Tokens.kt`. `Tarjetas.kt`, donde vive `BottomActionBar`, sí los nombra.
- **Las capturas viejas pasaban por nuevas.** En `ds-5` el juez cazó dos capturas «de antes del
  arreglo del icono de «Hoy»». Y `ElegirNegocioViewTest` guarda su captura dentro de un
  `runCatching` que se traga el fallo.

Hoy el kit no sabe qué pantalla implementa cada fichero, ni qué pantallas toca un cambio.

## What Changes

- **El proyecto declara dónde están las capturas y el design system.** `kit.conf` gana dos
  variables:
  - `CAPTURAS`: las carpetas, fuera de git y con comodines, donde sus tests dejan las capturas.
    Cada captura se llama como el fichero de su maqueta.
  - `COMPONENTES`: las carpetas del código del design system.
- **La firma dice cuándo empezó.** `verifica.sh` escribe `empezado:` en la cabecera de la firma,
  antes de correr los pasos. Una captura anterior a esa hora no la hizo esta verificación.
- **Cada pantalla con maqueta dice qué ficheros la implementan.** Quien implementa escribe
  `- Vista: <pantalla> · <fichero>[, <fichero>…]` donde van las rondas del cambio. Así no mueve la
  huella del acuerdo.
- **Una pantalla aprobada** es la de una línea `- Maqueta:` con ruta en el `proposal.md` de un cambio
  archivado, con su `- Vista:` en ese mismo cambio. Si varios archivados la citan, vale el último.
- **Un cambio toca una pantalla aprobada** si entrega alguno de sus ficheros de `- Vista:`, o alguno
  de los ficheros de `COMPONENTES` que esa vista usa:
  - la vista usa los ficheros que definen un símbolo que nombra;
  - y, de ahí, los ficheros de `COMPONENTES` cuyos símbolos nombran esos, hasta que no salgan más.
- **`scripts/capturas.sh`:**
  - `capturas.sh <cambio>` lista los pares que tocan: los de las `- Maqueta:` del propio cambio y
    los de las pantallas aprobadas que toca, diciendo por qué fichero. De cada uno dice si es un
    `par`, `sin captura`, `vieja` o `ambigua`. Exige una firma válida. Solo lee.
  - `capturas.sh --comparada <cambio> <VEREDICTO>` anota `- Ronda N del visual: <VEREDICTO> · diff
    <huella de la firma>`. La ronda queda atada al diff que se comparó.
- **El kit avisa de lo que no se comparó**, sin bloquear, siempre con la misma línea:
  `- Sin comparar al cerrar: <pantalla · estado>, …`. La calcula una sola función, y tiene tres
  lectores:
  - `estado.sh` la enseña bajo cada cambio activo al que le falta comparar, o dice que está
    comparado (ronda y veredicto);
  - el juez de aceptación la enseña tal cual en su informe y no la convierte en DEVUELTO. El juez
    corre antes del cierre, así que la pide a `capturas.sh --sin-comparar <cambio>`, que la imprime
    sin escribir nada;
  - `rodaja.sh --cierra` la escribe en el acuerdo, como ya hace con `- Sin revisar al cerrar:`.
- **`plantillas/kit.conf.ejemplo`**, bloque KMP: `CAPTURAS` y `COMPONENTES`, comentadas, con el
  patrón del test que pinta una pantalla a imagen.
- **Docs**: `docs/FLUJO.md` (`- Vista:` al implementar una pantalla con maqueta) y `docs/PIEZAS.md`
  (`capturas.sh`, `empezado:`, los avisos y sus límites).

## Capabilities

### New Capabilities
- `revision-visual`: qué pares compara un cambio (los suyos y los de las pantallas aprobadas que
  toca), cómo se emparejan con capturas frescas, cómo se anota la comparación y qué se avisa
  cuando falta. El juicio sobre el par lo añade `el-revisor-visual-compara-con-la-maqueta`.

### Modified Capabilities
- `verificacion-firmada`: la firma dice cuándo empezó la verificación.
- `preparacion-del-proyecto`: la plantilla enseña `CAPTURAS`, `COMPONENTES` y el test de captura.
- `juicio-de-aceptacion`: el juez enseña lo que queda sin comparar, sin que cambie su veredicto.

## Decisiones del owner (2026-12-09)

- **Partir la propuesta 8 en dos.** Esta es la parte mecánica y lleva juez.
- **Sin imagen de referencia, con una condición.** Palabras del owner: «Sí, sin imagen de
  referencia, con una condición: el revisor visual corre en todo cambio que toque una pantalla ya
  aprobada o un componente que use, no solo en el cambio que la crea.» La referencia sigue siendo la
  maqueta. Este cambio sabe qué pantallas toca cada cambio; el otro las compara.
- **`empezado:` en la firma**, no un límite declarado.
- **Las rondas del visual no cuentan** contra el presupuesto ni en la medida del juez. `estado.sh`
  lee la última para saber si se comparó, y no la suma a nada.
- Las preguntas 1 a 3 de abajo, también decididas: cada una lleva su decisión debajo, con la
  pregunta intacta.

## Fuera de alcance

- El agente, `/kit-compara`, los evals y su sitio en `/kit-ciclo`: son de
  `el-revisor-visual-compara-con-la-maqueta`.
- iOS y SwiftUI. Los símbolos se leen con la forma de las declaraciones de Kotlin, y las capturas
  son de Compose en la JVM.
- Bloquear el archivado o el commit. Se avisa y queda escrito (pregunta 1, decidida).
- Escribir en otro repositorio. Las pantallas que ValetLavanderia ya tiene aprobadas entran con un
  cambio sin código en ese repo, que se propone allí tras archivar este (pregunta 2, decidida;
  «Workflow follow-up» de `tasks.md`). Su lista está en el diseño, D10.
- Guardar capturas aprobadas, o comparar píxeles: es un `paso` del proyecto, como Roborazzi.

## Criterios de aceptación

- [ ] La cabecera de la firma lleva `empezado:`, no posterior a `verificado:`, y `--comprueba` la
      sigue dando por válida. Banco.
- [ ] `capturas.sh <cambio>` da `par`, `sin captura`, `vieja` y `ambigua` en los casos de su banco,
      y no pide captura para un «no aplica». Banco.
- [ ] Sin firma válida, `capturas.sh` no da pares y sale con 1; sin git o sin `CAPTURAS`, con 3.
      Banco.
- [ ] Un cambio que entrega el fichero de `- Vista:` de una pantalla aprobada la lista entre sus
      pares, aunque su acuerdo no la cite. Banco.
- [ ] Uno que entrega un fichero de `COMPONENTES` cuyo símbolo nombra la vista, también. Banco.
- [ ] Uno que entrega un fichero de `COMPONENTES` al que la vista solo llega a través de otro
      componente, también. Banco.
- [ ] Un fichero entregado fuera de la vista y de lo que usa no la lista. Banco.
- [ ] De una pantalla citada por dos archivados, vale el último. Banco.
- [ ] `--comparada` sin firma válida no escribe, y con ella anota la ronda con el diff, sin mover
      la huella del acuerdo. Banco.
- [ ] `estado.sh` enseña la línea `- Sin comparar al cerrar:` de un cambio al que le falta comparar,
      y una ronda sobre otro diff no cuenta como comparado. Banco.
- [ ] `capturas.sh --sin-comparar` imprime la misma línea que después escribe `rodaja.sh
      --cierra`, y no escribe nada. Banco.
- [ ] `rodaja.sh --cierra` escribe `- Sin comparar al cerrar:` cuando quedan, y no escribe nada
      cuando no. Banco.
- [ ] `agents/aceptacion.md` corre `capturas.sh --sin-comparar` y copia la línea en su informe, fuera
      de la tabla de criterios. Prosa: `grep` y `claude plugin validate --strict .`.
- [ ] `capturas.sh` sin `--comparada` no escribe nada en el repositorio. Banco.
- [ ] El bloque KMP de `kit.conf.ejemplo`, descomentado, pasa `bash -n`, y `CAPTURAS` y
      `COMPONENTES` siguen comentadas.
- [ ] `bash scripts/verifica.sh` del kit en verde, con el banco nuevo dentro.

## Cómo se prueba en el kit

Todo es de script, así que todo va a banco. Ningún eval.

- **`scripts/verifica-capturas.sh`** (nuevo, con `lib-banco.sh`, y su `paso` en el `kit.conf` del
  kit). Monta un repositorio con `CAPTURAS`, `COMPONENTES` y cambios archivados, lo firma con
  `verifica.sh` y fija las fechas de las capturas con `touch -t`. Casos:
  1. «una captura posterior al comienzo, con el nombre de su maqueta, es un par». Nace de
     `elegir-negocio.png` frente a su tablero, que nadie emparejó.
  2. «una maqueta sin captura sale como `sin captura`». Son las pantallas de `ds-5` que solo
     tenían captura del simulador.
  3. «una captura anterior al comienzo es vieja». Las dos capturas en oscuro de `ds-5` que cazó
     el juez.
  4. «dos capturas con el mismo nombre son ambiguas». **Sin fallo propio**: protege el emparejado
     por nombre con comodines (en ValetLavanderia, cada módulo escribe en su `build/capturas/`).
  5. «un estado «no aplica» no pide captura». En `ds-5`, el owner sacó «Elegir negocio» del
     criterio de las capturas.
  6. «sin firma válida no hay pares, y sale con 1, no con 3». Es el caso 3 por otro camino.
  7. «tocar la vista de una pantalla aprobada la trae». Nace de `pedidos-2e`, que amplía
     «Clientes», aprobada en `ds-5`.
  8. «tocar un componente que la vista nombra la trae». Nace de `pedidos-2c`, que tocó
     `Cabecera.kt` y dejó la franja blanca en «Cliente nuevo».
  9. «tocar un componente al que la vista llega por otro la trae». Nace de `Tokens.kt`: las seis
     vistas con `BottomActionBar` no lo nombran, `Tarjetas.kt` sí.
  10. «un fichero fuera de la vista y de lo que usa no la trae». **Sin fallo propio**: sin él, el
      disparo sacaría todas las pantallas por cualquier cambio.
  11. «vale el último archivado que la cita». `ds-5` rehízo nueve pantallas que habían hecho
      cambios anteriores.
  12. «`--comparada` anota la ronda con el diff de la firma, y sin firma no escribe». Nace de las
      capturas viejas de `ds-5`: una comparación vale para el diff que miró.
  13. «`estado.sh` enseña la línea `- Sin comparar al cerrar:`, y una ronda sobre otro diff no
      cuenta». Nace de `pedidos-2c`, que se commiteó con «Cliente nuevo» sin mirar.
  14. «sin `--comparada`, no escribe nada»: el `git status --porcelain` es el mismo antes y después.
      **Sin fallo propio**: es la regla de los scripts que leen el acuerdo.
  15. «`--sin-comparar` imprime, antes del cierre, la misma línea que `--cierra` escribe después».
      **Sin fallo propio**: lo pide la decisión 8.7 del owner. El juez corre antes del cierre, y el
      texto que enseña tiene que ser el que queda escrito.
- **`scripts/verifica-rodaja.sh`**: «`--cierra` escribe `- Sin comparar al cerrar:` con las
  pantallas que quedan» (de `pedidos-2c`), y «ni la ronda del visual ni `- Vista:` mueven la
  huella» (**sin fallo propio**: la regla de las demás líneas de ronda).
- **`scripts/verifica-salidas.sh`**: «la firma dice cuándo empezó, y no es posterior a cuándo
  acabó».
- **Prosa** (`docs/`, la plantilla, `agents/aceptacion.md`): `grep` de `CAPTURAS`, `COMPONENTES`,
  `- Vista:` y `--sin-comparar`, `autocomprueba.sh` y `claude plugin validate --strict .`. Que el
  juez copie la línea no tiene eval: los del juez no existen todavía, y uno nuevo solo para esto
  costaría unos 0,4 USD por corrida para una instrucción de una frase.

## Preguntas para el owner

1. **¿Bloquea el archivado un cambio que toca una pantalla aprobada sin compararla?** Propuesta: no.
   `estado.sh` lo dice y `--cierra` lo deja escrito en el acuerdo, como lo que queda sin revisar.
   Bloquear pide uno de dos sitios, y los dos tienen un coste:
   - un hook de archivado, que el kit decidió no poner;
   - la puerta de commit. La ronda del visual necesita la firma primero, así que la puerta
     dependería de un juicio del modelo hecho después de verificar.

   **Decisión del owner (2026-12-09):** «Sí, y que /kit-estado y el juez enseñen la línea «Sin
   comparar al cerrar».» Es un sí a la propuesta: se avisa sin bloquear. Además, la línea la enseñan
   `/kit-estado` y el juez, y el juez no la convierte en DEVUELTO (diseño D8).
2. **¿Cómo entran las pantallas aprobadas antes de este cambio?** Propuesta: sin mecanismo nuevo.
   Entran cuando un cambio archivado las cite con `- Maqueta:` y `- Vista:`. Si el owner quiere
   vigilar ya las de ValetLavanderia, basta un cambio sin código que solo lleve esas líneas.

   **Decisión del owner (2026-12-09):** «Vigiladas ya: en Valet, un cambio sin código que añada esas
   líneas a las pantallas aprobadas, en cuanto entre el 8a.» El kit no escribe en ValetLavanderia:
   tras archivar este cambio, se propone allí ese cambio para que el owner lo apruebe («Workflow
   follow-up» de `tasks.md`).
   La lista de pantallas, con su maqueta y su vista, está en el diseño (D10).
3. **¿Hasta dónde se sigue el uso de componentes?** Propuesta: hasta el final, dentro de
   `COMPONENTES`. Con un solo nivel, un cambio en `Tokens.kt` no traería ninguna de las seis vistas
   con `BottomActionBar`. El coste: un cambio de tokens trae todas las pantallas aprobadas, que es
   lo que hizo `03b 1/5`.

   **Decisión del owner (2026-12-09):** sí, hasta el final.
4. **¿Quién escribe los tests de captura de las pantallas que ValetLavanderia ya tiene aprobadas?**
   Hoy solo «Elegir lavandería» tiene uno. Con las líneas puestas y sin capturas, todo cambio que
   toque `designsystem` daría `sin captura` en cada pantalla, y el revisor visual bloquearía. En
   `/kit-ciclo`, eso aparca el cambio tras dos rondas. Propuesta: un segundo cambio en
   ValetLavanderia, con código (un test de captura por tablero), propuesto junto al de las líneas y
   aplicado antes de que el revisor visual entre allí. Hasta entonces, `sin captura` dice la verdad:
   esa pantalla no se puede comparar.

## Impact

- **Nuevo**: `scripts/capturas.sh`, `scripts/verifica-capturas.sh`.
- **Cambia**:
  - `scripts/verifica.sh` (`empezado:`);
  - `scripts/lib-kit.sh`: las expresiones de `- Vista:`, de la ronda del visual y de
    `- Sin comparar al cerrar:`, fuera de la huella del acuerdo, y la función que dice qué pantallas
    toca un cambio;
  - `scripts/estado.sh`, `scripts/rodaja.sh` (`--cierra`), `scripts/verifica-rodaja.sh`,
    `scripts/verifica-salidas.sh`;
  - `agents/aceptacion.md` (la línea en su informe);
  - `plantillas/kit.conf.ejemplo`, `kit.conf`, `docs/FLUJO.md`, `docs/PIEZAS.md`.
- **Quien usa el kit**: nada cambia hasta que declare `CAPTURAS`. En ValetLavanderia serían
  `CAPTURAS="features/*/build/capturas shared/build/capturas"` («Hoy» y «Más» viven en `shared`) y
  `COMPONENTES="platform/designsystem/src/commonMain"`.
- **Juez**: toca `scripts/`, una ronda, ceñida a los bancos. El revisor da una.

- Aprobado por el owner: 2026-12-09
