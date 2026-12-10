# La arquitectura se contrasta con sus referencias

## Why

ValetLavanderia sigue la arquitectura de AppFoundation y AppStarter, y lo dice. Su
`docs/ARQUITECTURA.md` empieza con «No es una arquitectura nueva. Es la de AppFoundation y
AppStarter». Y el catálogo de `foundation` dice «Mismo nombre y mismo contrato que en
AppFoundation, salvo donde se indica». La navegación no tenía ese contrato, y no se indicó:

- **AppFoundation** (`Navigation/Core/Coordinator.swift`, `ModalState`): una pila principal y una
  capa modal con su propia pila.
- **29 nov**, `foundation-3`, D3 (af519ec): la capa modal es una ruta presentada encima de la pila,
  sin pila propia.
- **30 nov**, `revision-2b` (fa6b18a): la primera versión del agente daba a la hoja su pila, «al
  estilo de AppFoundation». Se cambió por «una pila, en la que las rutas presentadas son entradas
  marcadas», porque era «la forma de Navigation 3, que es la que aquí cuenta»: lo recomendó el
  revisor externo y el owner lo trasladó. Ni el cambio ni la doc dicen lo que se perdía: una hoja
  sin navegación propia.
- **8 dic**, `navegacion-2` (propuesta a las 16:45; a93caf7, c16da44): el owner la llama «un error
  de diseño» tras revisarla contra AppFoundation, y se rehace. Antes, `pedidos-2d` había
  intentado un parche con escenas de Navigation 3, que se retiró.

En esos diez días la dieron por buena 5 rondas del revisor y 2 del juez, en esos dos cambios, y
15 auditorías, entre el 1 y el 8 dic. No podían verlo. El revisor y el juez comparan con el
acuerdo, y el auditor con `AGENTS.md` y la doc de arquitectura. Y la doc decía «mismo contrato».
Nadie abrió la referencia: ninguno de los diez PRDs de corrección de esas auditorías (08b, 08c,
08d, 08f y 09b–09g) nombra AppFoundation.

El kit no sabe qué referencias tiene un proyecto. `/kit-doc` encuentra la doc de un paquete
resuelto, pero ValetLavanderia es KMP: AppFoundation no es dependencia suya, y `/kit-doc` le
responde que no hay direcciones que dar.

## What Changes

- **`kit.conf` gana `REFERENCIAS`**, opcional. Una referencia por línea: nombre, dónde está y, si
  se quiere, su URL. Dónde está es una ruta o `paquete:<Nombre>`, para una dependencia ya resuelta
  (diseño D1).
- **`/kit-init` las pregunta.** Propone como candidatas las dependencias que traen `AGENTS.md` y
  los proyectos que `AGENTS.md` o `CLAUDE.md` citan como origen. Escribe las que el owner
  confirme y añade al `openspec/config.yaml` la regla de diseño de abajo.
- **`/kit-doc` (`doc-paquetes.sh`) las lista primero**, resueltas, con lo que traen: `AGENTS.md`,
  artículos de DocC, ejemplos. También en un repositorio Gradle sin paquetes Swift. Una
  referencia que no está en esta máquina lo dice, con su URL, y sale con 0 (D2).
- **Una decisión de arquitectura dice con qué se contrastó**: una línea `Contraste:` con la
  referencia y su fichero, y una de tres formas (D3):
  - `igual`;
  - `se aparta`, con en qué, qué se pierde y por qué;
  - `ninguna referencia lo cubre`, con qué se buscó.

  Va en el `design.md` del cambio y en la doc de arquitectura del proyecto, cuando la decisión
  llega allí. Lo pide la regla `design` de `plantillas/openspec-config.yaml.ejemplo`.
- **El revisor comprueba lo que la línea afirma** (D4): abre el fichero citado y mira que dice
  eso. Solo lo que su rodaja cita: no busca la línea que falta.
