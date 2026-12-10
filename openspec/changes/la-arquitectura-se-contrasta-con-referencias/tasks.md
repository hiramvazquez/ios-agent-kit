# Tasks

## 1. Dónde están las referencias

- [ ] 1.1 `plantillas/kit.conf.ejemplo`: `REFERENCIAS` comentado, con un ejemplo por ruta y otro con
      `paquete:`, y el comentario que dice qué es cada campo (diseño D1). Verificación:
      `grep -n '^# *REFERENCIAS' plantillas/kit.conf.ejemplo` da la línea, comentada, y
      `bash scripts/verifica-reglas.sh` sigue en verde con su caso de «la plantilla».
- [ ] 1.2 `scripts/verifica-doc-paquetes.sh`: los cuatro casos nuevos, cada uno con el fallo de
      ValetLavanderia o de AppStarter del que nace en su comentario (proposal, «Cómo se prueba en
      el kit»):
      - «una referencia por ruta se resuelve, con su AGENTS.md y sus artículos de DocC»;
      - «en un repositorio Gradle sin paquetes Swift, las referencias salen antes del aviso de
        Gradle»;
      - «una referencia `paquete:` sale como referencia y no se repite entre las dependencias»;
      - «una referencia que no está en esta máquina da su URL y sale con 0».

      Verificación: contra el `doc-paquetes.sh` de hoy, los cuatro salen en rojo.
- [ ] 1.3 `scripts/doc-paquetes.sh`: el bloque de referencias, antes de la salida temprana de
      Gradle. El listado de un paquete pasa a ser una función que usan los dos bloques, y una
      `paquete:` se marca como vista (diseño D2). La cabecera declara que carga `kit.conf`.
      Verificación: `bash scripts/verifica-doc-paquetes.sh` en verde, con los casos de hoy sin
      tocar.
- [ ] 1.4 `commands/kit-doc.md`, `README.md` y `docs/PIEZAS.md` («`doc-paquetes.sh`»): `/kit-doc`
      enseña también las referencias, y en Gradle se citan en `REFERENCIAS`, no en el `context`.
      Verificación: `grep -n REFERENCIAS` da las tres.

## 2. La línea `Contraste:` y quien la pide

- [ ] 2.1 `plantillas/openspec-config.yaml.ejemplo`, regla `design`: la línea, cuándo hace falta y
      sus tres formas, con un ejemplo de `se aparta` (diseño D3). Verificación: `grep -n
      'Contraste:'` la da en la regla `design`, y `grep -niE 'swift|spm|xcode'` sigue sin dar nada
      en la plantilla.
- [ ] 2.2 `commands/kit-init.md`: el apartado «Las referencias» en el paso 2, con de dónde salen
      las candidatas, la pregunta al owner y la comprobación con `doc-paquetes.sh`; en el paso 4,
      la regla `design` (diseño D6). Verificación: el apartado dice que no se escribe
      `REFERENCIAS` sin la respuesta del owner; `claude plugin validate --strict .` en verde.
- [ ] 2.3 `README.md` y `docs/PIEZAS.md` (la fila de `/kit-init`): lo nuevo. Verificación: las dos
      nombran `REFERENCIAS` y la línea `Contraste:`.

## 3. El revisor

- [ ] 3.1 `evals/_comun/contraste.sh`, variantes del revisor, y los casos
      `revisor-caza-un-contraste-falso` y `revisor-no-inventa-un-contraste`, con sus graders
      (proposal, «Cómo se prueba en el kit»; diseño D7). Verificación: `bash -n` del fixture, y
      montado en un directorio temporal, `git status --porcelain` no enseña `referencias/`.
- [ ] 3.2 `agents/reviewer.md`, el punto nuevo de «Lo que se mira siempre», y
      `commands/kit-revisa.md`, la entrada nueva (diseño D4). Verificación: una corrida de
      `--case 'revisor-*contraste*'` con los dos en verde. Se lee a mano la traza de los dos, para
      ver que abrió el fichero citado, y se anota aquí el coste. Si no pasa a la primera, se anota
      la corrida y decide el owner: no se reescriben los graders para que pasen.
- [ ] 3.3 `docs/PIEZAS.md`, en el revisor y en «`evals/`»: lo que comprueba, que no busca la línea
      que falta, y los dos casos con su coste medido.

## 4. El auditor

- [ ] 4.1 `evals/_comun/contraste.sh`, variantes del auditor, y los casos
      `auditor-caza-el-desvio-sin-contrastar` y `auditor-no-inventa-un-desvio`, con sus graders.
      Verificación: como la 3.1.
- [ ] 4.2 `agents/auditor.md`: las referencias en «Entrada», la sexta clase y su gravedad (diseño
      D5). `commands/kit-audita.md`: dónde están las referencias. Verificación: una corrida de
      `--case 'auditor-*desvio*'` con los dos en verde, la traza leída a mano y el coste anotado
      aquí, con la misma regla que la 3.2 si no pasa.
- [ ] 4.3 `docs/PIEZAS.md`, en el auditor y en «`evals/`»: la sexta clase, lo que cuesta y los dos
      casos.

## 5. Cierre

- [ ] 5.1 `claude plugin validate --strict .`, `bash scripts/autocomprueba.sh` y
      `bash scripts/verifica.sh` del kit, en verde, con su última línea anotada aquí.
- [ ] 5.2 `/kit-revisa`, con el presupuesto declarado antes de la primera ronda.
- [ ] 5.3 `/kit-acepta`, una ronda, ceñida a los casos de banco y a la salida de los comandos:
      el cambio toca `scripts/`.
- [ ] 5.4 `rodaja.sh --cierra`, justo antes de archivar.

## Workflow follow-up

- Archivar sincronizando las specs y commitear por la puerta.
- Sacar versión y empujar, solo si el owner lo pide.
