# Design

## Context

- **Lo que pasó en ValetLavanderia**, leído el 2026-12-09 en su historia de git y sus cambios
  archivados (proposal, Why):
  - El 28 nov la doc ya tenía una tabla de contraste, «Qué cambia respecto a AppStarter». La
    navegación no entró nunca en ella.
  - La fila del `Coordinator` en el catálogo de `foundation` decía «una pila más una capa modal»,
    con las mismas palabras que el artículo `Navigation` de AppFoundation. Pero allí la capa
    modal tiene su pila (`ModalState.stack`), y aquí no la tuvo hasta el 8 dic.
  - La primera versión de `revision-2b` sí seguía a AppFoundation, y se cambió a sabiendas, por
    recomendación del revisor externo que el owner trasladó. El fallo no fue apartarse: fue no
    escribir qué se perdía. Y la doc siguió diciendo «mismo contrato».
- **Dónde estaban las referencias.** En la máquina del owner, AppFoundation está en
  `~/Developer/PROYECTOS/spm-pro/AppFoundation`, un clon de su monorepo, y AppStarter en
  `~/Developer/PROYECTOS/AppStarter`. Las dos, junto a `ValetLavanderia`. Ninguna es dependencia
  de ValetLavanderia, que es KMP. En AppStarter, AppFoundation sí es dependencia, resuelta en
  `Packages/Platform/.build/checkouts/`.
- **`doc-paquetes.sh` ya hace la mitad.** Encuentra los paquetes resueltos y enseña de cada uno su
  `AGENTS.md`, sus artículos de DocC y sus ejemplos. Pero en un repositorio Gradle sin paquetes
  Swift sale antes de mirar nada, y no sabe nada de lo que no es dependencia.
- **El revisor no lee `design.md`.** Lee `proposal.md`, y la rodaja no trae `openspec/`. El auditor
  ya lee la doc de arquitectura que nombran `AGENTS.md` y `CLAUDE.md`.
- `kit.conf` ya tiene variables que leen los scripts de solo lectura con `valor_kitconf`: `PRDS`,
  `FUENTES`.

## Goals / Non-Goals

**Goals:**
- Que el kit sepa qué referencias tiene un proyecto y dónde están.
- Que una decisión que se aparta de su referencia lo diga al tomarse, con lo que se pierde.
- Que lo que se afirma de una referencia se pueda comprobar abriendo un fichero, y que alguien lo
  compruebe.

**Non-Goals:**
- Decidir si un desvío está bien. Lo decide el owner; el kit pide que quede escrito.
- Que la referencia sea la verdad. Si la referencia cambia, el contraste se rehace.

## Decisions

### D1. Las referencias van en `kit.conf`, como `REFERENCIAS`

Una por línea, con dos campos y un tercero opcional: nombre, dónde está y URL.

```bash
REFERENCIAS="AppFoundation  ../spm-pro/AppFoundation  https://github.com/hiramvazquez/AppFoundation
AppStarter     ../AppStarter            https://github.com/hiramvazquez/AppStarter"
```

- **Dónde está** es una ruta, relativa a la raíz del repositorio, con `~` o absoluta. O es
  `paquete:<Nombre>`, para una dependencia que el proyecto ya resuelve: AppStarter pondría
  `AppFoundation paquete:AppFoundation`. Así no se escribe en el repositorio una ruta de
  `checkouts`, que `/kit-doc` dice que no se copie.
- **La URL** solo se imprime cuando la ruta no existe, para saber de dónde clonarla.
- La leen los scripts con `valor_kitconf`, como `PRDS`.

*Alternativas descartadas:*
- El `context` de `openspec/config.yaml`. Es prosa: ningún script la resuelve, y leer YAML desde
  bash pide otro parser.
- Un fichero aparte en `openspec/`. Sería otro sitio que recordar, y `kit.conf` es el único
  fichero que el kit pide al proyecto.
- Solo URLs, con el kit clonando. Sería red en un comando que hoy no la usa, una descarga sin
  revisar y una versión que nadie eligió.

### D2. `/kit-doc` lista las referencias primero, también en Gradle

