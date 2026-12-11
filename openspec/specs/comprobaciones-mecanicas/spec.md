# comprobaciones-mecanicas Specification

## Purpose

Que las reglas de un proyecto que se pueden comprobar buscando texto las compruebe la verificación,
y no la memoria de un revisor.

## Requirements

### Requirement: Un proyecto declara sus reglas en kit.conf

`kit.conf` SHALL poder declarar reglas con `regla "<nombre>" <ficheros> <expresión> [excepto
<rutas>]` dentro de una función `reglas()`. Si `reglas()` existe, la verificación SHALL correrla
como un paso, «reglas del proyecto», en rojo con cualquier regla rota, y cada hallazgo SHALL salir
con su `fichero:línea`. Sin `reglas()`, la verificación SHALL ser la de antes.

#### Scenario: Una regla de capa rota

- **WHEN** un `*View.kt` nombra un `*Service` y `kit.conf` lo prohíbe con una `regla`
- **THEN** el paso «reglas del proyecto» sale en rojo con ese `fichero:línea`

#### Scenario: Un kit.conf de antes

- **WHEN** `kit.conf` no define `reglas()`
- **THEN** la verificación no tiene ese paso y firma como antes

### Requirement: Una regla que no mira no sale en verde

Una regla que no puede mirar —un directorio que no existe, ningún fichero que mirar, una expresión
inválida— y un comando de `reglas()` que falla SHALL contar como rotos. Un `kit.conf` que declara
`reglas()` y, cargado, no la deja definida —un error de sintaxis, un heredoc sin cerrar— SHALL
hacer salir la verificación con «no pude mirar», sin firmar.

**Límite declarado.** La declaración se reconoce al principio de una línea, no detrás de otra orden
en la misma. Y una línea de texto que empiece por `reglas()` dentro de un heredoc o una cadena
cuenta como declaración: sin una de verdad, bloquea la firma en vez de darla.

#### Scenario: Una errata en reglas()

- **WHEN** `reglas()` llama a `regla_secreto`, que no existe
- **THEN** el paso sale en rojo, en vez de firmar en verde sin haber mirado nada

#### Scenario: Un directorio que no existe

- **WHEN** una regla mira un directorio que no existe
- **THEN** sale rota y lo dice

### Requirement: El kit trae hechas las reglas de seguridad

El kit SHALL traer `regla_secretos`, `regla_consola` y `regla_http`. Las dos últimas SHALL mirar
solo el código de producción, sin los tests; `regla_consola` SHALL contar también `System.out` y
`System.err`, y `regla_http` NO SHALL contar un `xmlns`. `regla_secretos` SHALL mirar todo lo que
git ve, sin saltarse lo generado, lo binario ni lo grande, SHALL cazar un `sb_secret_` y un JWT
cuya carga diga `service_role`, y NO SHALL cazar uno con otro `role`.

#### Scenario: Un JWT de la clave anónima

- **WHEN** el código lleva un JWT cuya carga dice `"role": "anon"`
- **THEN** `regla_secretos` no lo cuenta

### Requirement: El kit trae hecha la regla del catch mudo

`regla_catch_mudo` SHALL cazar un `catch` del código de producción cuyo bloque no relanza ni llama
a la función del registro de errores que se le da, y NO SHALL contar los de la lista de
justificadas. El bloque SHALL leerse sin comentarios ni cadenas: un `throw` escrito en un
comentario no lo salva.

#### Scenario: Un catch mudo

- **WHEN** un fichero de producción tiene `catch (_: PowerSyncException) { }`
- **THEN** `regla_catch_mudo` lo nombra con su `fichero:línea`

### Requirement: Las reglas se corren sin compilar

`scripts/reglas.sh` SHALL correr solo las reglas de `kit.conf`, sin ningún otro paso, y SHALL
salir con 0 sin hallazgos y con 1 con alguno.

#### Scenario: Antes de leer el código

- **WHEN** alguien corre `reglas.sh` en un proyecto con `reglas()`
- **THEN** salen sus hallazgos sin que se compile nada

### Requirement: Las reglas se comprueban al escribir un fichero

