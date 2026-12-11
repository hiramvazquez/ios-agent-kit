## Context

Hoy, en el kit:

- `reglas.py expresion` se salta los tests: `es_test` reconoce las carpetas `test`, `tests`,
  `test<Algo>` y `*Test`/`*Tests`, y los ficheros `*Test`/`*Tests`. `regla_consola`, `regla_http` y
  `regla_catch_mudo` también se los saltan. `regla_secretos` no, porque mira todo lo que git ve.
- La puerta de commit es un hook de git en la máquina de quien commitea. Su límite está escrito: se
  la salta `--no-verify`, y también un merge, un revert, un cherry-pick o un rebase.
- `verifica.sh` se ubica solo, por `BASH_SOURCE`, y sale con 0 (verde), 1 (rojo) o 3 («no pude
  mirar»).

En ValetLavanderia, medido el 2026-12-09 sin cambiar el repositorio:

- 12 ficheros `*ViewModelTest.kt`. La expresión `\b[A-Z]\w*ViewModel\(\s*[A-Z]\w*Logic\(` da 21
  líneas en 5 de ellos. Otras 8 construcciones de un ViewModel acaban la línea en `(`, y la Logic va
  en la siguiente.
- El bucle de la auditoría, que busca en el `commonTest` de cada módulo una clase que implemente
  `<Base>LogicProtocol`, da 18 ViewModels sin doble y 5 con doble, con 0 falsos positivos.
- `kit.conf` fija `JAVA_HOME` con `/usr/libexec/java_home -v 21`, que solo existe en macOS. Tiene
  pasos de iOS (`compileKotlinIosSimulatorArm64`, `iosSimulatorArm64Test`).
- No tiene `.github/`. Su repositorio en GitHub es privado. El del kit es público, y sus versiones
  llevan tags `ios-agent-kit--vX.Y.Z`.

## Goals / Non-Goals

**Goals:**
- Que una norma sobre tests que se pueda buscar como texto sea una regla, y no un `paso` a mano.
- Que lo que no es una línea de texto, como una correspondencia o una firma partida, tenga una vía
  propuesta: un `paso` sin dependencias, o Konsist con el sí del owner.
- Que la verificación que firma corra también donde no se puede saltar, y decir qué falta para que
  bloquee.

**Non-Goals:**
- Que el kit añada dependencias o cambie la configuración de GitHub por su cuenta.
- Mantener tests de Konsist del proyecto.
- Correr los pasos externos en el CI.

## Decisions

### D1 · `regla_tests`, con el mismo motor

`reglas.py expresion` gana `--tests`, que invierte el filtro: solo mira lo que `es_test` reconoce.
`lib-kit.sh` gana `regla_tests`, con la forma de `regla` y la misma lista de directorios por
defecto. No hay otro reconocimiento de tests: si `es_test` cambia, cambian los dos.

Con DIR explícito, `regla_tests "PIN" '*.sh' '<expr>' supabase/tests` mira `supabase/tests/`, que es
test por su carpeta. `maestro/` no lo es. Por eso el `paso` de los PIN de Maestro de ValetLavanderia
seguiría siendo un `paso`. Es un límite, y se dice en la cabecera de `reglas.py`: el kit reconoce
los tests por el nombre, no por lo que hacen.

Con `las-reglas-se-comprueban-al-escribir`, `--solo` también vale con `--tests`, y el hook avisa al
escribir un test.

Alternativa descartada: una opción `--tests` en `regla`. Cambia el significado de una línea según
un argumento del final, y `regla_tests` se lee en `kit.conf` sin saber nada más.

### D2 · La correspondencia, como `paso` de la plantilla

La norma de H2 dice: cada ViewModel tiene un doble de su Logic en sus tests. No dice «ninguna línea
contiene X». Es una correspondencia entre dos ficheros, y `reglas.py` mira líneas. El bloque de
reglas de la plantilla trae el bucle de la auditoría, comentado y adaptado a `FUENTES`, con su
comentario: por qué es un `paso`, qué da en ValetLavanderia y que da por bueno un doble que herede
la lógica (H8). Es la vía sin dependencias. La vía con dependencias es D3.

### D3 · Konsist, no detekt

Lo que se pidió: tests de arquitectura para Kotlin que encajen con KMP y con una verificación sin
red.

**Konsist** (consultado el 2026-12-09):

- Se añade como dependencia de test desde Maven Central:
  https://docs.konsist.lemonappdev.com/getting-started/getting-started/add-konsist-dependency.md
  La versión que daba esa página era `1.0.0-beta.1`.
