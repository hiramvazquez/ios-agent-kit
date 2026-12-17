# preparacion-del-proyecto Specification

## Purpose

Que `/kit-init` deje un proyecto listo para el kit mirando lo que hay en él —Swift o Gradle—, y
que las plantillas den un punto de partida para los dos, sin que la primera firma salga en rojo por
algo que el propio build genera.

## Requirements

### Requirement: `/kit-init` reconoce un repositorio Gradle

`/kit-init` SHALL detectar un repositorio Gradle por `settings.gradle`, `settings.gradle.kts` o
`gradlew`, SHALL listar los módulos que declara `settings`, y SHALL escribir un `kit.conf` con pasos
de Gradle, a partir del bloque KMP de la plantilla. En ese `kit.conf` NO SHALL haber pasos de
SwiftPM, salvo que el repositorio tenga además paquetes Swift.

#### Scenario: Una app KMP

- **WHEN** se corre `/kit-init` sobre un repositorio con `settings.gradle.kts`
- **THEN** el `kit.conf` que escribe no contiene `swift build`
- **AND** termina con `/kit-verifica` en verde

### Requirement: Lo que Gradle genera se ignora antes de la primera firma

En un repositorio Gradle, `/kit-init` SHALL asegurar en `.gitignore` las rutas que Gradle genera
—`build/`, `.gradle/`, `.kotlin/` y `local.properties`— antes de verificar, sin duplicar las que ya
estén.

#### Scenario: Un .gitignore sin las rutas de Gradle

- **WHEN** el `.gitignore` del repositorio no las cubre
- **THEN** después de `/kit-init` las cubre, y la primera firma no sale en rojo por un fichero
  generado

### Requirement: Las plantillas sirven para Swift y para KMP

`plantillas/kit.conf.ejemplo` SHALL traer un bloque KMP comentado: `JAVA_HOME` fijado en vez de
heredado del shell, salvo cuando `CI=true`, que usa el que deja el CI; tests del código compartido,
build de Android, lint, `FUENTES` y un `LIMITES` propio de KMP. `plantillas/openspec-config.yaml.ejemplo`
SHALL tener un contexto que no dependa del lenguaje.

#### Scenario: El bloque KMP, descomentado

- **WHEN** se descomenta el bloque KMP de `kit.conf.ejemplo`
- **THEN** el fichero pasa `bash -n`

#### Scenario: Una configuración de OpenSpec neutra

- **WHEN** se busca Swift, SPM o Xcode en `openspec-config.yaml.ejemplo`
- **THEN** no aparece

#### Scenario: El JAVA_HOME en el CI

- **WHEN** se carga el bloque KMP descomentado con `CI=true` y `JAVA_HOME` ya puesto
- **THEN** `JAVA_HOME` sigue siendo el que estaba

### Requirement: /kit-init propone las comprobaciones mecánicas

`plantillas/kit.conf.ejemplo` SHALL traer, comentadas y en un bloque propio que descomentar el
bloque KMP no activa, reglas de capa para un proyecto KMP con View, ViewModel, Logic y Module, y las
cuatro reglas con nombre. `/kit-init` SHALL proponerlas en un proyecto que tenga esas capas, y NO
SHALL activarlas sin decirlo.

#### Scenario: Una app KMP con capas

- **WHEN** se corre `/kit-init` en un proyecto con ficheros `*View.kt` y `*Logic.kt`
- **THEN** propone las reglas de capa de la plantilla con los nombres de sus módulos

### Requirement: Las propuestas de dinero llevan la configuración mal

`plantillas/openspec-config.yaml.ejemplo` SHALL pedir, en las reglas de la propuesta, que una
propuesta que toca dinero, permisos o borrado de datos incluya al menos un escenario con la
configuración equivocada o desfasada.

#### Scenario: Un proyecto recién preparado

- **WHEN** `/kit-init` deja el `openspec/config.yaml` de la plantilla
- **THEN** sus reglas de propuesta llevan esa regla

### Requirement: La plantilla enseña un paso externo de interfaz

`plantillas/kit.conf.ejemplo` SHALL traer, comentado, un `paso_externo` que ejecuta los flujos de
interfaz con Maestro, en el bloque Swift y en el KMP. Su comentario SHALL decir por qué es externo
y no `paso`: necesita un dispositivo arrancado y puede fallar por él. Y SHALL decir que arrancar el
dispositivo y fijar la versión de Maestro son cosa del proyecto.

