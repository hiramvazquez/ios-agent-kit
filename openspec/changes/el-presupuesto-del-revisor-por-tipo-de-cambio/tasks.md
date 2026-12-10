# Tasks

## 1. La tabla y quién escribe el tipo

- [ ] 1.1 `docs/FLUJO.md`, «Cuántas rondas merece esto»: la tabla de cuatro filas —tipo, criterio,
      rondas— con transversal 4, interfaz 3, dominio 2 y prosa «2, y prepárate para parar»
      (diseño D3). Debajo: si encajan dos, el de más rondas; el tamaño no cuenta; son rondas del
      revisor y el tope del juez vive en `agents/aceptacion.md`; el límite (un proyecto, medido el
      2026-12-09). La primera celda de cada fila, en negrita con el nombre del tipo, y la cifra al
      principio de la segunda (diseño D4). Verificación: `grep -nE '^\| \*\*(transversal|interfaz|dominio|prosa)\*\*' docs/FLUJO.md`
      da cuatro líneas, y `grep -n 'código con tests' docs/FLUJO.md` ya no da la tabla vieja.
- [ ] 1.2 `docs/FLUJO.md`, paso 1: el `proposal.md` lleva `- Tipo:` y el owner lo aprueba con el
      resto, con un enlace a la tabla. Verificación: `grep -n -- '- Tipo:' docs/FLUJO.md` da el
      paso 1 y la tabla.
- [ ] 1.3 `commands/kit-revisa.md`: la línea de presupuesto lleva la cifra del tipo; si el
      `proposal.md` no lo trae, se decide con el criterio de la tabla, se escribe y se le dice al
      owner antes de la primera ronda (diseño D2). Verificación: el comando nombra `- Tipo:` y
      remite a la tabla, sin copiar las cifras (`grep -nE '[234] rondas' commands/kit-revisa.md`
      solo da el ejemplo de la línea).
- [ ] 1.4 `commands/kit-ciclo.md`, acción `propone`: el `proposal.md` lleva `- Tipo:` junto a
      `- PRD:`. Verificación: `grep -n -- '- Tipo:' commands/kit-ciclo.md`.
- [ ] 1.5 `plantillas/openspec-config.yaml.ejemplo`, `rules.proposal`: una regla que pide la línea
      y remite a la tabla del kit (diseño D7). Verificación: el fichero sigue siendo YAML válido
      (`python3 -c 'import yaml,sys; yaml.safe_load(open(sys.argv[1]))' plantillas/openspec-config.yaml.ejemplo`)
      y no copia las cifras.

## 2. Los scripts leen el tipo

- [ ] 2.1 `scripts/lib-kit.sh`: `RE_TIPO` junto a las demás expresiones; una función que, dado un
      tipo, lee su cifra de `$DIR/../docs/FLUJO.md` (diseño D4); `rondas_cambio` deja `TIPO` y
      `PRESUPUESTO_TIPO`. La cabecera dice que la norma vive en `FLUJO.md` y el límite de leerla
      por su forma. Verificación: `shellcheck --severity=warning scripts/lib-kit.sh` limpio.
- [ ] 2.2 `scripts/rodaja.sh --revisada`: sin presupuesto y con tipo, la cifra y la línea que hay
      que escribir; con un tipo fuera de la tabla, lo dice; en la ronda 1, si el presupuesto no es
      el del tipo, lo dice (diseño D5 y D6). Verificación: los casos de la 2.3.
- [ ] 2.3 `scripts/verifica-rodaja.sh`, en «las rondas del revisor las anota el kit»: `ronda_repo`
      acepta un tipo para el `proposal.md`, y cuatro casos nuevos, cada uno con el fallo de
      ValetLavanderia que lo motiva (42 de 55 cambios declararon 2 rondas fuera cual fuera su tipo;
      12 lo superaron):
      - «con tipo y sin presupuesto, dice la cifra del tipo» (interfaz → 3, y el acuerdo no gana
        línea de presupuesto);
      - «un tipo que no está en la tabla lo dice y no sugiere nada»;
      - «en la ronda 1, un presupuesto distinto del de su tipo se dice» (transversal con 2 → 4);
      - «la ronda 2 no lo repite».

      El caso de hoy «un acuerdo sin presupuesto lo dice» cubre el acuerdo sin tipo y no cambia.
      Verificación: `bash scripts/verifica-rodaja.sh` en verde, con los cuatro nombres en su
      salida.
- [ ] 2.4 `scripts/estado.sh`: la línea del revisor dice el tipo y, sin presupuesto o con otro, la
      cifra de la tabla. Sin banco, como declara su cabecera. Verificación a mano: un repo de
      prueba en el scratchpad con un cambio `- Tipo: interfaz` sin presupuesto, y otro
      `- Tipo: transversal` con 2 rondas y la ronda 1 anotada; `/kit-estado` dice «interfaz» y 3, y
      «ronda 1 de 2» con «transversal» y 4; `git status --porcelain` igual antes y después. La
      salida, anotada aquí.
- [ ] 2.5 `docs/PIEZAS.md`, secciones de `rodaja.sh` y `estado.sh`: leen el tipo y su cifra de la
      tabla, sugieren y no suponen, y el límite de la forma de la tabla. Verificación: las dos
      secciones nombran `- Tipo:`.

## 3. Cierre

- [ ] 3.1 `openspec validate el-presupuesto-del-revisor-por-tipo-de-cambio` en verde.
- [ ] 3.2 `/kit-verifica` del kit en verde —shellcheck, `claude plugin validate --strict .`,
      `scripts/autocomprueba.sh` y los bancos—, con su última línea anotada aquí.

## Workflow follow-up

- `/kit-revisa`, una ronda, como fija el `config.yaml` de este repo.
- `/kit-acepta`, una ronda: el cambio toca `scripts/`. Ceñida a la salida de los bancos y de los
  `grep` de arriba.
- Cerrar con `rodaja.sh --cierra`, archivar sincronizando las specs y commitear por la puerta.
- Sacar versión y empujar, solo si el owner lo pide.