- Lee el código con su propio compilador de Kotlin, y declara compatibilidad con proyectos KMP:
  https://docs.konsist.lemonappdev.com/help/compatibility.md
- Para KMP recomienda un módulo aparte: «To decouple Konsist tests from a single platform, a
  dedicated module containing Konsist tests should be added».
  https://docs.konsist.lemonappdev.com/advanced/isolate-konsist-tests.md
- Esa misma página avisa de que Gradle da el módulo por al día si no ha cambiado él, aunque cambien
  los demás. Propone `outputs.upToDateWhen { false }` en su tarea de test, o `--rerun-tasks`.
- Sus ámbitos separan producción y tests de todo el proyecto (`scopeFromProduction`,
  `scopeFromTest`), y también por módulo, source set, directorio o fichero:
  https://docs.konsist.lemonappdev.com/writing-tests/koscope.md

**Reglas propias de detekt** (consultado el 2026-12-09):

- Necesitan un módulo de reglas que extienda `Rule`, registrado con `META-INF/services` y
  `detektPlugins`. Todas vienen desactivadas por defecto:
  https://detekt.dev/docs/introduction/extensions/
- En KMP, las tareas por source set analizan sin resolución de tipos, y las de Native, JS y Wasm
  también: https://detekt.dev/docs/gettingstarted/type-resolution
- Un issue abierto dice que `detektJvmMain` no incluye los ficheros de `commonMain`:
  https://github.com/detekt/detekt/issues/7073

**Se propone Konsist.** Decisión del owner (2026-12-09): Konsist.

Un test de Konsist es un test normal de JUnit que recorre todo el proyecto desde un módulo JVM. Ahí
caben las tres formas que la auditoría no podía escribir como texto: la correspondencia de H2, la
firma de un composable hijo que recibe el ViewModel (H5) aunque ocupe varias líneas, y un protocolo
de Logic con cuerpos (H8). detekt mira fichero a fichero, y en
`commonMain`, que es donde vive todo en ValetLavanderia, sin tipos.

**La red.** Ninguno de los dos pide red al correr. Los dos la piden la primera vez, para bajar la
dependencia a la caché de Gradle, como cualquier otra. Konsist además trae un compilador de Kotlin
embebido: es una descarga grande, una vez. En una verificación sin red, funciona si la caché ya lo
tiene, igual que el resto de pasos Gradle del proyecto. Va escrito en `LIMITES`.

### D4 · Qué monta `/kit-init`, y con qué sí

En un repositorio Gradle, después de proponer las reglas de texto, `/kit-init` explica Konsist en
cuatro líneas: qué es, qué añade, la descarga de la primera vez y qué tres normas traen los
ejemplos. Solo con el sí del owner:

1. añade la versión de Konsist y JUnit al catálogo (`gradle/libs.versions.toml`), y el módulo
   `konsist` a `settings.gradle.kts`;
2. copia `plantillas/konsist/` a `konsist/`: un `build.gradle.kts` JVM con
   `outputs.upToDateWhen { false }` en su tarea de test, y tres tests de ejemplo con los nombres de
   capa del proyecto;
3. añade `paso "arquitectura · konsist" ./gradlew :konsist:test` a `verificaciones()`;
4. lo corre. Un test que falla sobre el código de hoy no se tapa: se queda, y se le dice al owner
   qué encontró, como con las reglas de seguridad.

Los tres ejemplos salen de la auditoría del 2026-12-09:

- **H2**: cada clase `*ViewModel` de producción tiene, en los tests, una clase que implementa su
  `*LogicProtocol`.
- **H5**: ninguna función `@Composable` de un `*View.kt`, salvo la que da nombre al fichero, recibe
  un parámetro de tipo `*ViewModel`.
- **H8**: ninguna función de un `*LogicProtocol` tiene cuerpo.

El kit no puede compilarlos: no tiene Gradle. Su cabecera dice con qué versión de Konsist se
compilaron y cuándo, y la tarea de comprobarlos es manual, sobre una copia de ValetLavanderia.

### D5 · La plantilla de CI

`plantillas/ci-kit-verifica.yml.ejemplo`, un solo job:

- `on: push` y `pull_request` a la rama principal, **sin `paths:`**. GitHub da por buenos los checks
  exigidos que salen «skipped», así que filtrar por rutas deja pasar justo lo que no se miró.
- `permissions: contents: read`.
- `actions/checkout` con la profundidad por defecto: `verifica.sh` no lee la historia. Lo que da
  por tocado sale del árbol de trabajo, y en un checkout limpio no hay nada tocado: el aviso de
  lógica repetida, que no bloquea, no dará ningún grupo en el CI. Es un límite de la plantilla.