`doc-paquetes.sh` carga `REFERENCIAS` y, antes que nada, imprime cada referencia:
- su nombre y su ruta resuelta;
- lo mismo que enseña de un paquete: `AGENTS.md`, `README.md`, `CHANGELOG.md`, artículos de DocC
  y `Examples/`;
- y los `.md` de su `docs/`, porque una app plantilla como AppStarter tiene ahí su doc.

El listado de un paquete pasa a ser una función, y la usan las dos partes. Una `paquete:` se busca
por nombre entre los `checkouts` ya encontrados, y se marca como vista para no repetirla abajo. El
bloque de referencias va antes de la salida temprana de Gradle, que es el caso de ValetLavanderia.

Una referencia que no está dice «no está en esta máquina», con la ruta que buscó y la URL. El script
sigue, y sale con 0.

*Alternativa descartada:* un script nuevo, `referencias.sh`. Sería la segunda pieza que localiza
doc, con su propio listado, y `/kit-doc` es ya donde se pregunta.

### D3. La línea `Contraste:`, en la decisión y no en una tabla aparte

Va debajo de la decisión, al principio de una línea, con una de tres formas:

```
Contraste: AppFoundation, `Sources/AppFoundation/Navigation/Core/Coordinator.swift` — igual.
Contraste: AppFoundation, `Sources/AppFoundation/Navigation/Core/Coordinator.swift` — se aparta:
  las presentadas son entradas marcadas de la única pila; la capa modal no tiene pila propia.
  Se pierde: navegar dentro de una hoja; lo que se apila desde ella la saca de su escena.
  Por qué: es la forma de Navigation 3.
Contraste: ninguna referencia lo cubre (buscado: `AGENTS.md` y el artículo `Navigation`).
```

La segunda es la que le faltó a `revision-2b` el 30 nov. Con ella escrita, la doc no habría podido
decir «mismo contrato».

- **Qué decisiones la llevan**: las que tocan una pieza que una referencia también tiene. Puede
  ser por el nombre de un tipo (`Coordinator`, `Router`, `Container`) o por un artículo de su doc
  sobre lo mismo: navegación, inyección, errores, estado de pantalla o módulos.
- **Dónde**: en el `design.md` del cambio, y en la doc de arquitectura del proyecto cuando la
  decisión pasa a ella. El formato de esa doc es del proyecto: el kit pide la línea, no una tabla.
- **Dónde vive la norma**: en la regla `design` de `plantillas/openspec-config.yaml.ejemplo`, que
  OpenSpec entrega al que escribe el diseño. El revisor y el auditor buscan `^Contraste:` y
  remiten a esa regla para las tres formas.

*Alternativas descartadas:*
- Una tabla de contraste al final del diseño. ValetLavanderia ya la tenía en su doc, y la
  navegación no entró: lo que va lejos de la decisión se olvida.
- La línea en toda decisión. Llenaría los diseños de «ninguna referencia lo cubre» en decisiones
  sobre un paso de `kit.conf`.

### D4. El revisor comprueba lo afirmado, no lo omitido

Un punto nuevo en «Lo que se mira siempre». Con `grep -n '^Contraste:'` sobre el `design.md` del
cambio y sobre la doc de arquitectura, si la rodaja la toca, el revisor abre el fichero que cita
cada línea, en la ruta que da `/kit-doc`, y comprueba que dice eso. Una línea falsa es hallazgo,
AMBER como mínimo: es contra lo que se medirá todo lo que venga después.

`commands/kit-revisa.md` da al revisor una lista cerrada de entradas. Gana una: las líneas
`Contraste:` del diseño y la salida de `doc-paquetes.sh`. Sin eso, el revisor no las mira. Pasó con
la skill del lenguaje, en `el-revisor-y-el-auditor-leen-la-skill-del-lenguaje`. Lo mismo para el
auditor en `commands/kit-audita.md`, que le dice dónde están las reglas: añade las referencias.

Que falte la línea no es hallazgo suyo. Su método es buscar el caso que hace falsa una afirmación;
la omisión necesita la doc entera, y eso lo hace el auditor. Así el coste queda acotado a un fichero
por línea.

*Alternativa descartada:* que el revisor busque también las decisiones sin línea. Abriría la
referencia en cada ronda, y cada ronda de más en ValetLavanderia ya pedía subir el presupuesto.

