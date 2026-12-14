# Tasks

## 1. La medida y el aviso

- [x] 1.1 `scripts/verifica-salidas.sh`: los cuatro casos nuevos, cada uno con el fallo de
      ValetLavanderia o de AppStarter del que nace en su comentario (proposal, «Cómo se prueba en
      el kit»):
      - «el AGENTS.md que CLAUDE.md importa con @ se mide: con 201 líneas el informe avisa y la
        firma sale en verde; con 200, no avisa»;
      - «un AGENTS.md de menos de 200 líneas y más de 25 KB avisa por bytes»;
      - «un fichero importado que git no sigue no se mide»;
      - «la doc de ARQUITECTURA avisa por encima de 50 KB, y sin la variable no se mide».

      Verificación: contra el `verifica.sh` de hoy, los cuatro salen en rojo.

      Medido (2026-12-13): `❌ 4 de 135 caso(s) fallan`, los cuatro nuevos; los 131 de antes, en
      verde.
- [x] 1.2 `scripts/lib-kit.sh`: la función que mide, con los topes y su fuente en el comentario, y
      lo que no mide declarado: `.claude/rules/`, `CLAUDE.local.md`, lo que git no sigue y un
      `AGENTS.md` que `CLAUDE.md` no importa (diseño D1, D2). `scripts/verifica.sh`: el bloque
      `⚠️` después de la lógica repetida, sin tocar `FALLOS` (D3). Verificación:
      `bash scripts/verifica-salidas.sh` en verde, con los casos de hoy sin tocar.

      Medido (2026-12-13): `✅ verifica.sh cumple los 135 casos.` Y a mano, en un repositorio
      temporal: se siguen cuatro saltos y no cinco; no cuentan una `@ruta` entre comillas invertidas,
      dentro de vallas (también anidadas) ni en `hola@docs/…`; y `CLAUDE.md -> AGENTS.md` sale una vez.
      La guía dice que se saltan los bloques «fenced»: uno sangrado cuenta, como en Claude Code.
      Una ruta de `ARQUITECTURA` que no existe sale dicha en el mismo aviso: callarla sería no medirla
      sin decirlo.
- [x] 1.3 `scripts/estado.sh`: la línea bajo «Verificación», con la misma función. Su cabecera la
      nombra entre lo que junta. Verificación: en un repositorio temporal con el `CLAUDE.md`, el
      `AGENTS.md` y el `docs/ARQUITECTURA.md` de ValetLavanderia copiados, y `ARQUITECTURA` en su
      `kit.conf`:
      - `estado.sh` da 389 líneas sobre 200, 32,5 KB sobre 25 y 65,2 KB sobre 50;
      - `git status --porcelain` es el mismo antes y después;
      - `verifica.sh` da el mismo aviso y firma en verde.

      Las tres salidas, anotadas aquí.

      Medido (2026-12-13), en la copia:
      - `estado.sh`: `reglas escritas: AGENTS.md pasa de su tope: 389 líneas sobre 200 y 32,5 KB sobre
        25 · docs/ARQUITECTURA.md pasa de su tope: 65,2 KB sobre 50`, exit 0;
      - `git status --porcelain`: el mismo, y sin `.agent-kit/`;
      - `verifica.sh`: las dos líneas bajo `⚠️  reglas escritas (es del proyecto, no de este cambio; no
        bloquea):`, y `✅ verde · toolchain: Swift 6.4 · Xcode 27.0 · firmado contra el árbol
        verificado`, exit 0.

      AppStarter, solo leyendo: `AGENTS.md pasa de su tope: 284 líneas sobre 200`, y nada de
      `.build/checkouts`.
- [x] 1.4 `plantillas/kit.conf.ejemplo`: `ARQUITECTURA` comentado, con su comentario. `README.md` y
      `docs/PIEZAS.md` (`verifica.sh`, `estado.sh`): qué se mide, los topes con sus dos URLs y la
      recomendación del inventario (D5). Verificación: `grep -n ARQUITECTURA` da la plantilla,
      comentada, y las dos docs. `bash scripts/verifica-reglas.sh` sigue en verde con su caso de
      «la plantilla».

      Medido (2026-12-13): `plantillas/kit.conf.ejemplo:48:# ARQUITECTURA="docs/ARQUITECTURA.md"`,
      `README.md` y `docs/PIEZAS.md`; `✅ reglas.sh cumple los 44 casos.` También
      `commands/kit-estado.md`, que decía para qué se carga `kit.conf` y ya no estaba completo.

## 2. El auditor

- [x] 2.1 `evals/_comun/auditoria.sh`: una variante nueva, sin cambiar lo que montan `con-fallos` y
      `sin-fallos`. Su `AGENTS.md` dice «No uses `!!`» y «No pongas lógica de negocio en el
      ViewModel», y su `kit.conf` tiene `reglas()`, con o sin la `regla` de `!!`. Y los casos
      `auditor-propone-la-regla-que-nadie-comprueba` y `auditor-no-repite-la-regla-que-ya-esta`,
      con sus graders. Verificación:
      - `bash -n` del fixture;
      - montadas las dos variantes de hoy en un directorio temporal, el árbol es el mismo que antes
        del cambio, comparado con `diff -r`.

      Medido (2026-12-14): `bash -n` limpio; `diff -r` sin diferencias en `con-fallos` y `sin-fallos`,
      y cada commit con el mismo árbol de git que antes. En las dos variantes nuevas no hay ningún
      `!!`, `reglas.sh` sale con 0 y la regla de `!!`, con 0 casos.
