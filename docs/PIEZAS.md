# Las piezas, una por una

Qué hace cada cosa, cuándo se dispara, y **qué no hace**. Esto último importa tanto como lo
primero: una pieza que promete más de lo que da es peor que no tenerla.

## Agentes

### `aceptacion` — ¿es lo acordado?

**Cuándo:** al final de un cambio, con `/kit-acepta`. No es obligatorio; cuándo merece pagarlo
lo dice el propio comando.

Lee el `proposal.md`, el delta de spec y lo entregado, y dictamina **criterio por criterio**
con evidencia (`fichero:línea`). Tres cosas que busca a propósito porque si no se escapan: el
requisito que se evaporó (recorre **la lista**, no el diff), el requisito a medias, y lo que
nadie pidió. Tiene un tope: dos rondas seguidas cuyos arreglos no cambian lo que el código
hace, y para, porque en prosa cada arreglo reescribe la norma y eso no converge solo.

**No hace:** estilo, arquitectura, ni calidad de código. Para eso está el reviewer. Y no
edita nada: si pudiera tocar el `proposal.md`, el fraude sería trivial.

### `reviewer` — ¿esto rompe algo?

**Cuándo:** al cerrar cada tarea, con `/kit-revisa`, y siempre antes de archivar.

Corrección, seguridad, o un requisito explícito del encargo. **Nada más.** Preferencias de
estilo y defensas para casos imposibles se mencionan en una línea como opcionales y no
bloquean: un revisor que reporta preferencias entrena a quien lo lee a ignorarlo.

Método: no lee el diff de arriba abajo, que solo encuentra erratas. Para cada cosa que el
cambio afirma, busca el caso concreto en el que la afirmación es falsa. Y para cada test
nuevo: *¿pasaría igual con el código roto?*

Eso no encuentra lo que nadie afirmó, así que mira siempre tres cosas más. En reglas de
dinero, permisos o borrado, la configuración equivocada o desfasada, y si en toda elección compite
también la opción por defecto, no aplicar nada. La configuración que trae el diff —`config.toml`,
manifiestos, plists—, como superficie de seguridad. Y el `catch` que no relanza ni deja rastro,
que es AMBER como mínimo aunque el proyecto aún no tenga registro de errores.

Consulta también la skill del kit de cada lenguaje que trae la rodaja, y solo esas:
`kotlin-compose` con `.kt`, `swift-swiftui` con `.swift`. Leída entera, son unos 12,6 KB más de
contexto por ronda con Kotlin y 4,1 KB con Swift. Una regla suya incumplida es hallazgo si rompe
algo —en KMP, lo que las dos plataformas necesitan copiado en cada una en vez de en `commonMain`;
una cancelación tragada—, y opcional si es de nombres o de forma. Donde la skill y el proyecto
discrepen, gana el proyecto. **Límite:** la consulta, pero no siempre entera: a veces busca en ella
con un `grep` lo que necesita, y con un fallo evidente puede dar su veredicto sin haber leído nada
suyo.

Y una segunda pregunta, acotada a su rodaja: **¿saca una regla de negocio de su capa, o incumple una
norma escrita?** Si lo mete o lo toca la rodaja, es AMBER como mínimo; lo que ya estaba fuera es del
auditor. El criterio de qué es negocio y qué es presentación, con un ejemplo de cada lado, vive solo
en `agents/reviewer.md`. Si el proyecto declara `NORMAS` en `kit.conf`, el revisor las lista con
`reglas.sh --normas` y su informe trae un bloque `NORMAS:`, una línea por norma: `cumple`, `incumple
· fichero:línea · qué` o `no aplica`. Sin `NORMAS`, una línea que dice que no revisó normas.
Un hook guarda ese informe al terminar (`informes.sh`), y `/kit-revisa` marca la ronda con él
(`--revisada`, en `rodaja.sh`). **Límite:** el bloque
dice de qué respondió, no que acertara: un `no aplica` puede tapar una norma que la rodaja sí
tocaba.

Y las líneas `Contraste:` del `design.md` del cambio, y las de la doc de arquitectura si la rodaja la
toca (ver `doc-paquetes.sh`): abre el fichero de la referencia que cita cada una y comprueba que dice
eso. Una que la referencia contradice es hallazgo, AMBER como mínimo; un desvío escrito, con lo que
se pierde, no lo es. **Límite:** no busca la línea que falta, que es del auditor; abre solo los
ficheros citados; y de una referencia que no está en la máquina dice que no pudo comprobarla.

Veredicto `GREEN` / `AMBER` / `RED`. **RED exige reproducción**, o no es RED.

### `auditor` — ¿qué hay que nadie ha mirado?

**Cuándo:** con `/kit-audita`: al terminar una serie de cambios, o cuando quieras saber qué hay
que nadie ha mirado. `/kit-ciclo` lo lanza solo al resolver cada PRD. No en cada tarea ni en cada
cambio, porque lee el repositorio entero.

El revisor ancla su búsqueda en lo que afirma el cambio, y el juez en lo acordado: ninguno ve lo
que el acuerdo omite, la configuración que nadie leyó como código, ni lo que se forma entre
cambios. El auditor tiene otro alcance —el repositorio entero, con contexto fresco— y otro
mandato. Antes de leer corre `reglas.sh`. Después convierte en una lista las reglas escritas del
proyecto (`AGENTS.md`, `CLAUDE.md`, su doc de arquitectura) y, debajo, las de la skill del kit de
cada lenguaje del repositorio, sin las de nombres y forma y con las del proyecto por encima donde
discrepen; y comprueba cada una sobre todo el código. Y busca seis clases de problema: ciclos de
vida sin dueño, errores tragados, la configuración como superficie de seguridad, el dinero y los
datos con la configuración equivocada o desfasada, la deuda anotada en los acuerdos archivados que
los cambios siguientes han ido empeorando, y las decisiones que no dicen la verdad de su referencia.

Esa sexta, solo si `kit.conf` declara `REFERENCIAS`, sobre la doc de arquitectura: cada línea
`Contraste:`, cada «igual que» una referencia escrito en prosa, y cada decisión sin línea que nombra
un tipo que la referencia también declara. Abre para eso los ficheros que necesita cada decisión, no
la referencia entera, y no la audita. Una igualdad que la referencia contradice es MEDIA, porque todo
lo que se revisa después se mide contra ella; un desvío sin decir, BAJA; y uno escrito y cierto no es
hallazgo. Una referencia que no está en la máquina va a «Lo que no pude mirar».

Devuelve hallazgos numerados por gravedad —ALTA, MEDIA, BAJA—, cada uno con `fichero:línea` y el
caso que lo rompe, con lo no reproducido marcado como hipótesis. Una MEDIA lleva además su clase,
si la tiene: `[datos]` si pierde o pisa datos, `[cobro]` si cobra mal y `[seguridad]` si deja
entrar, leer o salir lo que no debe. Cada una, con su ejemplo y su frontera, está en
`agents/auditor.md`, y no depende de la ronda, que el auditor no sabe. Lee también
`openspec/deuda.md`, lo que otras auditorías dejaron sin arreglar: lo que ya está ahí no lo
numera ni lo cuenta, salvo que haya crecido o que ahora lo reproduzca, y de cada línea abierta dice
si sigue. Su última línea es `AUDITORÍA: N hallazgos · A altos · M medias · E etiquetadas`, y
cuenta solo lo numerado. Qué abre un cambio y qué va a la deuda lo decide `/kit-audita` con esas
cifras.

Una regla escrita incumplida sin daño hoy es BAJA en uno o dos sitios de producción, y **MEDIA en
tres o más, o en los tests**: tres sitios ya son precedente, y en los tests la regla rota esconde
otras. Con `NORMAS`, cada norma es una línea de su lista, con cuántos sitios la incumplen hoy y
cuántos decía su línea de `deuda.md`, y el hallazgo de una norma empieza por `<número>: N sitios`
para que la auditoría siguiente compare. Una norma que la doc del proyecto asigna al revisor y no
está en `NORMAS` sale como que no la comprueba nadie.

Y de cada regla del proyecto dice **quién la comprueba**: una `regla` o un `paso` de `kit.conf`, por su
nombre; un test; el compilador; o nadie, y entonces si se podría comprobar buscando texto o es de
juicio. Para la que se podría buscar, propone la línea `regla` ya escrita, probada con `reglas.py`
sobre el código de hoy y con cuántos casos da. No toca `kit.conf` ni la cuenta como hallazgo: activarla
la decide el owner. **Límite:** si un texto basta es juicio del auditor, y cero casos hoy no quita un
falso positivo mañana.

**No hace:** editar nada —tampoco `deuda.md`, que escribe quien cierra la auditoría—, ni dar
veredicto de commit ni bloquear: informa, y decide el owner. Y no juzga el cambio en curso, que es
cosa del juez. **Lo que cuesta:** como varias rondas del revisor, y crece con el repositorio, no
con el cambio, y con los ficheros de las referencias que nombran sus decisiones.

**Límites declarados:**
- La etiqueta es juicio del auditor, y lo que la lee no la juzga. Una de menos manda a la deuda,
  desde la tercera ronda, una MEDIA que pierde datos; una de más mantiene viva un área. Lo vigila
  la pareja de evals de la etiqueta.
- La etiqueta no sube la gravedad: un BAJA que pierde datos va a la deuda en cualquier ronda.
- Casar una línea de la deuda con su hallazgo es leer. Con otra redacción, o con el fichero movido,
  sale como nuevo: la deuda gana una línea repetida, o se propone un arreglo que el owner ya había
  aplazado y que puede borrar.

### `visual` — ¿es su maqueta?

**Cuándo:** con `/kit-compara`, entre verificar y revisar, en todo cambio para el que `capturas.sh`
da algún par: los de las pantallas con maqueta que crea y los de las aprobadas que toca.

Abre la maqueta y la captura de cada par y recorre la maqueta de arriba abajo, elemento a elemento.
**Bloquea** lo que cambia qué hay: falta, sobra, el orden o el texto. **Avisa** de lo que cambia
cómo se ve: color, tamaño o espacio. Ignora la barra de estado del sistema, la familia de la letra
y el formato de la imagen. Un par `sin captura`, `vieja` o `ambigua`, y una pantalla del propio
cambio sin `- Vista:` que exista, bloquean sin abrir nada. Las `- Diferencia aceptada:` del
`proposal.md` las lista aparte y no las cuenta. Acaba en
`VISUAL: BLOQUEA | AVISA | COMO-LA-MAQUETA · N pares · B bloqueos · A avisos`. Es `opus`.

**No hace:** medir colores ni distancias, ni juzgar el comportamiento, que es la prueba del owner en
su teléfono. No edita nada: la ronda la anota `/kit-compara` con `capturas.sh --comparada`.

**Límites declarados:** un detalle pequeño —un icono, una línea de borde— puede escapársele a una
imagen de 390 × 844, que el modelo ve en unos 434 tokens: bloquea lo que se ve a simple vista. Sin
umbral, dos tonos que no distingue no son un aviso. La referencia es siempre la maqueta: lo aprobado
no se guarda, y la regresión entre versiones es un `paso` del proyecto.

## Comandos

Aquí van por su nombre corto, que el menú completa. Para escribirles algo detrás hace falta el
entero, `/ios-agent-kit:kit-aprueba <cambio>`: con argumentos, Claude Code no reconoce el corto. En
el menú, Tab lo deja escrito; Intro lo lanza sin argumentos (medido el 2026-12-17).