- El kit, clonado fuera del árbol del proyecto (`$RUNNER_TEMP`) en el tag de la versión que
  `/kit-init` lee del `plugin.json` instalado. Dentro del árbol, el kit entraría en la huella y en
  `regla_secretos`.
- Con Gradle, `actions/setup-java` con el JDK de `jvmToolchain`. Con Swift, la versión de Xcode
  fijada, como hace AppStarter en su CI.
- `bash "$RUNNER_TEMP/kit/scripts/verifica.sh"`. El job falla con 1 y con 3: «no pude mirar» no es
  verde.
- El job se llama `kit-verifica`, que es el nombre del check que exige el camino A (D6).
- `runs-on`: `macos-15` si `kit.conf` tiene pasos de iOS o de Xcode, y `ubuntu-latest` si no.
  Decisión del owner (2026-12-09): macOS solo con pasos de iOS.

**`JAVA_HOME`.** La plantilla de `kit.conf` lo fija porque una sesión de Claude Code no hereda el de
la terminal. En el CI, `setup-java` ya lo deja puesto, y `/usr/libexec/java_home` no existe en
Linux. El bloque KMP pasa a ser:

```bash
[ "${CI:-}" = true ] || export JAVA_HOME="$(/usr/libexec/java_home -v 21)"
```

GitHub Actions pone `CI=true`. Una sesión local no. Decisión del owner (2026-12-09): el
`JAVA_HOME` de `setup-java` con `CI=true`.

**Lo que no hace el CI:** los `paso_externo`, que necesitan red, credenciales o un dispositivo. La
firma que deja el CI se queda en el runner. No sustituye a la firma local, que es la que mira la
puerta de commit.

### D6 · Dos caminos, y el kit no elige cuál

Que el CI bloquee no depende del workflow: depende de que la rama esté protegida y exija su check.
Eso depende del plan de GitHub, y el kit no lo sabe.

**Qué dice GitHub de los planes** (consultado el 2026-12-09):

- La referencia de la API de protección de ramas dice: «Protected branches are available in public
  repositories with GitHub Free and GitHub Free for organizations, and in public and private
  repositories with GitHub Pro, GitHub Team, GitHub Enterprise Cloud, and GitHub Enterprise Server».
  https://docs.github.com/en/rest/branches/branch-protection
- La página de planes pone «Protected branches» en GitHub Pro y en GitHub Team, bajo «Advanced tools
  and insights in private repositories». En GitHub Free no lo nombra.
  https://docs.github.com/en/get-started/learning-about-github/githubs-plans

**Qué dice de cómo bloquea** (consultado el 2026-12-09):
https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-protected-branches/about-protected-branches

- un check exigido tiene que acabar en «successful, skipped, or neutral»: por eso la plantilla no
  filtra por rutas (D5);
- por defecto, las restricciones no se aplican a los administradores del repositorio, salvo que se
  active «Do not allow bypassing the above settings».

**Cómo lo sabe `/kit-init` sin escribir nada en GitHub.** Con `gh` instalado y con sesión, y solo
con GET:

1. `gh repo view --json visibility`. Si el repositorio es público, la protección está disponible en
   cualquier plan, según la cita de arriba.
