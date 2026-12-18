# coste-del-juicio Specification

## Purpose
Que quien abre un cambio sepa **cuántas vueltas de juicio va a pagar** antes de empezar, y no
al final, y que el coste de una ronda se diga por separado del de tener el kit instalado: cargar
el prompt del juez es barato y usarlo cuesta mucho más, porque lo que se paga es la ronda entera.

Lo que **no** pretende: contar tokens ni decidir por nadie. El kit cuenta las rondas del revisor
contra el presupuesto que declara quien orquesta, y avisa al agotarlo; parar o pagar otra ronda
sigue siendo del owner.

## Requirements

### Requirement: El kit dice lo que cuesta juzgar, y presupuesta las rondas

La documentación del kit SHALL decir cuántas rondas de juicio presupuestar y qué orden de
magnitud cuesta una, por separado de lo que cuesta tener el kit instalado.

1. `docs/FLUJO.md` SHALL llevar una tabla de rondas del revisor presupuestadas, al lado de la que
   decide qué artefactos escribir. El tope del juez NO SHALL decidirse en ella: vive en
   `agents/aceptacion.md`.
2. La tabla SHALL decidir por el **tipo del cambio** y NO por su tamaño. Los tipos SHALL ser
   cuatro, cada uno con su criterio escrito en la tabla: **transversal** (cambia algo de lo que
   dependen todas las pantallas o todos los módulos —navegación, cáscara, contenedor o raíz de
   composición, la base común, las reglas de módulos, el build—, o rehace a la vez pantallas de
   varias features), 4 rondas; **interfaz** (cambia lo que se ve o cómo se usa una pantalla o el
   design system, aunque traiga su lógica y sus datos), 3; **dominio** (reglas de negocio, datos,
   sincronización o servidor, sin que ninguna pantalla cambie de aspecto ni de navegación), 2; y
   **prosa** (no toca código), 2, y prepárate para parar. Si encajan dos, SHALL mandar el de más
   rondas.
3. SHALL decir qué pasa al agotar el presupuesto: se para y decide el owner, que puede pagar otra
   ronda, partir el cambio, o **archivar con un DEVUELTO que no sea del producto, dejando la deuda
   escrita en el acuerdo**. Un DEVUELTO del producto —una pieza que no hace lo acordado— y un
   ACUERDO-ROTO NO SHALL archivarse.
4. El coste de una ronda SHALL decirse como orden de magnitud respecto a cargar el prompt del
   agente, sin cifras: las que hubo no se podían recomprobar. Lo que sí se puede medir —lo que
   ocupa cada pieza cargada— SHALL remitirse al comando que lo da.

**Límite declarado.** No hay contador de tokens. Las rondas del revisor las cuenta el kit contra
el presupuesto declarado (requisito «El kit cuenta las rondas del revisor contra su
presupuesto»); el presupuesto lo sigue decidiendo quien orquesta, con la cifra del tipo que el
owner aprobó en la propuesta. Las cifras salen de un solo proyecto, ValetLavanderia, medido el
2026-12-09.

#### Scenario: Alguien va a abrir un cambio y no sabe cuántas vueltas pagará

- **WHEN** consulta `docs/FLUJO.md` antes de empezar
- **THEN** encuentra cuántas rondas del revisor presupuestar según el tipo del cambio, y el
  criterio de cada tipo
- **AND** encuentra qué hacer cuando se agoten

#### Scenario: Alguien quiere saber qué cuesta juzgar

- **WHEN** consulta el coste en `docs/PIEZAS.md`
- **THEN** distingue lo que cuesta tener el kit puesto de lo que cuesta una ronda de juicio
- **AND** encuentra el orden de magnitud de una ronda y el comando que mide lo demás

#### Scenario: Un cambio grande y uno pequeño

- **WHEN** se presupuestan las rondas de un cambio de muchos ficheros y las de uno de un solo
  fichero, y los dos son del mismo tipo
- **THEN** el presupuesto no se decide por el tamaño

#### Scenario: Un cambio que toca la navegación y una pantalla

- **WHEN** un cambio rehace una pantalla y además cambia la navegación de la base común
- **THEN** es transversal, y la tabla le da 4 rondas