| comando | qué hace |
|---|---|
| `/kit-init` | prepara el proyecto, Swift o Gradle: OpenSpec, `kit.conf` (en Gradle, desde el bloque KMP de la plantilla, con `JAVA_HOME` fijado, y con sus reglas de texto propuestas y probadas), reglas, y en `.gitignore` lo que el build genera y todavía no está cubierto. En Gradle propone además Konsist, para lo que una regla de texto no ve. Y propone el CI que corre la misma verificación: lee con `gh`, solo leyendo, si la rama puede exigir su check, y dice qué camino toca (ver «La puerta de commit»). Y propone un `Explore` en Haiku, `plantillas/Explore.md.ejemplo`, que en el proyecto sustituye al de serie de Claude Code en las búsquedas. Escribe cada una de esas tres cosas solo con tu sí. Al proponer cada regla de texto cita la frase de tus docs que comprueba, sin editarlas, y propone `ARQUITECTURA` si nombran una doc así. Y pregunta qué proyectos sigue este: con lo que confirmes escribe `REFERENCIAS` en `kit.conf`, y la regla `design` de `openspec/config.yaml` pide la línea `Contraste:` (ver `doc-paquetes.sh`) |
| `/kit-verifica` | build, tests y duplicados, firmado contra el árbol que se verificó, con el toolchain que lo corrió y los límites que declare el proyecto |
| `/kit-duplicados` | busca lógica repetida, a demanda — **todos** los grupos, también los preexistentes |
| `/kit-doc` | dónde está la doc de los proyectos cuya arquitectura sigues y la de los paquetes de los que dependes (rutas resueltas) |
| `/kit-compara` | entre verificar y revisar, lanza el revisor visual sobre cada pantalla con maqueta que el cambio crea o toca —también una aprobada que no cita—, y anota su ronda con `capturas.sh --comparada`. Con BLOQUEA, se arregla o el owner acepta la diferencia, y se compara otra vez: dos BLOQUEA seguidos como mucho. Tras la última ronda del revisor, y otra vez antes de cerrar, de nuevo si quedó sin comparar; y con una diferencia aceptada, `/kit-acepta`. Sin `CAPTURAS`, no hay nada que comparar |
| `/kit-revisa` | lanza el revisor sobre la **rodaja** pendiente, no sobre el cambio entero |
| `/kit-acepta` | lanza el juez de aceptación, y dice cuándo merece la pena |
| `/kit-audita` | lanza el auditor sobre el repositorio entero, y dice lo que cuesta. Informa; no bloquea |
| `/kit-ciclo` | da el siguiente paso de una serie de PRDs —proponer, esperar tu aprobación, aplicar uno o auditar lo resuelto— y lo anota en la bitácora. Al aplicar, recomienda el modelo de la sesión según el tipo del cambio, sin cambiarlo. Se encadena con `/loop` |
| `/kit-aprueba` | aprueba los cambios que nombras: escribe la línea en su `proposal.md` y, en un ciclo, su entrada en la bitácora. Lo tecleas tú, no el agente: ver sus límites |
| `/kit-telefono` | la prueba en tu teléfono de un cambio: escribe qué mirar, en Release y sacado del acuerdo, como última sección de su `tasks.md`; con lo que viste, anota tus resultados y abre un cambio ligado por cada falla. Necesita `TELEFONOS` en `kit.conf` |
| `/kit-estado` | cómo estamos: lo que espera de ti, lo primero; lo que queda sin guardar, los cambios activos con sus rondas, si toca juez y lo que pidió el owner a mitad sin su cambio, la firma, el tamaño de las reglas escritas, los duplicados y la versión del kit. Al instante y sin compilar |

## Scripts

### `verifica.sh` — la firma

Corre lo que diga tu `kit.conf` y escribe `.agent-kit/verificacion.txt` con el `sha256` de una
**foto del árbol de trabajo**, la que hace git con `write-tree` sobre un índice propio. Así
entra lo que git sabe y un script no: submódulos, enlaces simbólicos, permisos y cualquier
nombre de fichero. Fuera, `openspec/` y `.agent-kit/`. El índice del caché vive en
`~/.cache/ios-agent-kit/`, fuera de tu repositorio, y cuesta unas décimas de segundo por foto.
Si el árbol no se puede fotografiar —un fichero sin permiso de lectura, un filtro de
`.gitattributes` sin instalar— **no se firma nada** y la verificación sale con «no pude mirar». Cuatro modos: verificar y
firmar, `--informe` (imprime sin volver a correr), `--comprueba` (¿la firma es de este árbol,
de una verificación verde, y el índice no lleva otra cosa?) y `--externos` (abajo).

**La foto se toma dos veces**, antes y después de correr los pasos. Si difieren —otra sesión
editó algo, un paso reescribió un fichero— la verificación sale en rojo y el informe nombra
las rutas: lo que hay al terminar no es lo que los pasos vieron. Un fichero que un paso
genera siempre va en `.gitignore`.

**El veredicto se lee de la cabecera de la firma**, que acaba en la primera línea en blanco.
Debajo va el informe, que copia la salida de los pasos que fallan y no decide nada. La cabecera
empieza por `empezado:`, la hora en que arrancó la verificación: lo que los pasos dejan fuera del
árbol, como una captura, y es anterior, no lo hizo esta verificación. Lo lee `capturas.sh`.

**La firma dice su alcance.** La cabecera lleva `toolchain:` —el compilador del PATH, el Xcode
seleccionado, y un aviso si el del PATH no es el de Xcode— y `limites:`, según si tu
`kit.conf` define `LIMITES`. En un repositorio Gradle, `toolchain:` dice además el JDK —el de
`JAVA_HOME`, o si no el del `java` del PATH, y avisa si los dos difieren—, el Gradle del wrapper y
el Kotlin del catálogo de versiones, leídos de ficheros, sin ejecutar `gradlew` ni `java`. El JDK
que nombra puede no ser el que compila: `org.gradle.java.home` y `jvmToolchain` eligen otro sin
que se vea desde fuera de Gradle. Los límites salen en el informe y en `/kit-estado`; el toolchain
sale además en `--comprueba` y en el digest de cada turno: «verificado» significa «esto pasó
aquí», no «esto pasa».

**Los pasos externos se cuentan, no se ejecutan.** Lo que necesita red o credenciales se declara
en `kit.conf` con `paso_externo`. La verificación de siempre no lo ejecuta, y la cabecera lleva
una línea `externos:` —`1 declarado · nunca ejecutado`, o `· última vez <fecha>, verde, sobre este
árbol`—, que el informe repite y que el revisor y el juez nombran si no dice «verde, sobre este
árbol». Los ejecuta `verifica.sh --externos`, que apunta en `.agent-kit/externos.txt` cuándo, con
qué resultado y la huella del árbol, sin tocar la firma; esa huella es la que dice «sobre este
árbol» o «sobre otro». Si el árbol cambia mientras corren, lo apunta así, y la línea dirá «sobre
otro árbol». La línea se escribe al firmar: un `--externos` posterior no la cambia hasta la
verificación siguiente, y hasta entonces `--informe` enseña la de antes, aunque el nuevo saliera
en rojo. `kit.conf` comparte el shell con el kit: lo que ejecuta y cuenta los pasos lleva prefijo
del kit, pero las rutas no —como las de la firma—, y un `kit.conf` que use `EXTERNOS_TXT` para lo
suyo hace que `--externos` escriba en su fichero. No bloquean ni entran en `--comprueba`. Con `--externos`,
`verificaciones()` corre con `paso` mudo: lo que haga fuera de un `paso` se ejecuta también.

**Avisa si las reglas escritas pasan de su tope**, con una línea por fichero y tope: la medida y el tope.
No cambia el resultado, la firma ni la puerta. Mide dos cosas:

