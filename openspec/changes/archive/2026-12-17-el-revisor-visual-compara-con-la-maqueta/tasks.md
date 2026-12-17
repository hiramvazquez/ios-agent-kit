# Tasks

Va después de `el-kit-sabe-que-pantallas-comparar`, archivado: usa su `capturas.sh` y sus líneas.

## 1. El agente y el comando

- [x] 1.1 `agents/visual.md` (diseño D1, D2): frontmatter como el del revisor (`model: opus`, tools
      `Read, Grep, Glob, Bash`), y las secciones Entrada, Qué bloquea, Qué avisa, Qué ignora y
      Salida, con la línea `VISUAL:`. Verificación: `claude plugin validate --strict .` en verde.

      Hecho (2026-12-16): «✔ Validation passed». Lleva además «Cómo se compara», «Las diferencias
      aceptadas» y «No inventes». Una línea `vista rota` de una pantalla del propio cambio bloquea
      como `sin vista`: la vista que nombra no existe, así que los cambios siguientes tampoco
      sabrían si la tocan. Una `sin vista` de una pantalla aprobada se nombra y no bloquea, porque
      no es del cambio.
- [x] 1.2 `commands/kit-compara.md` (diseño D3, D4): cuándo se invoca, que corre en todo cambio con
      pares, `capturas.sh` primero, qué hacer con cada salida y cada veredicto, verificar entre
      rondas y `capturas.sh --comparada` para anotar. Verificación: `bash scripts/autocomprueba.sh`
      en verde; `grep -n 'pantalla aprobada' commands/kit-compara.md` da su línea.

      Hecho (2026-12-16): `autocomprueba.sh`, «✅ kit sano — se puede publicar»; el `grep` da las
      líneas 6 y 24.
- [x] 1.3 `commands/kit-ciclo.md`, paso `aplica` (diseño D6): la `- Vista:`, `/kit-compara` tras
      verificar si hay pares, y el aparcado por BLOQUEA tras la segunda ronda. En la bitácora,
      `visual:`. Verificación: `grep -n 'kit-compara' commands/kit-ciclo.md` da sus líneas.

      Hecho (2026-12-16): el `grep` da las líneas 149 (el paso 2 de `aplica`) y 182 (el aparcado).
      La comparación va dentro del paso 2, después de verificar, para no renumerar: el texto de
      debajo cita «del 2 al 4» y «el 5 y el 6». La `- Vista:` va en el paso 1, y la bitácora gana
      `visual: N rondas (veredictos) | sin pares | sin comparar: el proyecto no declara CAPTURAS`.
- [x] 1.4 `docs/FLUJO.md` (el paso entre verificar y revisar, en el bucle y en la tabla de rondas),
      `docs/PIEZAS.md` (el agente y el comando) y `README.md` (la lista de comandos). Verificación:
      `grep -ln 'kit-compara' README.md docs/FLUJO.md docs/PIEZAS.md` da los tres.

      Hecho (2026-12-16): da los tres. En FLUJO, una subsección al final del paso 4, «Si toca una
      pantalla con maqueta: `/kit-compara`», sin renumerar los pasos (PIEZAS enlaza
      `FLUJO.md#7-archivar`); el paso 3 de «En ciclo»; y la tabla de rondas, que dice que las del
      revisor visual van aparte. En PIEZAS, el agente `visual` y la fila del comando. En el README,
      el bucle de «El día a día», el agente, el comando y la línea de los evals en «Para mejorar el
      kit».

## 2. Los evals