#### Scenario: Se agota el presupuesto y lo que queda no es del producto

- **WHEN** se agota el presupuesto y el juez devuelve el cambio solo por prosa
- **THEN** el owner puede archivarlo
- **AND** la deuda queda escrita en el acuerdo

#### Scenario: Se agota el presupuesto y el producto no cumple

- **WHEN** se agota el presupuesto y el juez devuelve el cambio porque una pieza no hace lo
  acordado, o dice ACUERDO-ROTO
- **THEN** el cambio no se archiva

### Requirement: Una rodaja no se marca sobre código que no ha visto nadie

Una marca SHALL cubrir solo lo que vio el revisor: se pone al recibir el veredicto, antes de
arreglar nada, y lo arreglado después entra en la rodaja siguiente. Cuando ese arreglo cambie lo
que el código hace, esa rodaja SHALL pasarse antes de archivar.

1. El disparador SHALL ser el mismo que usa el tope del juicio —que un arreglo cambie lo que hace
   el código que se entrega— y SHALL remitir a él en vez de definir uno nuevo.
2. Corregir pruebas, prosa, comentarios, mensajes o una cláusula —también una que cambie lo que la
   norma manda— NO SHALL obligar a repetir la pasada.
3. `docs/FLUJO.md` SHALL describir esa condición donde describe el marcado.
4. Con un RED, `rodaja.sh --revisada` NO SHALL mover la marca: anota la ronda y la siguiente
   rodaja sigue incluyendo lo que el revisor rechazó.
5. La única marca que cubre lo que no vio el revisor SHALL ser la de `rodaja.sh --cierra`, y solo
   dejando escrito en el acuerdo qué cubre (ver «No se archiva sobre el arreglo de un juicio que
   no ha visto ningún revisor»).

**Límite declarado.** Con GREEN o AMBER nadie comprueba si el arreglo movió el comportamiento:
`rodaja.sh --revisada` marca cuando se lo piden. Lo que acota la serie es el presupuesto de
rondas, que el kit cuenta, y al agotarse decide el owner.

#### Scenario: El arreglo de una revisión mueve el comportamiento

- **WHEN** el revisor devuelve AMBER y arreglar lo que señaló cambia lo que el código hace
- **THEN** la marca se puso al recibir el AMBER y no cubre el arreglo
- **AND** el arreglo entra en la rodaja siguiente, que se pasa antes de archivar

#### Scenario: El arreglo solo corrige una descripción

- **WHEN** arreglar lo que el revisor señaló solo cambia pruebas, comentarios, mensajes, prosa o
  una cláusula que describía mal lo que ya se hacía
- **THEN** no hace falta otra pasada antes de archivar

#### Scenario: El arreglo reescribe lo que una norma manda

- **WHEN** arreglar lo que el revisor señaló cambia lo que manda una cláusula del acuerdo o un
  prompt, sin que el código cambie
- **THEN** no hace falta otra pasada antes de archivar
- **AND** si esa prosa sigue dando hallazgos, lo que acota la serie es el presupuesto

#### Scenario: El flujo describe el paso como es

- **WHEN** alguien lee en `docs/FLUJO.md` el paso del revisor
- **THEN** encuentra que se marca al recibir el veredicto, antes de arreglar

#### Scenario: Lo que sigue faltando

- **WHEN** alguien busca en el kit un contador de tokens, o algo que impida pagar una ronda por
  encima del presupuesto
- **THEN** no existe: el kit cuenta rondas y avisa al agotarse, y decide el owner

#### Scenario: El revisor devuelve RED

- **WHEN** se marca la rodaja con el veredicto RED
- **THEN** la ronda queda anotada en el acuerdo
- **AND** la marca no se mueve, y la siguiente rodaja vuelve a traer lo revisado

#### Scenario: La marca de cierre

- **WHEN** se cierra un cambio con `rodaja.sh --cierra` y hay líneas desde la última marca
- **THEN** la marca se mueve a ese punto
- **AND** el acuerdo dice cuántas líneas cubre sin que el revisor las viera, y en qué ficheros

### Requirement: No se archiva sobre el arreglo de un juicio que no ha visto ningún revisor

