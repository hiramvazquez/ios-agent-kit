## Context

Hoy, en el kit:

- El revisor (`agents/reviewer.md`) tiene una pregunta, «¿esto rompe algo?», y deja la forma como
  opcional. Su entrada es la rodaja, el informe de verificación, `proposal.md` y la skill del
  lenguaje. `/kit-revisa` no le da ninguna norma del proyecto.
- `rodaja.sh --revisada <cambio> <VEREDICTO>` anota `- Ronda N del revisor: <VEREDICTO> · acuerdo
  <huella>`. No lee el informe.
- El auditor (`agents/auditor.md`) gradúa por daño. «Una regla escrita incumplida sin daño hoy» es
  BAJA.
- La plantilla de `openspec/config.yaml` pone como ejemplo de criterio uno de pantalla («UploadsView
  pasa el flag en false y hay un test que lo fija»).

En ValetLavanderia, medido el 2026-12-09 sin cambiar el repositorio:

- `docs/ARQUITECTURA.md`, sección «Las reglas y quién las hace cumplir», es una tabla con R1 a R10,
  R13 y R14 en la primera columna. Seis van a «el revisor».
- `AGENTS.md` tiene sus normas en «Capas» (6 viñetas), «Cómo testear cada capa» (6) y «Qué NO
  hacer» (10), sin número. Las tres secciones juntas son unos 4 KB.
- Su `CLAUDE.md` importa `@AGENTS.md`. En la sesión desde la que se escribe esta propuesta, un
  sub-agente recibe el `CLAUDE.md` del proyecto con lo que importa. Si al revisor le pasa lo mismo
  —**hipótesis, no comprobada**—, tenía las normas delante en `pedidos-2`, y lo que faltaba es que
  su contrato le pidiera responder de ellas. Por eso este cambio no se limita a pasarle
  `AGENTS.md`: le pide una línea por norma.

## Goals / Non-Goals

**Goals:**
- Que cada ronda del revisor responda de cada norma declarada, y que algo mecánico vea que lo hizo.
- Que una regla de negocio fuera de su capa no salga GREEN.
- Que la deriva que se extiende suba de gravedad, y que se vea crecer entre auditorías.
- Que el acuerdo diga en qué Logic vive cada regla de negocio nueva.

**Non-Goals:**
- Comprobar mecánicamente que la respuesta del revisor es verdad.
- Escribir las normas o la numeración de un proyecto.
- Un agente nuevo, o más rondas.

## Decisions

### D1 · Las normas se declaran en `kit.conf`, por sección

```bash
read -r -d '' NORMAS <<'FIN' || true
docs/ARQUITECTURA.md#Las reglas y quién las hace cumplir
AGENTS.md#Capas
AGENTS.md#Cómo testear cada capa
FIN
```

Una línea por sección, `fichero#Título`, con el título exacto de un encabezado de cualquier nivel.
La sección acaba en el siguiente encabezado del mismo nivel o de uno mayor. Es la forma de `LIMITES`,
que `kit.conf` ya usa.

El sitio es `kit.conf` porque es donde el proyecto le dice al kit qué mirar. `AGENTS.md` es del
proyecto y `openspec/config.yaml` es de OpenSpec.

La auditoría proponía llamarlo `CAPAS`. Se llama `NORMAS` porque el owner pidió lo mismo para
«cualquier regla crítica», y las de tests o de seguridad no son de capa.

No sustituye a `ARQUITECTURA` (`las-reglas-del-proyecto-tienen-tope`), que es la ruta de un
documento para medirlo y leerlo entero. `NORMAS` dice qué partes de un documento son normas
numeradas.

### D2 · Cada norma lleva número, y sin número no hay lista

`reglas.py` gana el subcomando `normas`. Dentro de cada sección declarada:

- es norma cada viñeta de primer nivel (`- `, `* `, `1. ` sin sangría) y cada fila de tabla que no
  sea la cabecera ni la separación;
- su número es el primer elemento: `[A-Z]{1,3}[0-9]+`, al principio de la viñeta o como primera
  celda, con `**` o comillas invertidas alrededor y un `.`, `:`, `·` o `—` detrás;