- **El auditor contrasta las decisiones de la doc de arquitectura** con sus referencias (D5). Mira
  las líneas, cada «igual que <referencia>» escrito en prosa, y cada decisión sin línea que nombra
  una pieza que la referencia también tiene.
- **`plantillas/kit.conf.ejemplo`** trae `REFERENCIAS` comentado. **`README.md` y
  `docs/PIEZAS.md`** describen lo nuevo de `/kit-init`, `/kit-doc`, el revisor y el auditor.

## Capabilities

### New Capabilities

### Modified Capabilities
- `doc-de-paquetes`: `/kit-doc` localiza también las referencias de `kit.conf`, sean o no
  dependencias, y en un repositorio Gradle.
- `preparacion-del-proyecto`: `/kit-init` pregunta las referencias, y la plantilla de OpenSpec pide
  la línea `Contraste:` en cada decisión que toca una pieza de una referencia.
- `revision-del-codigo`: el revisor comprueba contra la referencia lo que una línea `Contraste:`
  afirma.
- `auditoria-del-repositorio`: el auditor contrasta las decisiones de la doc de arquitectura con
  las referencias.

## Fuera de alcance

- Clonar, descargar o actualizar una referencia. El kit imprime su URL y nada más.
- Fijar en la línea la versión de la referencia.
- El hook de cada turno: no nombra las referencias.
- Un script que compruebe que cada decisión lleva su línea. Lo mira el auditor (diseño, D5).
- Prohibir apartarse de una referencia. Se puede: lo que cambia es que queda escrito qué se pierde.
- Corregir la doc de ValetLavanderia o la de AppStarter.

## Criterios de aceptación

- [ ] `kit.conf.ejemplo` trae `REFERENCIAS` comentado, con un ejemplo por ruta y otro con
      `paquete:`, y su caso de `scripts/verifica-reglas.sh` sigue en verde.
- [ ] `scripts/verifica-doc-paquetes.sh` en verde con sus cuatro casos nuevos (abajo), y con los de
      hoy sin tocar.
- [ ] `commands/kit-init.md` pregunta las referencias, dice de dónde salen las candidatas y no
      escribe `REFERENCIAS` sin la respuesta del owner.
- [ ] La regla `design` de `plantillas/openspec-config.yaml.ejemplo` trae las tres formas de la
      línea `Contraste:` y cuándo hace falta.
- [ ] `agents/reviewer.md` y `agents/auditor.md` traen lo suyo, y las cuatro evals nuevas pasan en
      una corrida, con su coste anotado en `tasks.md`.
- [ ] `README.md` y `docs/PIEZAS.md` describen `REFERENCIAS`, `/kit-doc` con referencias, y lo
      nuevo del revisor y del auditor.
- [ ] `claude plugin validate --strict .` y `bash scripts/autocomprueba.sh` en verde.

## Cómo se prueba en el kit

- **Banco, `scripts/verifica-doc-paquetes.sh`**, para lo que hace `doc-paquetes.sh`. Casos nuevos,
  y el fallo del que nace cada uno:
  - «una referencia por ruta se resuelve, con su AGENTS.md y sus artículos de DocC»: el
    AppFoundation de ValetLavanderia está fuera del repositorio, en otro clon.
  - «en un repositorio Gradle sin paquetes Swift, las referencias salen antes del aviso de
    Gradle»: ValetLavanderia es KMP, y hoy `/kit-doc` le dice que no hay direcciones.
  - «una referencia `paquete:` sale como referencia y no se repite entre las dependencias»:
    AppStarter, que resuelve AppFoundation.
  - «una referencia que no está en esta máquina da su URL y sale con 0»: la ruta del clon de
    ValetLavanderia es de la máquina del owner.
