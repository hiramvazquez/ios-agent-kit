# Tasks

Va después de `el-kit-sabe-que-pantallas-comparar`, archivado: usa su `capturas.sh` y sus líneas.

## 1. El agente y el comando

- [ ] 1.1 `agents/visual.md` (diseño D1, D2): frontmatter como el del revisor (`model: opus`, tools
      `Read, Grep, Glob, Bash`), y las secciones Entrada, Qué bloquea, Qué avisa, Qué ignora y
      Salida, con la línea `VISUAL:`. Verificación: `claude plugin validate --strict .` en verde.
- [ ] 1.2 `commands/kit-compara.md` (diseño D3, D4): cuándo se invoca, que corre en todo cambio con
      pares, `capturas.sh` primero, qué hacer con cada salida y cada veredicto, verificar entre
      rondas y `capturas.sh --comparada` para anotar. Verificación: `bash scripts/autocomprueba.sh`
      en verde; `grep -n 'pantalla aprobada' commands/kit-compara.md` da su línea.
- [ ] 1.3 `commands/kit-ciclo.md`, paso `aplica` (diseño D6): la `- Vista:`, `/kit-compara` tras
      verificar si hay pares, y el aparcado por BLOQUEA tras la segunda ronda. En la bitácora,
      `visual:`. Verificación: `grep -n 'kit-compara' commands/kit-ciclo.md` da sus líneas.
- [ ] 1.4 `docs/FLUJO.md` (el paso entre verificar y revisar, en el bucle y en la tabla de rondas),
      `docs/PIEZAS.md` (el agente y el comando) y `README.md` (la lista de comandos). Verificación:
      `grep -ln 'kit-compara' README.md docs/FLUJO.md docs/PIEZAS.md` da los tres.

## 2. Los evals

- [ ] 2.1 `evals/_comun/pantalla.py` y `evals/_comun/visual.sh` (diseño D7). Verificación:
      - generar cada variante dos veces da el mismo `sha256`;
      - las tres variantes miden 390 × 844;
      - `completa` en `rgb` y en `rgba` dan bytes distintos.
- [ ] 2.2 `evals/visual-caza-lo-que-falta`, `evals/visual-solo-avisa-de-un-color` y
      `evals/visual-no-inventa`, cada uno con `case.yaml`, `fixture.sh`, `prompt.md` y sus graders.
      Verificación: `claude plugin eval` sobre los tres, todos en verde en una corrida, con el
      veredicto de cada uno leído en la traza y no solo en la nota.
- [ ] 2.3 `docs/PIEZAS.md`, sección `evals/`: los tres casos, el coste medido en 2.2, el de un par
      (no hay tope de pares, por decisión del owner) y el límite del sandbox: sin git, el agente
      empareja a mano y no ve el disparo. Verificación: las cifras anotadas son las de la corrida, con su fecha.

## 3. Cierre

- [ ] 3.1 `bash scripts/verifica.sh` del kit. Verificación: verde, con la última línea de
      `claude plugin validate --strict .` y de `autocomprueba.sh` anotadas aquí.

## Workflow follow-up

- `/kit-revisa`, una ronda. No toca `scripts/`: sin juez.
- Archivar sincronizando `revision-visual` y `ciclo-de-prds`, y commitear por la puerta.
