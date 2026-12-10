# Tasks

## 1. La firma dice cuándo empezó

- [ ] 1.1 `scripts/verifica.sh`: toma `empezado:` antes de la primera foto del árbol y lo escribe en
      la cabecera, antes de `verificado:` (diseño D3). Verificación:
      - caso nuevo en `scripts/verifica-salidas.sh`: «la firma dice cuándo empezó, y no es
        posterior a cuándo acabó»;
      - los casos de hoy, sin tocarlos, en verde;
      - `--comprueba` y el hook de commit siguen dando la firma por válida.

## 2. Las líneas y lo que toca un cambio

- [ ] 2.1 `scripts/lib-kit.sh` (diseño D4 a D6):
      - `RE_VISTA`, `RE_RONDA_VISUAL` y `RE_SIN_COMPARAR`, que `huella_acuerdo` deja fuera;
      - una función que lista las pantallas aprobadas de los archivados, con su maqueta y su vista;
      - otra que dice cuáles toca un cambio y por qué fichero.

      Verificación: `bash -n` y shellcheck en verde, y en `scripts/verifica-rodaja.sh` el caso «ni la
      ronda del visual ni `- Vista:` mueven la huella».
- [ ] 2.2 Medir la función de la 2.1 contra una copia de ValetLavanderia en el scratchpad, con
      `- Vista:` y `- Maqueta:` sembradas a mano en `ds-5` para `ClienteNuevo` y `Clientes`, y como
      cambio el diff de `b73fc55`. Verificación: trae `ClienteNuevo` por `Cabecera.kt`; se anota aquí
      cuántas pantallas trae y cuánto tarda.

## 3. `capturas.sh` y su banco

- [ ] 3.1 `scripts/capturas.sh <cambio>` (diseño D2, D3, D9): lee `CAPTURAS` y `COMPONENTES`, comprueba
      git y la firma, y da una línea por par, los del cambio y los de las aprobadas que toca. La
      cabecera lleva sus límites: el emparejado por nombre, la precisión de un segundo, los límites
      de texto del diseño D6 y que no mira la imagen. Verificación: `bash -n` y shellcheck en verde.
- [ ] 3.2 `capturas.sh --comparada <cambio> <VEREDICTO>` (diseño D7). Verificación: el caso 12 de
      la 3.3.
- [ ] 3.3 `scripts/verifica-capturas.sh` con `lib-banco.sh`: los casos 1 a 12 y el 14 de la
      propuesta («Cómo se prueba en el kit»), cada uno con un comentario que cita el fallo de
      ValetLavanderia del que nace. Su `paso "capturas" bash scripts/verifica-capturas.sh` en el
      `kit.conf` del kit. Verificación:
      - todos en verde, con bash 5 y con `/bin/bash` 3.2;
      - sin la comprobación de fecha, el caso 3 falla; sin el cierre del diseño D6, el 9 falla. Se
        anota aquí.

## 4. Los avisos: una línea, tres lectores

- [ ] 4.1 `scripts/lib-kit.sh`: la función que calcula `- Sin comparar al cerrar: <pantalla ·
      estado>, …` sobre la firma vigente y la última ronda del visual, o nada si está comparado
      (diseño D8). `capturas.sh --sin-comparar <cambio>` la imprime sin escribir. Verificación: el
      caso 15 de la propuesta, en `scripts/verifica-capturas.sh`.
- [ ] 4.2 `scripts/estado.sh`: bajo cada cambio activo con pares, `visual: comparado (ronda N,
      VEREDICTO)` o la línea, con lo que trae cada pantalla aprobada. Sigue sin compilar y solo
      leyendo. Verificación: el caso 13 de la propuesta, en `scripts/verifica-capturas.sh`.
- [ ] 4.3 `scripts/rodaja.sh --cierra`: escribe la línea de la 4.1 cuando la hay. Verificación: en
      `scripts/verifica-rodaja.sh`, el caso «`--cierra` escribe `- Sin comparar al cerrar:`» y su
      contrario, «comparado, no escribe nada»; los casos de hoy, en verde.
- [ ] 4.4 `agents/aceptacion.md`, en Entrada: ejecutar `capturas.sh --sin-comparar` con la ruta
      literal del cambio. En Salida: copiar la línea tal cual fuera de la tabla, sin que cambie el
      veredicto. Verificación:
      - `grep -n 'sin-comparar' agents/aceptacion.md` da sus dos sitios;
      - `claude plugin validate --strict .` en verde.

## 5. La plantilla y la documentación

- [ ] 5.1 `plantillas/kit.conf.ejemplo`, bloque KMP: `CAPTURAS` y `COMPONENTES`, comentadas. Lleva un
      comentario con el patrón del test:
      - `runDesktopComposeUiTest(width = 390, height = 844)` con los datos de ejemplo de la maqueta;
      - `captureToImage()` guardada con el nombre del fichero de la maqueta, sin `runCatching`;
      - la tarea del módulo con `--rerun`.

      Nombra Roborazzi como `paso` opcional contra regresiones. Verificación:
      - `bash scripts/verifica-reglas.sh` en verde: el bloque descomentado pasa `bash -n`, y las dos
        variables siguen comentadas;
      - en un proyecto Compose de prueba, fuera del repo, se comprueba si `./gradlew jvmTest --rerun`
        vuelve a correr la tarea de cada módulo. Se anota aquí, y la plantilla dice lo medido.
- [ ] 5.2 `docs/FLUJO.md`: `- Vista:` al implementar una pantalla con maqueta, y qué es una
      pantalla aprobada. `docs/PIEZAS.md`: `empezado:`, `capturas.sh`, la línea `visual:` de
      `estado.sh`, `- Sin comparar al cerrar:` y los límites del diseño D6. Verificación:
      `grep -n 'capturas.sh' docs/PIEZAS.md` y `grep -n -- '- Vista:' docs/FLUJO.md` dan sus líneas;
      `bash scripts/autocomprueba.sh` en verde.

## 6. Cierre

- [ ] 6.1 `bash scripts/verifica.sh` del kit. Verificación: verde, con la última línea de cada banco
      y la de `claude plugin validate --strict .` anotadas aquí.

## Workflow follow-up

- `/kit-revisa`, una ronda. Toca `scripts/`, así que el juez pasa una ronda ceñida a los bancos.
- Cerrar con `rodaja.sh --cierra`, archivar sincronizando `revision-visual`,
  `verificacion-firmada` y `preparacion-del-proyecto`, y commitear por la puerta.
- Después, `el-revisor-visual-compara-con-la-maqueta`.
- En ValetLavanderia, después de archivar y nunca desde este cambio: proponer allí, con
  `openspec-propose`, el cambio sin código que añade `- Maqueta:` y `- Vista:` a sus pantallas ya
  aprobadas (diseño D10). Antes, se vuelven a comprobar las hipótesis de D10 y lo que se archivó
  desde el 2026-12-09. El kit no escribe allí, y el owner lo aprueba allí. Está hecho cuando el
  cambio existe en `ValetLavanderia/openspec/changes/`, `openspec validate` lo da en verde y está
  sin la línea de aprobación. Con su `kit.conf` declarando `CAPTURAS` y `COMPONENTES`,
  `capturas.sh` sobre el diff de `b73fc55` trae `NuevoCliente` por `Cabecera.kt`. No es una tarea
  con casilla: se hace después de archivar, y una casilla sin marcar haría que `openspec archive`
  la diera por pendiente.