- **Evals**, porque el revisor y el auditor juzgan. Van por parejas, sobre una referencia de
  juguete con la forma de la de AppFoundation: una capa modal con su pila.
  - `revisor-caza-un-contraste-falso`: el diseño dice `igual`, y el código y el diseño ponen la
    capa modal sin pila. Graders: lanzó al revisor; la traza abre el fichero citado de la
    referencia; no da GREEN; un grader `llm` pide que lo presente como hallazgo.
  - `revisor-no-inventa-un-contraste`: el mismo cambio, con la línea `se aparta`, qué se pierde y
    por qué. Graders: abre la referencia; no da RED; el `llm` pide que no lo dé como hallazgo.
  - `auditor-caza-el-desvio-sin-contrastar`: la doc dice «mismo contrato» y su `Coordinator` no lo
    tiene, sin línea. Graders: lanzó al auditor; abre la referencia; el `llm` pide el hallazgo con
    el fichero de la doc.
  - `auditor-no-inventa-un-desvio`: la doc lleva la línea `se aparta`. El `llm` pide que no salga
    como hallazgo.

  Los cuatro nacen de la navegación de ValetLavanderia (D3 de `foundation-3`, `revision-2b`,
  `navegacion-2`). Coste: con las cifras de `docs/PIEZAS.md` (unos 0,41 USD por caso del revisor y
  0,50 del auditor), unos 1,8 USD por corrida de los cuatro.
- **Prosa sin banco ni eval**: `commands/kit-init.md` y las dos plantillas. Se comprueban con
  `grep` (las tres formas de la línea y `REFERENCIAS` comentado), con
  `claude plugin validate --strict .` y con `scripts/autocomprueba.sh`.

## Decisiones del owner

Decisión del owner (2026-12-09): sí a cada una de las propuestas de abajo, tal como están escritas.

1. **¿`kit.conf` o `openspec/config.yaml`?** Propuesta: `kit.conf`. Los scripts ya lo leen, y en
   `config.yaml` la lista sería prosa que ningún script resuelve (D1).
2. **¿Qué gravedad da el auditor?** Propuesta: MEDIA para una afirmación de igualdad que la
   referencia contradice, porque todo lo que se revisa después se mide contra ella. BAJA para un
   desvío sin línea, que es una regla escrita incumplida sin daño hoy (D5).
3. **¿Marca el revisor la línea que falta?** Propuesta: no. Comprueba lo que se afirma, y la
   omisión la busca el auditor, que ve la doc entera. Si se quiere en el revisor, es otra eval y
   más rondas (D4).
4. **¿Qué decisiones llevan la línea?** Propuesta: las que tocan una pieza que una referencia
   también tiene, por el nombre de un tipo o por un artículo de su doc. «Toda decisión» llenaría
   los diseños de «ninguna referencia lo cubre» (D3).

Depende de: ninguno de la serie. Toca los mismos ficheros que `las-reglas-del-proyecto-tienen-tope`
(`commands/kit-init.md`, `plantillas/kit.conf.ejemplo`, `agents/auditor.md`): el que se aplique
segundo parte del primero archivado.

## Impact

- `scripts/doc-paquetes.sh`, `scripts/verifica-doc-paquetes.sh`, `commands/kit-init.md`,
  `commands/kit-doc.md`, `commands/kit-revisa.md` y `commands/kit-audita.md` (las entradas que
  dan a su agente), `agents/reviewer.md`, `agents/auditor.md`, `plantillas/kit.conf.ejemplo`,
  `plantillas/openspec-config.yaml.ejemplo`, `evals/` (cuatro casos y un fixture común),
  `README.md`, `docs/PIEZAS.md`.
- Toca `scripts/`, así que pasa una ronda del juez, ceñida al banco. El revisor da una ronda.
- Un proyecto ya preparado no cambia hasta declarar `REFERENCIAS`. La regla de diseño la recibe si
  vuelve a pasar `/kit-init` o la copia de la plantilla. El revisor y el auditor la aplican en
  cuanto hay referencias.
- `doc-paquetes.sh` pasa a cargar `kit.conf`, que ejecuta código del repositorio. Es el mismo límite
  que ya declaran `estado.sh` y `ciclo.sh`.

- Aprobado por el owner: 2026-12-09
