# Design

## Context

- **Cómo se midió.** En `ValetLavanderia/openspec/changes/` y `archive/`, el 2026-12-09, solo
  lectura. Rondas de un cambio: la N mayor de sus líneas `- Ronda N del revisor: GREEN|AMBER|RED`,
  el formato que escribe `rodaja.sh --revisada`. Las anotaciones con otra forma («Ronda 4 del
  revisor, fuera del presupuesto: …», «Ronda extra…») no se cuentan, igual que no las cuenta el
  kit. Primer presupuesto: la primera línea `- Presupuesto del revisor:`. Entran los 51 archivados
  y pedidos-2b, 2c, 2d y 2e; navegacion-1 y pedidos-3 a 5 no tienen ninguna ronda.
- **Cómo se clasificó.** Con el criterio de la tabla nueva, leyendo el título y el «Why» de cada
  propuesta y los ficheros de sus commits por zona: `platform/domain`, `platform/data` y `supabase`
  como dominio; vistas, `platform/designsystem` e `iosApp` como interfaz; `platform/foundation`,
  `shared` (la cáscara y la raíz de composición), `build-logic` y los ficheros de Gradle como
  transversal. Lo clasificó quien escribe esta propuesta, no el owner:
  - **dominio (22)**: calculo-del-pedido, datos-2, catalogo-1, negocio-1, poco-peso-1, poco-peso-2,
    revision-1, revision-3, auditoria-1, ofertas-1, auditoria-3, cuarta-1, quinta-1, tercera-1,
    tercera-2, septima-1, sexta-1, octava-1, decima-1, novena-1, undecima-1, pedidos-1.
  - **interfaz (16)**: design-system-1, design-system-2, catalogo-2, catalogo-3, negocio-2,
    negocio-3, ofertas-2, ofertas-3, clientes-1, clientes-2, clientes-3, ds-1, ds-2, ds-4,
    pedidos-2, pedidos-2c.
  - **transversal (16)**: foundation-1, foundation-2, foundation-3, modulos-y-reglas-de-dependencia,
    datos-1, datos-3, revision-2, revision-2b, auditoria-2, pruebas-1, ds-3, ds-5, navegacion-2,
    pedidos-2b, pedidos-2d, pedidos-2e.
  - **prosa (1)**: duodecima-1.
- **Las dudosas**, por si el owner las quiere en otra fila: datos-1 (la prueba de sincronización
  montó la pila de datos y su arranque en la app: transversal o dominio); auditoria-2 (toca el
  rastro de errores de cinco features: transversal o dominio); pedidos-2b, 2d y 2e (correcciones de
  una pantalla que tocaron `Coordinator` o la estrategia de hojas de `foundation`: transversal o
  interfaz). Con pedidos-2b, 2d y 2e en interfaz, interfaz queda en 16 de 19 dentro de 3 y
  transversal en 11 de 13 dentro de 4: las cifras aguantan.
- **Las rondas, por tipo:**

  | tipo | 1 | 2 | 3 | 4 | 5 | 6 |
  |---|---|---|---|---|---|---|
  | dominio | 9 | 12 | 1 | | | |
  | interfaz | 4 | 6 | 4 | | 2 | |
  | transversal | 1 | 5 | 5 | 2 | 1 | 2 |
  | prosa | 1 | | | | | |

- **Los 6 que superarían la cifra de su tipo**, y por qué, según su `tasks.md`:
  - tercera-1 (dominio, 3): la 3, tras un DEVUELTO del juez, con el presupuesto subido a 3;
  - clientes-2 (interfaz, 5): las rondas 4 y 5 son de un alcance renegociado en la prueba 6.1 del
    owner;
  - clientes-3 (interfaz, 5): la 4, elegida por el owner tras un AMBER cuyo arreglo cambiaba el
    código; la 5, solo para la tarea 5.3;
  - ds-3 (transversal, 5): de la 3 a la 5, autorizadas por el owner tras el juez;
  - ds-5 (transversal, 6): de la 3 a la 6, autorizadas por el owner; la 3, tras un DEVUELTO del
    juez con «comportamiento: sí»;
  - pedidos-2b (transversal, 6): cuatro trozos revisados por separado, con un presupuesto de 6.

  Ninguno lo evita un presupuesto: son el punto de parada que el kit reserva al owner.
- `rondas_cambio` (`lib-kit.sh`) ya lee las líneas del acuerdo para `rodaja.sh` y `estado.sh`. La
  regex de cada línea vive allí, una vez. `estado.sh` lee ya un fichero del kit por su ruta
  relativa a `scripts/` (`plugin.json`).
- `estado.sh` no tiene banco, por decisión declarada en su cabecera. Lo que decide cada línea vive
  en piezas con banco.

## Goals / Non-Goals

**Goals:**
- Que el presupuesto del revisor dependa de lo que toca el cambio, y que el owner lo vea al
  aprobar.
