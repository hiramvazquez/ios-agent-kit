# Tasks

## 1. La tabla y quién escribe el tipo

- [x] 1.1 `docs/FLUJO.md`, «Cuántas rondas merece esto»: la tabla de cuatro filas —tipo, criterio,
      rondas— con transversal 4, interfaz 3, dominio 2 y prosa «2, y prepárate para parar»
      (diseño D3). Debajo: si encajan dos, el de más rondas; el tamaño no cuenta; son rondas del
      revisor y el tope del juez vive en `agents/aceptacion.md`; el límite (un proyecto, medido el
      2026-12-09). La primera celda de cada fila, en negrita con el nombre del tipo, y la cifra al
      principio de la segunda (diseño D4). Verificación: `grep -nE '^\| \*\*(transversal|interfaz|dominio|prosa)\*\*' docs/FLUJO.md`
      da cuatro líneas, y `grep -n 'código con tests' docs/FLUJO.md` ya no da la tabla vieja.
- [x] 1.2 `docs/FLUJO.md`, paso 1: el `proposal.md` lleva `- Tipo:` y el owner lo aprueba con el
      resto, con un enlace a la tabla. Verificación: `grep -n -- '- Tipo:' docs/FLUJO.md` da el
      paso 1 y la tabla.
- [x] 1.3 `commands/kit-revisa.md`: la línea de presupuesto lleva la cifra del tipo; si el
      `proposal.md` no lo trae, se decide con el criterio de la tabla, se escribe y se le dice al
      owner antes de la primera ronda (diseño D2). Verificación: el comando nombra `- Tipo:` y
      remite a la tabla, sin copiar las cifras (`grep -nE '[234] rondas' commands/kit-revisa.md`
      solo da el ejemplo de la línea).
- [x] 1.4 `commands/kit-ciclo.md`, acción `propone`: el `proposal.md` lleva `- Tipo:` junto a
      `- PRD:`. Verificación: `grep -n -- '- Tipo:' commands/kit-ciclo.md`.
- [x] 1.5 `plantillas/openspec-config.yaml.ejemplo`, `rules.proposal`: una regla que pide la línea
      y remite a la tabla del kit (diseño D7). Verificación: el fichero sigue siendo YAML válido
      (`python3 -c 'import yaml,sys; yaml.safe_load(open(sys.argv[1]))' plantillas/openspec-config.yaml.ejemplo`)
      y no copia las cifras.
      Medido el 2026-12-15: el `python3` del sistema no trae `yaml` (`ModuleNotFoundError`), así
      que el comando no se pudo correr. YAML válido con `ruby -ryaml` (9 reglas de `proposal`), y
      `openspec instructions proposal` sobre una copia con esta plantilla lee la regla nueva. Sin
      cifras: `grep -nE '[234] rondas|transversal|interfaz'` no da nada.

## 2. Los scripts leen el tipo

- [x] 2.1 `scripts/lib-kit.sh`: `RE_TIPO` junto a las demás expresiones; una función que, dado un
      tipo, lee su cifra de `$DIR/../docs/FLUJO.md` (diseño D4); `rondas_cambio` deja `TIPO` y
      `PRESUPUESTO_TIPO`. La cabecera dice que la norma vive en `FLUJO.md` y el límite de leerla
      por su forma. Verificación: `shellcheck --severity=warning scripts/lib-kit.sh` limpio.
- [x] 2.2 `scripts/rodaja.sh --revisada`: sin presupuesto y con tipo, la cifra y la línea que hay
      que escribir; con un tipo fuera de la tabla, lo dice; en la ronda 1, si el presupuesto no es
      el del tipo, lo dice (diseño D5 y D6). Verificación: los casos de la 2.3.
- [x] 2.3 `scripts/verifica-rodaja.sh`, en «las rondas del revisor las anota el kit»: `ronda_repo`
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
      Medido el 2026-12-15: 55 de 55 con bash 5.3.20 y con 3.2.57, los cuatro nombres en la
      salida. Contra los scripts de `HEAD` caen los tres primeros; con la cifra de la tabla movida
      a la tercera columna caen los dos que la leen; con el aviso en todas las rondas cae el cuarto.