#### Scenario: La plantilla, tal cual

- **WHEN** se busca `maestro test` en `kit.conf.ejemplo`
- **THEN** aparece en una línea comentada con `paso_externo`, en el bloque Swift y en el KMP
- **AND** el comentario dice que el dispositivo y la versión de Maestro los pone el proyecto

#### Scenario: Los bloques, descomentados

- **WHEN** se descomentan el bloque KMP y el de REGLAS de `kit.conf.ejemplo`, cada uno con su `sed`
- **THEN** los dos pasan `bash -n`
- **AND** el paso de Maestro sigue comentado: descomentar un bloque no lo activa

### Requirement: La plantilla enseña a exigir un doble por ViewModel

El bloque de reglas de `plantillas/kit.conf.ejemplo` SHALL traer, comentado, un `paso` que nombre
cada `*ViewModel.kt` de producción cuyos tests no tengan una clase que implemente su
`*LogicProtocol`, y SHALL decir por qué es un `paso` y no una `regla_tests`. Descomentar el bloque
KMP NO SHALL activarlo.

#### Scenario: El paso, descomentado

- **WHEN** se descomenta ese `paso`
- **THEN** el fichero pasa `bash -n`

### Requirement: /kit-init propone tests de arquitectura con Konsist

En un repositorio Gradle, `/kit-init` SHALL proponer un módulo JVM `konsist/` con los tests de
`plantillas/konsist/` y un `paso "arquitectura · konsist"` que los corra sin darlos por al día. NO
SHALL añadir la dependencia, el módulo ni el `paso` sin el sí del owner, y NO SHALL instalar nada.

#### Scenario: Un proyecto KMP sin respuesta

- **WHEN** `/kit-init` propone Konsist y el owner no dice que sí
- **THEN** ni `settings.gradle.kts` ni el catálogo de versiones ni `kit.conf` cambian

#### Scenario: Un proyecto Swift

- **WHEN** se corre `/kit-init` en un proyecto sin Gradle
- **THEN** no propone Konsist

### Requirement: /kit-init propone el CI que corre la misma verificación

`plantillas/ci-kit-verifica.yml.ejemplo` SHALL ser un workflow de GitHub Actions con un job
`kit-verifica` que corra `verifica.sh` del kit, fijado a una versión, y que falle si sale con 1 o
con 3. NO SHALL filtrar por rutas. `/kit-init` SHALL proponerlo con la versión del kit instalada, y
NO SHALL escribirlo en `.github/workflows/` sin el sí del owner.

**Límite declarado.** No corre los `paso_externo`.

#### Scenario: La plantilla

- **WHEN** se lee `ci-kit-verifica.yml.ejemplo`
- **THEN** su job `kit-verifica` corre `verifica.sh`, y no lleva `paths:` ni `paths-ignore:`

#### Scenario: Sin respuesta del owner

- **WHEN** `/kit-init` propone el CI y el owner no dice que sí
- **THEN** no existe `.github/workflows/kit-verifica.yml`

### Requirement: /kit-init averigua si se puede proteger la rama, sin escribir en GitHub

Al proponer el CI, `/kit-init` SHALL leer con `gh`, solo con lecturas, si el repositorio es público y
si la rama principal está protegida y exige el check `kit-verifica`. Si es privado y la rama no está
protegida, o si no puede leerlo, SHALL preguntar al owner si su plan permite proteger ramas. NO SHALL
deducir el plan de un error, NO SHALL escribir en GitHub y NO SHALL proteger la rama.

#### Scenario: Un repositorio privado sin la rama protegida

- **WHEN** se corre `/kit-init` en un repositorio privado cuya rama principal no está protegida
- **THEN** pregunta al owner si su plan permite proteger ramas en privados
- **AND** la configuración del repositorio en GitHub no cambia

#### Scenario: Sin gh

- **WHEN** se corre `/kit-init` en una máquina sin `gh` o sin sesión
- **THEN** pregunta al owner, en vez de suponer un camino

#### Scenario: La rama ya protegida con el check del kit

- **WHEN** la rama principal está protegida y exige `kit-verifica`
- **THEN** `/kit-init` dice que el CI ya bloquea, y no pregunta el plan

### Requirement: /kit-init describe el camino que toca, y los dos si no lo sabe

