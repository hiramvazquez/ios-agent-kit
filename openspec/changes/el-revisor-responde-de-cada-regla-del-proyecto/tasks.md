# Tasks

## 1. Los bancos primero

- [ ] 1.1 `scripts/verifica-reglas.sh`, grupo «las normas del proyecto», con los cuatro casos de la
      propuesta. Cada uno cita en su comentario el fallo de ValetLavanderia del que nace. El de la
      tabla usa una copia reducida de la tabla R1-R14 de su ARQUITECTURA, con la fila de cabecera y
      tres filas. Verificación: contra el `reglas.sh` de hoy, los cuatro salen en rojo.
- [ ] 1.2 `scripts/verifica-rodaja.sh`, grupo «la ronda trae su informe», con los seis casos de la
      propuesta. Uno de ellos comprueba que, tras una ronda con `· normas: …`, la ronda siguiente
      cuenta 2 y la huella se lee igual. Verificación: contra el `rodaja.sh` de hoy, los cinco que
      piden `--informe` salen en rojo, y «sin `NORMAS`, como hoy» sale en verde.

## 2. Las normas, listadas

- [ ] 2.1 `scripts/reglas.py`: el subcomando `normas` (diseño D2), con su forma y sus límites en la
      cabecera. `scripts/lib-kit.sh`: la función que carga `NORMAS` y llama a `reglas.py normas`, que
      usan `reglas.sh` y `rodaja.sh`. `scripts/reglas.sh`: `--normas`, con la búsqueda de `kit.conf`
      subiendo de directorio si no hay git. Verificación: `bash scripts/verifica-reglas.sh` en verde,
      con los casos de la 1.1.
- [ ] 2.2 La medida en ValetLavanderia, sobre una copia temporal y sin tocar el original: con
      `NORMAS` apuntando a «Las reglas y quién las hace cumplir» de `docs/ARQUITECTURA.md`,
      `reglas.sh --normas`. Verificación: lista R1 a R10, R13 y R14 con su `fichero:línea`. Con
      `AGENTS.md#Capas` añadida, sale con 3 y nombra sus seis viñetas. Las dos salidas, anotadas
      aquí.

## 3. La ronda con su informe

- [ ] 3.1 `scripts/rodaja.sh`: `--informe <fichero|->` en `--revisada`, con las comprobaciones de D5
      y el sufijo de la ronda. La cabecera declara los límites. Verificación:
      `bash scripts/verifica-rodaja.sh` en verde, con los casos de la 1.2 y los de hoy.
- [ ] 3.2 `commands/kit-revisa.md`: guardar el mensaje del revisor tal cual en
      `.agent-kit/revisor.txt` y marcar con `--informe`. Decirle al revisor que, con `NORMAS`, liste
      sus normas con `reglas.sh --normas`. Verificación: `grep -n -- '--informe' commands/kit-revisa.md`
      da la orden de marcar.

## 4. El revisor y el auditor

- [ ] 4.1 `evals/_comun/capas.sh` con sus cuatro variantes (diseño D9), y los cuatro casos con sus
      graders. Verificación:
      - `bash -n` del fixture;
      - montadas `con-fallos` y `sin-fallos` de `auditoria.sh` en un directorio temporal, el árbol
        es el mismo que antes del cambio, comparado con `diff -r`.
- [ ] 4.2 `agents/reviewer.md`:
      - en «Entrada», `reglas.sh --normas`;
      - la sección de la segunda pregunta, con el criterio y sus ejemplos (D3);
      - en «Salida», el bloque `NORMAS:` (D4), y que quien orquesta marca con `--informe`.

      Verificación: una corrida de `--case 'revisor-*regla-en-el-viewmodel'` con los dos en verde.
      Se lee a mano la traza, para ver que corrió `--normas`, y se anota aquí el coste. Si no pasa a
      la primera, se anota la corrida y decide el owner: no se reescriben los graders para que pasen.
- [ ] 4.3 `agents/auditor.md`:
      - en «Gravedad», la extensión y los tests (D6);
      - en «Las reglas, como lista», los sitios por norma, la comparación con `deuda.md` y las normas
        asignadas al revisor sin declarar;
      - la remisión al criterio de `reviewer.md`.

      Verificación: una corrida de `--case 'auditor-*'` con los dos casos nuevos y los dos de hoy en
      verde, con su coste anotado aquí.

## 5. La preparación y la prosa

- [ ] 5.1 `plantillas/kit.conf.ejemplo`: `NORMAS` comentado, con un ejemplo de tabla y uno de
      viñetas. `plantillas/openspec-config.yaml.ejemplo`: la línea de D7. Verificación:
      `grep -n NORMAS plantillas/kit.conf.ejemplo` da la línea, comentada; `grep -n LogicTest
      plantillas/openspec-config.yaml.ejemplo` da la regla `proposal`; `bash scripts/verifica-reglas.sh`
      sigue en verde con su caso de «la plantilla».
- [ ] 5.2 `commands/kit-init.md`: proponer `NORMAS` y la numeración, sin editar `AGENTS.md` (D8). Si
      `openspec/config.yaml` existe y no pide dónde vive cada regla de negocio, proponer la línea
      (D7). Verificación: `grep -n NORMAS commands/kit-init.md`; `claude plugin validate --strict .`
      en verde.
- [ ] 5.3 `docs/PIEZAS.md`, en el revisor, el auditor, `rodaja.sh`, `reglas.sh` y «evals/»: la
      pregunta, el bloque, lo que comprueba `--revisada` con sus límites, la gravedad por extensión
      y el coste medido de las evals. `docs/FLUJO.md`, donde explica `/kit-revisa`: guardar el
      informe y marcar con él. Verificación: `grep -n -- '--informe' docs/PIEZAS.md docs/FLUJO.md`
      da las dos.

## 6. Cierre

- [ ] 6.1 `claude plugin validate --strict .`, `bash scripts/autocomprueba.sh` y
      `bash scripts/verifica.sh` del kit, en verde, con su última línea anotada aquí.
- [ ] 6.2 `/kit-revisa`, con el presupuesto declarado antes de la primera ronda.
- [ ] 6.3 `/kit-acepta`, una ronda, ceñida a los casos de banco y a la salida de los comandos: el
      cambio toca `scripts/`.
- [ ] 6.4 `rodaja.sh --cierra`, justo antes de archivar.

## Workflow follow-up

- Archivar sincronizando las specs y commitear por la puerta.
- Sacar versión y empujar, solo si el owner lo pide.
