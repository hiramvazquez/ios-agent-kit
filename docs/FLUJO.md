# El flujo completo, de una tarea a un commit

Cómo encaja todo, contado de principio a fin sobre un caso concreto. Si tienes que
explicarle el kit a alguien, este es el documento.

Empezamos con una tarea de Jira, pero lo primero es decir lo que **no** hay: el kit no habla
con Jira. Nadie lee el ticket por ti; el flujo empieza cuando tú lo pegas en la sesión.

## Dónde se trabaja

Todo el flujo ocurre dentro de una sesión de Claude Code, con comandos de barra. La terminal
solo aparece para instalar y actualizar el kit ([INSTALACION.md](INSTALACION.md)). Tú traduces
el ticket, apruebas el acuerdo y decides lo que es decisión de producto; OpenSpec guarda el
acuerdo y lo valida; el agente propone, implementa y verifica; dos jueces preguntan *¿rompe
algo?* y *¿es lo acordado?*; dos hooks recuerdan, otro avisa al escribir, dos guardan el informe
de cada agente, dos más le impiden al agente escribir lo que no le toca, y un hook de git bloquea.

## 0. El ticket

```
PROJ-482 — "Al volver de la ficha de producto, el listado se recarga entero
            y se pierde el scroll"
```

Abres Claude Code en la raíz del proyecto y lo pegas. Si en vez de un ticket tienes un PRD,
está en [Cuando partes de un PRD](#cuando-partes-de-un-prd).

## 1. Proponer — se acuerda, no se programa

```
/openspec-propose "PROJ-482: al volver de la ficha, el listado no debe recargarse ni perder el scroll"
```

El agente tiene prohibido tocar código en este paso. Explora, pregunta lo que no esté claro,
y escribe en `openspec/changes/proj-482-listado-no-recarga/`:

| fichero | qué lleva |
|---|---|
| `proposal.md` | el porqué, el alcance, el **fuera de alcance**, los **criterios de aceptación** y el **tipo** |
| `specs/<dominio>/spec.md` | el delta: qué se comporta distinto, en `SHALL` + escenarios `WHEN`/`THEN` |
| `tasks.md` | la checklist ejecutable |

El tipo va en una línea propia, `- Tipo: dominio`, con uno de los cuatro de
[Cuántas rondas merece esto](#cuántas-rondas-merece-esto). De él sale cuántas rondas de revisor
se pagan y en qué modelo conviene aplicarlo, así que lo apruebas con el resto: si no te cuadra,
corrígelo aquí, no a mitad. Si toca seguridad o dinero, `- Toca:` también, como dice esa sección.

Las reglas de tu `openspec/config.yaml` se le inyectan solas. Dos que importan:

- **Un criterio tiene que poder comprobarse mirando el resultado.** *«El listado va más
  fluido»* no pasa; *«`ProductsView` conserva su `ScrollPosition` al volver, y hay un test
  que lo fija»* sí.
- **Nombra ficheros concretos.** *«Las pantallas que recargan»* no dice cuáles, y por tanto
  nadie puede verificar que estén todas.

### El delta de spec, en el formato del CLI

Esto es lo que más cuesta la primera vez. No es prosa libre: si no lleva esta forma,
`openspec list --specs` dice `requirements 0` y ni `validate` ni `archive` sirven de nada.

```markdown
## ADDED Requirements

### Requirement: El listado conserva el scroll al volver de la ficha

`ProductsView` SHALL conservar su posición de scroll cuando el usuario vuelva de la ficha
de un producto, y SHALL NOT recargar el listado si los datos no han cambiado.

#### Scenario: Volver de la ficha

- **WHEN** el usuario hace pop de la ficha de un producto
- **THEN** el listado muestra la misma posición de scroll que tenía
- **AND** no se lanza ninguna carga de red
```

Encabezados y `SHALL` en inglés; el cuerpo, en tu idioma. Un bloque `## MODIFIED
Requirements` lleva el requisito **entero**, con todos los escenarios que sobreviven.
Comprueba con `openspec validate --all` antes de seguir.

## 2. Lees el acuerdo ⬅ el momento importante

Son dos minutos y es donde se gana o se pierde todo: estás corrigiendo un malentendido antes
de que cueste una tarde. Si no te convence, se corrige el `proposal.md` y se vuelve a
proponer. No hay nada que revertir.

## 3. Implementar

```
/openspec-apply-change
```

Ejecuta las tareas marcando `[x]`. En cada turno, el hook `UserPromptSubmit` le reinyecta el
acuerdo: las tareas que quedan, el fuera de alcance, y las reglas que ningún linter puede
comprobar. No se le pide que recuerde —cree que se acuerda, y no relee—: se le pone el texto
delante otra vez, corto. Dos reglas que ese recordatorio repite:

- **Antes de escribir una función, `/kit-duplicados`.** Es barato y evita el mismo cuerpo
  escrito tres veces en tres semanas distintas.
- **Si descubres que el acuerdo estaba mal, se corrige el acuerdo por escrito.** Lo
  prohibido es seguir en silencio porque «es obvio que hace falta».

**Lo que pide el owner a mitad va al siguiente, salvo un fallo.** Un fallo es lo que el acuerdo ya
pedía y no hace, o lo que el cambio rompió: se arregla dentro. Lo demás —una pantalla más, un botón
que no estaba— no entra: se anota donde van las rondas,
`- Para el siguiente: AAAA-MM-DD · <lo que pidió, con sus palabras>`, y se sigue con lo acordado.
En la duda, se le pregunta con las dos salidas. Si lo nombra para este cambio, entra con la enmienda
por escrito y `- Decisión del owner (AAAA-MM-DD): …`: el acuerdo cambia, y eso ya pide al juez.
Antes de cerrar, cada una se propone como cambio propio; «Archivar» dice cómo.

**Una pantalla con maqueta dice qué ficheros la implementan.** Al implementarla, añade donde van
las rondas —al final de `tasks.md`, o del `proposal.md` si no lleva lista—
`- Vista: <pantalla> · <fichero>[, <fichero>…]`, con rutas desde la raíz. Al archivarse, la pantalla
queda **aprobada**: un archivado cita su `- Maqueta:` con ruta y lleva su `- Vista:`; si la citan
varios, vale el último. Desde entonces, con `CAPTURAS` y `COMPONENTES` en `kit.conf`, un cambio que
entregue un fichero de su vista, o un componente que esa vista usa, la trae para compararla con su
maqueta aunque no la nombre. Sin `- Vista:` la pantalla no se vigila, y `capturas.sh` lo dice.

## 4. Verificar

```
/kit-verifica
```

Corre lo que diga tu `kit.conf`, pasa el detector de duplicados, y firma el resultado contra
el `sha256` del árbol que acaba de verificar. La firma vive en `.agent-kit/verificacion.txt`,
fuera de git, y dice **con qué** se verificó —`toolchain: Swift 6.4 · Xcode 27.0`, y en un
proyecto Gradle también `JDK 21.0.13 (JAVA_HOME) · Gradle 9.6.1 · Kotlin 2.4.10`— y **qué no
cubre**, si tu `kit.conf` lo declara en `LIMITES`. Un verde no significa «esto pasa»,
significa «esto pasó aquí».

Los duplicados avisan, no bloquean: uno puede ser deliberado, y eso lo decide quien tiene el
cambio delante.

Lo que necesita red o credenciales —los tests contra el servidor, por ejemplo— se declara con
`paso_externo` en vez de `paso`. `/kit-verifica` no lo ejecuta, pero su firma lleva una línea
`externos:` con cuántos hay y cuándo se ejecutaron por última vez, en verde o en rojo, y si fue
sobre este mismo árbol: `externos: 1 declarado · nunca ejecutado` dice justo lo que el verde no
cubre. Los ejecuta `verifica.sh --externos`, que no toca la firma. No bloquean.

Si tu `kit.conf` declara `reglas()` —las reglas de texto de tu proyecto, de capas o de seguridad—,
la verificación las corre como un paso más, «reglas del proyecto», y una rota lo pone en rojo con
su `fichero:línea`. Para probarlas sin compilar, `scripts/reglas.sh` del kit.

### Si toca una pantalla con maqueta: `/kit-compara`

```
/kit-compara
```

Entre verificar y revisar, en todo cambio para el que `capturas.sh` da algún par: el que crea una
pantalla con maqueta y el que toca una aprobada, por su vista o por un componente que esa vista usa,
aunque su acuerdo no la cite. Después de verificar, porque solo vale una captura de esa
verificación; antes de revisar, porque arreglar la pantalla cambia el diff que se revisa.

El revisor visual, un sub-agente con contexto fresco, mira cada par —la maqueta y la captura— de
arriba abajo. **Bloquea** lo que cambia qué hay en la pantalla: falta algo, sobra algo, el orden o
el texto son otros. **Avisa** de lo que cambia cómo se ve: color, tamaño o espacio. Con AVISA, ves
los avisos y se sigue. Con BLOQUEA, se arregla la pantalla o aceptas la diferencia, con
`- Diferencia aceptada: <pantalla> · <estado> · <qué>` en el `proposal.md`, y se verifica y compara
otra vez: dos BLOQUEA seguidos como mucho, y si la segunda sigue en BLOQUEA, decides tú. Cada ronda
queda anotada con el diff que miró, y lo que arregla el revisor lo cambia: tras su última ronda, y
otra vez antes de cerrar, se compara de nuevo si `capturas.sh --sin-comparar` nombra pares. Y una
diferencia aceptada pide al juez antes de archivar. Sin `CAPTURAS` en `kit.conf`, no hay nada que
comparar.

## 5. El reviewer — *¿esto rompe algo?*

```
/kit-revisa
```

Sub-agente con contexto fresco y solo el diff delante. Corrección, seguridad, o un requisito
explícito del encargo. Estilo y refactors oportunistas se mencionan en una línea y no
bloquean: un revisor que reporta preferencias enseña a quien lo lee a ignorarlo.

Y una segunda pregunta, acotada a la rodaja: si saca una regla de negocio de su capa o incumple
una norma escrita. Si el proyecto declara `NORMAS` en `kit.conf`, el revisor responde de cada una
en un bloque `NORMAS:` de su informe.

Veredicto `GREEN` / `AMBER` / `RED`. Un RED sin reproducción no es un RED. **Se marca en cuanto
llega el veredicto, antes de arreglar nada** (`rodaja.sh --revisada <ruta> <VEREDICTO>`). El informe
del revisor lo guarda un hook en `.agent-kit/revisor.txt` al terminar, y la ronda no se anota sin él
ni con un veredicto distinto del suyo. Con `NORMAS`, si al informe le falta una norma, tampoco: se
le pide al mismo revisor que lo repita entero, no se completa a mano. El kit
anota la ronda en el acuerdo y, salvo con RED, pone la marca sobre lo que vio el revisor. Con
RED la marca no se mueve, para que lo rechazado entre entero en la revisión siguiente. Lo
arreglado después entra en la rodaja siguiente, y **si cambió lo que hace el código que se
entrega, ese arreglo no lo ha visto nadie**: se pasa antes de archivar. Corregir pruebas o prosa
no obliga.

### Se revisa al cerrar cada tarea, no al final

Revisar al final significa revisar el cambio **entero**, y volver a revisarlo entero en cada
vuelta: el coste es «tamaño de lo revisado × número de rondas», y así los dos factores están
al máximo. Y un hallazgo al final llega cuando el contexto ya se perdió y cuando devolver una
cosa devuelve las que venían detrás.

No hace falta proceso nuevo: `tasks.md` ya trocea el trabajo. `rodaja.sh` recuerda dónde
acabó la revisión anterior —con un objeto de `git stash create`, sin tocar tu índice— y te
enseña lo que hay desde ahí. La primera rodaja siempre es la más grande; si una pasa de 400
líneas, el script avisa de que se está revisando tarde.

Con un matiz, que fija el revisor en [`agents/reviewer.md`](../agents/reviewer.md): **la rodaja
la define el compilador, no `tasks.md`.**

## 6. El juez de aceptación — *¿es lo acordado?* · opcional

```
/kit-acepta
```

Es el único paso del flujo que no es obligatorio. Cuándo merece pagarlo lo dice el propio
comando, `/kit-acepta`. Cuesta una ronda entera, así que conviene decidirlo al empezar.

Lee el `proposal.md`, el delta y lo entregado, y va **criterio por criterio**, cada uno con
evidencia (`fichero:línea`):

| veredicto | qué significa |
|---|---|
| **ACEPTADO** | todos cumplidos, con evidencia |
| **DEVUELTO** | falta algo. Dice qué, y para |
| **ACUERDO-ROTO** | hay criterios incomprobables, o el diff hace cosas que ningún criterio pedía |

Busca tres cosas a propósito: el requisito que se evaporó (recorre **la lista**, no el
diff), el requisito a medias, y lo que nadie pidió.

**Anota la ronda** con `rodaja.sh --juzgada <ruta> sí|no|pedido`: el kit escribe la línea al final
de `tasks.md`, con el veredicto del informe que guardó el hook y lo que dices de tus arreglos, si
cambiaron lo que hace el código. Es el contador de su tope, porque él empieza en blanco en cada
invocación; el detalle está en `/kit-acepta`.

### Por qué no basta con el reviewer

Este es un veredicto real, sobre un cambio que subía dos paquetes y adoptaba la cancelación
del trabajo en vuelo al desmontar una pantalla:

> El cambio **compila, pasa 144 tests y hace lo que hacía falta**. Y aun así rompió su
> propio acuerdo en dos sitios:
>
> 1. **Hizo lo que su «Fuera de alcance» prohibía.** Subir el `from:` de los tres
>    manifiestos no estaba autorizado. Y no fue capricho: era necesario —el resolutor de
>    Xcode se quedaba en la versión vieja—, pero eso es justamente el momento de volver al
>    acuerdo y renegociarlo por escrito.
> 2. **Un criterio escrito de forma incomprobable.** «Las pantallas que lanzan trabajo
>    largo» no dice cuáles.
>
> Ninguno de los dos fallos lo habría visto nada de lo que ya había: el compilador no opina
> de alcance, los 144 tests pasan, el linter de arquitectura está verde, y un reviewer
> mirando el diff habría dicho GREEN — porque el diff, en sí, es correcto.

El cambio no se revirtió: **se corrigió el acuerdo**, que era lo que estaba mal, y por
escrito. Esa es la dirección legítima. La prohibida es la contraria — retocar el acuerdo en
silencio para que encaje con lo entregado.

## 7. Archivar

```
/openspec-archive-change
```

Funde el delta en `openspec/specs/<dominio>/spec.md` y mueve la carpeta a
`openspec/changes/archive/<fecha>-<nombre>/`.

Si pasaste el juez, su veredicto manda: **no se archiva con ACUERDO-ROTO** —se corrige el
acuerdo primero, por escrito— **ni con un DEVUELTO del producto**, una pieza que no hace lo
acordado. Con un DEVUELTO que no es del producto y el presupuesto de rondas agotado, decides
tú: puedes archivar, y la deuda queda escrita en el acuerdo.

Y si arreglar lo que el juez señaló cambió lo que hace el código, pásalo por el revisor antes
de archivar: el juez pregunta si es lo acordado, no si rompe algo.

**Justo antes de archivar, cierra.** Si lo arreglado necesita otra pasada, pásala antes: cerrar
mueve la marca, y después la rodaja sale vacía.

```bash
bash "${CLAUDE_PLUGIN_ROOT}/scripts/rodaja.sh" --cierra openspec/changes/<nombre>
```

Cuenta lo que ha cambiado fuera de `openspec/` desde la última marca: lo que arreglaste después de
la última ronda. Si hay algo, lo anota en el acuerdo —`- Sin revisar al cerrar: N líneas ·
<ficheros>`— y pone la marca ahí, así que se archiva escrito y el cambio siguiente no lo arrastra.
Con un fichero nuevo sin stagear se niega, porque la marca no lo guardaría: stagea y vuelve a cerrar.
Y se niega mientras quede una `- Para el siguiente:` sin su cambio, porque archivada nadie la
volvería a leer: propón cada una como cambio nuevo, con `- Pedido a mitad de: <cambio> · <fecha>` y
la `- PRD:` del actual si la lleva, que espera tu aprobación; un cambio puede juntar varias si tocan
lo mismo, diciéndolo. Después, deja en cada línea `→ <cambio nuevo>`, un cambio que exista, activo
o archivado, y vuelve a cerrar.
Lo que no hace es decidir si esas líneas necesitaban otra pasada: eso lo sabe quien arregló, según
si su arreglo cambió lo que hace el código, y nada lo comprueba. El kit ha decidido no poner un
hook en el archivado. Si nadie cierra y el cambio siguiente aún no ha commiteado su propuesta, su
rodaja dice cuántas líneas quedaron sin revisar, en vez de traerlas.

Tu spec viva acaba de crecer. Dentro de seis meses, cuando alguien pregunte *«¿esto se
recarga al volver o no?»*, la respuesta está escrita, con la razón al lado.

## 8. Commit y cierre del ticket

Al intentar `git commit`, la puerta —un hook `pre-commit` de git que `/kit-verifica` dejó
instalado en el repositorio— comprueba la firma. Si algo fuera de `openspec/` cambió desde
que verificaste, bloquea y dice por qué, desde cualquier terminal y con cualquier forma de
escribir el comando. Archivar entre la verificación y el commit no obliga a verificar otra
vez: commitea el código y el acuerdo juntos.
Stagear, verificar y commitear van por separado, y la razón está en
[PIEZAS.md](PIEZAS.md#verificash--la-firma).

En el PR va el código **y** el cambio de `openspec/`. Quien lo revise lee el `proposal.md` y
sabe qué se acordó sin tener que reconstruirlo del diff. Cierras PROJ-482.

## Lo que espera del owner

Una prueba en tu teléfono, un despliegue, unos datos: lo que solo puedes hacer tú se escribe donde
`/kit-estado` lo lee, y es lo primero que enseña.

**Si es de un cambio, es una tarea de su `tasks.md`**, y el resultado va en una línea debajo:

```markdown
- [x] 6.1 Owner, en iPhone · Release: entra y sale de «Precios» tres veces; la lista no parpadea
      - Resultado: 2026-12-08 · iPhone 15 Pro · Release · bien
- [x] 6.2 Owner, en Realme: lo mismo
      - Resultado: 2026-12-08 · Realme 12 · falla: la lista sale en blanco → pedidos-2c-lista
- [ ] 6.3 Owner: despliega `sync-config`
```

- La tarea la escribe quien propone, con un dispositivo por tarea y solo las palabras que el resultado
  tiene que repetir: «iPhone · Release», no «el iPhone». Sin dispositivo si es otra cosa.
- El resultado lo escribes tú, o el agente con tus palabras: fecha, dispositivo y `bien`, `falla: <qué
  viste>` o `falla: <qué viste> → <cambio que lo arregla>`. Sin dispositivo, `hecho`. Si una parte va
  bien y otra falla, la falla va en su propio trozo: `bien el alta · falla: la lista en blanco`. Si se
  repite la prueba, otra línea debajo: manda la última.
- La tarea se marca `[x]` solo con su resultado. Pedirte la prueba no la cierra.

**La prueba en el teléfono la escribe [`/kit-telefono`](../commands/kit-telefono.md)**, como última
sección del `tasks.md`: una tarea por pantalla que el cambio construye o cambia y por teléfono de
`TELEFONOS`, en Release, y una por criterio que solo se ve en el dispositivo. Sale del acuerdo, y
sin `TELEFONOS` en `kit.conf` no se escribe. `/kit-ciclo` la pide al proponer; fuera del ciclo, se
pide con `/ios-agent-kit:kit-telefono <cambio>`, entero: con el cambio detrás, el corto no existe.
Cuando le cuentes lo que viste, anota tus resultados, y por cada falla abre un cambio del mismo PRD,
con `- Sale de la prueba: <cambio> · <tarea>`, que espera tu aprobación; tu resultado acaba en
`→ <ese cambio>`. `/kit-estado` avisa de un cambio con maquetas que no tiene
ninguna prueba en un dispositivo.

**Cuenta como contestada** si está marcada y su último resultado dice `bien` o `hecho`, sin ninguna
falla detrás, o `falla` con otro cambio que existe, activo o archivado, escrito con el nombre entero
de su carpeta, sin la fecha si está archivado. Una flecha al propio cambio no cuenta: la falla se
arregla en otro, ligado, que abre `/kit-telefono`. Cada palabra del dispositivo pedido tiene que
estar en el del resultado, y un simulador o un emulador solo vale si la tarea lo nombra. Mientras
falte alguna, la línea del juez de ese cambio dice «espera al owner».

**Si no es de ningún cambio, va en `openspec/pendientes-del-owner.md`**, una línea por pendiente, y
`[x]` cuando se haga. Lo de un cambio no se copia ahí:

```markdown
- [ ] 2026-12-01 · cargar los precios de solo secado · bloquea: nada
```

**Límites:** es texto. Nada comprueba que la prueba se hiciera, que el resultado diga lo bastante ni
que el código no cambiara después. Una tarea escrita de otra forma —«Pedir al owner que…»— cuenta
como del agente, y un resultado escrito de otra forma, como que no lo hay. Solo se ve la falla que
empieza un trozo, en minúscula: «bien, pero falla la lista» cuenta como bien, y «bien · fallaba, ya
no», como falla. Y nada impide archivar con algo tuyo sin contestar: con la tarea abierta, OpenSpec
avisa y sigue si se le confirma; marcada sin resultado, ni avisa. Un cambio archivado ya no sale en
`/kit-estado`.

## Un cambio que no toca código

Pasa más de lo que parece y es correcto. Ejemplo real: decidir si un login en vuelo debe
sobrevivir a su pantalla. La decisión fue **mantener el comportamiento actual**, así que no
hubo diff de código, solo un escenario nuevo en la spec con la razón al lado. Antes, ese
login se cancelaba por accidente, porque nadie miró el default de la dependencia. Después se
cancela por decisión. El comportamiento es idéntico; lo que cambia es que deja de ser una
casualidad.

## Cuando partes de un PRD

Un PRD es la entrada del `propose`, no su sustituto. Guárdalo en el repositorio —`docs/prd/`
sirve— y pásale la ruta en vez de pegarlo:

```
/openspec-propose "implementa docs/prd/login-biometrico.md"
```

El agente lo lee una vez, mira el código y escribe la propuesta. Que sea largo no estorba.

**El kit vigila la propuesta, no el PRD.** El digest de cada turno, el revisor y el juez miran
`openspec/changes/<cambio>/`; lo que esté en el PRD y no llegue a la propuesta, nadie lo exige.
Por eso el paso 2 sigue siendo tuyo, y aquí consiste en comprobar que la propuesta recoge el
PRD:

| en el PRD | en la propuesta |
|---|---|
| objetivos y motivación | el «Why» |
| lo que no entra | «Fuera de alcance» |
| criterios de éxito | criterios de aceptación, reescritos para poder comprobarse |
| historias de usuario | escenarios `WHEN`/`THEN` del delta |
| pantallas y su maqueta en cada estado | las líneas `- Maqueta:` y un criterio por cada una |

Un criterio vago del PRD —«que vaya más fluido»— tiene que salir en la propuesta como
pregunta o como algo comprobable. Si sale igual de vago, corrígelo ahí.

**Un PRD largo suele ser varios cambios.** El cambio es lo que se verifica y se revisa de una
vez; si el PRD cubre varias pantallas o capas, propón por trozos —`"de
docs/prd/login-biometrico.md, solo la sección 2"`— y que cada cambio cite el mismo PRD.

**Si tiene pantallas, trae su maqueta.** La forma de un PRD, con las marcas que lee el ciclo, está
en [`plantillas/prd.md.ejemplo`](../plantillas/prd.md.ejemplo). Cada pantalla se dibuja en cinco
estados —`con datos`, `vacío`, `cargando`, `error` y `teclado`—, con una línea por estado:
`- Maqueta: <pantalla> · <estado> · <ruta del PNG>`, desde la raíz. Si un estado no aplica, la línea
lo dice en lugar de la ruta, `no aplica: <motivo>`, salvo `con datos`, que lleva siempre la suya.
Guárdalas en `docs/prd/maquetas/`: dentro de la carpeta de PRDs no ensucian el árbol para el
ciclo. En ValetLavanderia, vacío, cargando, error y teclado costaron una corrección cada uno, por
construirse sin dibujar.

**Y el design system, primero.** Con `DESIGN_SYSTEM="docs/prd/03-design-system.md"` en `kit.conf`
—una o varias rutas—, el PRD que nombra cita al menos la maqueta de la que salen sus valores, todo PRD
dice `Pantallas:` (o `Pantallas: ninguna`), y ninguna pantalla se aplica antes que él. Un design
system hecho fuera de la serie vale si el fichero existe. Sin `DESIGN_SYSTEM`, el ciclo no mira
maquetas, salvo para decir que un PRD con pantallas lo necesita.

**No todo necesita PRD.** Para un arreglo pequeño basta una frase en el `propose`.

Escríbelo antes de abrir el cambio. Está fuera de `openspec/`, así que editarlo después de
verificar cambia el árbol y la firma deja de valer.

## En ciclo: una carpeta de PRDs

Con varios PRDs en `docs/prd/` (o en la carpeta que diga `PRDS` en `kit.conf`), `/kit-ciclo`
los resuelve uno a uno. Cada invocación da **un paso** —el que decide `ciclo.sh` leyendo el
disco— y lo anota en `openspec/ciclo.md`. Para encadenarlos:

```
/loop /kit-ciclo
```

Como el estado está en disco, da igual que el contexto se compacte o que retomes en otra sesión.

1. **Fase 1, propuestas.** Primero propone todos los PRDs pendientes, por orden de nombre, y
   para con `espera-aprobación`. Un PRD que repite un título `#` o `##` no se propone: el ciclo te
   enseña los títulos repetidos y para hasta que lo arregles. Uno al que le falta su maqueta
   tampoco, pero no frena a los demás: sale en «esperan maqueta:» con lo que le falta, pantalla por
   pantalla y estado por estado, y si no queda nada más que hacer, ni nada que espere tu aprobación
   o tus pruebas, el ciclo para con `espera-maqueta`.
2. **Tu parte.** Repasa cada propuesta como en el paso 2, y apruébala tecleando
   `/ios-agent-kit:kit-aprueba <cambio>…`, que escribe la línea y su entrada en la bitácora, o escribiendo tú
   `- Aprobado por el owner: AAAA-MM-DD` al final de su `proposal.md`. El agente no la escribe,
   aunque se lo pidas: te dirá que teclees el comando. El ciclo no aprueba nada solo.
3. **Fase 2, de uno en uno.** Aplica los aprobados con el flujo de siempre: verificar, comparar con
   la maqueta si hay pares, revisar con presupuesto, juez si está indicado o hay una diferencia
   aceptada, archivar y commit por la puerta. Dos rondas seguidas del revisor visual en BLOQUEA
   aparcan el cambio. Al empezar uno, el ciclo escribe `- En curso:` en su acuerdo, y mientras no
   esté archivado ni aparcado no empieza otro. Un PRD con `Depende de: <otro PRD>`, en una línea
   propia y sin negrita, espera a que el otro esté archivado, y uno con pantallas espera además al
   del design system.

   **Lo que espera de ti no se aplica en bucle.** Si a un cambio solo le quedan tus pruebas o tus
   tareas, escritas como en «Lo que espera del owner», el ciclo commitea su código sin archivarlo y
   no empieza otro cambio mientras espera: sigue proponiendo y auditando, y si no queda nada de eso
   ni nada que aprobar, para con `espera-owner` y la lista de lo que espera. Cuando contestas, el
   cambio vuelve a salir para cerrarlo y archivarlo. Si contestas con una falla, `/kit-telefono` abre
   el cambio ligado que la arregla, que espera tu aprobación. Una prueba escrita de otra forma no
   cuenta: el cambio sigue en curso, y la serie se queda esperando con él.
4. **Al resolver un PRD, una auditoría.** Con su último cambio archivado, y antes de proponer o
   aplicar nada más, el ciclo lanza `/kit-audita` —una vez para todos los PRDs que la piden— y
   apunta en cada uno su ronda:
   `- Auditado: AAAA-MM-DD · N hallazgos, A altos, M medias, E etiquetadas`. Lo que se arregla —los ALTA y las MEDIA reproducidas— entra como cambio del
   mismo PRD, con `- Corrige: ronda <n>`, propuesto para que lo apruebes; nunca como un PRD
   nuevo. Lo demás va a `openspec/deuda.md`, que el auditor lee la vez siguiente para no
   repetirlo. Al archivarse, un arreglo pide la ronda siguiente, pero desde la tercera ronda solo
   un ALTA o una MEDIA que pierde datos, cobra mal o es de seguridad abre cambio y pide otra. Dos
   rondas limpias seguidas, sin altos ni medias, cierran el área. Con algún alto en la última
   ronda, el ciclo para hasta que escribas `- Auditoría vista por el owner: AAAA-MM-DD` debajo de
   ella, o se lo pidas en el chat nombrando los PRDs. La regla entera está en `/kit-audita`. La
   primera vuelta tras instalar esta versión audita también los PRDs que ya tuvieras resueltos.

Si un cambio choca con algo que decides tú, **se aparca** y la serie sigue con el siguiente que
no dependa de él. Lo hecho va a un stash con nombre y el motivo, al acuerdo. Si ya esperó tus
pruebas, su código está commiteado y el stash no lo saca: el agente para y te lo dice. Si vuelves a
lanzar el ciclo sin decidir, el siguiente se construye encima. Qué aparca, y cómo, está en
`/kit-ciclo`. Para desaparcarlo, borra la línea `- Aparcado:` y recupera el stash.

La cabecera de cada entrada de la bitácora la da `ciclo.sh --entrada`, con la hora del reloj y no
la que recuerde el agente, y solo con una acción del ciclo. Si la última entrada sale sin hora,
fuera de orden o con otra acción, `ciclo.sh` lo avisa sin parar. Las de antes no las mira: son
historia, y no se reescriben.

El ciclo **no empuja ni saca versión**: al terminar tienes los commits en local y la bitácora con
lo que pasó en cada paso.

## Lo que corre de fondo sin que nadie lo pida

| hook | cuándo | qué hace |
|---|---|---|
| `UserPromptSubmit` | cada turno | reinyecta el acuerdo y las tareas pendientes |
| `SessionStart(compact)` | tras compactar | lo mismo — es justo cuando se pierden las reglas |
| `PreToolUse` | antes de cada `Edit`, `Write`, `MultiEdit`, `Bash` o `Skill` | rechaza que el agente escriba la aprobación del owner o lance `/kit-aprueba`, y le dice que la escribe el owner. Lo demás pasa sin decir nada |
| `PreToolUse` | antes de cada `Edit`, `Write`, `MultiEdit`, `NotebookEdit` o `Bash` | rechaza que el agente escriba el informe de un agente del kit, porque con él se marca la ronda: si lo copiara quien orquesta, fabricaría su propia prueba. Leerlo desde `Bash` también se rechaza: se lee con `Read`. Lo demás pasa sin decir nada |
| `PostToolUse` | tras cada `Edit`, `Write` o `MultiEdit` | pasa las reglas de `kit.conf` al fichero escrito y, si rompe una, se lo dice al agente en ese turno. Avisa, no deshace |
| `PostToolUse` | cuando un agente del kit entrega con `SubagentHandback` | aparta lo entregado, que es el informe: en modo automático, su último mensaje no lo es |
| `SubagentStop` | al terminar el revisor, el juez, el revisor visual o el auditor | guarda su informe en `.agent-kit/`, del que `rodaja.sh --revisada` y `--juzgada` leen el veredicto de la ronda |
| `pre-commit` de git | en cada `git commit` | lo bloquea sin firma válida. No es de Claude Code: lo instala `/kit-verifica` en `.git/hooks/` |

Su código corre fuera del contexto del modelo; lo que cuesta es lo que devuelven, y está
en [PIEZAS.md](PIEZAS.md#coste).

## Cuánto proceso pide cada cambio

No todo cambio necesita los seis pasos, y forzarlos es la forma más rápida de que la gente
deje de usar esto:

| tamaño del cambio | qué escribes | ¿conviene el juez? |
|---|---|---|
| menos de ~5 ficheros, alcance claro | **proposal + delta**. Salta `tasks.md` | no suele aportar: el revisor llega |
| varios ficheros, o toca varias capas | proposal + delta + tasks | sí, aquí es donde paga |
| el alcance creció a mitad | lo que ya tuvieras, **más la enmienda por escrito**; si es algo nuevo que pide el owner, va al siguiente salvo que lo nombre (paso 3) | sí, y por eso mismo |

Ninguna fila obliga: la columna dice cuándo aporta, no qué hay que hacer. Lo que **nunca** se
salta es el **«Fuera de alcance»** y el **delta de spec**, aunque el cambio sea de una línea.
Y no escribas números de línea en la prosa: caducan durante la propia implementación que los
cita. `grep` los encuentra siempre.

## Cuántas rondas merece esto

La tabla de arriba decide qué artefactos escribes. Esta decide **cuántas vueltas de revisor
pagas**, que es donde de verdad se va el coste. Decide por el **tipo del cambio**, que va en la
línea `- Tipo:` de su `proposal.md`: la escribe quien propone y tú la apruebas con el resto del
acuerdo, así que el presupuesto lo ves antes de aprobar.

| tipo | rondas del revisor | modelo | qué toca |
|---|---|---|---|
| **transversal** | 4 | opus | algo de lo que dependen todas las pantallas o todos los módulos —la navegación, la cáscara, el contenedor o la raíz de composición, la base común, las reglas de módulos, el build—, o rehace a la vez pantallas de varias features |
| **interfaz** | 3 | sonnet | lo que se ve o cómo se usa una pantalla o el design system, aunque traiga su lógica y sus datos |
| **dominio** | 2 | sonnet | reglas de negocio, datos, sincronización o servidor. Ninguna pantalla cambia de aspecto ni de navegación; un texto de error sí puede |
| **prosa** | 2, y prepárate para parar | sonnet | no toca código: reglas, `AGENTS.md`, docs, un prompt |

- **Si encajan dos, manda el de más rondas.** Un cambio que rehace una pantalla y toca la
  navegación de la base común es transversal: quien lo revisa tiene que mirar todas las
  pantallas.
- **El tamaño no cuenta.** Mueve el coste de una ronda mucho menos que el número de rondas, así
  que **acotar las rondas rinde más que acotar el alcance**.
- **Son rondas del revisor.** El tope del juez es otro eje y vive en `agents/aceptacion.md`. Las del
  revisor visual tampoco cuentan aquí: van aparte, en `/kit-compara`, con su propio tope: dos
  BLOQUEA seguidos.
- **La prosa no converge sola**: no hay tests que cierren nada, y cada arreglo reescribe la norma.
- **El modelo es el de la sesión que aplica, y solo se recomienda.** `ciclo.sh` lo dice en `aplica`
  y `/kit-ciclo` lo anota en la bitácora; lo eliges tú al abrir esa sesión. En `/loop`, la sesión no
  cambia de modelo entre vueltas: la recomendación sirve para abrir la siguiente. Los agentes del
  kit —revisor, juez, auditor y visual— van siempre en Opus.
- **Seguridad y dinero no son tipos: piden Opus sea cual sea el tipo.** Quien propone lo dice en una
  línea propia del `proposal.md`, `- Toca: seguridad`, `- Toca: dinero` o las dos separadas por
  coma, y lo apruebas con el resto. No mueve las rondas. Sin ella, un cambio de seguridad se
  recomienda en Sonnet: un fallo así lo cazó el revisor, con una ronda más.

Límite: las cifras salen de un solo proyecto, ValetLavanderia, medido el 2026-12-09 sobre 55
cambios. Son el percentil 75 de cada tipo, una cifra de partida: lo que la supere lo decides
tú, como abajo. El modelo se midió en un solo cambio de dominio, una vez con cada uno: Sonnet costó
un 44 % menos, con una ronda más del revisor.

### Qué hacer cuando se agote

**Para y decide tú.** Puedes pagar otra vuelta, partir el cambio, o archivar con la deuda
escrita en el acuerdo si lo que queda no es del producto (paso 7). Lo que no vale es seguir
por inercia. El tope del juez es lo mismo por el otro lado: él lo detecta desde dentro —dos
rondas sin cambiar lo que el código hace— y el presupuesto se declara antes, en el acuerdo,
con la cifra de su tipo y la línea que dice `/kit-revisa`. El kit anota cada ronda del revisor
al marcarla, avisa cuando una agota el presupuesto, y `/kit-estado` dice en cuál va cada cambio
y qué da su tipo.

## Los tres sitios donde decide un humano

Aprobar el acuerdo (paso 2); las decisiones de producto, que el agente deja escritas como
cambio activo y `openspec list` enseña; y los duplicados: extraer, o dejarlo con una razón.

## Lo que este flujo NO hace

No impide que el modelo alucine; no obliga a nadie a leer una skill (pone el texto delante,
no fuerza la lectura); y no defiende contra quien se lo quiera saltar: qué deja abierto la
puerta está en [PIEZAS.md](PIEZAS.md#la-puerta-de-commit--un-hook-de-git). Lo que sí hace:
frena el **error de proceso** —el modelo no miente, se olvida— y convierte la deriva en algo
visible y comprobable.