Cuando arreglar lo que el juez señaló cambie lo que el código hace, el cambio NO SHALL archivarse
sin que un revisor haya visto ese arreglo. Y lo que se archive sin que lo viera SHALL quedar
escrito en el acuerdo.

1. El disparador SHALL ser el mismo que usa el tope del juicio.
2. `docs/FLUJO.md` SHALL describir la condición donde describe el archivado, y SHALL decir que
   nada comprueba si un arreglo movió el comportamiento.
3. Antes de archivar, `rodaja.sh --cierra <cambio>` SHALL contar lo que ha cambiado fuera de
   `openspec/` desde la última marca. Sin nada, SHALL decirlo y NO SHALL escribir en el acuerdo.
   Con algo, SHALL escribir `- Sin revisar al cerrar: N líneas · <ficheros>` donde van las rondas
   del cambio, y SHALL poner la marca en ese punto. Con un fichero nuevo sin stagear fuera de
   `openspec/`, NO SHALL escribir ni marcar, y SHALL nombrarlo y pedir que se stagee: la marca no
   guarda lo que no está en el índice. Uno sin trackear en `.claude/` puede ser un ajuste local:
   NO SHALL contarse ni obligar a stagearlo, pero SHALL nombrarse.
4. `--cierra` NO SHALL decidir si faltaba otra pasada, NO SHALL contar como ronda del revisor, y
   su línea NO SHALL mover la huella del acuerdo.

**Límite declarado.** El script dice qué hay sin revisar, no si cambió lo que hace el código: eso
lo sabe quien arregló, y nada más. El kit ha decidido no poner un hook en el archivado
—`hooks/hooks.json` exige que uno nuevo traiga escrito el fallo que lo motiva—, así que nada
obliga a correr `--cierra`. Si nadie lo corre, el aviso llega en la rodaja del cambio siguiente
solo si este aún no ha commiteado su propuesta; si la commiteó aparte, lo pendiente no se ve en
ningún sitio. Y como `--cierra` mueve la marca, la pasada que haga falta va antes de cerrar.

#### Scenario: El arreglo de un DEVUELTO mueve el comportamiento

- **WHEN** el juez devuelve el cambio y arreglar lo que señaló cambia lo que el código hace
- **THEN** no se archiva sin que un revisor haya visto ese arreglo

#### Scenario: El arreglo de un juicio solo corrige una descripción

- **WHEN** arreglar lo que el juez señaló solo cambia pruebas, comentarios, mensajes, prosa o una
  cláusula
- **THEN** se archiva sin pasada nueva
- **AND** `--cierra` deja escrito en el acuerdo lo que quedó sin revisar

#### Scenario: Saber si falta una pasada

- **WHEN** alguien va a archivar y quiere saber si el revisor ha visto lo último
- **THEN** la rodaja le enseña lo que hay desde la última marca
- **AND** si hacía falta otra pasada lo decide quien arregló, según si su arreglo cambió lo que el
  código hace, y la pasa antes de `--cierra`, que mueve la marca

#### Scenario: Cerrar sin nada pendiente

- **WHEN** se corre `--cierra` y fuera de `openspec/` nada ha cambiado desde la última marca
- **THEN** lo dice, no escribe en el acuerdo y sale con 0

#### Scenario: Un fichero nuevo sin stagear al cerrar

- **WHEN** se corre `--cierra` con un fichero nuevo sin stagear fuera de `openspec/`
- **THEN** lo nombra y pide stagearlo
- **AND** no escribe en el acuerdo ni mueve la marca

#### Scenario: Un ajuste local en .claude/ al cerrar

- **WHEN** se corre `--cierra` con un fichero sin trackear en `.claude/`
- **THEN** lo nombra, no lo cuenta y no obliga a stagearlo

#### Scenario: Cerrar sin ninguna marca

- **WHEN** se corre `--cierra` sin ninguna revisión marcada, con código del cambio ya commiteado
- **THEN** lo cuenta todo desde el principio del cambio, también lo commiteado

#### Scenario: Lo que el acuerdo cambia no es lo pendiente

- **WHEN** desde la última marca solo han cambiado ficheros de `openspec/`
- **THEN** `--cierra` no cuenta nada sin revisar

#### Scenario: La línea de cierre no es una ronda