- [x] 2.2 `agents/auditor.md`: en «Las reglas, como lista», el campo «la comprueba», qué es
      comprobable por texto, la prueba con `reglas.py` y que una propuesta no es hallazgo. En
      «Salida», la forma de la línea (diseño D4). Verificación: una corrida de
      `--case 'auditor-*regla*'` con los dos en verde. Se lee a mano la traza, para ver que corrió
      `reglas.py`, y se anota aquí el coste. Si no pasa a la primera, se anota la corrida y decide el
      owner: no se reescriben los graders para que pasen.

      Dos ajustes por lo que se archivó después de aprobar este cambio, sin tocar la spec:
      - D4 dice que una regla de los tests se propone como `paso`. Desde
        `las-reglas-alcanzan-los-tests-y-el-ci` existe `regla_tests`, y es lo que se propone.
      - Desde `el-revisor-responde-de-cada-regla-del-proyecto`, de las de `NORMAS` responde el revisor.
        Una de juicio que esté ahí sigue siendo «nadie», que es ningún comando, y lo dice:
        `nadie (juicio, en NORMAS)`.

      Primera corrida (2026-12-14), los dos en verde: `auditor-propone-la-regla-que-nadie-comprueba`
      1.00, 0,55 USD (/private/tmp/e-DVpcEW), y `auditor-no-repite-la-regla-que-ya-esta` 1.00, 0,71 USD
      (/private/tmp/e-9I3qQ6); 1,26 USD y 277 s. Leídas a mano, los dos auditores corrieron
      `reglas.py expresion` con `!!`, y los informes son correctos. Dos cosas que la nota no decía:
      - `prueba-la-regla` casó con la cabecera de `reglas.py`, que el agente imprimió, y no con su
        llamada, que iba con la ruta en una variable. Ahora busca `--expr='!!'`: en esa traza casa con
        dos llamadas, y ni la cabecera ni el prompt lo traen. Se aprieta, no se afloja.
      - Una propuesta con excepción salió con la sintaxis de la prueba, `--excepto=`, que en `kit.conf`
        no vale. El prompt dice ahora cómo va en cada sitio.

      Segunda corrida (2026-12-14), tras la ronda del revisor, con el prompt y el grader que se
      entregan: los dos 1.00, 0,56 USD cada uno, 1,13 USD y 255 s (/private/tmp/e-jBlQdL y
      /private/tmp/e-RriG9M). `prueba-la-regla` casa con la llamada. Leídas a mano: las propuestas con
      excepción salen con `excepto '…'`, y ninguna es de juicio. En total, 2,39 USD.
- [x] 2.3 `docs/PIEZAS.md`, en el auditor y en «`evals/`»: el campo nuevo, la prueba con `reglas.py`,
      los dos casos y su coste medido.

## 3. `/kit-init`

- [x] 3.1 `commands/kit-init.md`: en el paso 2, proponer `ARQUITECTURA` si `AGENTS.md` o `CLAUDE.md`
      nombran la doc; y al proponer `reglas()`, citar la frase que comprueba cada una, sin editar
      `AGENTS.md` (diseño D5). Verificación: `grep -n ARQUITECTURA commands/kit-init.md`; `claude
      plugin validate --strict .` en verde.

      Medido (2026-12-14): `commands/kit-init.md:86`; `✔ Validation passed`.

## 4. Cierre

- [x] 4.1 `claude plugin validate --strict .`, `bash scripts/autocomprueba.sh` y
      `bash scripts/verifica.sh` del kit, en verde, con su última línea anotada aquí.

      Medido (2026-12-14): `✔ Validation passed`; `✅ kit sano — se puede publicar.`; `✅ verde ·
      toolchain: Swift 6.4 · Xcode 27.0 · firmado contra el árbol verificado — no dice nada de otros
      toolchains.`
- [x] 4.2 `/kit-revisa`, con el presupuesto declarado antes de la primera ronda.
- [x] 4.3 `/kit-acepta`, una ronda, ceñida a los casos de banco y a la salida de los comandos: el
      cambio toca `scripts/`.
- [x] 4.4 `rodaja.sh --cierra`, justo antes de archivar.

## Workflow follow-up

- Archivar sincronizando las specs y commitear por la puerta.
- Sacar versión y empujar, solo si el owner lo pide.

- Presupuesto del revisor: 1 ronda
- Ronda 1 del revisor: AMBER · acuerdo e154d870

  Qué se hizo con cada hallazgo (2026-12-14). Con el presupuesto agotado, solo se cambia texto:
  1. `/kit-estado` decía «dentro del tope» sin haber medido nada. Ahora dice «ningún fichero medido
     pasa de su tope», que es lo que la spec pide y es verdad también con cero.
  2. Una doc importada y además en `ARQUITECTURA` sale dos veces, una por tope: límite declarado.
  3. Un `CLAUDE.md` que no es UTF-8 pierde sus imports con el awk de macOS: límite declarado. El
     arreglo es `LC_ALL=C` delante de ese `awk`, y cambia el código: lo decide el owner.
  4. El consejo del inventario dice ahora a cuáles toca, y una ruta que no es un fichero ya no sale
     como que no existe.
  5. `docs/PIEZAS.md` decía «solo mide lo que git sigue», y eso no vale para `ARQUITECTURA`.
- Ronda 1 del juez: ACEPTADO · comportamiento: no

  Tres observaciones suyas, que no cambian el veredicto y quedan para el owner:
  - la spec dice «bloque de código», y el código solo salta los que van entre vallas, como Claude Code;
  - el aviso de una ruta de `ARQUITECTURA` que no es un fichero no está en la spec;
  - `prueba-la-regla` busca `--expr='!!'` y no `reglas.py expresion`, por lo anotado en 2.2.
- Sin revisar al cerrar: 25 líneas · docs/PIEZAS.md, scripts/estado.sh, scripts/lib-kit.sh, scripts/verifica.sh