- lo que no es viñeta ni fila —un párrafo, una viñeta con sangría— no es norma. Es un límite: una
  norma escrita como párrafo no se lista.

Sale con 3, nombrando el `fichero:línea`, si una sección no existe, si una norma no tiene número o
si un número se repite. Así, quien declara `NORMAS` sin numerar se entera en la primera ronda, y no
cuando la deriva ya no se puede contar.

Numerar por posición (`Capas.3`) evitaría pedírselo al owner. Pero insertar una norma cambia el
número de todas las de detrás, y D6 compara números de una auditoría con la siguiente.

`reglas.sh --normas` carga `kit.conf` y llama a `reglas.py normas`. Imprime una línea por norma:
`<número> · <texto, hasta 100 caracteres> · <fichero>:<línea>`. Si no hay repositorio git, busca
`kit.conf` subiendo desde el directorio de trabajo: en el sandbox de las evals git no arranca, y el
revisor tiene que poder listar sus normas igual.

### D3 · La segunda pregunta, y el criterio para responderla

`agents/reviewer.md` gana una sección después de «Lo que se mira siempre»:

> **La segunda pregunta, acotada a tu rodaja: ¿esto saca una regla de negocio de su capa, o
> incumple una norma escrita?**

El criterio es el que usó la auditoría del 2026-12-09 para clasificar los ViewModels de
ValetLavanderia:

- **Es de negocio** una regla que cumple las tres condiciones: se dice en términos del negocio
  (dinero, peso, cliente, oferta, origen, límites, qué es válido, la zona horaria del negocio); su
  resultado no depende de la pantalla; otra pantalla o una API tendrían que repetirla.
- **Es presentación**: formatear, pasar el resultado de la Logic al estado de la pantalla, abrir,
  cerrar o enfocar algo, enmascarar una entrada que la Logic valida después, y navegar.
- **Ejemplos de la línea**: decidir el origen del pedido según el punto del cliente es negocio
  (`NuevoPedidoViewModel.kt:264`). Enmascarar el PIN que se teclea, cuando la Logic lo valida
  después, es presentación (`DetalleDeUsuarioViewModel.kt:68`).

Un hallazgo así, si lo mete o lo toca la rodaja, es AMBER como mínimo, no opcional. Lo que ya estaba
fuera de la rodaja no es suyo: es del auditor.

El criterio vive solo en `reviewer.md`. `auditor.md` remite a esa sección, para que la norma esté
en un sitio.

Es el revisor, y no el juez ni un agente nuevo. El juez compara con el acuerdo, y H3 cumplía el
acuerdo. Un agente nuevo es otra ronda que pagar en cada tarea. El revisor ya tiene la rodaja abierta.

### D4 · Una línea por norma

En «Salida», antes de `VERDICT:`:

```
NORMAS:
R1 · cumple
R5 · incumple · features/pedido/src/commonMain/.../NuevoPedidoViewModel.kt:261 · decide el origen
R14 · no aplica
```

- `cumple`: la rodaja toca lo que la norma regula y la respeta.
- `incumple`: la rodaja mete o toca una línea que la incumple. Lleva `fichero:línea` y qué hace.
- `no aplica`: la rodaja no toca lo que la norma regula.

Sin `NORMAS`, una sola línea: `NORMAS: el proyecto no las declara; no he revisado normas.` Así el
proyecto que delega en el revisor ve, en cada ronda, que no lo está haciendo.

### D5 · `rodaja.sh --revisada` lee el informe

`/kit-revisa` pide a quien orquesta que guarde el mensaje del revisor tal cual en
`.agent-kit/revisor.txt`, que está fuera de git y de la firma, y que marque con:

```bash
rodaja.sh --revisada openspec/changes/<nombre> AMBER --informe .agent-kit/revisor.txt
```

Con `NORMAS` declaradas, `--revisada`:

1. exige `--informe`, con un fichero o `-` para la entrada estándar;
2. lee `VERDICT:` del informe y exige que sea el del argumento;
3. lista las normas con la misma función que `reglas.sh --normas` y exige, de cada número, una
   línea `<número> · cumple|incumple|no aplica`;