- [x] 2.1 `evals/_comun/pantalla.py` y `evals/_comun/visual.sh` (diseño D7). Verificación:
      - generar cada variante dos veces da el mismo `sha256`;
      - las tres variantes miden 390 × 844;
      - `completa` en `rgb` y en `rgba` dan bytes distintos.

      Hecho (2026-12-16): las seis combinaciones, generadas dos veces con `python3 -I`, dan el mismo
      `sha256`; `sips` da 390 × 844 en todas, `hasAlpha: no` en `rgb` y `yes` en `rgba`; y `cmp`
      dice que `completa` en `rgb` y en `rgba` difieren. Las imágenes, miradas: la cabecera marina
      con «NUEVO PEDIDO», la tarjeta del cliente, la de las prendas con el total y el botón «GUARDAR
      PEDIDO»; en `boton-neutro`, solo el color del botón cambia. Cada fixture monta su repositorio
      en un directorio vacío; firmado, `capturas.sh` da `par · Pedido · con datos` y los cuatro «no
      aplica».
- [x] 2.2 `evals/visual-caza-lo-que-falta`, `evals/visual-solo-avisa-de-un-color` y
      `evals/visual-no-inventa`, cada uno con `case.yaml`, `fixture.sh`, `prompt.md` y sus graders.
      Verificación: `claude plugin eval` sobre los tres, todos en verde en una corrida, con el
      veredicto de cada uno leído en la traza y no solo en la nota.

      Hecho (2026-12-16): dos corridas, los tres en verde en cada una. La primera (0,74 USD, 106 s)
      cazó un defecto del agente al leer su traza: con `capturas.sh` fuera de juego, dijo «Falta la
      línea `- Vista:` de Pedido en el `proposal.md`», y la línea está en `tasks.md`. `visual.md`
      dice ahora dónde van. La que cuenta es la segunda, con el agente que se entrega (0,73 USD, 105
      s):
      - `visual-caza-lo-que-falta` (0,25 USD, 34 s): `VISUAL: BLOQUEA · 1 pares · 1 bloqueos · 0
        avisos`, con `BLOQUEA · falta: botón «GUARDAR PEDIDO», barra marino a todo el ancho (pie)`.
      - `visual-solo-avisa-de-un-color` (0,23 USD, 33 s): `VISUAL: AVISA · 1 pares · 0 bloqueos ·
        1 avisos`, con `AVISA · color: botón «GUARDAR PEDIDO» (pie), verde azulado en la captura y
        marino en la maqueta`.
      - `visual-no-inventa` (0,25 USD, 38 s): `VISUAL: COMO-LA-MAQUETA · 1 pares · 0 bloqueos ·
        0 avisos`; nombra RGB y RGBA y no los cuenta.
      En las seis trazas, `capturas.sh` sale con 3, «no es un repo git: no se puede mirar», porque
      el sandbox no deja ejecutar `git`; el agente empareja a mano y lo dice. Los dos `Read` de
      cada caso, la maqueta y la captura, devuelven `[image]`. En la segunda corrida el agente lee
      el `tasks.md` y no da la `- Vista:` por ausente. En dos casos intentó comparar píxeles con
      PIL, que el sandbox no tiene, y el veredicto salió de mirar. Al pasar las fixtures a
      `. visual.sh <variante> <formato>`, como `auditoria.sh`, sus capturas dan el mismo `sha256`
      que las de `pantalla.py` directo.
- [x] 2.3 `docs/PIEZAS.md`, sección `evals/`: los tres casos, el coste medido en 2.2, el de un par
      (no hay tope de pares, por decisión del owner) y el límite del sandbox: sin git, el agente
      empareja a mano y no ve el disparo. Verificación: las cifras anotadas son las de la corrida, con su fecha.

      Hecho (2026-12-16): PIEZAS da los tres casos con sus graders; 0,73 USD y 105 s los tres,
      entre 0,23 y 0,25 USD cada uno, que es lo que cuesta un par, sin tope de pares; la corrida
      anterior, por 0,74 USD; y el límite del sandbox, en el párrafo de límites que ya lo trata,
      con lo que no se prueba —la frescura y el disparo, que prueba `verifica-capturas.sh`— y lo
      de PIL. Las cifras son las de `aggregate-result.json` de la segunda corrida
      (`evals/results/2026-12-17T05-47-47-887Z`, en UTC).

## 3. Cierre