### D5. El auditor contrasta la doc de arquitectura entera

En «Entrada», paso 1, el auditor añade las referencias, con las rutas de `doc-paquetes.sh`. En «Lo
que una rodaja no ve» entra una sexta clase, «Decisiones contra su referencia». Mira tres cosas:
- cada línea `Contraste:`, como el revisor;
- cada afirmación en prosa de igualdad, como «mismo contrato que en AppFoundation»;
- cada decisión sin línea que nombra un tipo que la referencia declara. Lo encuentra buscando la
  declaración en sus fuentes, y la compara él.

Gravedad, según su propia escala:
- Una igualdad que la referencia contradice es MEDIA: real y acotada, y engaña a todo el que revisa
  después.
- Un desvío sin línea es BAJA: una regla escrita incumplida sin daño hoy.
- Una referencia que no está va a «Lo que no pude mirar».

Abre solo los ficheros que necesita cada decisión. En ValetLavanderia son unas diez piezas del
catálogo y ocho decisiones cerradas: del orden de una docena de ficheros de AppFoundation.

### D6. `/kit-init` pregunta, con candidatas

En el paso 2, al escribir `kit.conf`, un apartado «Las referencias». Las candidatas salen de dos
sitios:
- `doc-paquetes.sh`: los paquetes que traen `AGENTS.md`;
- la cabecera de `AGENTS.md` y `CLAUDE.md`: lo que dicen que es su origen, como «Sale de
  `AGENTS.md` de AppStarter y de la documentación de AppFoundation».

Pregunta cuáles son referencias y dónde están, y propone `../<Nombre>` si existe. Con lo confirmado,
escribe `REFERENCIAS` y corre `doc-paquetes.sh` para ver que resuelven. En el paso 4, la regla
`design` va con el resto de la plantilla.

### D7. Las evals, sobre una referencia de juguete fuera de lo que ve git

Un fixture común nuevo, `evals/_comun/contraste.sh`, monta una app Kotlin pequeña y una referencia
`referencias/Base/`. La referencia trae un `AGENTS.md` y un `Navigation/Coordinator.swift` cuya
capa modal tiene pila propia. `.gitignore` la deja fuera, como el clon vecino de ValetLavanderia, y
`kit.conf` dice `REFERENCIAS="Base referencias/Base"`.

El fixture tiene dos variantes por agente. Para el revisor, un cambio abierto; para el auditor, una
doc de arquitectura y un cambio archivado. La variante `falso` dice `igual` o «mismo contrato»; la
`escrito`, `se aparta` con lo que se pierde. Los de hoy (`_comun/base.sh`, `_comun/auditoria.sh`) no
cambian, y sus casos no hay que volver a correrlos.

## Risks / Trade-offs

- **[Una ruta de referencia es de una máquina]** → La URL va en `kit.conf`. `/kit-doc` dice que no
  está, y el revisor y el auditor lo declaran como no mirado.
- **[La referencia cambia después del contraste]** → El auditor compara con la de hoy. Una
  diferencia porque la referencia se movió también vale la pena decirla. Fijar versiones queda
  fuera.
- **[Un agente escribe `igual` sin mirar]** → Es justo lo que comprueba el revisor.
- **[Mismo nombre, otra semántica]**: un `Container` de Kotlin no tiene por qué ser el de Swift. →
  El auditor compara y puede concluir que es igual en lo que importa. Un desvío sin línea es BAJA:
  no domina el informe.
- **[No habría evitado la decisión del 30 nov]** → No pretende evitarla. Apartarse fue a sabiendas:
  lo recomendó el revisor externo y el owner lo trasladó. Lo que se habría evitado es que la doc dijera «mismo contrato» durante diez días, y
  las 15 auditorías habrían tenido una línea que comprobar.
- **[Más coste por auditoría]** → Acotado a los ficheros de cada decisión, y declarado en
  `docs/PIEZAS.md`.

## Migration Plan

Nada que migrar. Un proyecto entra al declarar `REFERENCIAS`. Hasta entonces, `/kit-doc`, el
revisor y el auditor hacen lo de hoy.