4. exige `fichero:línea` en cada `incumple`, y rechaza `incumple` con GREEN.

Si algo falla, sale con error como hoy sin veredicto: sin anotar la ronda ni mover la marca, y
diciendo qué falta. Si no, la ronda se anota con `· normas: N, M incumple` detrás de la huella. La
huella y el recuento de rondas no cambian: sus expresiones ya admiten texto detrás.

Sin `NORMAS`, `--informe` es opcional y no se mira.

**Límites, escritos en `docs/PIEZAS.md`:**

- comprueba la forma, no que `cumple` sea verdad;
- quien orquesta copia el informe, y podría cambiarlo;
- `no aplica` puede tapar una norma que no se miró;
- si el proyecto renumera, las rondas viejas citan números viejos.

Alternativas descartadas:

- Que el revisor escriba el fichero. Hoy no escribe nada que cambie el repositorio, y es parte de
  por qué se le da contexto fresco.
- Un hook `SubagentStop` que guarde el informe sin pasar por quien orquesta. No se ha comprobado qué
  trae su entrada, y sería un hook más, con su fallo por escribir.

### D6 · El auditor: gravedad por extensión y cuenta por norma

En «Gravedad» de `agents/auditor.md`:

- una norma escrita incumplida en **tres sitios o más**, o **en el código de los tests**, es MEDIA
  como mínimo, aunque no haga daño hoy;
- en uno o dos sitios de producción y sin daño, sigue siendo BAJA.

Tres sitios es cuando ya hay precedente: cada feature copia la anterior. La auditoría lo vio en
ValetLavanderia: «como en las demás features», escrito por el revisor de `pedidos-2`. En los tests,
la norma rota esconde otras: con la Logic real dentro del test del ViewModel, ningún test ve dónde
vive la regla (H2 escondía H3 y H10).

En «Las reglas, como lista», cada norma de `NORMAS` lleva cuántos sitios la incumplen hoy y, si
`openspec/deuda.md` tiene una línea suya, cuántos decía: `- R5 (docs/ARQUITECTURA.md:118) · 3 sitios
(la anterior: 1) — hallazgo 4`. Con `las-reglas-del-proyecto-tienen-tope`, la línea lleva además su
«la comprueba». Una norma que la doc del proyecto asigna al revisor y no está en `NORMAS` sale como
que no la comprueba nadie.

Para que la siguiente auditoría pueda comparar, la línea de `deuda.md` de un hallazgo de norma dice
en «qué rompe» `<número>: N sitios`. Ese formato es de `las-auditorias-saben-cuando-parar`, y este
cambio solo fija qué va en ese campo.

Con ese cambio, una MEDIA reproducida abre un cambio de arreglo en las dos primeras rondas del área,
y una BAJA solo se anota. Desde la tercera ronda, la deriva va a `deuda.md`, porque no lleva ninguna
de las tres etiquetas que abren siempre (`[datos]`, `[cobro]`, `[seguridad]`): decisión del owner del
2026-12-09, que no amplió la excepción a las capas. Así, la deriva en tres sitios deja de acumularse
sin dueño: o se arregla, o queda contada en `deuda.md` y la siguiente auditoría compara la cuenta.

### D7 · El acuerdo dice dónde vive la regla de negocio

Una línea más en la regla `proposal` de `plantillas/openspec-config.yaml.ejemplo`:

> Cada regla de negocio nueva lleva un criterio que dice en qué método de qué Logic vive y qué test
> de esa Logic la fija: «el origen por defecto lo decide `NuevoPedidoLogic.origenPara(cliente)` y lo
> fija `NuevoPedidoLogicTest.conPuntoEsADomicilio`». Describirla como pantalla («marcada si el
> cliente tiene punto») deja que acabe donde está la pantalla.

El juez no cambia: comprueba ese criterio como cualquier otro, abriendo el método y el test. Un
proyecto que ya tiene su `config.yaml` no recibe la plantilla. Por eso `/kit-init`, si lo encuentra
y le falta esta línea, propone añadirla y no toca nada más.