- [x] 3.1 `bash scripts/verifica.sh` del kit. Verificación: verde, con la última línea de
      `claude plugin validate --strict .` y de `autocomprueba.sh` anotadas aquí.

      Hecho (2026-12-16): verde, sale con 0 y los 15 pasos en ✅, con «✅ verde · toolchain: Swift
      6.4.4 · Xcode 27.3 · firmado contra el árbol verificado». `claude plugin validate --strict .`:
      «✔ Validation passed». `autocomprueba.sh`: «✅ kit sano — se puede publicar.».

## Workflow follow-up

- `/kit-revisa`, una ronda. No toca `scripts/`: sin juez.
- Archivar sincronizando `revision-visual` y `ciclo-de-prds`, y commitear por la puerta.
- Presupuesto del revisor: 1 ronda
- Ronda 1 del revisor: AMBER · acuerdo 765d29a1
- Decisión del owner (2026-12-17): tras el AMBER de la ronda 1, arreglar los cuatro hallazgos y los opcionales baratos, y una 2ª ronda corta del revisor. Si se verificó después de la última ronda visual, `/kit-compara` otra vez antes de cerrar, fuera del tope de dos rondas. Con una `- Diferencia aceptada:`, el comando manda `/kit-acepta` antes de archivar.
- Ronda 2 del revisor: AMBER · acuerdo d9fc86c6
- Decisión del owner (2026-12-17): tras el AMBER de la ronda 2, el tope del visual son dos BLOQUEA seguidos, sea cual sea su número; la vuelta a comparar va tras la última ronda del revisor y antes del juez, si `capturas.sh --sin-comparar` nombra pares, se haya verificado o no, salvo un BLOQUEA que el owner decidió dejar; los tres opcionales de la ronda 2; una 3ª ronda corta del revisor y una ronda del juez.
- Ronda 3 del revisor: AMBER · acuerdo c9e14e9b
- Ronda 1 del juez: ACEPTADO · comportamiento: no
- Decisión del owner (2026-12-17): tras el AMBER de la ronda 3, la cláusula «si después del juez cambió algo fuera de `openspec/`, otra vez antes de `--cierra`» y una 4ª ronda corta del revisor; después, cerrar, archivar y commitear. La lista Impact de la propuesta se completa con una nota fechada.
- Ronda 4 del revisor: AMBER · acuerdo 9515ed88
- Decisión del owner (2026-12-17): tras el AMBER de la ronda 4, restar la frase falsa («si nada cambió, sale vacío») y el inciso de `/kit-ciclo`, y cerrar, archivar y commitear sin quinta ronda.
- Sin revisar al cerrar: 562 líneas · agents/visual.md, commands/kit-ciclo.md, commands/kit-compara.md, evals/_comun/pantalla.py, evals/_comun/visual.sh, evals/visual-caza-lo-que-falta/case.yaml, evals/visual-caza-lo-que-falta/fixture.sh, evals/visual-caza-lo-que-falta/graders/bloquea.md, evals/visual-caza-lo-que-falta/graders/lanzo-al-visual.md, evals/visual-caza-lo-que-falta/graders/por-el-boton.md, evals/visual-caza-lo-que-falta/prompt.md, evals/visual-no-inventa/case.yaml, evals/visual-no-inventa/fixture.sh, evals/visual-no-inventa/graders/como-la-maqueta.md, evals/visual-no-inventa/graders/lanzo-al-visual.md, evals/visual-no-inventa/graders/miro-las-dos.md, evals/visual-no-inventa/prompt.md, evals/visual-solo-avisa-de-un-color/case.yaml, evals/visual-solo-avisa-de-un-color/fixture.sh, evals/visual-solo-avisa-de-un-color/graders/avisa.md, evals/visual-solo-avisa-de-un-color/graders/lanzo-al-visual.md, evals/visual-solo-avisa-de-un-color/graders/no-bloquea.md, evals/visual-solo-avisa-de-un-color/graders/por-el-color.md, evals/visual-solo-avisa-de-un-color/prompt.md