Un hook `PostToolUse` del kit, para `Edit`, `Write` y `MultiEdit`, SHALL correr las reglas de
`kit.conf` sobre el fichero recién escrito. Si rompe una, SHALL salir con 2 y escribir en su salida
de error cada hallazgo con su `fichero:línea` y qué hacer. Si no, SHALL salir con 0 y callar.

**Límite declarado.** Avisa, no deshace. Lo escrito por `Bash`, un generador o un editor no pasa
por aquí.

#### Scenario: Un Write que rompe una regla

- **WHEN** el agente escribe un `*View.kt` con `TimeZone.currentSystemDefault()` y `kit.conf` lo
  prohíbe en las Views con una `regla`
- **THEN** el hook sale con 2
- **AND** su salida de error nombra la regla con ese `fichero:línea`

#### Scenario: Un Write limpio

- **WHEN** el agente escribe un `*View.kt` que no rompe ninguna regla
- **THEN** el hook sale con 0 y no escribe nada en ninguna salida

### Requirement: Al escribir, solo cuenta el fichero escrito

El hook SHALL mirar solo el fichero de la entrada, y solo si es del repositorio del proyecto de la
sesión (`CLAUDE_PROJECT_DIR`), con su `kit.conf`; de otro repositorio NO SHALL cargar nada. Una
`regla` SHALL aplicarse si el fichero está en sus directorios, casa con su patrón y no está
exceptuado; si no, NO SHALL decir nada. `regla_secretos` SHALL mirarlo si git lo ve, aunque esté
fuera de `FUENTES`. El hook NO SHALL correr ningún `paso`, ni compilar, ni guardar estado.

#### Scenario: Hallazgos en otros ficheros

- **WHEN** el repositorio tiene reglas rotas en otros ficheros y el agente escribe uno limpio
- **THEN** el hook sale con 0 sin nombrar ninguno de los otros

#### Scenario: Una ruta exceptuada

- **WHEN** el agente escribe un fichero bajo una ruta que la regla exceptúa
- **THEN** esa regla no dice nada de él

#### Scenario: Un secreto fuera de FUENTES

- **WHEN** el agente escribe un `sb_secret_` en un fichero de `openspec/` y `reglas()` llama a
  `regla_secretos`
- **THEN** el hook sale con 2 y nombra ese `fichero:línea`

#### Scenario: Un fichero de otro repositorio

- **WHEN** la sesión está abierta en un repositorio y el agente escribe un fichero de otro
- **THEN** el hook sale con 0, sin salida
- **AND** el `kit.conf` de ese otro repositorio no se carga

### Requirement: El hook calla donde no hay reglas que mirar

Fuera del repositorio de la sesión, sin `CLAUDE_PROJECT_DIR`, sin `kit.conf`, sin `reglas()`, con
el fichero fuera de un repositorio git o con una entrada que no trae ruta, el hook SHALL salir con 0 sin escribir nada, ni en las salidas ni en disco. SHALL leer su
entrada con un tope de un segundo. Un `kit.conf` que declara `reglas()` y no la deja definida, y una
regla que no puede mirar el fichero, SHALL avisar como un hallazgo.

#### Scenario: Un repositorio sin kit.conf

- **WHEN** el agente escribe un fichero en un repositorio sin `kit.conf`
- **THEN** el hook sale con 0, sin salida
- **AND** `git status` de ese repositorio no cambia

#### Scenario: Una entrada que no se cierra

- **WHEN** el hook recibe un pipe abierto que nunca cierra
- **THEN** sale con 0 en menos de dos segundos

#### Scenario: Un kit.conf roto

- **WHEN** `kit.conf` declara `reglas()` y un heredoc sin cerrar se la traga
- **THEN** el hook sale con 2 y dice que las reglas no se pudieron cargar

### Requirement: Las reglas de un fichero se corren a mano

`reglas.sh --fichero <ruta>` SHALL correr las reglas de `kit.conf` sobre ese fichero solo, con las
mismas reglas de aplicación que el hook y la salida de `reglas.sh`, y SHALL salir con 0 sin
hallazgos, con 1 con alguno y con 3 si el fichero no existe o las reglas no se pudieron cargar. Una
regla que no aplica a ese fichero NO SHALL contar como «no pude mirar».