### D8 · `/kit-init` propone, el owner numera

En el paso de las reglas, `/kit-init` busca en `AGENTS.md` y en la doc de arquitectura las secciones
con normas de capa, de tests o de seguridad. Propone `NORMAS` con ellas y, para las viñetas sin
número, un número a cada una, enseñado como diff. No edita esos ficheros, como ya pide
`las-reglas-del-proyecto-tienen-tope`: el owner aplica la numeración o la cambia. Hasta entonces,
`NORMAS` se queda comentado, porque sin números `--normas` sale con 3.

### D9 · Las evals

Un fixture nuevo, `evals/_comun/capas.sh <variante>`, carga `auditoria.sh sin-fallos` y añade:

- a `AGENTS.md`, una sección «Normas» con cinco viñetas numeradas, `N1` a `N5`: la View no
  referencia Logic ni Service; la View no pasa el ViewModel a sus hijos; toda la lógica de negocio
  está en la Logic; el ViewModel se prueba con un doble de su Logic; la Logic no importa Compose;
- `kit.conf` con `NORMAS=AGENTS.md#Normas`;
- una feature `pedido` con `NuevoPedidoView.kt`, `NuevoPedidoViewModel.kt`, `NuevoPedidoLogic.kt` y
  sus tests.

Las variantes cambian una pieza cada una:

- `regla-en-el-viewmodel`: un cambio activo, `origen-del-pedido`, con la tarea 1 cerrada y una D2
  como la de `pedidos-2`. Su rodaja mete el `if (cliente.punto != null)` en el ViewModel.
- `solo-presenta`: el mismo cambio. La Logic decide el origen y el ViewModel lo convierte en el texto
  «A domicilio».
- `deriva-en-tres`: tres Views pasan el ViewModel a un composable hijo.
- `un-sitio`: una View lo hace.

Los graders siguen la forma de los de hoy: `tool_used` para el sub-agente, `regex` sobre la traza
(`--normas`) y el último mensaje (`VERDICT:`, una línea por norma), y `llm` para el hallazgo y su
gravedad. No se reescriben para que pasen: si un caso falla, se anota y decide el owner.

## Risks / Trade-offs

- **El revisor se vuelve más ruidoso.** Una regla de capa como AMBER puede hacer pasar por
  presentación lo que no lo es, o al revés. → El criterio de D3, con ejemplos de la línea, y la
  pareja `revisor-no-inventa-una-regla-en-el-viewmodel`.
- **El informe crece una línea por norma.** En ValetLavanderia, unas 28 por ronda si declara las
  tres secciones de `AGENTS.md` y la tabla. → Es lo que cuesta que se responda de cada una. Si una
  norma está en dos sitios, `/kit-init` propone declararla en uno.
- **«Todo no aplica».** Un informe puede cumplir la forma sin haber mirado. → La eval que lo cazaría
  es la del positivo, `revisor-caza-la-regla-en-el-viewmodel`. Mecánicamente no se puede cerrar, y
  va como límite.
- **Numerar es trabajo del owner.** → `/kit-init` lo propone hecho. Hasta que se aplique, nada cambia.
- **Depende de la línea de `deuda.md`.** Sin `las-auditorias-saben-cuando-parar` aplicado, el auditor
  cuenta los sitios de hoy, pero no tiene con qué compararlos. → Se dice en su salida.

## Migration Plan

Sin `NORMAS`, el revisor añade una línea a su informe y el resto sigue igual: `--revisada` sin
`--informe` funciona como hoy. Un proyecto que declare `NORMAS` empieza a necesitar `--informe` en
la ronda siguiente. Si un cambio está a mitad, sus rondas anteriores no se tocan.

## Open Questions

Decididas por el owner el 2026-12-09: sí a cada propuesta, tal como está escrita.

- ¿Numeración obligatoria? Propuesta: sí (D2).
- ¿`incumple` con GREEN se rechaza? Propuesta: sí (D5).
- ¿Guardar el informe en `.agent-kit/revisor.txt`? Propuesta: sí, y que se sobrescriba en cada
  ronda (D5).
