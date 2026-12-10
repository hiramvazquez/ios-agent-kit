# Tasks

## 1. La medida y el aviso

- [ ] 1.1 `scripts/verifica-salidas.sh`: los cuatro casos nuevos, cada uno con el fallo de
      ValetLavanderia o de AppStarter del que nace en su comentario (proposal, «Cómo se prueba en
      el kit»):
      - «el AGENTS.md que CLAUDE.md importa con @ se mide: con 201 líneas el informe avisa y la
        firma sale en verde; con 200, no avisa»;
      - «un AGENTS.md de menos de 200 líneas y más de 25 KB avisa por bytes»;
      - «un fichero importado que git no sigue no se mide»;
      - «la doc de ARQUITECTURA avisa por encima de 50 KB, y sin la variable no se mide».

      Verificación: contra el `verifica.sh` de hoy, los cuatro salen en rojo.
- [ ] 1.2 `scripts/lib-kit.sh`: la función que mide, con los topes y su fuente en el comentario, y
      lo que no mide declarado: `.claude/rules/`, `CLAUDE.local.md`, lo que git no sigue y un
      `AGENTS.md` que `CLAUDE.md` no importa (diseño D1, D2). `scripts/verifica.sh`: el bloque
      `⚠️` después de la lógica repetida, sin tocar `FALLOS` (D3). Verificación:
      `bash scripts/verifica-salidas.sh` en verde, con los casos de hoy sin tocar.
- [ ] 1.3 `scripts/estado.sh`: la línea bajo «Verificación», con la misma función. Su cabecera la
      nombra entre lo que junta. Verificación: en un repositorio temporal con el `CLAUDE.md`, el
      `AGENTS.md` y el `docs/ARQUITECTURA.md` de ValetLavanderia copiados, y `ARQUITECTURA` en su
      `kit.conf`:
      - `estado.sh` da 389 líneas sobre 200, 32,5 KB sobre 25 y 65,2 KB sobre 50;
      - `git status --porcelain` es el mismo antes y después;
      - `verifica.sh` da el mismo aviso y firma en verde.

      Las tres salidas, anotadas aquí.
- [ ] 1.4 `plantillas/kit.conf.ejemplo`: `ARQUITECTURA` comentado, con su comentario. `README.md` y
      `docs/PIEZAS.md` (`verifica.sh`, `estado.sh`): qué se mide, los topes con sus dos URLs y la
      recomendación del inventario (D5). Verificación: `grep -n ARQUITECTURA` da la plantilla,
      comentada, y las dos docs. `bash scripts/verifica-reglas.sh` sigue en verde con su caso de
      «la plantilla».

## 2. El auditor

- [ ] 2.1 `evals/_comun/auditoria.sh`: una variante nueva, sin cambiar lo que montan `con-fallos` y
      `sin-fallos`. Su `AGENTS.md` dice «No uses `!!`» y «No pongas lógica de negocio en el
      ViewModel», y su `kit.conf` tiene `reglas()`, con o sin la `regla` de `!!`. Y los casos
      `auditor-propone-la-regla-que-nadie-comprueba` y `auditor-no-repite-la-regla-que-ya-esta`,
      con sus graders. Verificación:
      - `bash -n` del fixture;
      - montadas las dos variantes de hoy en un directorio temporal, el árbol es el mismo que antes
        del cambio, comparado con `diff -r`.
- [ ] 2.2 `agents/auditor.md`: en «Las reglas, como lista», el campo «la comprueba», qué es
      comprobable por texto, la prueba con `reglas.py` y que una propuesta no es hallazgo. En
      «Salida», la forma de la línea (diseño D4). Verificación: una corrida de
      `--case 'auditor-*regla*'` con los dos en verde. Se lee a mano la traza, para ver que corrió
      `reglas.py`, y se anota aquí el coste. Si no pasa a la primera, se anota la corrida y decide el
      owner: no se reescriben los graders para que pasen.
- [ ] 2.3 `docs/PIEZAS.md`, en el auditor y en «`evals/`»: el campo nuevo, la prueba con `reglas.py`,
      los dos casos y su coste medido.

## 3. `/kit-init`

- [ ] 3.1 `commands/kit-init.md`: en el paso 2, proponer `ARQUITECTURA` si `AGENTS.md` o `CLAUDE.md`
      nombran la doc; y al proponer `reglas()`, citar la frase que comprueba cada una, sin editar
      `AGENTS.md` (diseño D5). Verificación: `grep -n ARQUITECTURA commands/kit-init.md`; `claude
      plugin validate --strict .` en verde.

## 4. Cierre

- [ ] 4.1 `claude plugin validate --strict .`, `bash scripts/autocomprueba.sh` y
      `bash scripts/verifica.sh` del kit, en verde, con su última línea anotada aquí.
- [ ] 4.2 `/kit-revisa`, con el presupuesto declarado antes de la primera ronda.
- [ ] 4.3 `/kit-acepta`, una ronda, ceñida a los casos de banco y a la salida de los comandos: el
      cambio toca `scripts/`.
- [ ] 4.4 `rodaja.sh --cierra`, justo antes de archivar.

## Workflow follow-up

- Archivar sincronizando las specs y commitear por la puerta.
- Sacar versión y empujar, solo si el owner lo pide.