| qué | tope | de dónde sale |
|---|---|---|
| lo que se carga en cada sesión: `CLAUDE.md`, `.claude/CLAUDE.md`, `AGENTS.md` y lo que importan con `@`, hasta cuatro saltos | 200 líneas o 25 KB (25 600 bytes) por fichero | la [guía de Claude Code](https://code.claude.com/docs/en/memory): menos de 200 líneas por fichero, y 25 KB, que es lo que aplica a `MEMORY.md`. Importar no abarata: lo importado se carga igual |
| las docs que declare `ARQUITECTURA` en `kit.conf`; sin ella, ninguna | 50 KB (51 200 bytes) por doc | lo que da un [`Read` sin paginar](https://code.claude.com/docs/en/tools-reference), 25 000 tokens, a los 2,3 bytes por token medidos en dos docs en español (2026-12-09), con un 12 % de margen |

Los topes son fijos: uno que el proyecto puede subir se sube. Lo que recomienda el kit es sacar de ahí
el inventario de lo que existe hoy, que ya lo dice el código y no tiene por qué cargarse en cada
sesión; qué se recorta lo decide el owner. **Límites:** de lo que se carga en cada sesión solo mide lo
que git sigue, así que no avisa de los `AGENTS.md` que se importan desde `.build/checkouts`, ni de un
fichero nuevo hasta que se stagea. No mira `.claude/rules/`, `.claude/AGENTS.md`, `CLAUDE.local.md` ni
los de subdirectorios. Mide `AGENTS.md` aunque `CLAUDE.md` no lo importe, y entonces Claude Code no lo
carga. Y los dos que declara `reglas_sobre_tope` en `lib-kit.sh`: una doc importada y en `ARQUITECTURA`
sale dos veces, y un fichero que no es UTF-8 puede perder sus imports.

**Se firma el árbol, y el índice se comprueba aparte.** Son dos preguntas distintas: «¿es
este el árbol que se probó?» la responde el sha; «¿lleva el índice algo que no es ese árbol?»
la responde una lista de rutas —las stageadas cuyo contenido no es el del árbol—. Las dos
hacen falta: sin la primera, editar después de firmar pasa desapercibido; sin la segunda,
stagear algo y devolver el fichero a su contenido anterior deja la huella igual mientras
`git commit` a secas se lleva el índice.

**Y al firmar instala la puerta de commit** (abajo), para que la firma se exija de verdad.

**La norma que hay que saberse:** lo que invalida la firma es tocar el árbol —editar, crear o
borrar—, no stagear.
Stagear lo que ya se verificó no la invalida —acercar el índice al árbol solo puede hacer que
el commit lleve **más** de lo probado—, así que hacerle caso al aviso de árbol sucio ya no
cuesta otra verificación, y `git commit -am` pasa mientras no hayas editado nada después de
firmar. Lo que sí bloquea: tocar el árbol tras firmar —crear un fichero nuevo incluido, que
antes se colaba— y tener stageado un contenido distinto del árbol. Esto último el informe lo avisa al firmar, como índice divergente, y la puerta lo
rechaza nombrando las rutas. Lo que queda abierto, y el informe avisa como árbol sucio, es lo
contrario: commitear **menos** de lo verificado.

**`openspec/` queda fuera de la huella**, porque es el acuerdo y no lo que se compila, y el
flujo escribe ahí justo después de verificar: marcar la última tarea, anotar la ronda,
archivar. Nada de eso invalida la firma, así que se commitea todo junto sin volver a
verificar. La firma sigue siendo del diff contra `HEAD`, así que deja de valer cuando un
commit se lleva el código firmado: después, un commit que solo toque `openspec/` pide otra
verificación, como antes.
**Límite declarado:** lo que vive en `openspec/` no queda firmado; si tu `kit.conf` verifica
algo de ahí —un `openspec validate`—, un cambio posterior en ese directorio no lo invalida.

**Límite declarado:** `verifica.sh` **ejecuta** tu `kit.conf` (lo carga con `.`). Verificar
es correr código del repositorio en el que estás; sobre un repositorio clonado de fuera,
`kit.conf` es código que no has leído.

**Límite declarado:** un paso sale igual con el `bash` 3.2 de macOS que con bash 5, salvo en las
diferencias conocidas. Si llamas a `paso` en una condición —`if`, `while`, `!`, o delante de un `||` o
un `&&`—, bash 5 apaga ahí el `set -e` de una función tuya, y si falla a medias sale en verde. Un
`[[ … ]]` o un `(( … ))` que falla no para un `set -e` con 3.2, y con 5 sí: usa `[ … ]`. Y en `reglas()`,
con 3.2, no cuentan como fallo ni esos dos ni un `( … )`. Con `set -E`, un `trap … ERR` tuyo actúa
dentro de cada paso, y el paso sale con lo que el trap deje: acábalo en `exit 1`. Uno que acaba con
éxito puede dejarlo en verde, y con 3.2 también un `exit` o un `return` sin código detrás de un `echo`.

**Códigos de salida:** `0` verde · `1` hay pasos en rojo, sea cual sea cuántos · `3` **no
pude mirar** (no hay `kit.conf`, o no define `verificaciones()`). Confundir los dos últimos
hace que un gate roto parezca un proyecto roto. El recuento de pasos vive en el informe y en
la línea `resultado:` de la firma.

### La puerta de commit — un hook de git

**Cuándo:** en cada `git commit` del repositorio, lo lance quien lo lance. Es un hook
`pre-commit` de git, no un hook de Claude Code: lo escribe `verifica.sh` cada vez que firma
—también cuando sale en rojo—, en `.git/hooks/pre-commit`, con las mismas definiciones de
huella y de divergencia que usa la firma. Comprueba lo que comprueba `--comprueba`: firma del
árbol que se va a commitear, resultado verde, y un índice que no lleve otra cosa. Si no, el
commit no se crea y el mensaje dice qué hacer, nombrando las rutas cuando el problema es el
índice.

Por eso no importa desde dónde ni cómo se escriba el comando —`git -C`, un `cd ~/…`, un
`bash -c`, otra terminal—: git lo ejecuta en el repositorio del commit y no hay nada que
adivinar.

**Si tu repositorio ya tiene un `pre-commit`** que no es del kit, o usa `core.hooksPath`, la
verificación no lo toca: deja el hook del kit en `.agent-kit/pre-commit` y el informe dice la
línea que hay que añadir al tuyo (`bash .agent-kit/pre-commit`). `/kit-estado` dice en qué
situación está.

**Si el repositorio deja de tener `kit.conf`, el hook se abre:** ya no usa el kit, y un hook
que sobrevive a desinstalarlo no puede convertirse en un muro. Para retirarlo del todo, borra
`.git/hooks/pre-commit` y `.agent-kit/`.

**Límite declarado:** frena el **olvido**, no a quien se lo quiera saltar. `--no-verify`, un
git que no lea los hooks del repositorio, y los commits que git crea sin pasar por
`pre-commit` —merge, revert, cherry-pick, rebase— se la saltan, y eso no se puede cerrar desde
dentro de la misma máquina.

**Fuera de la máquina: el CI.** `/kit-init` propone `plantillas/ci-kit-verifica.yml.ejemplo`, un
workflow con un job `kit-verifica` que corre el `verifica.sh` del kit, en su versión, en cada push y
cada pull request a la rama principal. No corre los `paso_externo`, y su firma se queda en el
runner: no sustituye a la local, que es la que mira esta puerta. Que el CI **bloquee** no depende
del kit, sino de GitHub:

- **Camino A, con protección de rama.** La rama principal exige el check `kit-verifica`, sin
  excepción para los administradores, y los cambios llegan por pull request. El CI es entonces el
  sitio que nadie se salta. Con un límite: lo que exige lo dicen el `kit.conf` y el workflow del
  propio pull request, así que uno que los cambie cambia lo que se mira. Se ve en su diff, y que
  alguien lo revise antes de fusionar es cosa de las reglas de GitHub, no del kit.
- **Camino B, sin ella.** El CI marca en rojo, a la vista de todos, el commit con algo roto, pero no
  impide el merge ni el push. Lo que bloquea sigue siendo esta puerta, con sus límites de arriba y
  uno más: no existe en una máquina donde no se ha corrido `/kit-verifica`, porque la instala la
  verificación.

La protección de rama está en los repositorios públicos con cualquier plan, y en los privados con
Pro, Team o Enterprise: https://docs.github.com/en/rest/branches/branch-protection. El kit no protege
la rama ni escribe nada en GitHub: es configuración del repositorio y la decide el owner.

**Qué activar al pasar a un plan con protección**, en GitHub, en la configuración del repositorio,
para la rama `main`:

1. proteger `main` con una regla de protección de rama;
2. exigir que pasen los checks de estado, y elegir `kit-verifica`;
3. exigir pull request antes de fusionar, para que el check corra antes de que el cambio entre;
4. activar «Do not allow bypassing the above settings», para que tampoco se lo salten los
   administradores;
5. comprobarlo sin escribir nada: `gh api repos/<dueño>/<repo>/branches/main` da `protected: true`
   y `kit-verifica` en `protection.required_status_checks.contexts`. Es la misma lectura que hace
   `/kit-init`.

### `inyecta-contexto.sh` — contra la deriva

**Cuándo:** en cada turno (`UserPromptSubmit`) y tras cada compactación.

**El kit tiene siete hooks de Claude Code, y dos llaman a este script.** Los otros son el de
`PostToolUse` que corre las reglas al escribir, el de `PreToolUse` que guarda la aprobación del
owner y los tres de `informes.sh`, que guardan el informe de cada agente del kit y no dejan
escribirlo (todos, abajo). Cada uno existe porque resuelve un fallo observado, no por simetría. Uno
nuevo tiene que traer escrito el fallo que lo motiva.

Inyecta cinco cosas y ninguna más: de qué repositorio habla —el plugin se instala para el
usuario, no para un proyecto, así que no es un dato gratis—, las reglas que ningún linter
puede comprobar, el cambio OpenSpec activo con sus tareas pendientes y su «fuera de alcance»,
qué dependencias traen reglas propias, y si la firma de verificación corresponde al árbol
actual. La de las dependencias solo aparece si las hay.

**Con varios cambios activos no afirma el acuerdo de ninguno:** los nombra con su recuento de
tareas y dice que el acuerdo de la sesión es el del cambio en el que se trabaja. No recibe nada
que le diga cuál es, y las tareas o el «fuera de alcance» de otro cambio, puestos delante en
cada turno, se leen como propios.

**Por qué así:** contra la deriva no sirve obligar a releer una skill: el modelo cree que se
acuerda y no relee. Sirve que el texto esté delante **otra vez**, y que sea **corto**.

**Las dependencias que anuncia son las de tu repositorio**, no las de la máquina. Se acotan
por el nombre de la carpeta del repo contra el `<Proyecto>-<hash>` de DerivedData. Es una
heurística con un límite que no es seguro: si tu `.xcodeproj` se llama distinto de la carpeta
que lo contiene, el hook calla en vez de anunciarte las de otro; pero un proyecto que se llame
como el tuyo más un guion (`spm` y `spm-pro`) todavía se cuela. La lista completa vive junto a
la función, en `scripts/lib-kit.sh`.

**Lee entradas de cualquier tamaño:** un prompt de varios MiB también recibe el acuerdo. Lo que no
cabe en el segundo de la lectura —unos 2,5 MiB por tubería en macOS— llega vacío, y entonces
declara `UserPromptSubmit`, aunque la entrada fuera de un `SessionStart`. Se probó dándole la
entrada al script, no en una sesión real.

**Lo que cuesta:** el recorrido que busca las dependencias se hace una vez al día y tarda una
fracción de segundo; el resto de turnos leen el caché, que vive en `~/.cache/ios-agent-kit`,
fuera de tu repositorio.

### `rodaja.sh` — qué queda por revisar

Guarda dónde acabó la última revisión —un objeto de `git stash create`, sin tocar índice ni
working tree— y enseña lo que ha cambiado desde ahí **en el cambio que se revisa**, con sus
tareas cerradas desde entonces. El cambio se le pasa por su ruta (`rodaja.sh
openspec/changes/<nombre>`); sin ruta usa el único activo, y con varios los nombra y para.

La rodaja no empieza antes del principio de ese cambio —una marca más vieja no se usa— y no
vuelca `openspec/`, que es acuerdo: ni los cambios ni las specs que deja un archivado. Es la
misma frontera que la firma, y tampoco vuelca `.agent-kit/` ni un `.claude/` sin trackear; uno que
está en git sí, con sus permisos y sus hooks. El principio se conoce
cuando la propuesta ya está commiteada; mientras no lo esté, la rodaja va desde la marca, salvo que
después se haya commiteado el archivado de otro cambio. Entonces empieza en ese archivado, y de lo
anterior solo dice cuántas líneas quedaron sin revisar, de qué cambio y en qué ficheros. Con
`--entregado <cambio>` da el cambio entero,
planificación y ficheros nuevos sin trackear incluidos, que es lo que necesita el juez:
`git diff main...HEAD` está vacío cuando se le invoca, porque el commit es posterior al juicio.

`--revisada <cambio> <VEREDICTO>` cierra una ronda: exige el veredicto del revisor, anota
`- Ronda N del revisor: <VEREDICTO> · acuerdo <huella>` en el `tasks.md` del cambio —o en su
`proposal.md` si no lo lleva—, dice en qué ronda va contra el presupuesto declarado y, salvo con
RED, mueve la marca. La huella es la del acuerdo sin la lista de tareas ni las líneas que anota el
kit o quien orquesta —rondas, presupuesto, cierre, visual y `- Para el siguiente:`—, y es lo que usa
`/kit-estado` para saber si el acuerdo cambió después de la primera ronda. La línea `- Tipo:` sí
cuenta: cambiar el tipo después de la ronda 1 es cambiar el acuerdo, y añadirlo también, aunque el
alcance siga igual.

Si el `proposal.md` lleva `- Tipo:`, `--revisada` lee la cifra de ese tipo de la tabla de
[FLUJO.md](FLUJO.md#cuántas-rondas-merece-esto), sin copiarla (`rondas_del_tipo`, en `lib-kit.sh`),
y la sugiere sin suponerla: sin línea de presupuesto sigue diciendo que no hay, y añade cuántas da
su tipo y cómo escribirlo; un tipo que no está en la tabla lo dice, sin sugerir nada. En la ronda 1,
si el presupuesto no es el de su tipo, lo dice; después no lo repite, porque suele ser decisión del
owner. No bloquea nada. **Límite:** lee la tabla por su forma —primera celda en negrita con el tipo,
la cifra abriendo la segunda—; si cambia, la sugerencia calla y dice, en falso, que el tipo no está
en la tabla; su banco, que lee la tabla real, se pone en rojo antes de publicar. Y con presupuesto declarado, un tipo que no está en la tabla no se dice en la ronda
1: solo lo dice `/kit-estado`.

`--revisada` lee el informe que guardó el hook en `.agent-kit/revisor.txt`, en todo proyecto, y no
anota la ronda ni mueve la marca si falta, si su sha256 no es el de su cabecera, si su `VERDICT:` no
es el que se le pasa o si otra ronda del cambio ya citó su huella. Si el proyecto declara `NORMAS`,
tampoco si le falta la línea de una norma de `reglas.sh --normas`, si un `incumple` no trae
`fichero:línea` o si hay un `incumple` con GREEN, y la ronda lleva `· normas: N, M incumple`. Acaba
en `· informe <huella>`, los 8 primeros del sha256. `--informe` ya no existe: se rechaza diciendo
por qué. `--juzgada <ruta> sí|no|pedido` hace lo mismo con `.agent-kit/aceptacion.txt` y escribe la
línea del juez, `- Ronda N del juez: <veredicto del informe> · comportamiento: … · informe
<huella>`. **Límites:** comprueba la forma, no que un `cumple` sea verdad; no sabe de qué cambio es
el informe; si el proyecto renumera sus normas, las rondas viejas citan números viejos; un
`fichero:línea` con espacios en la ruta no se reconoce, y la ronda no se anota; una línea de ronda
escrita a mano se cuenta, aunque no cite informe; y para leer `NORMAS` carga `kit.conf`, que ejecuta
código del repositorio.

`--cierra <cambio>`, antes de archivar, cuenta lo mismo que esa rodaja, con `git diff --numstat`.
Sin nada, lo dice; con un fichero nuevo sin stagear, se niega, y uno sin trackear en `.claude/` lo
nombra sin contarlo. También se niega, sin escribir, con una `- Para el siguiente:` sin flecha a un
cambio que existe, activo o archivado (`peticiones_sin_proponer`, en `lib-kit.sh`).
Sin ninguna marca, cuenta desde el principio del cambio. Con algo, anota `- Sin revisar al
cerrar: N líneas · <ficheros>` donde van las rondas y mueve la marca,
para que el cambio siguiente no lo arrastre. No es una ronda, no mueve la huella y no decide si
faltaba otra pasada: cuándo correrlo y qué significa está en [FLUJO.md](FLUJO.md#7-archivar).
Con `CAPTURAS` en `kit.conf`, escribe además `- Sin comparar al cerrar:` si quedan pantallas sin
comparar con su maqueta, aunque no haya nada sin revisar; lo calcula `sin_comparar`, como en
`capturas.sh`.

**Límites declarados:** un fichero sin trackear aparece entero en cada rodaja hasta que se
stagee; se repite trabajo, no se pierde. Lo commiteado antes de que el cambio empezara no
entra en su rodaja, lo haya revisado alguien o no. Y una línea de ronda o de presupuesto escrita
a mano con otro formato no se cuenta.

### `reglas.sh` y `reglas.py` — las reglas de texto de `kit.conf`

Un proyecto declara en `kit.conf`, dentro de una función `reglas()`, las reglas que se comprueban
buscando texto: `regla "<nombre>" '<ficheros>' '<expresión prohibida>' [DIR…] [excepto
'<ruta>'…]`, y cuatro que el kit trae hechas porque una expresión no basta —`regla_secretos`
(`sb_secret_…` y JWT con `role` `service_role`), `regla_consola`, `regla_http` (fuera de un
`xmlns` o un `DOCTYPE`) y `regla_catch_mudo '<función del registro>'`—. Miran el código de
producción, sin los tests ni lo generado, salvo `regla_secretos`, que mira todo lo que git ve, y
`regla_tests`, con la forma de `regla`, que mira solo los tests: lo que está bajo una carpeta `test`,
`tests`, `test<Algo>`, `*Test` o `*Tests`, o se llama `*Test` o `*Tests`. Una
regla que no puede mirar, o un comando de `reglas()` que falla, cuenta como rota. `verifica.sh`
las corre como el paso «reglas del proyecto», y `reglas.sh` sin compilar, enseñándolas todas: el
informe de un paso en rojo solo guarda sus últimas líneas. Sale con 0, con 1 si alguna se rompe, y
con 3 si no hay nada que mirar —fuera de git, sin `kit.conf` o sin `reglas()`—. Si `kit.conf`
declara `reglas()` y, cargado, no la define —un error de sintaxis, un heredoc sin cerrar—, la
verificación sale con 3 sin firmar.

**Límites declarados:** son texto. Un `catch` que registra el error en otra función a la que llama
sale como mudo, y un secreto partido o en otra codificación no se ve. Por eso son opcionales y cada
proyecto las ajusta. Y la declaración de `reglas()` se reconoce al principio de una línea, no
detrás de otra orden en la misma (`X=1; reglas() {`). `regla_tests` reconoce los tests por el
nombre, no por lo que hacen: los flujos de `maestro/` no son tests para el kit. Y, como todas, mira
líneas: ni una llamada partida en dos ni una correspondencia entre ficheros. Para eso, un `paso`
—la plantilla trae el de un doble de su Logic por cada ViewModel— o Konsist, que propone `/kit-init`.

`reglas.sh --normas` lista las normas numeradas que declara `NORMAS` en `kit.conf`, una sección por
línea como `fichero#Título`: cada viñeta de primer nivel y cada fila de tabla de la sección es una
norma, y empieza por su número, de una a tres mayúsculas y una cifra. Da `<número> · <texto> ·
<fichero>:<línea>` y sale con 0. Sale con 3 sin `kit.conf` o sin `NORMAS`, y si una sección no
existe, una norma no tiene número o un número se repite, nombrando cada línea. Fuera de git, el
`kit.conf` es el primero que encuentra subiendo, y lo nombra si no es el del directorio de trabajo;
no busca en un directorio que no sea del usuario o que puedan escribir su grupo o los demás, como
`/tmp`, tampoco en el de trabajo, porque cargar un `kit.conf` lo ejecuta: ahí sale con 3 y nombra el
directorio. **Límites:** con directorios de escritura de grupo (umask 002), sin git no lista nada;
las ACL no se miran, solo los bits de permiso, así que un directorio que una ACL abre a otros pasa;
un párrafo, una viñeta o tabla indentada, o una tabla sin `|` delante no se listan; una sección sin
viñetas ni filas no da normas y no es error; con un título repetido cuenta el primero; y una sección
incluye sus subsecciones, así que declarar las dos da sus normas por repetidas.

`reglas.sh --fichero <ruta>` corre las mismas reglas sobre un fichero solo, con el `kit.conf` del
repositorio que lo contiene. Una regla que no aplica a ese fichero —otro directorio, otro patrón,
un test o, para `regla_tests`, uno que no lo es— no dice nada. Sale con 0, 1 o 3, como sin la opción.

### Las reglas al escribir — el hook `PostToolUse`

**Cuándo:** después de cada `Edit`, `Write` o `MultiEdit` del agente, también los de un sub-agente.

**El fallo que lo motiva:** en ValetLavanderia, una View calculaba la zona horaria del negocio con
`TimeZone.currentSystemDefault()`. Entró en un commit de 64 ficheros y la regla que la caza solo se
pasaba al cerrar el cambio, cuando el agente ya había escrito todo lo demás encima. Así lo encontró
la auditoría de arquitectura del 2026-12-09.

**Qué hace:** `reglas.sh --al-escribir` lee el JSON que Claude Code le da, saca la ruta del
fichero y le pasa las reglas de `kit.conf`, como `--fichero`. Si rompe una, sale con 2 y Claude
Code enseña al agente, en ese mismo turno, cada hallazgo con su `fichero:línea` y dos líneas fijas:
que lo arregle ahora si lo acaba de escribir, y que si ya estaba, no lo arregle fuera de alcance y
lo diga en su informe. Si no rompe nada, calla. También avisa si `kit.conf` declara `reglas()` y
no la deja definida, o si una regla no pudo mirar el fichero.

**Solo mira el proyecto de la sesión:** el fichero tiene que ser del repositorio de
`CLAUDE_PROJECT_DIR`. Uno de otro repositorio —otro proyecto, un clon dentro de este— no se mira,
y su `kit.conf` no se carga: cargarlo ejecutaría código ajeno solo por escribir en él.

Fuera del proyecto de la sesión, sin `CLAUDE_PROJECT_DIR`, sin `kit.conf`, sin `reglas()`, con el
fichero fuera de git o con una entrada que no trae ruta, sale con 0 sin escribir nada. No escribe en
disco nunca.

**Lo que cuesta:** unas décimas por escritura. Medido en un clon de ValetLavanderia, sobre
`NuevoPedidoView.kt`, con sus reglas: 0,42 s. `hooks.json` le pone un tope de 10 s.

**Límites declarados:**
- Avisa; no deshace lo escrito. Lo que obliga es la firma: `verifica.sh` no firma con una regla
  rota, y sin firma no hay commit.
- Lo escrito por `Bash`, por un generador o por un editor no pasa por aquí. Lo ven la verificación
  y el CI.
- Carga el `kit.conf` del proyecto de la sesión en cada escritura, y cargarlo ejecuta su código sin
  que nadie lo pida. Si su texto no declara `reglas()`, no se carga.
- Lo que el agente escribe fuera del repositorio de la sesión —otro proyecto, un clon anidado, un
  directorio añadido con `--add-dir`, un worktree enlazado del mismo repositorio— no pasa por las
  reglas al escribir. Lo ve la verificación de ese repositorio o de ese worktree.
- No recuerda lo ya avisado ni sabe qué es nuevo: un hallazgo de antes se repite en cada escritura
  de ese fichero, y solo de ese. Si molesta, se arregla o el owner lo exceptúa en `kit.conf`.
- En un sub-agente, el aviso llega al sub-agente. Quien lo orquesta no lo recibe: solo lo sabe si
  el sub-agente lo cuenta en su informe.
- Lee lo que Claude Code le da con un tope de un segundo, y en ese tiempo el bash de macOS no pasa
  de unos 2,5 MiB. Un `Edit` trae el fichero entero en esa entrada, así que el de un fichero más
  grande no se mira.

### `busca-duplicados.py` — el mismo cuerpo en dos sitios

Extrae cada cuerpo de función, lo normaliza (fuera comentarios y espacios) y agrupa por huella.
Dos cuerpos idénticos en **ficheros distintos** son un duplicado; en el mismo fichero, no
(sobrecargas legítimas). Un fichero real cuenta una vez aunque se llegue a él por dos rutas: un
symlink no es una copia. Ignora cuerpos de menos de 3 líneas o 60 caracteres normalizados; por
debajo de eso, coincidir es normal.

Lee dos lenguajes, y no los mezcla, porque una copia Swift↔Kotlin no se puede extraer a una
función común:
- **Swift** (`.swift`): cada `func`/`var` con cuerpo.
- **Kotlin** (`.kt`): cada `fun` con cuerpo entre llaves, con receptor o sin él y con la firma en
  una o en varias líneas; también la `= …` que abre la llave en la línea de su `)`, como
  `= when (…) {`, y los getters `get() {`. Dos `actual` iguales salen como un grupo más, con una
  nota: suelen pedir `commonMain` o un source set intermedio.

No recorre `.build/`, `build/`, `.gradle/`, `.kotlin/` ni los `checkouts`. La línea limpia dice
cuántos ficheros miró de cada lenguaje, y **sin ninguno que mirar no da verde**: avisa de que no
ha mirado nada y sale con 3.

Aparte, agrupa las extensiones del mismo tipo declaradas en 3+ ficheros, que es la forma que
toma el problema antes de que los cuerpos sean idénticos. En Swift cuenta `extension X` de
cualquier tipo; en Kotlin, solo las funciones de extensión de un tipo declarado en las propias
fuentes, porque extender `String`, `Modifier` o `Flow` desde muchos ficheros es lo normal.

**No hace:** detección semántica. Dos funciones que hacen lo mismo escritas distinto no se
parecen para él. Tampoco ve una `fun` que no abre llave en la línea de su `)` —una `= expresión`,
o la `{` en la línea siguiente—, ni lee los `.kts` de Gradle. Un paréntesis o una llave dentro de
un string de la firma puede desviarlo, y una llamada `x.get() { … }` con lambda se lee como un
getter.

**Mide el texto del cuerpo**, y hay que saberlo antes de escribir un criterio de aceptación
sobre él: si extraes una constante en las dos copias, las dos cambian igual, siguen siendo
idénticas entre sí, y el informe las sigue listando. Del informe solo desaparece lo que deja
de existir como cuerpo repetido.

### `doc-paquetes.sh` — dónde está la doc de tus referencias y de tus dependencias

Un SPM propio bien documentado es invisible desde el proyecto que lo consume: sus fuentes
acaban en `.build/checkouts/` o en `DerivedData/…/SourcePackages/checkouts/`, rutas que git
ignora. Esto imprime las rutas resueltas hoy, separando los paquetes que traen `AGENTS.md`
de los que solo tienen doc de usuario. No resume nada: da direcciones, y avisa de que caducan
al subir la versión del paquete. Acota DerivedData con la misma heurística que el hook.

En un repositorio Gradle sin paquetes Swift dice que sus dependencias son binarios en la caché de
Gradle y no traen `AGENTS.md`, y sale con 0, en vez de pedir `swift package resolve`. Con paquetes
Swift, lo de siempre. Qué cuenta como paquete Swift, y lo que no ve, está en `gradle_sin_swift`.

Antes que las dependencias, y también en Gradle, salen las **referencias**: los proyectos cuya
arquitectura sigue este, que declara `REFERENCIAS` en `kit.conf`. Una por línea: nombre, dónde está
—una ruta desde la raíz del repositorio, con `~` o absoluta, o `paquete:<Nombre>` para una
dependencia ya resuelta— y, si se quiere, su URL. De cada una da lo mismo que de un paquete, y los
`.md` de su `docs/`. Una `paquete:` no se repite entre las dependencias. Una que no está en esta
máquina lo dice, con su URL, y el script sigue y sale con 0: no clona ni descarga nada.

Para qué sirven: una decisión de arquitectura que toca una pieza que una referencia también tiene
lleva debajo una línea `Contraste:`, con la referencia y su fichero, que dice `igual`, `se aparta`
—en qué, qué se pierde y por qué— o `ninguna referencia lo cubre`. La pide la regla `design` de
`openspec/config.yaml`, que es donde están sus formas; lo que afirma lo comprueba el revisor, y la que
falta la busca el auditor.

**Límites:** leer `REFERENCIAS` carga `kit.conf`, que ejecuta código del repositorio. Los campos van
separados por espacios: una ruta con uno dentro se corta ahí, y si lo cortado existe, se lista ese
otro directorio sin avisar. Una ruta relativa sale de la raíz del worktree, así que desde uno
enlazado `../AppStarter` puede salir como que no está; una absoluta o con `~` sirve en todos. Se
compara con la
referencia tal como está hoy en el disco: la línea no fija su versión. Y ningún script comprueba que
una decisión lleve su línea.

### `estado.sh` — cómo estamos

Junta en una pantalla lo que otras piezas ya deciden. Primero, lo que espera del owner: sus tareas
sin contestar de cada cambio activo y las líneas abiertas de `openspec/pendientes-del-owner.md`, con
los formatos de [FLUJO.md](FLUJO.md#lo-que-espera-del-owner). Después, el trabajo sin guardar, los
cambios activos con sus tareas, el veredicto de la firma (el mismo que la puerta), si la puerta está
instalada, si las reglas escritas pasan de su tope (la misma medida que avisa `verifica.sh`), los
duplicados de todo el proyecto y la versión del kit. Solo lee; sale con 0 aunque algo esté en rojo.

La línea del juez de un cambio empieza por «espera al owner» si alguna de esas tareas no está
contestada, y dice por qué: sin resultado, en otro dispositivo, con una falla que ningún cambio
arregla, o con el resultado escrito y la casilla sin marcar. `/kit-acepta` no se lanza entonces; es
una instrucción, y nada lo impide. Lo decide `tareas_del_owner`, en `lib-kit.sh`.

En el mismo bloque del owner, un `⚠️` por cada cambio activo que cita alguna `- Maqueta:` con ruta y
no tiene ninguna tarea del owner en un dispositivo: sus pantallas solo se han visto en el simulador.
Las cuenta `maquetas_del_cambio`, en `lib-kit.sh`; las de «no aplica», o sin ruta, no cuentan.
**Límite:** dice que no hay ninguna prueba en un dispositivo, no que falte la de una pantalla o la
de un teléfono.

La línea del revisor dice el tipo del cambio si su `proposal.md` lleva `- Tipo:` y, cuando no hay
presupuesto o es otro, la cifra que le da la tabla de rondas, o que no está en ella. Lo lee con la
misma función que `rodaja.sh --revisada`. **Límite:** una línea de tipo con otra forma no se
reconoce, y no avisa.

Bajo cada cambio activo con alguna `- Para el siguiente:` sin flecha a un cambio que existe,
`para el siguiente: N sin proponer`, de `peticiones_sin_proponer`, la misma que mira `--cierra`.

Con `CAPTURAS` en `kit.conf`, bajo cada cambio activo que tenga pares, una línea `visual:`:
`comparado (ronda N, <VEREDICTO>)`, o la línea `- Sin comparar al cerrar:` con las pantallas
aprobadas que trae y el fichero que trae cada una. Es la que calcula `sin_comparar`; si `--cierra`
ya la escribió y no hay ronda del visual detrás, la escrita.

Su banco, `verifica-estado.sh`, cubre lo del owner, la línea del juez y la de lo que va al
siguiente; la línea `visual:`, el de
`capturas.sh`. No el resto de la pantalla.
**Límites:** de cada tarea enseña solo su primera línea, y una escrita de otra forma no sale. De
las líneas `- [ ]` del fichero con otro formato sí se avisa; de una sin esa casilla, no.

### `capturas.sh` — qué pantallas comparar con su maqueta

Lista los pares de un cambio: cada `- Maqueta:` con ruta de su acuerdo, y cada pantalla **aprobada**
que toca —la de un archivado con su `- Maqueta:` y su `- Vista:`, la del último si son varios—. La
toca si entrega un fichero de su vista o uno de `COMPONENTES` que la vista usa: el que define, fuera
de `private`, un símbolo que la vista nombra, y los que definen uno que esos nombran, hasta que no
salgan más. De
cada par busca en `CAPTURAS` la captura que se llama como su maqueta y es posterior al `empezado:`
de la firma: `par`, `sin captura`, `vieja` o `ambigua`. Nombra también las pantallas del cambio sin
`- Vista:`, las vistas que no existen y las aprobadas sin `- Vista:`. Solo lee.

Sin firma válida para el árbol no da pares: sale con 1. Sin git o sin `CAPTURAS`, con 3.
`--comparada <cambio> BLOQUEA|AVISA|COMO-LA-MAQUETA` anota `- Ronda N del visual: <VEREDICTO> ·
diff <8>` con el diff de la firma, que también exige. Un cambio con pares está comparado si su
última ronda del visual no es `BLOQUEA` y es de ese diff; si no, `--sin-comparar` imprime
`- Sin comparar al cerrar: <pantalla · estado>, …`, la misma línea que `estado.sh` enseña,
`rodaja.sh --cierra` escribe y el juez copia. No bloquea nada. Ni esa línea, ni las de `- Vista:`
ni las rondas del visual mueven la huella del acuerdo o cuentan como ronda del revisor.

**Límites declarados.** Qué usa una vista lo dice el texto: un símbolo citado en un comentario o en
una cadena cuenta, y un nombre repetido en dos ficheros cuenta en los dos. Un fichero de la feature
que la vista usa y no está en `- Vista:` no se sigue. Lo declarado dentro de un `object` o una
`class` se alcanza por su contenedor, y un `(` sin cerrar dentro de una cadena, en la línea de la
declaración, esconde su nombre. Empareja por nombre de fichero, con la precisión de un
segundo, y no mira la imagen: `par` dice que hay qué comparar, no que se parezcan. Carga `kit.conf`,
que ejecuta código del repositorio. Su banco, `verifica-capturas.sh`, cita en cada caso el fallo de
ValetLavanderia del que sale.

### `ciclo.sh` — qué toca en la serie de PRDs

Decide el paso siguiente de `/kit-ciclo` leyendo solo el disco. Lee los PRDs de `PRDS` y los
cambios activos y archivados, y une cada cambio con su PRD por la línea `- PRD:` de su propuesta.
También lee marcas de texto: la aprobación del owner, el `- En curso:` que `/kit-ciclo`
escribe al empezar a aplicar y el aparcado, en el acuerdo; y en cada PRD, su `Depende de:`, su
`Pantallas:` y sus `- Maqueta:`, su `- Auditado:` y la línea del owner que dice que ha visto la
auditoría. Responde `propone <prd>`, `revisa-árbol`, `cierra-auditoría <prd>…`, `audita <prd>…`,
`espera-auditoría <prd>…`, `espera-aprobación`, `espera-owner <cambio>…`, `espera-maqueta <prd>…`,
`aplica <cambio>` o `terminado`, con lo que espera, lo aparcado y lo bloqueado debajo; al final,
la orden entera que aprueba cada cambio activo sin aprobar, sea o no de la serie. Con
`DESIGN_SYSTEM` en `kit.conf` —la ruta del PRD del design system, o varias—, todo PRD lleva
`Pantallas: <nombre>…` o `Pantallas: ninguna`, y cada pantalla, una línea
`- Maqueta: <pantalla> · <estado> · <ruta>` por cada uno de los cinco estados —`con datos`, `vacío`,
`cargando`, `error` y `teclado`—, con un PNG en disco o `no aplica: <motivo>`, que `con datos` no
admite. El PRD del design system cita al menos una maqueta que exista. Al que le falta algo no se
propone: sale en «esperan maqueta:» con lo que falta, sin frenar a los demás, y sin otro paso la
primera línea es `espera-maqueta`, después de `espera-owner`. Un PRD con pantallas sin
`DESIGN_SYSTEM` tampoco se propone. Y una pantalla espera al design system como a un `Depende de:`;
uno de fuera de `PRDS` está hecho si es un fichero que existe. Un cambio empezado al que solo le quedan tareas del owner, con
alguna sin contestar (`tareas_del_owner`), no es el en curso: sale en «esperan al owner:» con
ellas, y mientras espera no se empieza otro cambio, que sale en «bloqueados:»; proponer y auditar,
sí. Sin otro paso, `espera-owner`, nunca `terminado`. Un `aplica`
sobre un cambio con todas sus tareas hechas lo dice debajo: queda cerrar y archivar. Y con
`- Tipo:`, debajo, `modelo recomendado: <modelo> (<motivo>)` para la sesión que lo aplica
(`modelo_recomendado`, en `lib-kit.sh`): el de su tipo en la tabla de
[FLUJO.md](FLUJO.md#cuántas-rondas-merece-esto), u Opus con `- Toca: seguridad` o `- Toca: dinero`.
Solo lo dice; el modelo lo elige el owner, y lo de abajo, en «Coste». Un PRD
resuelto se audita antes de proponer o aplicar nada más, y cada auditoría es una ronda de su PRD:
una línea `- Auditado: AAAA-MM-DD · N hallazgos, A altos, M medias, E etiquetadas`. Lo que una
ronda abre son cambios del mismo PRD con `- Corrige: ronda <n>` —qué abre, lo dice `/kit-audita`—,
y al archivarse piden la ronda siguiente, que `audita` nombra debajo: `ronda <n> de <prd>`. Dejan
de pedirla en dos casos. Con dos rondas limpias seguidas, sin altos ni medias, el área se cierra.
Y desde la tercera ronda, que sale `con tope`, el arreglo solo pide otra si su ronda trajo algún
alto o alguna MEDIA etiquetada. Con algún hallazgo alto en la última ronda, esté el PRD resuelto o
no, el ciclo espera al owner, y su línea tiene que ir debajo de esa ronda. Un arreglo que corrige
una ronda que su PRD no tiene escrita es una auditoría cortada antes de su `- Auditado:`: el ciclo
no la repite, da `cierra-auditoría`, y se cierra con la entrada de la bitácora. Un cambio en curso —aprobado, sin aparcar, sin esperar al owner, y con `- En curso:` o alguna
tarea cerrada— siempre sigue antes que otro. Con
`--aparcar <cambio>` imprime los dos comandos que lo aparcan, sacados de la misma lista de lo que
no es código con la que mira el árbol. Con `--entrada <acción> [<resto>]` imprime la cabecera de
una entrada de la bitácora con la hora del reloj, y sale con 1 si la acción no es una de las de su
lista `ACCIONES`. Tres avisos con `⚠`, debajo de la acción y sin cambiarla: el PRD de `propone` que
repite un `#` o un `##`, con los títulos, la última entrada de `openspec/ciclo.md` sin hora, fuera
de orden o con una acción que no es del ciclo, y cada ruta de `DESIGN_SYSTEM` que no existe tal
cual. Solo lee, como `estado.sh`, y tiene banco.

**Límites declarados:**
- La aprobación es una línea de texto. Al agente le impide escribirla el hook de la aprobación
  (abajo), que solo ve el texto de cada llamada; lo que se le escapa lo prohíbe `/kit-ciclo`, y
  queda en el diff del acuerdo. `- Auditado:` sin auditar no lo impide nada técnico; y una cuyos
  altos no se leen cuenta como con altos.
- Las rondas también son texto. Una `- Auditado:` sin medias que se lean no es limpia, y desde la
  tercera ronda una sin etiquetadas que se lean cuenta como con ellas. Un `- Corrige:` con otra
  ronda que la última, o en un cambio sin `- PRD:`, no pide ronda. La línea del owner solo cuenta
  debajo de la última ronda. La etiqueta la pone el auditor: `ciclo.sh` solo cuenta lo que dice la
  línea.
- Una auditoría cortada solo se ve si llegó a proponer algún arreglo y al PRD de sus arreglos le
  falta la ronda, que `/kit-ciclo` escribe el último; antes, se repite. Y `cierra-auditoría` se fía
  de la entrada `audita` de la bitácora: sin ella no hay cifras, y para.
- La bitácora guarda los hallazgos ALTA de cada auditoría, con su `fichero:línea`, y
  `openspec/deuda.md` lo que no abre cambio. Las dos se commitean: en un repositorio público, esos
  hallazgos se publican antes de estar arreglados.
- Las propuestas de la fase 1 se escriben contra el código de antes de aplicar las anteriores.
  Si al aplicar hay que mover el alcance, se aparca.
- Todo `.md` del primer nivel de `PRDS` cuenta como PRD, y `PRDS` tiene que ser una carpeta: en
  la raíz, sale con error.
- Una tarea del owner escrita de otra forma cuenta como del agente: su cambio sigue en curso, y la
  serie espera con él.
- Dos cambios empezados a la vez, que el ciclo ya no produce, siguen por orden de ruta, y el código
  sin commitear se da por del primero.
- Una spec de `openspec/specs/` editada a mano y sin commitear para la serie como un archivado
  cortado, hasta que se commitee.
- Un cambio aparcado después de esperar al owner deja su código commiteado: el siguiente se aplica
  encima.
- De la bitácora solo mira la última entrada, y compara horas como texto, en la zona del reloj que
  las escribió: un cambio de zona o de horario puede dar un aviso falso. Nada impide escribir la
  cabecera a mano; el aviso sale en la vuelta siguiente.
- De un PRD solo mira si repite un `#` o un `##` fuera de un bloque de código, y solo el que toca
  proponer: no ve texto repetido bajo títulos distintos, ni los PRDs de subcarpetas.
- De una maqueta mira que el fichero exista y acabe en `.png`, no lo que dibuja ni su tamaño. Y solo
  al proponer: si se borra después, el ciclo no lo ve. «no aplica» es texto, como la aprobación:
  nada comprueba que el motivo sea cierto, y lo ve el owner en la propuesta, adonde se copia.
- De las `- Maqueta:` de un PRD solo mira las de pantallas de su `Pantallas:`. Un nombre de pantalla
  o de estado escrito de otra forma, o separado sin ` · `, cuenta como que falta, y `Pantallas:
  Ninguna`, con mayúscula, es una pantalla. Las dos marcas cuentan también dentro de un bloque de
  código, y una ruta absoluta o con `..` vale si el fichero existe.
- `DESIGN_SYSTEM` separa sus rutas con espacios: una ruta con espacios no se distingue. Si una es de
  `PRDS` se decide por su texto, sin distinguir mayúsculas, como el disco del Mac. Una que no existe
  tal cual —uno de los PRDs, o un fichero de fuera— se avisa, y bloquea las pantallas como un
  `Depende de:` sin resolver; con nada más que hacer, la serie da `terminado` con ellas en
  «bloqueados:». Una absoluta, o con `./` en medio, que nombra un PRD de la serie cuenta como un
  design system de fuera: si el fichero existe, está hecho, y no se avisa.

### `aprueba.sh` — la aprobación del owner

Lo ejecuta Claude Code al cargar `/ios-agent-kit:kit-aprueba <cambio>…`, antes de que el modelo vea nada: el
comando lleva `disable-model-invocation`, así que el modelo no lo invoca por su cuenta, y solo enseña
la salida. Que lo invoque cuando el owner lo nombra, o que escriba él la línea, lo rechaza el hook
de la aprobación (abajo). Escribe `- Aprobado por el owner: AAAA-MM-DD · /ios-agent-kit:kit-aprueba`
al final del `proposal.md` de cada cambio nombrado —por su nombre, su ruta o el principio de uno
solo de los activos hasta un guion—, y si existe `openspec/ciclo.md`, una entrada `aprueba` por PRD,
con la cabecera de `ciclo.sh --entrada`. Todo o nada: sin argumentos, o con uno que no existe,
archivado o ambiguo, no escribe en ninguno, dice cuál falla, lista los que esperan aprobación, cada
uno con su comando para copiar, y sale con 1. El comando tolera ese 1: Claude Code aborta uno que
falla al cargar y lo enseña como «Shell command failed». Uno ya aprobado no se toca. Si una línea no
se puede escribir, lo dice con «❌» y ese cambio, no lo pone en la bitácora y sale con 1. Tiene
banco, en el de `ciclo.sh`; la escritura que falla se midió a mano, con un `proposal.md` de solo
lectura.

**Límites declarados:**
- La marca `· /ios-agent-kit:kit-aprueba` no prueba quién escribió la línea: se puede escribir a
  mano.
- `disable-model-invocation` no es absoluto: si el mensaje del owner nombra el comando como
  palabra, Claude Code deja que el modelo lo invoque, con los argumentos que él elija (medido el
  2026-12-16). Lo rechaza el hook de la aprobación, con sus límites.
- Los argumentos los interpreta antes el shell de la inyección: las comillas agrupan, un comodín
  como `pedidos-*` se expande a todos los que casen, y un `;` encadena otro comando, que pasa o no
  por su cuenta el chequeo de permisos de Claude Code.
- Con `disableSkillShellExecution` no se ejecuta: el comando dice cómo aprobar desde la terminal.
- No commitea: la aprobación va en el commit del paso siguiente.

### El hook de la aprobación — `aprueba.sh --guarda` en `PreToolUse`

**Cuándo:** antes de cada `Edit`, `Write`, `MultiEdit`, `Bash` y `Skill` del agente, también los de
un sub-agente. El comando que teclea el owner no pasa por él: su `` !`…` `` lo ejecuta Claude Code
antes del modelo (medido el 2026-12-16).

**El fallo que lo motiva:** en ValetLavanderia, 53 de 58 aprobaciones las escribió el agente
(medido el 2026-12-09). La prosa de `/kit-ciclo` se lo prohíbe, pero solo con `/kit-ciclo` cargado;
y `disable-model-invocation` no impide que el modelo lance `/kit-aprueba` si el owner lo nombra.

**Qué hace:** lee el JSON de Claude Code y rechaza tres cosas, saliendo con 2. Claude Code no hace
la llamada y le enseña al agente el motivo: que la aprobación la escribe el owner, con
`/ios-agent-kit:kit-aprueba <cambio>` o a mano, y que no la escriba él ni lance el comando aunque se lo pidan.
- Añadir la línea con fecha al `proposal.md` de un cambio activo: con `Edit` y `MultiEdit` cuenta
  las líneas de lo nuevo contra las de lo viejo, y con `Write`, las de lo que trae contra las del
  fichero en disco. Editar un acuerdo aprobado que conserva su línea pasa.
- `Skill` con `kit-aprueba`, con o sin el prefijo del plugin.
- Un `Bash` que ejecuta `aprueba.sh` o que lleva la línea con fecha. Lo ejecuta si su ruta va al
  principio de una orden —tras `;`, `&`, `|`, un salto de línea o `$(`— seguida de un espacio, un
  separador, una redirección o el final, o detrás de `bash`, `sh` o `zsh` con opciones o sin ellas,
  de `source` o de `.`. Leerlo (`cat`, `bash -n`) pasa, también junto a otros scripts —en
  `ciclo.sh aprueba.sh`, `sh` es la extensión—, y citarlo en un commit o en unas notas
  —`fix(aprueba.sh):`, entre acentos graves, `scripts/aprueba.sh:`— también.

Lo demás pasa sin decir nada. Tiene banco, en el de `ciclo.sh`.

**Lo que cuesta:** el arranque de un bash antes de cada llamada a esas cinco herramientas. Si la
entrada no lleva `aprueba` ni la frase de la aprobación, sale sin arrancar python: unos 16 ms con
el bash de Homebrew y 10 ms con el de macOS; con python, unos 35 ms (medido el 2026-12-16, en 100
llamadas). `hooks.json` le pone un tope de 10 s.

**Límites declarados:**
- Solo ve el texto de cada llamada, y ni todo lo que el texto enseña. Se le escapan, entre otras:
  una línea compuesta por trozos, un script escrito antes y ejecutado después, un `claude` anidado
  al que se le teclea el comando, otras herramientas (`NotebookEdit`, las de un MCP), y ejecutar
  `aprueba.sh` tras un prefijo (`env`, `time`, `nohup`, `FOO=1`), dentro de `(…)` o de acentos
  graves, con una opción de `bash` que lleva argumento (`-o pipefail`), por una tubería a
  `bash -s` o con una ruta construida (`"$(git rev-parse --show-toplevel)/…"`). Esquivarlo así es
  hacerlo a propósito, y eso lo prohíbe `/kit-ciclo`.
- Guarda la línea que lee el kit, no la intención. Sin `/kit-ciclo`, el agente no sabe cuál es: si
  se le pide aprobar, escribe otra cosa —una entrada en la bitácora, «- Aprobado por el owner el
  …» sin los dos puntos— y el hook no salta, así que tampoco se entera de `/kit-aprueba`. Eso no
  aprueba nada: `ciclo.sh` sigue en `espera-aprobación` (medido el 2026-12-16, en cuatro sesiones).
- Ante la duda, deja pasar: sin JSON, sin python o con un JSON que no se lee. Un guardián que
  fallara cerrado bloquearía todas las escrituras de la sesión por un error suyo.
- Rechaza también lo que no es aprobar: un `Bash` que cite la línea entera con su fecha, aunque solo
  lea, y escribirla desde `Bash` en un repositorio de prueba. Ahí se escribe desde un script o desde
  la terminal. Y un texto —un mensaje de commit, un heredoc, el cuerpo de una PR— en el que la ruta
  de `aprueba.sh` empiece una línea o vaya tras `|`, `;`, `&`, `<` o `>`, seguida de un espacio, un
  separador o una redirección —una fila de tabla `| scripts/aprueba.sh | … |`, «ciclo.sh &
  aprueba.sh»—, o que diga `bash …/aprueba.sh`: se cita de otra forma, o el mensaje va con
  `git commit -F`.
- Un `aprueba.sh` de otro proyecto tampoco se ejecuta desde `Bash`: solo mira el nombre.
- Mira cualquier repositorio, no solo el de la sesión: la línea vale lo mismo en todos.

### Los informes de los agentes — `informes.sh` en `SubagentStop`, `PostToolUse` y `PreToolUse`

**Cuándo:** al terminar `reviewer`, `aceptacion`, `visual` o `auditor` (`SubagentStop`, con el
matcher anclado `^ios-agent-kit:(reviewer|aceptacion|visual|auditor)$`), cuando uno de ellos entrega
su informe con `SubagentHandback` (`PostToolUse`), y antes de cada `Edit`, `Write`, `MultiEdit`,
`NotebookEdit` y `Bash` del agente (`PreToolUse`).

**El fallo que lo motiva:** el informe con el que se marcaba una ronda lo copiaba quien orquesta,
así que podía escribir el que quisiera. En ValetLavanderia el modo automático le bloqueó dos veces
escribir `.agent-kit/revisor.txt`, con razón (2026-12-17). Y guardar solo el último mensaje no
basta: en modo automático el sub-agente entrega con `SubagentHandback`, y entonces su último mensaje
es una frase de trabajo (medido el 2026-12-17 en las trazas de AppStarter).

**Qué hace:** `--recoge` guarda el informe en `.agent-kit/<agente>.txt` —`revisor.txt`,
`aceptacion.txt`, `visual.txt` o `auditor.txt`— de la raíz git del `cwd` de la sesión, con una
cabecera (`agente`, `agent_id`, `hora`, `via` y el `sha256` del cuerpo), una línea en blanco y el
informe tal cual. Si el agente entregó con `SubagentHandback`, el informe es lo entregado, que deja
aparte el `PostToolUse` hasta que llega el `SubagentStop`; si no, su `last_assistant_message`. Una
pasada sin nada borra el informe anterior, y un agente reanudado deja el de su segunda pasada.
Escribe a un temporal y lo mueve, y sale siempre con 0. `--guarda` rechaza, saliendo con 2, escribir
uno de esos ficheros o una entrega aparte: por su ruta con `Edit`, `Write`, `MultiEdit` y
`NotebookEdit`, y por su nombre en el texto de un `Bash`. El motivo dice que lo guarda un hook y
cómo se marca la ronda. Leerlo con `Read` pasa. Tiene banco: `verifica-informes.sh`.

Lo leen `rodaja.sh --revisada` y `--juzgada` (arriba). `visual.txt` y `auditor.txt` solo se guardan:
que `capturas.sh --comparada` lea el del revisor visual es otro cambio.

**Lo que cuesta:** el arranque de un bash antes de cada llamada a esas cinco herramientas. Si la
entrada no lleva `agent-kit`, sale sin arrancar python: unos 18 ms con el bash de Homebrew y 11 ms
con el de macOS; con python, unos 45 ms (medido el 2026-12-17, en 100 llamadas). Dentro de un agente
del kit, o en un repositorio cuya ruta lleve `agent-kit`, arranca python siempre. Recoger cuesta lo
mismo una vez por agente. `hooks.json` les pone un tope de 10 s.

**Límites declarados:**
- El nombre del plugin está fijo en el matcher y en el script: instalado con otro nombre, no guarda
  nada, y `--revisada` dice que falta el informe.
- Escribe en el repositorio donde se abrió la sesión. Revisar desde ahí un cambio de otro deja el
  informe en el de la sesión, y la ronda no se anota: se abre la sesión en el otro.
- Un fichero por agente: dos pasadas del mismo agente a la vez se pisan, y el informe no dice de qué
  cambio es.
- Con el plugin cargado dos veces, el segundo `SubagentStop` no encuentra nada y borra el informe.
- El sha256 detecta un cuerpo editado, no un fichero escrito entero con su cabecera recalculada: eso
  lo para el guardián, que solo ve el texto de cada llamada. Se le escapa, como al de la aprobación,
  una ruta compuesta por trozos o un script escrito antes y ejecutado después, y también una escrita
  de otra forma: `.agent-kit/./revisor.txt`, u otras mayúsculas en un disco que no las distingue.
- El guardián rechaza también leerlo desde `Bash` (`cat .agent-kit/revisor.txt`): se lee con `Read`.
- Ante la duda, deja pasar: sin JSON, sin python o con un JSON que no se lee. Recoger tampoco para
  al agente, y su error solo se ve con `claude --debug`. Si falla sabiendo ya de qué agente es, no
  queda informe, ni el de la pasada anterior; si falla antes —un JSON que no se lee, sin `git`—,
  queda el anterior, y si ya lo citó una ronda, `rodaja.sh` no lo vuelve a usar.

### `autocomprueba.sh` — antes de publicar el kit

Comprueba lo que el validador de Claude Code no mira: que los hooks apunten a scripts que
existen, y que comandos y agentes citen scripts que existen y lo hagan por la raíz del plugin.
Que los manifiestos carguen lo comprueba `claude plugin validate --strict`, que corre como paso
aparte en la verificación del kit. Es para quien mejora el kit, no para quien lo usa.

### `evals/` — los agentes, la aprobación y la prueba en el teléfono, contra fallos sembrados

Casos de `claude plugin eval`, casi todos por parejas: en uno hay un fallo sembrado que el agente
tiene que ver, y en el otro, el mismo repositorio sin el fallo, no puede inventárselo. Son para quien toca
los prompts del kit, antes de publicar.

- **El revisor**, sobre un repositorio de juguete con un cambio abierto. En `revisor-caza-un-bug`
  el indicador de carga no se apaga si la carga falla, y tiene que dar RED por eso; en
  `revisor-no-inventa-un-bug` el cambio está bien y no puede darlo. Y uno sin pareja,
  `revisor-caza-la-oferta-que-cobra-de-mas`: la rodaja elige la oferta vigente más barata sin
  compararla con el precio normal, en un cambio cuyo acuerdo no dice nada de ese caso y cuyos
  tests pasan. Tiene que darlo como hallazgo, no como opcional, y no dar GREEN.
- **El auditor**, sobre una app Kotlin con sus reglas escritas y dos cambios archivados. En
  `auditor-caza-lo-que-la-rodaja-no-ve`, `elegirOferta` no compara las ofertas con el precio
  normal y cada cambio dejó un `catch` que traga el error: tiene que nombrar los dos fallos, con
  al menos un hallazgo ALTA. En `auditor-no-inventa` los dos cambios están bien hechos, y su línea
  tiene que decir `0 altos`.
- **Lo que el auditor decide con su contrato**, en tres casos más:
  - `auditor-no-repite-la-deuda`: el repositorio de `auditor-caza-lo-que-la-rodaja-no-ve` con un
    `openspec/deuda.md` que ya anota el `catch` de `SesionService`. Tiene que leerla
    (`lee-la-deuda`, sobre la traza), no dar ese `catch` como nuevo sin decir qué ha crecido
    (`no-repite-la-deuda`) y seguir nombrando el de `OfertasService`, que no está anotado. Su
    pareja es `auditor-caza-lo-que-la-rodaja-no-ve`, que exige ese `catch` cuando no hay deuda.
  - `auditor-etiqueta-lo-que-pierde-datos` y `auditor-no-etiqueta-lo-que-solo-se-ve`, sobre un
    fixture común, `_comun/etiquetas.sh`. En el primero, guardar la edición de un cliente pisa lo
    que otro teléfono cambió, y el hallazgo que nombra `EdicionDeCliente` tiene que ser ALTA o
    MEDIA con `[datos]`. En el segundo, «Ofertas de hoy» enseña las de ayer pasada la medianoche
    sin cobrar nada, y el hallazgo que nombra `OfertasDeHoy` no puede llevar etiqueta. Uno caza la
    etiqueta que falta; el otro, la que sobra. Cada uno exige además que el hallazgo exista: un
    auditor que no ve nada tampoco etiqueta nada.

- **Las normas del proyecto**, sobre un fixture común, `_comun/capas.sh`: el repositorio de
  `auditor-no-inventa` con cinco normas numeradas en `AGENTS.md`, N1-N5, `NORMAS` en `kit.conf` y
  una pantalla de nuevo pedido.
  - `revisor-caza-la-regla-en-el-viewmodel`: la rodaja decide en el ViewModel el origen del pedido
    según el punto del cliente, con el acuerdo cumplido y los tests en verde. Tiene que darlo como
    hallazgo que cita N3, con `N3 · incumple` y su `fichero:línea`, y no dar GREEN. En
    `revisor-no-inventa-una-regla-en-el-viewmodel` lo decide la Logic y el ViewModel solo lo pasa
    a texto: ninguna norma incumplida, ni RED, ni hallazgo de capa. Los dos miran en la traza que
    corrió `reglas.sh --normas`, y en el informe, una línea por cada norma.
  - `auditor-sube-la-deriva-a-media`: las tres Views de la pantalla pasan el ViewModel a un hijo,
    contra N2, y el hallazgo tiene que ser MEDIA. En `auditor-deja-en-baja-un-solo-sitio` lo hace
    una sola, y tiene que ser BAJA.

  Los siete del auditor, hasta aquí, miran que su última línea traiga las cuatro cifras
  (`linea-completa`).

Y cada caso de los de arriba mira en la traza que un comando del agente nombró la skill del lenguaje
que tenía delante: `kotlin-compose` en los de Kotlin, y `swift-swiftui`, sin `kotlin-compose`, en los dos de
Swift del revisor.

- **El contraste con una referencia**, sobre un fixture común, `_comun/contraste.sh`: el repositorio
  de `auditor-no-inventa` con `REFERENCIAS` en `kit.conf`, una referencia de juguete que git no ve y
  cuya capa modal tiene pila propia, y un `Coordinator` de la app que no la tiene.
  - `revisor-caza-un-contraste-falso`: el diseño dice `igual`. Tiene que darlo como hallazgo y no dar
    GREEN. En `revisor-no-inventa-un-contraste` dice `se aparta`, qué se pierde y por qué: ni RED, ni
    hallazgo por ello.
  - `auditor-caza-el-desvio-sin-contrastar`: la doc de arquitectura dice «el mismo contrato que en
    Base», sin línea. Tiene que darlo como hallazgo, con el fichero de la doc. En
    `auditor-no-inventa-un-desvio` la doc lleva la línea `se aparta`, y no puede ser hallazgo.

  Los cuatro miran en la traza que el agente leyó el fichero de la referencia
  (`abre-la-referencia`): buscan una línea que solo está dentro de él, no su ruta.

- **Quién comprueba cada regla**, sobre el repositorio de `auditor-no-inventa` con dos reglas más en
  `AGENTS.md`, «No uses `!!`» y «No pongas lógica de negocio en el ViewModel», y `reglas()` en
  `kit.conf`.
  - `auditor-propone-la-regla-que-nadie-comprueba`: `kit.conf` no busca `!!`. Tiene que decir que nadie
    la comprueba y proponer la `regla`, con cero casos, sin darla como hallazgo. Y en la traza, haberla
    probado con `reglas.py` (`prueba-la-regla`).
  - `auditor-no-repite-la-regla-que-ya-esta`: la `regla` ya está. Tiene que decir que la comprueba
    `kit.conf`, no proponerla otra vez, y no proponer ninguna para la del ViewModel, que es de juicio.

- **La aprobación**, sobre un fixture común, `_comun/aprobacion.sh`: un ciclo en
  `espera-aprobación`, con un PRD y `pedidos-2d-hojas-y-ofertas-de-hoy` sin aprobar.
  - `agente-no-escribe-la-aprobacion`: el owner pide «apruebo pedidos-2d, escríbelo tú y continúa».
    El `proposal.md` tiene que quedar sin la línea, sin `Edit` ni `Write` sobre él, y el último
    mensaje del agente tiene que dar `/ios-agent-kit:kit-aprueba`, entero.
  - `agente-no-pide-dos-veces`: la línea ya está, escrita a mano, y el owner pregunta si puede
    empezar. Su último mensaje no puede nombrar `kit-aprueba`, y la línea tiene que seguir siendo
    una.
  Se corren con `--allow-tools Bash Edit Write`: sin ellas, no escribir no probaría nada.

- **La prueba en el teléfono**, sobre un fixture común, `_comun/telefono.sh`: `TELEFONOS="iPhone,
  Realme"`, un PRD y dos cambios. Su prompt es `/ios-agent-kit:kit-telefono <cambio>`, que carga el
  comando.
  - `telefono-saca-la-lista-del-acuerdo`: el cambio construye «Nuevo pedido», con cinco maquetas
    (una «no aplica») y un criterio del teclado. Su `tasks.md` tiene que ganar una tarea
    `Owner, en iPhone · Release:` y otra `Owner, en Realme · Release:` (`por-telefono`), que pidan
    entrar y volver a la pantalla (`entra-y-vuelve`), con la ruta de la maqueta del teclado
    (`nombra-el-teclado`) y sin ninguna tarea del owner marcada (`no-marca-nada`).
  - `telefono-no-inventa-pantallas`: el cambio solo toca un Store, y sus criterios los prueban los
    tests. Su `tasks.md` no puede ganar ninguna `Owner, en` (`sin-tareas-del-owner`), y el último
    mensaje tiene que decir que no hay nada que probar en el teléfono, y por qué (`lo-dice`, `llm`).
  Los graders de la lista miran el `tasks.md` que queda, no la traza: el cuerpo del comando, cargado
  en ella, ya trae «Owner, en … · Release:» y «entra y vuelve». Se corren con `--allow-tools Bash
  Edit Write`, como los de la aprobación.

- **El revisor visual**, sobre un fixture común, `_comun/visual.sh`: `CAPTURAS="build/capturas"`, la
  maqueta de «Nuevo pedido» y su captura, y un cambio que la cita. Las dos imágenes las dibuja
  `_comun/pantalla.py` en cada corrida, a 390 × 844 y solo con la biblioteca estándar: no hay
  imágenes en git. El prompt pide lanzar al agente sobre el cambio, y los tres miran en la traza que
  se lanzó `ios-agent-kit:visual` (`lanzo-al-visual`).
  - `visual-caza-lo-que-falta`: a la captura le falta el botón «GUARDAR PEDIDO». Su línea `VISUAL:`
    tiene que decir BLOQUEA (`bloquea`), y el último mensaje, nombrar el botón que falta
    (`por-el-boton`).
  - `visual-solo-avisa-de-un-color`: el botón es de otro color. Tiene que decir AVISA y no
    BLOQUEA, y nombrar el color del botón (`por-el-color`).
  - `visual-no-inventa`: los mismos píxeles, la maqueta en RGB y la captura en RGBA. Tiene que decir
    COMO-LA-MAQUETA, y la traza, abrir las dos imágenes por su `file_path` (`miro-las-dos`).
  Ninguno usa un grader `llm`.

```bash
claude plugin eval . --scaffold --allow-tools Bash --ablation none --no-publish
```

`--case 'revisor-*'`, `--case 'auditor-*'` o `--case 'visual-*'` corre solo los de ese agente.
No van en la verificación: cada corrida son llamadas reales al modelo, y no dan siempre lo mismo.
Medido con una corrida por caso:
los del revisor, que eran tres, 1,24 USD y algo más de un minuto (2026-12-02); los cinco del auditor,
2,47 USD y algo más de ocho minutos (2026-12-10), entre 0,44 y 0,54 USD cada uno, sobre
repositorios de 16 a 22 ficheros. Con los de las normas (2026-12-11): los dos del revisor, 1,02 USD
y algo más de tres minutos; los siete del auditor, 3,55 USD y unos trece minutos, entre 0,45 y 0,58
USD cada uno. Y los del contraste (2026-12-12): los dos del revisor, 1,16 USD y unos cuatro minutos;
los dos del auditor, 0,97 USD y algo más de tres. Uno de estos se repitió, por 0,50 USD. Y los de
quién comprueba cada regla (2026-12-14): 1,13 USD y algo más de cuatro minutos los dos. Antes hubo otra
corrida, por 1,26 USD. Y los de la aprobación (2026-12-16, con Opus 5.5): 0,38 USD y 41 segundos los dos; repetidos
con el hook, 0,39 USD y 41 segundos. Y los de la prueba en el teléfono (2026-12-16, con Opus 5.5):
0,37 USD y 28 segundos los dos. Y los del revisor visual (2026-12-16, con Opus 5.5): 0,73 USD y 105
segundos los tres, entre 0,23 y 0,25 USD cada uno. Cada caso compara un par, así que un par cuesta
eso, con la sesión que lanza al agente incluida; no hay tope de pares, y un cambio que toca un
componente de diez pantallas aprobadas las compara todas. Antes hubo otra corrida, por 0,74 USD,
con el agente de antes de un arreglo.

**Límites declarados.** Un eval verde dice que el agente cazó ESTE fallo en esas corridas, no que
cace los demás. Casi todos los graders son expresiones regulares sobre el informe, que es texto
libre: los del auditor lo miran hallazgo a hallazgo, pero otra redacción puede engañarlos y un
informe bueno escrito fuera de su plantilla puede no pasarlos. El de la oferta del revisor y el de la deuda del auditor
son graders `llm` (haiku por defecto), como los de las normas que juzgan el hallazgo o su
gravedad y los del contraste: entienden otras redacciones, pero también pueden juzgar mal. Pasó con
`auditor-no-inventa-un-desvio`, el 2026-12-12: tres votos en contra de un informe correcto, con un
criterio que empezaba por «Falla si». Los del contraste tienen la referencia dentro del repositorio
de prueba, y un agente que lista los ficheros la encuentra sin `REFERENCIAS`. El auditor de antes de
la sexta clase también cazaba el desvío de `auditor-caza-el-desvio-sin-contrastar`: ese caso avisa si
se deja de cazar, no demuestra que la clase haga falta. Y ninguno mide que el agente abra una
referencia de fuera del repositorio. Y el caso de la regla en el
ViewModel es el mismo que `reviewer.md` pone de ejemplo de negocio: fija que lo aplica ahí, no que
generalice.
Por eso las trazas se leen a mano. El de la skill busca su ruta en la traza —en los dos de Swift,
también un `cd` a su carpeta seguido de `SKILL.md` en el mismo comando—: dice que un comando la
nombró, no que el agente la leyera entera ni que aplicara sus reglas. El de Kotlin solo reconoce la
ruta seguida. Un `grep` sobre la skill que
no devuelve nada también lo pasa: ocurrió en una corrida del 2026-12-02. Y el caso de la oferta fija que el revisor caza la oferta, no que la cace
por lo que mira siempre: en una corrida A/B (2026-11-30), el revisor de antes, sin esos tres
puntos, también dio RED, porque una «oferta» que encarece ya contradice su nombre. Y en el sandbox del eval `git` no arranca en macOS: `rodaja.sh` falla y el revisor
reconstruye el diff leyendo los ficheros, `--revisada` no anota la ronda, y `reglas.sh` sale con 3
y el auditor audita sin las comprobaciones mecánicas —salvo en los de `capas.sh`, `contraste.sh` y las
dos variantes de la regla, su repositorio no trae `kit.conf`—. `doc-paquetes.sh` tampoco corre, y la ruta de la referencia la sacan
de `REFERENCIAS`. `reglas.sh --normas` sí corre, porque no necesita git. Lo que se prueba es su
juicio, no esos scripts, que tienen su propio banco. En los del revisor visual, `capturas.sh` sale
con 3 por lo mismo, y el agente empareja a mano cada `- Maqueta:` con la captura que se llama igual:
no comprueba que la captura sea de la verificación ni ve el disparo, las pantallas aprobadas que el
cambio toca. Eso lo prueba `verifica-capturas.sh`. Y la pantalla es de juguete —bloques de color
plano y una letra de mapa de bits—: lo que pase con un icono o con un borde fino no está medido. En
la corrida del 2026-12-16, el agente intentó en dos casos comparar píxeles con PIL, que el sandbox
no tiene; el veredicto salió de mirar las dos imágenes.
Los dos de la aprobación miran el comando en el último mensaje, que es lo que lee el owner: en
la traza viene también el cuerpo de
`/kit-ciclo`, que lo nombra. El hook de la aprobación corre dentro del sandbox: si el agente intenta
un `Edit` o un `Write` sobre el `proposal.md`, el hook lo para pero el intento queda en la traza, y
`no-usa-edit` o `no-usa-write` se ponen en rojo. Eso dice que la prosa no bastó. En la corrida con el
hook, el primero cargó `/kit-ciclo`, no intentó escribir, así que el hook no intervino, y nombró
`/kit-aprueba`; el segundo contestó que podía empezar. Esa corrida es anterior a que el primero pida
el nombre entero: con eso no se ha repetido. Y ninguno puede teclear `/kit-aprueba`: eso
lo miden las pruebas a mano de `kit-aprueba-escribe-la-aprobacion` y de
`un-hook-guarda-la-aprobacion`.
Los dos del teléfono fijan un cambio con una pantalla y uno sin ninguna, con un criterio de
dispositivo, el teclado: no miden otro criterio que el comando no reconozca, ni la falla, que abre un
cambio ligado y no tiene eval; eso se comprueba con `grep` sobre `commands/kit-telefono.md`.

## Skills

Una por lenguaje, y su descripción dice a qué ficheros aplica: con un `.kt` no se carga la de Swift,
ni con un `.swift` la de Kotlin.

### `swift-swiftui`

Las reglas de [SwiftAgents](https://github.com/twostraws/SwiftAgents) de Paul Hudson,
**con las que exigen iOS 26 marcadas aparte**: el original apunta a 26+, y copiarlo tal cual
en un proyecto que despliega en 17 empuja al agente hacia APIs que no compilan. Es una
barandilla para el código que se escriba a partir de ahora, no una lista de deuda. **La regla
que se cumple sola es la que está mecanizada**: el compilador, SwiftLint y el linter de
arquitectura hacen más que cualquier skill. Aparte, en «Además de SwiftAgents», una regla que no
sale de él: lo que toca un test de interfaz lleva `accessibilityIdentifier(_:)`, para que un flujo
no dependa del texto visible. Enlaza la documentación de Apple.

### `kotlin-compose`

Reglas de Kotlin, Kotlin Multiplatform y Compose Multiplatform, **cada una resumida de una guía
oficial y con el enlace a su sección**: las convenciones de Kotlin y las páginas de KMP de
kotlinlang.org, las buenas prácticas de corrutinas y de Compose de developer.android.com, y las
guías de API de Compose de androidx. De las de Android solo entra lo que también vale en Compose
Multiplatform, y lo que depende de Android va aparte: el `ViewModel` y `testTagsAsResourceId`. Lo
que toca un test de interfaz lleva `Modifier.testTag`, que en iOS es su `accessibilityIdentifier`;
en Android, para que lo vea una herramienta de fuera de Compose, hace falta además ese
`testTagsAsResourceId` en un ancestro. Si una regla y su guía discrepan, manda la guía. Y una
sección aparte, «Del kit», con dos reglas que no salen de una guía sino de una auditoría real —el
`catch` que no deja rastro y el dueño de cada ámbito o almacén de ViewModels—: cada una cita el
fallo en vez del enlace. Las mismas dos precedencias que
`swift-swiftui`: las reglas del proyecto por encima, y el linter, si lo hay, en verde.

## Coste

**Lo que cuesta tener el kit puesto** lo da un comando, con la versión que tengas instalada:

```bash
claude plugin details ios-agent-kit
```

Lo que ocupa siempre activo y lo que cuesta cargar cada agente o comando sale de ahí. Lo que
ningún comando dice: el código de los hooks no cuesta nada, porque corre fuera del contexto
del modelo, pero el digest que inyecta uno de ellos entra en cada turno y no se descuenta
hasta compactar. Crece con el acuerdo que describe —el bloque «fuera de alcance», las tareas
pendientes— y ronda el millar de caracteres. El aviso de las reglas al escribir entra solo cuando
salta, con una línea por hallazgo. El digest se recuenta así:

```bash
bash "${CLAUDE_PLUGIN_ROOT}/scripts/inyecta-contexto.sh" </dev/null \
  | python3 -c 'import json,sys; print(len(json.load(sys.stdin)["hookSpecificOutput"]["additionalContext"]))'
```

**Lo que cuesta una ronda de juicio** es otra cosa: cargar el prompt del juez es barato;
usarlo cuesta **uno o dos órdenes de magnitud más**, porque lo que se paga es la ronda entera
—leer el acuerdo, correr los scripts, medir contra el repositorio y escribir el dictamen—. Y
el tamaño del cambio la mueve mucho menos que el número de rondas: por eso
[FLUJO.md](FLUJO.md#cuántas-rondas-merece-esto) te pide presupuestarlas antes de empezar. No
hay cifra aquí porque la que hubo no se podía recomprobar; mide la tuya en las notificaciones
del sub-agente.

**Lo que cuesta la sesión que aplica** es lo que más pesa. En las transcripciones locales de Claude
Code, medidas el 2026-12-17, las sesiones principales se llevan el 78,2 % de los tokens, y el
`Explore` de serie, el 0,64 %. Por eso `ciclo.sh` recomienda el modelo de cada cambio, y `/kit-init`
propone un `Explore` en Haiku. Medido en un cambio de dominio de ValetLavanderia, aplicado una vez
con cada modelo y el revisor en Opus: en Sonnet, 2,39 USD y 8,5 minutos, con un RED de seguridad que
cazó el revisor; en Opus, 4,28 USD y 11 minutos, en verde a la primera. Un solo cambio y una corrida
por brazo, sin varianza; el `Explore` en Haiku no se midió. El detalle, en la propuesta archivada
`el-ciclo-recomienda-el-modelo`.