2. `gh api repos/<dueño>/<repo>/branches/<rama>`, que da `protected`, `protection.enabled` y
   `protection.required_status_checks.contexts`. La documentación de ese endpoint no dice qué
   permiso necesita (https://docs.github.com/en/rest/branches/branches). Medido el 2026-12-09 sobre
   `cli/cli`, un repositorio público del que esta cuenta no es administradora, devolvió esos tres
   campos. No se ha medido en un privado con permiso de solo lectura.
3. `gh api repos/<dueño>/<repo>/branches/<rama>/protection` **no se usa**. Sobre `cli/cli`, sin ser
   administrador, dio 404. Y cuando responde que la protección no está disponible, lo dice con un
   texto que la documentación no fija.

Con eso:

- si la rama está protegida y entre sus checks exigidos está `kit-verifica`, el camino A ya está
  montado, y `/kit-init` lo dice;
- si el repositorio es público o la rama ya está protegida, la protección está disponible: camino A;
- si es privado y la rama no está protegida, **pregunta al owner** si su plan permite proteger ramas
  en privados, con la cita de arriba. Sin respuesta, no supone ninguno: describe los dos;
- sin `gh`, o sin sesión, pregunta.

`/kit-init` nunca protege la rama, ni con `gh api` ni de ninguna otra forma. Es cambiar la
configuración del repositorio, hace falta ser administrador, y es decisión del owner.

**Camino A, con protección de rama.** Se protege `main` y se exige el check del job del kit,
`kit-verifica`, con «Do not allow bypassing the above settings» activado, para que tampoco se lo
salten los administradores. Para que el check corra antes de que el cambio entre, en la práctica los
cambios llegan por pull request. Entonces el CI bloquea: es el sitio que nadie se salta.

**Camino B, sin protección de rama.** El CI corre en cada push y en cada pull request, y marca en rojo
el commit con una regla rota, a la vista de los tres. Pero no impide el merge ni el push. Lo que
bloquea es la puerta `pre-commit` local, y su límite se dice entero:

- se salta con `git commit --no-verify`;
- no existe en una máquina donde nadie ha corrido `/kit-verifica`, porque la instala la
  verificación: en el clon de alguien sin el kit, no hay puerta;
- y, como ya dice `docs/PIEZAS.md`, no la pasan un merge, un revert, un cherry-pick ni un rebase.

En el camino B, el CI convierte el error de proceso de uno en algo que ven los demás. No lo impide.

**Qué activar al pasar a un plan con protección.** La lista vive en un solo sitio: `docs/PIEZAS.md`,
«La puerta de commit». `/kit-init` remite a ella en el camino B, y también la cabecera de la plantilla
de CI. Es esta, en GitHub, en la configuración del repositorio, para la rama `main`:

1. proteger `main` con una regla de protección de rama;
2. exigir que pasen los checks de estado, y elegir `kit-verifica`;
3. exigir pull request antes de fusionar, para que el check corra antes de que el cambio entre;
4. activar «Do not allow bypassing the above settings», para que tampoco se lo salten los
   administradores;
5. comprobarlo sin escribir nada: `gh api repos/<dueño>/<repo>/branches/main` da `protected: true` y
   `kit-verifica` entre los checks exigidos. Es la misma lectura que hace `/kit-init`.

Nada de esto lo hace el kit.

**Lo medido en ValetLavanderia** (2026-12-09, solo GET): `branches/main` da `protected: false`. Y
`branches/main/protection` respondió 403 con el mensaje «Upgrade to GitHub Pro or make this
repository public to enable this feature.». Decisión del owner (2026-12-09): «Free, confirmado por el
403: el CI solo avisa y la puerta local es la defensa. El cambio 13 deja escrito qué activar si paso
a Pro.» Así que ValetLavanderia va por el camino B. El kit sigue sin deducir el plan de un 403: lo ha
confirmado el owner.

## Risks / Trade-offs

- **Las plantillas de Konsist y de CI no se pueden probar en el banco del kit.** → Cabecera con la
  versión y la fecha de comprobación, y comprobación manual al aplicar. Si Konsist cambia su API, el
  `paso` falla en el proyecto, a la vista.
- **Konsist está en beta 1.0** según su página. → Se propone con su versión fijada en el catálogo.
  El `paso` correspondencia sin dependencias sigue en la plantilla.
- **`regla_tests` mira nombres de carpeta.** Un test fuera de una carpeta de tests no se mira. → Es
  el mismo criterio que ya usan las demás reglas, en sentido contrario. Va declarado.
- **El CI gasta minutos**, y los de macOS cuestan más. → Linux cuando no hay pasos de iOS.
- **En el camino B, el CI no impide nada.** → Se dice así en `/kit-init` y en `docs/PIEZAS.md`, con
  el límite de la puerta local. No se vende como bloqueo.
- **La lectura del estado de la rama depende de `gh` y de un endpoint cuyo permiso no está
  documentado.** → Si falla, `/kit-init` pregunta. Nunca deduce el plan de un error.
- **Clonar el kit en el CI depende de GitHub y del tag.** → El tag fijado hace la ejecución
  reproducible. El repositorio del kit es público hoy: si deja de serlo, el CI necesitará un token.
  Va escrito en la cabecera de la plantilla.

## Migration Plan

Nada cambia en un proyecto hasta que escriba una `regla_tests` o acepte lo que propone `/kit-init`.
El cambio de `JAVA_HOME` solo toca la plantilla. Un `kit.conf` ya escrito, como el de
ValetLavanderia, sigue igual hasta que su owner lo cambie, y `/kit-init` lo propone si va a montar
el CI.

## Open Questions

Ninguna. Decididas por el owner el 2026-12-09: Konsist (D3), macOS solo con pasos de iOS (D5), el
`JAVA_HOME` de `setup-java` con `CI=true` (D5), y ValetLavanderia en Free, camino B, con la lista de
qué activar al pasar a Pro escrita en `docs/PIEZAS.md` (D6).