- **WHEN** `--cierra` escribe su línea
- **THEN** el número de rondas del revisor y la huella del acuerdo son los de antes

#### Scenario: El flujo lo dice donde se archiva

- **WHEN** alguien lee en `docs/FLUJO.md` el paso de archivar
- **THEN** encuentra la condición y el paso de `--cierra`
- **AND** encuentra que nada comprueba si un arreglo movió el comportamiento

### Requirement: La rodaja es del cambio que se revisa

Lo que paga una ronda de revisión es el tamaño de lo que se le entrega. La rodaja que
`rodaja.sh` entrega al revisor SHALL ser la del cambio que se revisa, no la del repositorio.

1. `rodaja.sh` SHALL aceptar la ruta del cambio en todos sus modos. Sin ruta SHALL usar el
   único cambio activo; con varios activos y sin ruta SHALL nombrarlos, pedir cuál, y NO SHALL
   imprimir tareas ni diff ni mover la marca.
2. Las tareas cerradas que lista SHALL ser las de ese cambio.
3. La rodaja NO SHALL empezar antes del principio de ese cambio: una marca de revisión
   anterior a él NO SHALL usarse, y una posterior SHALL usarse como hoy. «El principio del
   cambio» SHALL calcularse de una sola manera para la rodaja y para `--entregado`. Cuando
   ese principio no se conoce —la propuesta aún sin commitear— la marca SHALL usarse, salvo que
   después de ella se haya commiteado el archivado de otro cambio. Sin ninguna marca, la rodaja
   SHALL empezar en ese principio cuando se conoce, y no en HEAD.
4. En ese caso la rodaja SHALL empezar en el último de esos archivados, y SHALL decir cuántas
   líneas de él quedaron sin revisar, de qué cambio y en qué ficheros. Cuenta cualquier fichero
   cambiado, también uno sin líneas, como un cambio de modo. Sin ningún fichero sin revisar
   —porque se cerró con `--cierra`— NO SHALL avisar.
5. La rodaja NO SHALL volcar ficheros de `openspec/`, trackeados o nuevos: ni los cambios ni
   las specs que deja un archivado. Es la misma frontera que la de la firma. La salida de
   `--entregado` NO SHALL cambiar por este requisito.
6. Sin ningún cambio activo y sin ruta, la rodaja SHALL seguir yendo desde la marca.

**Límite declarado.** Lo que se commiteó antes de que el cambio empezara y nadie revisó deja de
entrar en la siguiente revisión: la rodaja ya no barre el repositorio, y lo de un archivado solo
se nombra. Un commit del propio cambio hecho antes de ese archivado se cuenta como del archivado.
Y un commit ajeno al cambio hecho a mitad de él sí entra, porque nada dice de quién es cada
línea.

#### Scenario: Una marca más vieja que el cambio

- **WHEN** la última revisión marcada es anterior al commit que introdujo la propuesta del
  cambio, y en medio hay commits de otros cambios
- **THEN** la rodaja no contiene esos commits
- **AND** contiene todo lo del cambio que se revisa

#### Scenario: Una marca dentro del cambio

- **WHEN** la última revisión marcada es posterior al principio del cambio
- **THEN** la rodaja empieza en la marca, y solo trae lo hecho desde entonces

#### Scenario: La propuesta sigue sin commitear y hay un commit tras la marca

- **WHEN** el `proposal.md` del cambio no está commiteado, se marcó una revisión y después se
  commiteó código del cambio, sin ningún archivado en medio
- **THEN** la rodaja empieza en la marca
- **AND** contiene ese commit

#### Scenario: La propuesta va en un commit aparte, antes que el código

- **WHEN** el `proposal.md`, el diseño y las tareas del cambio se commitearon antes de
  implementarlo
- **THEN** la rodaja no vuelca esos ficheros
- **AND** las tareas cerradas siguen saliendo en su lista

#### Scenario: Dos cambios activos y nadie dice cuál

- **WHEN** se invoca `rodaja.sh` sin ruta con dos cambios activos
- **THEN** nombra los dos y pide la ruta
- **AND** no imprime tareas ni diff

#### Scenario: Un archivado entre la marca y el cambio siguiente