Con la protección de rama disponible, `/kit-init` SHALL recomendar proteger `main`, exigir el check
`kit-verifica` y no dejar que se lo salten los administradores, y SHALL decir que lo hace el owner.
Sin ella, SHALL decir que el CI solo avisa y que lo que bloquea es la puerta `pre-commit` local, con
su límite. Si no sabe cuál es, SHALL describir los dos, sin suponer ninguno.

#### Scenario: Con protección de rama

- **WHEN** el repositorio es público, o el owner dice que su plan permite proteger ramas en privados
- **THEN** `/kit-init` recomienda proteger `main` y exigir `kit-verifica`, sin excepción para los
  administradores
- **AND** dice que el kit no lo hace: lo hace el owner en GitHub

#### Scenario: Sin protección de rama

- **WHEN** el owner dice que su plan no permite proteger ramas en un repositorio privado
- **THEN** `/kit-init` dice que el CI avisa en cada push pero no impide el merge
- **AND** dice que la defensa que bloquea es la puerta `pre-commit` local, que se salta con
  `--no-verify` y no existe en una máquina donde no se ha corrido `/kit-verifica`
- **AND** remite a la lista de `docs/PIEZAS.md` con lo que hay que activar si el plan cambia

#### Scenario: Sin respuesta del owner

- **WHEN** el repositorio es privado y el owner no contesta qué plan tiene
- **THEN** `/kit-init` describe los dos caminos y no da ninguno por hecho

### Requirement: Qué activar al pasar a un plan con protección está escrito en un sitio

`docs/PIEZAS.md`, en «La puerta de commit», SHALL traer la lista de qué activar en GitHub para que el
CI bloquee: proteger `main`, exigir el check `kit-verifica`, exigir pull request, no dejar que se lo
salten los administradores, y cómo comprobarlo solo leyendo. La plantilla de CI SHALL remitir a ella.

#### Scenario: Un proyecto que pasa a Pro

- **WHEN** el owner de un repositorio privado en Free pasa a un plan con protección de rama
- **THEN** encuentra en `docs/PIEZAS.md` los pasos, con `kit-verifica` y «Do not allow bypassing the
  above settings»

### Requirement: /kit-init propone las normas del proyecto

`plantillas/kit.conf.ejemplo` SHALL traer `NORMAS` comentado, con un ejemplo. `/kit-init` SHALL
proponer `NORMAS` con las secciones de `AGENTS.md` y de la doc de arquitectura que contienen normas
de capa, y la numeración que les falte. NO SHALL editar `AGENTS.md` ni la doc: la numeración la
aplica el owner.

#### Scenario: Un AGENTS.md con normas sin número

- **WHEN** se corre `/kit-init` en un proyecto cuyo `AGENTS.md` tiene una sección «Capas» con
  viñetas sin número
- **THEN** propone `NORMAS` con esa sección y un número para cada viñeta
- **AND** `AGENTS.md` no cambia

### Requirement: El acuerdo dice dónde vive cada regla de negocio nueva

La regla `proposal` de `plantillas/openspec-config.yaml.ejemplo` SHALL pedir, para cada regla de
negocio nueva, un criterio que diga en qué método de qué Logic vive y qué test de esa Logic la fija.
Si `openspec/config.yaml` ya existe y no lo pide, `/kit-init` SHALL proponer añadirlo, sin quitar
nada.

#### Scenario: La plantilla

- **WHEN** se busca `LogicTest` en `openspec-config.yaml.ejemplo`
- **THEN** aparece en la regla `proposal`, con un ejemplo de criterio

#### Scenario: Un config.yaml que ya existe

- **WHEN** se corre `/kit-init` en un proyecto con `openspec/config.yaml` que no lo pide
- **THEN** propone la línea nueva y el resto del fichero no cambia

### Requirement: /kit-init pregunta las referencias de arquitectura

`/kit-init` SHALL preguntar al owner si el proyecto sigue la arquitectura de otro. SHALL proponer
como candidatas las dependencias que traen `AGENTS.md` y los proyectos que `AGENTS.md` o
`CLAUDE.md` citan como origen. SHALL escribir en `REFERENCIAS` de `kit.conf` solo las que el owner
confirme. NO SHALL escribirlas sin respuesta.

#### Scenario: Un AGENTS.md que dice de dónde sale

- **WHEN** se corre `/kit-init` en un proyecto cuyo `AGENTS.md` dice que sale de AppStarter y de
  AppFoundation
