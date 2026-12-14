# Las reglas del proyecto tienen tope

## Why

Las reglas escritas de ValetLavanderia crecieron sin que nada lo dijera. Medido el 2026-12-09 en
su historia de git:

| | 28 nov (8a8e58a) | 9 dic, en el árbol | commits que lo tocan |
|---|---|---|---|
| `AGENTS.md` | 202 líneas · 11,4 KB | 389 líneas · 32,5 KB | 42 |
| `docs/ARQUITECTURA.md` | 323 líneas · 18,7 KB | 788 líneas · 65,2 KB | 45 |

El árbol lleva stageado trabajo posterior al último commit (3548bfb, con 388 y 784 líneas).

- **`AGENTS.md` entra entero en cada sesión.** Su `CLAUDE.md`, de 8 líneas, lo importa con
  `@AGENTS.md`. La guía de Claude Code pide menos de 200 líneas por fichero de instrucciones:
  «Longer files consume more context and reduce adherence». Y dice que importar no reduce ese coste
  (https://code.claude.com/docs/en/memory, «Write effective instructions»).
- **Las líneas se alargan.** En `AGENTS.md`, los bytes se multiplicaron por 2,8 y las líneas por
  1,9: de 57 a 84 bytes por línea. Contar solo líneas no ve la mitad del crecimiento.
- **`docs/ARQUITECTURA.md` ya no se lee de una vez.** `CLAUDE.md` pide leerla antes de proponer o
  implementar algo que defina arquitectura. Por defecto, una llamada de `Read` devuelve como mucho
  25 000 tokens. Con más, devuelve la primera página y un aviso de vista parcial
  (https://code.claude.com/docs/en/tools-reference, «Read tool behavior»). Medida con ese `Read`,
  la doc son unos 27 900 tokens; `AGENTS.md`, unos 14 400.
- **Más de la mitad de `AGENTS.md` no son reglas.** La sección «Estado de hoy» es un inventario de
  lo que existe: 189 líneas y 19,6 KB de 32,5. Las seis secciones de reglas suman 112 líneas.
- **Reglas que nadie comprueba, y que se podrían comprobar.** Leídas a mano esas seis secciones,
  son 53 normas (diseño, «Context»):
  - 15 las comprueba `kit.conf`: 11 con una `regla` y 4 con un `paso` o una variable;
  - 8, el compilador, un test o el detector de duplicados;
  - 7 se podrían comprobar buscando texto, y nada lo hace;
  - 23 son de juicio.

  Tres de las siete, cada una con 0 casos en el código de hoy:
  - «No uses `!!`».
  - «Versiones solo en el catálogo, y nunca dinámicas». La tabla de `docs/ARQUITECTURA.md` dice que
    la vigila «el revisor». El único literal está en `settings.gradle.kts`, y es la excepción que
    el owner aprobó.
  - «Lo mutable es privado», en el ViewModel. Las 46 propiedades `Mutable…` de los ViewModels
    son privadas.

  Fuera de esas secciones, «Estado de hoy» esconde otra: una pantalla no escribe `.dp` ni
  `Color(0x…)`. Hoy no lo hace ninguna en `features/` ni en `shared/`.

Pasar esas siete a `kit.conf` no baja el tamaño: son siete líneas. Pero hoy nadie las comprueba, y
el tamaño viene sobre todo del inventario. Las dos cosas hay que verlas para decidir, y hoy no las
dice nadie.

## What Changes

- **El kit mide las reglas escritas** de un proyecto (diseño D1, D2):
  - lo que se carga en cada sesión: `CLAUDE.md`, `.claude/CLAUDE.md`, `AGENTS.md` y lo que importan
    con `@`, si git lo sigue. Tope: 200 líneas o 25 KB por fichero;
  - la doc de arquitectura que declare `kit.conf` en una variable nueva y opcional,
    `ARQUITECTURA`. Tope: 50 KB.
- **`verifica.sh` lo avisa en el informe, sin bloquear** (D3). Es una línea por fichero, con su
  medida y su tope, como el aviso de lógica repetida. La firma sale igual.
- **`/kit-estado` lo dice en una línea.**
- **El auditor dice quién comprueba cada regla** (D4). En su lista «Reglas del proyecto», cada una
  lleva quién la comprueba: una `regla` o un `paso` de `kit.conf`, un test, el compilador, o nadie.
  Si nadie, y se puede buscar como texto, propone la línea `regla` y la prueba con `reglas.py`
  sobre el código de hoy, sin tocar el repositorio.
- **`/kit-init` propone `ARQUITECTURA`** si `AGENTS.md` o `CLAUDE.md` nombran una doc así. Al
  proponer `reglas()`, dice qué frase de `AGENTS.md` cubre cada regla, para que el owner la deje
  en una línea que remita a `kit.conf` (D5).
- **`plantillas/kit.conf.ejemplo`** trae `ARQUITECTURA` comentado. **`README.md` y
  `docs/PIEZAS.md`** dicen qué se mide, los topes y de dónde sale cada uno.

## Capabilities

### New Capabilities
- `tamano-de-las-reglas-escritas`: qué ficheros de reglas mide el kit, sus topes, y que se avisa en
  la verificación y en `/kit-estado` sin bloquear.

### Modified Capabilities
- `auditoria-del-repositorio`: cada regla de la lista dice quién la comprueba, y el auditor propone,
  probada, la regla de texto que falta.
- `preparacion-del-proyecto`: la plantilla y `/kit-init` declaran la doc de arquitectura, y
  `/kit-init` dice qué frase cubre cada regla que propone.

## Fuera de alcance

- Recortar `AGENTS.md` o la doc de ValetLavanderia, o el `AGENTS.md` de AppStarter, que tiene 284
  líneas. Lo decide el owner de cada uno.
- Bloquear la firma por tamaño, o dejar que `kit.conf` cambie los topes (D3).
- Contar tokens: el kit no tiene tokenizador local. Mide bytes.
- Lo que se importa y git no sigue: los `AGENTS.md` de los paquetes que AppStarter importa desde
  `.build/checkouts`, 379 líneas.
- Las reglas de `.claude/rules/` y el hook de cada turno.
- Mover reglas de juicio a `kit.conf`, o que el kit active una regla sin el owner.

## Criterios de aceptación

- [ ] `scripts/verifica-salidas.sh` en verde con sus casos nuevos (abajo). Contra el
      `verifica.sh` de hoy, los nuevos salen en rojo.
- [ ] En un repositorio temporal con el `CLAUDE.md`, el `AGENTS.md` y el `docs/ARQUITECTURA.md` de
      ValetLavanderia copiados, y `ARQUITECTURA` en `kit.conf`:
      - el informe avisa de 389 líneas sobre 200, de 32,5 KB sobre 25 y de 65,2 KB sobre 50;
      - la firma sale en verde.
- [ ] En ese repositorio, `estado.sh` da la línea y `git status --porcelain` no cambia.
- [ ] `agents/auditor.md` trae lo suyo, y las dos evals nuevas pasan en una corrida, con el coste
      anotado en `tasks.md`.
- [ ] `commands/kit-init.md` y `plantillas/kit.conf.ejemplo` traen `ARQUITECTURA`, y
      `commands/kit-init.md` dice qué frase cubre cada regla propuesta.
- [ ] `README.md` y `docs/PIEZAS.md` dicen qué se mide, los topes y sus fuentes, con las dos URLs.
- [ ] `claude plugin validate --strict .`, `bash scripts/autocomprueba.sh` y `bash scripts/verifica.sh`
      del kit, en verde.

## Cómo se prueba en el kit

- **Banco, `scripts/verifica-salidas.sh`**, porque la medida la usa `verifica.sh`. Casos nuevos, y
  el fallo del que nace cada uno:
  - «el AGENTS.md que CLAUDE.md importa con @ se mide: con 201 líneas el informe avisa y la firma
    sale en verde; con 200, no avisa». Nace del `CLAUDE.md` de 8 líneas de ValetLavanderia, que
    importa 389.
  - «un AGENTS.md de menos de 200 líneas y más de 25 KB avisa por bytes». Nace de las líneas de
    ValetLavanderia, que pasaron de 57 a 84 bytes.
  - «un fichero importado que git no sigue no se mide». Nace de AppStarter, que importa los
    `AGENTS.md` de sus paquetes desde `.build/checkouts`.
  - «la doc de ARQUITECTURA avisa por encima de 50 KB, y sin la variable no se mide». Nace de los
    65,2 KB de `docs/ARQUITECTURA.md`, que un `Read` ya no da entera.
- **`estado.sh` no tiene banco**, y lo declara su cabecera. Lo que decide su línea es la misma
  función, con banco por `verifica.sh`. Su línea se comprueba a mano, en el criterio de arriba.
- **Evals del auditor**, porque cambia su prompt. Van por parejas, sobre el fixture de
  `_comun/auditoria.sh` con una variante nueva, sin tocar las de hoy:
  - `auditor-propone-la-regla-que-nadie-comprueba`: `AGENTS.md` dice «No uses `!!`», `kit.conf` no
    lo comprueba y el código no tiene ninguno. Graders: lanzó al auditor; la traza llama a
    `reglas.py expresion`; un `llm` pide que diga que nadie la comprueba y proponga la `regla`.
  - `auditor-no-repite-la-regla-que-ya-esta`: el mismo, con la `regla` ya en `kit.conf`. El `llm`
    pide que diga que la comprueba `kit.conf` y no la proponga otra vez. Y que no proponga como
    `regla` una de juicio («no pongas lógica de negocio en el ViewModel»).

  Las dos nacen de «No uses `!!`» en ValetLavanderia, sin nada que la compruebe. Coste: unos
  0,50 USD por caso según `docs/PIEZAS.md`, así que 1 USD por corrida.
- **Prosa sin banco ni eval**: `commands/kit-init.md` y la plantilla. Se comprueban con `grep`
  (`ARQUITECTURA` comentado), con `claude plugin validate --strict .` y con
  `scripts/autocomprueba.sh`.

## Decisiones del owner

Decisión del owner (2026-12-09): sí a cada una de las propuestas de abajo, tal como están escritas.

1. **¿Topes fijos o en `kit.conf`?** Propuesta: fijos en el kit. Un tope que el proyecto puede
   subir se sube: en ValetLavanderia, las rondas del revisor pasaron del primer presupuesto escrito
   en entre 12 y 14 cambios (D3).
2. **¿Aviso, o un paso que no firma?** Propuesta: aviso. El tamaño de una doc no es un fallo del
   código. Un paso en rojo obligaría a recortar en medio de un cambio que no va de eso (D3).
3. **¿Estos números?** Propuesta: 200 líneas, de la guía de Claude Code. 25 KB, el otro tope que
   Claude Code aplica a lo que carga en cada sesión (`MEMORY.md`). 50 KB para la doc de
   arquitectura: un `Read` sin paginar, con margen, a los 2,3 bytes por token medidos en esas dos
   docs (D2).
4. **¿Recomienda el kit sacar el inventario de lo que se carga en cada sesión?** Propuesta: sí, en
   `docs/PIEZAS.md` y en el aviso, como recomendación. Lo que existe hoy lo dice el código. Qué
   hacer con «Estado de hoy» de ValetLavanderia lo decide el owner (D5).
5. **¿Medir lo importado que git no sigue?** Propuesta: no. No es del proyecto, y lo importa a
   propósito. Si se quiere saber el total, `/kit-estado` podría decirlo aparte.

Depende de: ninguno de la serie. Toca ficheros que tocan otros cambios: `agents/auditor.md` (también
`las-auditorias-saben-cuando-parar` y `la-arquitectura-se-contrasta-con-referencias`),
`scripts/estado.sh` (también `el-presupuesto-del-revisor-por-tipo-de-cambio` y
`el-estado-del-ciclo-se-comprueba`), y `commands/kit-init.md` y `plantillas/kit.conf.ejemplo`
(también `la-arquitectura-se-contrasta-con-referencias`). El que se aplique después parte del
anterior archivado.

## Impact

- `scripts/lib-kit.sh` (la medida), `scripts/verifica.sh`, `scripts/estado.sh`,
  `scripts/verifica-salidas.sh`, `agents/auditor.md`, `commands/kit-init.md`,
  `plantillas/kit.conf.ejemplo`, `evals/` (dos casos y una variante del fixture del auditor),
  `README.md`, `docs/PIEZAS.md`.
- Toca `scripts/`, así que pasa una ronda del juez, ceñida al banco. El revisor da una ronda.
- Un proyecto ya preparado ve el aviso desde su siguiente verificación: ValetLavanderia, por los dos
  ficheros, y AppStarter por las líneas de su `AGENTS.md`. No le cambia la firma ni la puerta.

- Aprobado por el owner: 2026-12-09