- **WHEN** se marcó una revisión, después se commiteó el archivado de ese cambio con su spec en
  `openspec/specs/` y con código que el revisor no vio, y el cambio siguiente tiene la propuesta
  sin commitear
- **THEN** la rodaja del cambio siguiente no contiene esa spec ni ese código
- **AND** dice cuántas líneas del archivado quedaron sin revisar, de qué cambio y en qué ficheros
- **AND** contiene entero lo del cambio siguiente

#### Scenario: Un archivado cerrado con --cierra

- **WHEN** el cambio anterior se cerró con `rodaja.sh --cierra` antes de commitear su archivado
- **THEN** la rodaja del cambio siguiente no avisa de nada sin revisar

### Requirement: El kit cuenta las rondas del revisor contra su presupuesto

Cada vez que se marca una rodaja, el kit SHALL dejar la ronda escrita en el acuerdo del cambio,
y SHALL leer el presupuesto declarado para decir cuándo se agota.

1. `rodaja.sh --revisada` SHALL exigir el veredicto del revisor —GREEN, AMBER o RED—. Sin él
   SHALL salir con error, sin mover la marca ni escribir nada, y diciendo cómo invocarlo.
2. SHALL añadir al `tasks.md` del cambio —o al final de su `proposal.md` si no lleva lista— una
   línea `- Ronda N del revisor: <VEREDICTO> · acuerdo <huella>`, con N una más que las rondas
   del revisor ya anotadas. La huella SHALL ser la del acuerdo sin la lista de tareas ni las
   líneas de ronda y de presupuesto: `proposal.md`, `design.md` y `specs/`.
3. El presupuesto SHALL declararse en el acuerdo con una línea `- Presupuesto del revisor: N
   rondas`, escrita por quien orquesta antes de la primera ronda.
4. Al anotar la ronda que alcanza el presupuesto, SHALL decir que se ha agotado y que decide el
   owner. Sin presupuesto declarado SHALL decirlo, en vez de suponer uno.
5. Sin cambio activo ni ruta, el veredicto SHALL exigirse igual y RED SHALL dejar la marca
   donde está, pero no SHALL anotarse nada: las rondas son de un cambio.
6. Con varios cambios activos y sin ruta, SHALL fallar como hoy —nombrándolos— antes de mirar
   el veredicto.

**Límite declarado.** El kit cuenta rondas, no las impide: una ronda por encima del presupuesto
se anota igual, y repetir `--revisada` por un reintento cuenta dos. Una línea escrita a mano con
otro formato no se cuenta.

#### Scenario: Dos rondas del mismo cambio

- **WHEN** se marca dos veces la rodaja de un cambio, con AMBER y luego con GREEN
- **THEN** su `tasks.md` lleva la línea de la ronda 1 con AMBER y la de la ronda 2 con GREEN

#### Scenario: Se marca sin veredicto

- **WHEN** se invoca `rodaja.sh --revisada` con la ruta del cambio y sin veredicto
- **THEN** sale con error y dice cómo invocarlo
- **AND** ni la marca ni el acuerdo cambian

#### Scenario: La ronda que agota el presupuesto

- **WHEN** el acuerdo declara un presupuesto de 1 ronda y se marca la primera
- **THEN** la salida dice que el presupuesto está agotado y que decide el owner

#### Scenario: Un acuerdo sin presupuesto

- **WHEN** se marca una ronda de un cambio cuyo acuerdo no declara presupuesto
- **THEN** la ronda se anota
- **AND** la salida dice que no hay presupuesto declarado

### Requirement: El kit dice cuándo está indicado el juez

El kit SHALL medir el criterio con el que `/kit-acepta` dice cuándo merece la pena el juez, y
SHALL decir si está indicado. La norma sigue viviendo en `/kit-acepta`; el kit la mide.

1. SHALL contar los ficheros que entrega el cambio fuera de `openspec/`, desde su principio,
   incluidos los nuevos sin trackear. Más de cinco SHALL dar «juez indicado».
2. SHALL comparar la huella actual del acuerdo con la anotada en la primera ronda del revisor.
   Si difieren —el acuerdo cambió después de empezar a revisarse— SHALL dar «juez indicado».