#### Scenario: Un fichero al que no aplica ninguna regla

- **WHEN** se corre `reglas.sh --fichero` sobre un `README.md` con reglas que solo miran `*.kt`
- **THEN** sale con 0

### Requirement: El python de las reglas no ejecuta código del venv del proyecto

El python de las reglas, al escribir y al verificar, SHALL arrancar sin el directorio actual, sin
las variables `PYTHON*` y sin `site`: un `.pth` o un `sitecustomize.py` del venv del proyecto NO
SHALL ejecutarse, y los hallazgos y el código de salida SHALL ser los mismos que sin ellos. El
`kit.conf` del proyecto se sigue cargando como hasta ahora.

#### Scenario: Un sitecustomize del proyecto con su venv en el PATH

- **WHEN** el agente escribe un fichero que rompe una regla, con el venv del proyecto el primero en
  el PATH, un `.pth` de ese venv que añade la raíz y un `sitecustomize.py` en ella
- **THEN** el hook sale con 2 y nombra el hallazgo, como sin el `sitecustomize.py`
- **AND** el código de ese `sitecustomize.py` no se ejecuta, ni en el hook ni con
  `reglas.sh --fichero`

#### Scenario: Un proyecto sin kit.conf con su venv en el PATH

- **WHEN** el agente escribe un fichero de un proyecto sin `kit.conf`, con el mismo venv, `.pth` y
  `sitecustomize.py`
- **THEN** el hook sale con 0 y no escribe nada
- **AND** el código de ese `sitecustomize.py` no se ejecuta

#### Scenario: Un sitecustomize que escribe en la salida o termina el proceso

- **WHEN** el `sitecustomize.py` escribe en la salida estándar, o termina el proceso, y el fichero
  escrito rompe una regla
- **THEN** el hook sale con 2 y nombra el hallazgo

#### Scenario: Un proyecto sin ficheros .py en la raíz

- **WHEN** las reglas corren en un repositorio sin ningún `.py` en la raíz
- **THEN** la salida y el código de `reglas.sh`, de `reglas.sh --fichero` y del hook son los mismos
  que sin `-S`

Decisión del owner (2026-12-10), tras el juez: este escenario vale cuando `site` no ejecuta nada del
proyecto: sin su venv en el PATH, o con uno sin `.pth` que ejecuten código ni `sitecustomize.py`.
Con un `.pth` que ejecuta código, la salida cambia, y ese cambio es lo que pide el requisito.

### Requirement: Una regla puede mirar solo los tests

`kit.conf` SHALL poder declarar `regla_tests`, con la forma de `regla`, que mire solo los tests:
lo que está bajo una carpeta `test`, `tests`, `test<Algo>` (como `testFixtures`), `*Test` o
`*Tests`, o se llama `*Test` o `*Tests`.
Cada hallazgo SHALL salir con su `fichero:línea`, y sin ningún test que mirar SHALL salir rota.
`regla` NO SHALL mirar los tests, como hoy.

**Límite declarado.** Mira líneas: no casa una llamada partida en dos, ni una correspondencia entre
ficheros.

#### Scenario: Un ViewModel probado con su Logic real

- **WHEN** un `*ViewModelTest.kt` de `commonTest` construye `OfertasViewModel(OfertasLogic(…))` y
  `kit.conf` lo prohíbe con una `regla_tests`
- **THEN** el paso «reglas del proyecto» sale en rojo con ese `fichero:línea`

#### Scenario: La misma expresión en producción

- **WHEN** esa construcción está en un fichero de `commonMain`
- **THEN** la `regla_tests` no la cuenta

#### Scenario: Un PIN escrito en los guiones de tests

- **WHEN** `supabase/tests/probar.sh` lleva `pin=123456` y una `regla_tests` sobre `supabase/tests`
  lo prohíbe
- **THEN** sale ese `fichero:línea`

#### Scenario: Sin tests que mirar

- **WHEN** una `regla_tests` mira un directorio sin ningún test
- **THEN** sale rota y lo dice