- **THEN** propone las dos como referencias y pregunta dónde están
- **AND** `kit.conf` solo lleva las que el owner confirma

#### Scenario: Sin referencias

- **WHEN** el owner dice que el proyecto no sigue a ninguno
- **THEN** `kit.conf` no lleva `REFERENCIAS`

### Requirement: Las plantillas enseñan las referencias y su contraste

`plantillas/kit.conf.ejemplo` SHALL traer `REFERENCIAS` comentado, con un ejemplo por ruta y otro
con `paquete:`. La regla `design` de `plantillas/openspec-config.yaml.ejemplo` SHALL pedir, si hay
referencias, una línea `Contraste:` en cada decisión que toca una pieza que una referencia también
tiene, con una de tres formas: `igual`; `se aparta`, con en qué, qué se pierde y por qué; o
`ninguna referencia lo cubre`, con qué se buscó.

#### Scenario: La plantilla de OpenSpec

- **WHEN** se busca `Contraste:` en `openspec-config.yaml.ejemplo`
- **THEN** aparece en la regla `design`, con las tres formas

#### Scenario: La plantilla de kit.conf

- **WHEN** se busca `REFERENCIAS` en `kit.conf.ejemplo`
- **THEN** aparece comentado, con una ruta y con `paquete:`

### Requirement: La doc de arquitectura se declara en kit.conf

`plantillas/kit.conf.ejemplo` SHALL traer `ARQUITECTURA` comentado, con la ruta de un ejemplo.
`/kit-init` SHALL proponer declararla si `AGENTS.md` o `CLAUDE.md` nombran una doc de arquitectura,
con esa ruta.

#### Scenario: Un CLAUDE.md que nombra su doc

- **WHEN** se corre `/kit-init` en un proyecto cuyo `CLAUDE.md` dice que la arquitectura está en
  `docs/ARQUITECTURA.md`
- **THEN** propone `ARQUITECTURA="docs/ARQUITECTURA.md"` en `kit.conf`

### Requirement: /kit-init dice qué frase cubre cada regla que propone

Al proponer las reglas de `reglas()`, `/kit-init` SHALL decir, para cada una, qué frase de `AGENTS.md`
o de la doc de arquitectura comprueba. NO SHALL editar esos ficheros: lo que se hace con la frase lo
decide el owner.

#### Scenario: Una regla de capa

- **WHEN** `/kit-init` propone «View sin Logic ni datos» en un proyecto cuyo `AGENTS.md` dice que la
  View nunca referencia un Logic, un Service ni un Store
- **THEN** cita esa frase junto a la regla
- **AND** `AGENTS.md` no cambia

### Requirement: La plantilla enseña cómo dejar las capturas

El bloque KMP de `plantillas/kit.conf.ejemplo` SHALL traer `CAPTURAS` y `COMPONENTES`, comentadas,
y un comentario con el patrón del test que pinta una pantalla a imagen en la JVM: el tamaño y los
datos de la maqueta, el nombre de su fichero y guardar sin tragarse el fallo. SHALL decir que ese
test no se salta por estar al día y que el kit no instala librerías.

#### Scenario: La plantilla, tal cual

- **WHEN** se busca `CAPTURAS` y `COMPONENTES` en `kit.conf.ejemplo`
- **THEN** aparecen comentadas en el bloque KMP, con el patrón del test

#### Scenario: El bloque, descomentado

- **WHEN** se descomenta el bloque KMP con su `sed`
- **THEN** pasa `bash -n`
- **AND** `CAPTURAS` y `COMPONENTES` siguen comentadas: descomentar el bloque no las activa

### Requirement: /kit-init propone un `Explore` en Haiku

`/kit-init` SHALL proponer copiar `plantillas/Explore.md.ejemplo` a `.claude/agents/Explore.md` del
proyecto, y SHALL escribirlo solo con el sí del owner. La plantilla SHALL llamarse `Explore`, llevar
`model: haiku` y solo herramientas de lectura. Si el proyecto ya tiene un
`.claude/agents/Explore.md`, NO SHALL tocarlo.

#### Scenario: El owner dice que sí

- **WHEN** `/kit-init` lo propone y el owner acepta
- **THEN** el proyecto gana `.claude/agents/Explore.md` con `model: haiku`

#### Scenario: Ya tiene uno

- **WHEN** el proyecto ya tiene `.claude/agents/Explore.md`
- **THEN** `/kit-init` lo dice y no lo propone