3. SHALL decir el motivo con su medida: cuántos ficheros, o que el acuerdo cambió tras la
   ronda 1.
4. «El principio del cambio» SHALL calcularse con la misma definición que la rodaja.

**Límite declarado.** El tercer criterio de `/kit-acepta` —quien orquesta no es quien acordó— no
se mide: nada en el repositorio lo dice. Sin ninguna ronda del revisor anotada, el segundo
criterio no se puede medir y no se da por cumplido. Los ficheros se cuentan desde el principio del
cambio, como la rodaja: con varios cambios activos a la vez, o tras traer `main`, entra lo de
otros. Y en un repositorio que decide no usar el juez la línea sale igual: el criterio es del kit,
y la regla del repositorio manda sobre él.

#### Scenario: Un cambio que toca seis ficheros

- **WHEN** el cambio entrega seis ficheros fuera de `openspec/`
- **THEN** el juez sale indicado, con los seis ficheros como motivo

#### Scenario: Un cambio pequeño con el acuerdo intacto

- **WHEN** el cambio entrega dos ficheros y su acuerdo no ha cambiado desde la ronda 1
- **THEN** el juez no sale indicado

#### Scenario: Un cambio pequeño cuyo acuerdo se movió

- **WHEN** el cambio entrega dos ficheros y su acuerdo cambió después de la ronda 1
- **THEN** el juez sale indicado, con el cambio del acuerdo como motivo

### Requirement: Con normas declaradas, la ronda se anota con el informe del revisor

Con `NORMAS` en `kit.conf`, `rodaja.sh --revisada` SHALL comprobar además que el informe guardado
responde de cada norma. NO SHALL anotar la ronda ni mover la marca, y SHALL decir por qué, si le
falta una norma, si un `incumple` no trae `fichero:línea` o si hay `incumple` con GREEN. La ronda
anotada SHALL llevar `· normas: N, M incumple`.

**Límite declarado.** Comprueba la forma, no la verdad.

#### Scenario: Sin informe

- **WHEN** el proyecto declara `NORMAS` y no hay informe guardado
- **THEN** sale con error, sin anotar la ronda ni mover la marca, como en cualquier proyecto

#### Scenario: Le falta una norma

- **WHEN** el informe guardado no trae la línea de `R5`
- **THEN** no se anota la ronda y la salida nombra `R5`

#### Scenario: Un incumple con GREEN

- **WHEN** el informe dice `R1 · incumple · A.kt:3 · …` y el veredicto es GREEN
- **THEN** no se anota la ronda

#### Scenario: Un informe completo

- **WHEN** el informe trae las 12 normas, una con `incumple` y su `fichero:línea`, y el veredicto
  es AMBER
- **THEN** la línea de la ronda lleva `· normas: 12, 1 incumple`

#### Scenario: Un proyecto sin NORMAS

- **WHEN** `kit.conf` no declara `NORMAS`
- **THEN** las normas no se comprueban y la ronda no lleva `· normas:`

### Requirement: El tipo del cambio se declara en su propuesta

El `proposal.md` SHALL llevar, en una línea propia, `- Tipo: <tipo>`, con uno de los cuatro tipos
de la tabla. SHALL escribirla quien propone, al proponer, para que el owner la apruebe con el resto
del acuerdo. Si un cambio llega a su primera ronda sin ella, quien orquesta SHALL decidirla con el
criterio de la tabla, escribirla y decírsela al owner antes de esa ronda. La línea de presupuesto
SHALL llevar la cifra de ese tipo, salvo decisión del owner.

#### Scenario: Una propuesta en ciclo

- **WHEN** `/kit-ciclo` propone un PRD que añade una pantalla con su lógica
- **THEN** el `proposal.md` lleva `- PRD:` y `- Tipo: interfaz`

#### Scenario: Un cambio sin tipo llega a su primera ronda

- **WHEN** quien orquesta va a declarar el presupuesto de un cambio cuyo `proposal.md` no lleva
  `- Tipo:`
- **THEN** decide el tipo con el criterio de la tabla, lo escribe y se lo dice al owner
- **AND** declara el presupuesto con la cifra de ese tipo

### Requirement: Sin presupuesto, el kit dice la cifra del tipo