- [x] 2.4 `scripts/estado.sh`: la línea del revisor dice el tipo y, sin presupuesto o con otro, la
      cifra de la tabla. Sin banco, como declara su cabecera. Verificación a mano: un repo de
      prueba en el scratchpad con un cambio `- Tipo: interfaz` sin presupuesto, y otro
      `- Tipo: transversal` con 2 rondas y la ronda 1 anotada; `/kit-estado` dice «interfaz» y 3, y
      «ronda 1 de 2» con «transversal» y 4; `git status --porcelain` igual antes y después. La
      salida, anotada aquí.
      Medido el 2026-12-15, igual con bash 5.3.20 y con 3.2.57, en un repo del scratchpad con un
      tercer cambio sin tipo como control:
      `revisor: sin rondas · tipo interfaz, la tabla da 3`;
      `revisor: ronda 1 de 2 · última AMBER · tipo transversal, la tabla da 4`;
      `revisor: ronda 1 de 2 · última AMBER` (sin tipo, la de antes). `git status --porcelain`,
      vacío antes y después. Con el presupuesto en 4 sale `· tipo transversal` sin cifra, y con
      `- Tipo: interfáz`, `· tipo interfáz, que no está en la tabla`.
      Nota: desde que se propuso, `estado.sh` tiene banco, `verifica-estado.sh`; su cabecera dice
      que cubre lo del owner y la línea del juez, no el resto. La línea del revisor sigue sin
      banco, y por eso se comprueba a mano, como se acordó.
- [x] 2.5 `docs/PIEZAS.md`, secciones de `rodaja.sh` y `estado.sh`: leen el tipo y su cifra de la
      tabla, sugieren y no suponen, y el límite de la forma de la tabla. Verificación: las dos
      secciones nombran `- Tipo:`.

## 3. Cierre

- [x] 3.1 `openspec validate el-presupuesto-del-revisor-por-tipo-de-cambio` en verde.
      Medido el 2026-12-15: «is valid», con salida 0 y un aviso: el requisito MODIFIED «El kit dice
      lo que cuesta juzgar, y presupuesta las rondas» pasa de 500 caracteres. Con `--strict` el
      aviso cuenta como error. El texto es el del acuerdo aprobado y no se ha tocado; ninguna pieza
      del kit valida en estricto, y la spec principal de hoy valida sin ese aviso.
      Corrección al archivar (2026-12-15): eso último es falso. Los avisos salen debajo de la línea
      `✓` de su spec y solo miré esa línea: en `HEAD`, `coste-del-juicio` ya daba el aviso en sus
      siete requisitos, este incluido. Tras sincronizar, `openspec validate --specs` sale igual que
      en `HEAD`, línea por línea: este cambio no añade ningún aviso.
- [x] 3.2 `/kit-verifica` del kit en verde —shellcheck, `claude plugin validate --strict .`,
      `scripts/autocomprueba.sh` y los bancos—, con su última línea anotada aquí.
      Medido el 2026-12-15: «✅ verde · toolchain: Swift 6.4 · Xcode 27.0 · firmado contra el árbol
      verificado — no dice nada de otros toolchains.»; `--comprueba`, firma válida; `claude plugin
      validate --strict .`, «✔ Validation passed»; `autocomprueba.sh`, «✅ kit sano — se puede
      publicar.». La primera pasada dio rojo en «variables pegadas» (`«$TIPO»` en `rodaja.sh`), ya
      corregido. Con bash 3.2, `verifica-rodaja.sh` 55/55 y `verifica-estado.sh` 9/9.

## Workflow follow-up

- `/kit-revisa`, una ronda, como fija el `config.yaml` de este repo.
- `/kit-acepta`, una ronda: el cambio toca `scripts/`. Ceñida a la salida de los bancos y de los
  `grep` de arriba.
- Cerrar con `rodaja.sh --cierra`, archivar sincronizando las specs y commitear por la puerta.
- Sacar versión y empujar, solo si el owner lo pide.
- Presupuesto del revisor: 1 ronda
- Ronda 1 del revisor: GREEN · acuerdo 89e964f1
- Tras la ronda 1 (2026-12-15): los hallazgos 1–3, en prosa y en un comentario (`commands/kit-revisa.md`, `docs/PIEZAS.md`, cabecera de `scripts/estado.sh`); ninguna línea de código cambia. Sin tocar: el 4, que no puede pasar con el kit instalado; el 5, que es de otro acuerdo; y el 6, porque `config.yaml` fija aquí una ronda.
- Ronda 1 del juez: ACEPTADO · comportamiento: no
- Tras el juez (2026-12-15): de sus tres notas, la 1 —el límite de «la tabla cambia de forma» decía «calla» y además dice, en falso, que el tipo no está en la tabla— se precisa en `lib-kit.sh` y `PIEZAS.md`, sin tocar la spec, cuyo «la sugerencia calla» sigue siendo cierto; la 2, la fecha de la medida en el comentario del banco. La 3, `commands/kit-estado.md`, queda fuera: no está en «Impact».
- Sin revisar al cerrar: 23 líneas · commands/kit-revisa.md, docs/PIEZAS.md, scripts/estado.sh, scripts/lib-kit.sh, scripts/verifica-rodaja.sh