- Que la cifra viva en un solo sitio y que los scripts no la copien.

**Non-Goals:**
- Que el kit deduzca el tipo de los ficheros.
- Medir el juez por tipo: el owner dio cifras del revisor, y el tope del juez es otro eje.

## Decisions

### D1. Una línea en el `proposal.md`, no un campo de `.openspec.yaml`

`- Tipo: interfaz`, en una línea propia, con la misma forma que `- PRD:` y `- Aprobado por el
owner:`. El owner la lee al aprobar, entra en la huella del acuerdo, y cambiarla después de la
ronda 1 pone el juez como indicado, que es lo que debe pasar si el alcance cambió de tipo.

- **Alternativa descartada:** un campo en `.openspec.yaml`. Lo escribe el CLI, el owner no lo lee
  al aprobar y no entra en la huella.
- **Alternativa descartada:** declararlo solo en la línea de presupuesto (`- Presupuesto del
  revisor: 3 rondas · interfaz`). La escribe quien orquesta después de aprobar, que es el fallo
  medido.

### D2. Lo elige quien propone; lo aprueba el owner

El agente lo propone con el criterio de la tabla, igual que propone el alcance. El owner lo
corrige o lo aprueba con el resto. Si falta al llegar a la primera ronda —un cambio anterior a esta
versión, o un `openspec-propose` sin la regla en su `config.yaml`—, `/kit-revisa` pide decidirlo,
escribirlo y decírselo al owner, y no bloquea.

### D3. La tabla nueva sustituye a la de hoy

Dos tablas de presupuesto serían dos normas para lo mismo. La de hoy se absorbe así:
- «código con tests» es casi siempre dominio (2);
- «código cuyo efecto se ve leyendo» es casi siempre interfaz (3);
- «prosa» se queda como fila, con su cifra y su aviso;
- «manda la prosa» pasa a la regla general: si encajan dos, el de más rondas.

La frase «y de juez, si decides invocarlo» sale: las cifras son del revisor, y el juez ya tiene su
tope en `agents/aceptacion.md`.

### D4. Los scripts leen la cifra de `docs/FLUJO.md`, no la copian

`lib-kit.sh` gana una función que, dado un tipo, busca su fila en la tabla de
`$DIR/../docs/FLUJO.md` y devuelve la cifra. Las filas se reconocen por su forma: la primera celda
en negrita con el nombre del tipo, y la cifra al principio de la segunda celda. `rondas_cambio`
deja además `TIPO` (de `proposal.md`) y `PRESUPUESTO_TIPO` (la cifra, o vacío).

- **Alternativa descartada:** copiar las cifras en `lib-kit.sh`, como hace `juez_indicado` con su
  «más de cinco». Serían dos sitios para una norma, y nada avisaría si divergen.
- **Riesgo aceptado:** depende de la forma de una tabla de prosa. El banco lee la tabla real, así
  que un cambio de forma se ve en la verificación del kit, antes de publicar.

### D5. Sugerir, nunca suponer

Sin línea de presupuesto, `--revisada` y `/kit-estado` dicen la cifra del tipo, pero no cuentan
contra ella: «sin presupuesto declarado» sigue siendo verdad y sigue saliendo. Así hay una sola
forma de declarar un presupuesto, y el requisito de hoy —«sin presupuesto, dilo en vez de suponer
uno»— no cambia.

### D6. La diferencia se dice en la ronda 1 y en `/kit-estado`, no en cada ronda

En la ronda 1 la diferencia es casi siempre un descuido, y todavía es barato corregirla. Después
suele ser una decisión del owner («- Presupuesto del revisor: 5 rondas · decisión del owner»), y
repetirlo en cada ronda sería ruido. `/kit-estado` sí la dice siempre, porque es la pregunta de
«cómo estamos».

### D7. La regla de la plantilla remite a la tabla, no la copia

`plantillas/openspec-config.yaml.ejemplo` gana una regla de `proposal`: «lleva `- Tipo:` con uno de
los tipos de la tabla de rondas del kit (`/kit-revisa` dice dónde)». Es el único canal que llega a
un `openspec-propose` fuera del ciclo. Los proyectos ya preparados no la reciben: la plantilla solo
la copia `/kit-init`.

## Risks / Trade-offs

- **[Las cifras salen de un solo proyecto, de 11 días]** → La tabla lo dice en su límite, con la
  fecha. Es una cifra de partida: el aviso de agotado y la decisión del owner siguen igual.
- **[La clasificación de la medida es de quien propone]** → `Context` da la lista entera y las
  dudosas, para que el owner las mueva; las cifras aguantan con las dudosas en la otra fila.
- **[Un tipo mal elegido da un presupuesto equivocado]** → Lo ve el owner al aprobar, y `/kit-estado`
  lo enseña en cada consulta.
- **[La tabla de FLUJO.md cambia de forma]** → La sugerencia calla; el banco se pone en rojo en la
  verificación del kit.