`rodaja.sh --revisada` SHALL leer el tipo del `proposal.md` y su cifra de la tabla de
`docs/FLUJO.md` del kit, sin copiarla. Sin línea de presupuesto SHALL seguir diciéndolo, y SHALL
añadir la cifra del tipo y la línea que hay que escribir, sin contar contra ella. Un tipo que no
está en la tabla SHALL decirse, sin sugerir cifra.

**Límite declarado.** Si la tabla cambia de forma, la sugerencia calla; el banco, que lee la tabla
real, lo pone en rojo antes de publicar.

#### Scenario: Con tipo y sin presupuesto

- **WHEN** se marca la ronda 1 de un cambio con `- Tipo: interfaz` y sin línea de presupuesto
- **THEN** la ronda se anota
- **AND** la salida dice que no hay presupuesto declarado, que su tipo da 3 rondas y cómo
  escribirlo
- **AND** el acuerdo no gana ninguna línea de presupuesto

#### Scenario: Un tipo que no está en la tabla

- **WHEN** se marca una ronda de un cambio con `- Tipo: otro` y sin presupuesto
- **THEN** la salida dice que no hay presupuesto declarado y que ese tipo no está en la tabla
- **AND** no sugiere ninguna cifra

#### Scenario: Un acuerdo sin tipo

- **WHEN** se marca una ronda de un cambio sin línea `- Tipo:`
- **THEN** la salida es la de antes de este requisito

### Requirement: En la ronda 1, el kit dice si el presupuesto no es el de su tipo

Al anotar la ronda 1, `rodaja.sh --revisada` SHALL decir si el presupuesto declarado no es la
cifra de su tipo. NO SHALL bloquear, mover la marca de otra forma ni repetirlo en las rondas
siguientes: a partir de ahí, un presupuesto distinto suele ser decisión del owner.

#### Scenario: Un presupuesto que no es el de su tipo

- **WHEN** se marca la ronda 1 de un cambio con `- Tipo: transversal` y
  `- Presupuesto del revisor: 2 rondas`
- **THEN** la salida dice ronda 1 de 2
- **AND** dice que su tipo da 4

#### Scenario: La ronda 2 no lo repite

- **WHEN** se marca la ronda 2 de ese mismo cambio
- **THEN** la salida dice ronda 2 de 2 y no habla de su tipo

### Requirement: La ronda del revisor se anota con su informe guardado

En todo proyecto, `rodaja.sh --revisada` SHALL leer `.agent-kit/revisor.txt`, que guarda el hook
(`informes-de-los-agentes`). NO SHALL anotar ni marcar, y SHALL decir por qué, si falta, si su
sha256 no es el de su cabecera, si su `VERDICT:` no es el del argumento o si otra ronda del cambio
ya lo citó. La ronda SHALL acabar en `· informe <huella>`. `--informe` SHALL rechazarse.

**Límite declarado.** El informe no dice de qué cambio es.

#### Scenario: Sin informe guardado

- **WHEN** se marca una ronda y no existe `.agent-kit/revisor.txt`
- **THEN** sale con error, sin anotar la ronda ni mover la marca, y dice que lo guarda el hook

#### Scenario: Un informe tocado después

- **WHEN** el cuerpo de `revisor.txt` ya no da el sha256 de su cabecera
- **THEN** no se anota la ronda

#### Scenario: Otro veredicto

- **WHEN** el informe dice `VERDICT: AMBER` y se marca GREEN
- **THEN** no se anota la ronda, y la salida dice los dos

#### Scenario: El mismo informe dos veces

- **WHEN** la ronda 1 citó `· informe 3fa9c1d2` y se marca la 2 con el mismo `revisor.txt`
- **THEN** no se anota la ronda 2, y dice que ese informe ya se usó

#### Scenario: Un informe bueno en un proyecto sin NORMAS

- **WHEN** `kit.conf` no declara `NORMAS` y `revisor.txt` trae `VERDICT: GREEN`
- **THEN** la ronda se anota con GREEN y acaba en `· informe <huella>`

#### Scenario: Con --informe

- **WHEN** se marca con `--informe .agent-kit/revisor.txt`
- **THEN** sale con error, sin anotar, y dice que el informe lo guarda el hook
