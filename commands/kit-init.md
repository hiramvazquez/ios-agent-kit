---
description: Prepara este proyecto para el kit — kit.conf, OpenSpec y las reglas del proyecto.
allowed-tools: Bash, Read, Write, Edit, Glob, Grep
---

Prepara ESTE proyecto. Son seis pasos y ninguno se hace a ciegas: mira el repo antes de
escribir nada.

## 1. OpenSpec

```bash
command -v openspec >/dev/null || echo "FALTA: npm install -g @fission-ai/openspec@latest"
[ -d openspec ] || openspec init --tools claude --language es
```

Si falta el CLI, dilo y para. Es la dependencia del kit y no se sustituye a mano.

## 2. `kit.conf` — el único fichero que el kit necesita del proyecto

Descúbrelo, no lo supongas:

- `find . -name Package.swift -not -path "*/.build/*"` → qué paquetes hay y dónde.
- `find . -maxdepth 1 \( -name '*.xcodeproj' -o -name '*.xcworkspace' -o -name project.yml \)` →
  si hay app de Xcode. Con `find` y no con `ls *.xcodeproj …`: en zsh, un patrón sin
  coincidencias aborta la línea entera —«no matches found»— y no llegas a ver lo que sí está.
- `find . -maxdepth 1 \( -name settings.gradle -o -name settings.gradle.kts -o -name gradlew \)` →
  si es un repositorio Gradle. Sus módulos y sus builds incluidos, de los `include` e
  `includeBuild` de `settings`, con paréntesis o sin ellos (Groovy), y sangrados o no:
  `grep -hE '^[[:space:]]*include(Build)?[[:space:](]' settings.gradle*`.
- Mira si ya existe un script de build/test del proyecto antes de inventar comandos.

Escribe `kit.conf` en la raíz con `${CLAUDE_PLUGIN_ROOT}/plantillas/kit.conf.ejemplo` como
base, con **los comandos reales de este proyecto**. Se verifica al final, con todo escrito.

**En un repositorio Gradle**, la base es el bloque KMP de la plantilla, no lo de Swift:
- Descoméntalo con el `sed` que trae y pon los módulos de `settings`, en `FUENTES` y en los pasos.
- `JAVA_HOME`, fijado con el JDK que pida el proyecto: el de `jvmToolchain(…)` si lo declara, o el
  que diga su README. `JavaVersion` y `JvmTarget` no sirven: son el bytecode que genera, no el JDK
  que ejecuta Gradle. Una sesión de Claude Code no hereda el `JAVA_HOME` de tu terminal, y sin él
  `gradlew` usaría el `java` del PATH.
- Los pasos, con las tareas que el proyecto ya documenta si las hay (su README): la del bloque es
  el punto de partida, no la norma.
- Nada más del entorno: el SDK de Android lo resuelve `local.properties`, así que `ANDROID_HOME`
  no va en el `kit.conf`.
- Sin `swift build` ni `swift test`, salvo que haya además un `Package.swift`: un `iosApp/` con
  paquetes Swift recibe también sus pasos de SwiftPM.
- Las reglas de texto van en su propio bloque de la plantilla, «REGLAS», que el `sed` del bloque
  KMP no activa. Si el proyecto tiene capas —`*View.kt`, `*ViewModel.kt`, `*Logic.kt`—,
  **propónlas**, con los nombres de sus capas, su cáscara y la función de su registro de errores, y
  pruébalas antes de dejarlas: `bash "${CLAUDE_PLUGIN_ROOT}/scripts/reglas.sh"`. Una regla de capa
  que da hallazgos sobre código que hoy está bien está mal escrita para este proyecto: ajústala. Una
  de seguridad o la del `catch` mudo que encuentra algo real no se tapa con una excepción: se queda
  comentada, y se le dice al owner qué encontró. Solo se activan las que salen en verde. Una norma
  de los tests que se lee en una línea —un ViewModel probado con su Logic real— es una `regla_tests`,
  que mira solo los tests. Al proponerlas, **cita junto a cada una la frase que comprueba**, con su
  `fichero:línea`, de `AGENTS.md` o de la doc de arquitectura; si ninguna la dice, dilo. Así el owner
  puede dejar esa frase en una línea que remita a `kit.conf`. Tú no edites esos ficheros.

**Y Konsist**, para lo que una regla de texto no ve: una correspondencia entre ficheros, o una firma
partida en varias líneas. Explícaselo al owner en cuatro líneas. Son tests de JUnit que leen el
código de todo el proyecto desde un módulo JVM aparte. Montarlo añadiría ese módulo, `konsist/`, y
Konsist y JUnit al catálogo, como dependencias de test. La primera ejecución baja Konsist y su compilador de Kotlin,
unos 60 MB. Y los ejemplos traen tres normas: cada ViewModel con Logic tiene en los tests un doble
de su `*LogicProtocol`, solo el composable que da nombre a un `*View.kt` recibe el ViewModel, y un
`*LogicProtocol` no tiene cuerpos. **Solo con su sí**:
1. añade al catálogo (`gradle/libs.versions.toml`) las líneas de la cabecera de
   `${CLAUDE_PLUGIN_ROOT}/plantillas/konsist/build.gradle.kts`, e `include(":konsist")` a
   `settings.gradle.kts`;
2. copia `${CLAUDE_PLUGIN_ROOT}/plantillas/konsist/` a `konsist/`, con los nombres de capa de este
   proyecto;
3. corre `./gradlew :konsist:test`;
4. añade `paso "arquitectura · konsist" ./gradlew :konsist:test` a `verificaciones()`, y a `LIMITES`
   que Konsist necesita red la primera vez: sin ella, solo corre si ya está en la caché de Gradle.
   Si algún test falla sobre el código de hoy, no se tapa: el test se queda como está, se le dice
   al owner qué encontró, como con las reglas de seguridad, y se quedan comentados el `paso` y el
   `include(":konsist")`. Incluido, el módulo corre en cualquier `./gradlew test`, `check` o `build`,
   y la firma saldría en rojo igual.

Sin su sí no cambian ni el catálogo, ni `settings.gradle.kts`, ni `kit.conf`. En un proyecto sin
Gradle, Konsist no se propone.

### La doc de arquitectura

Si `AGENTS.md` o `CLAUDE.md` nombran una doc de arquitectura —«la estructura y las decisiones están
en `docs/ARQUITECTURA.md`»—, **propón** declararla en `kit.conf`, con esa ruta:
`ARQUITECTURA="docs/ARQUITECTURA.md"`. Con ella, la verificación avisa si la doc ya no cabe en una
lectura. Si no nombran ninguna, no la lleva.

### Las referencias

Un proyecto suele seguir la arquitectura de otro, y entonces sus decisiones se contrastan con él.
Busca candidatas en dos sitios:
- las dependencias que traen `AGENTS.md`: `bash "${CLAUDE_PLUGIN_ROOT}/scripts/doc-paquetes.sh"`;
- lo que `AGENTS.md` y `CLAUDE.md` citan como su origen, como «Sale de `AGENTS.md` de AppStarter y de
  la documentación de AppFoundation».

**Pregunta al owner** si el proyecto sigue la arquitectura de otro, con las candidatas delante, y
dónde está cada una: `paquete:<Nombre>` si es una dependencia, y si no, su ruta; propón
`../<Nombre>` si existe. Que una dependencia traiga `AGENTS.md` no la hace referencia: lo es si este
proyecto copia su forma.

Con lo que confirme, y solo con eso, escribe `REFERENCIAS` en `kit.conf`, con el formato de la
plantilla, y corre otra vez `doc-paquetes.sh` para ver que cada una sale con su ruta. Sin su respuesta
no escribas `REFERENCIAS`, y si no sigue a ninguno, `kit.conf` no la lleva.

## 3. Estado local fuera de git

```bash
grep -q '^\.agent-kit/' .gitignore 2>/dev/null || printf '\n# Firma de verificación del kit: estado local, ligado a un diff\n.agent-kit/\n' >> .gitignore
```

**En un repositorio Gradle, también lo que Gradle genera.** Sin ignorarlo, la primera firma sale en
rojo por un fichero del build. Pregunta a git si ya está cubierto, en vez de buscar las líneas: un
`.gitignore` puede decirlo de otra forma (`**/build/`, `.gradle` sin barra), y no se duplica.

Se pregunta por los ficheros que hacen que Gradle genere algo, no por lo que declara `settings`, que
no siempre lo dice todo: cada `build.gradle*` deja su `build/`, y cada `settings.gradle*` —o
`buildSrc/`— sus cachés.

```bash
dirs() { { find . \( -name .git -o -name build -o -name .gradle -o -name .kotlin -o -name node_modules \) \
               -prune -o -name "$1" -print | sed 's|/[^/]*$||'; [ -d buildSrc ] && echo ./buildSrc; } | sort -u; }
dirs 'build.gradle*' | while read -r d; do git check-ignore -q --no-index "$d/build/" || echo "falta: $d/build/"; done
dirs 'settings.gradle*' | while read -r d; do
    for r in .gradle/ .kotlin/; do git check-ignore -q --no-index "$d/$r" || echo "falta: $d/$r"; done
done
git check-ignore -q --no-index local.properties || echo "falta: local.properties"
```

Añade al `.gitignore` solo lo que falte, sin barra delante —`build/`, `.gradle/`, `.kotlin/`—, que
así vale a cualquier profundidad, y `local.properties`. Con `build/`, también `!**/src/**/build/`:
si no, un paquete de código llamado `build` queda ignorado. Si no falta nada, no lo toques.

## 4. Las reglas del proyecto, en `openspec/config.yaml`

Ese fichero es el punto de extensión de OpenSpec y sobrevive a `openspec update`, así que
las reglas van ahí y no en otro documento que haya que recordar. Usa
`${CLAUDE_PLUGIN_ROOT}/plantillas/openspec-config.yaml.ejemplo` y **rellena el `context`
con lo de este proyecto**: módulos, capas, dónde vive la lógica, qué linter manda.

Si el repo ya tiene `AGENTS.md` o `CLAUDE.md`, **no los dupliques**: cítalos desde el
`context` y deja que sigan mandando ellos.

Si `openspec/config.yaml` ya existe, no lo sustituyas por la plantilla. Si su regla `proposal` no
pide que cada regla de negocio nueva diga en qué método de qué Logic vive y qué test la fija,
**propón** añadir esa línea de la plantilla, la que cita `NuevoPedidoLogicTest`. Y si el owner ha
confirmado referencias y su regla `design` no pide la línea `Contraste:`, propón también la de la
plantilla que la pide. No toques nada más.

### Las normas numeradas, en `NORMAS` de `kit.conf`

Busca en `AGENTS.md` y en la doc de arquitectura las secciones con normas de capa, de tests o de
seguridad, y **propón** al owner:
- `NORMAS` con esas secciones, una por línea, como en la plantilla de `kit.conf`;
- un número para cada viñeta de primer nivel o fila de tabla que no lo tenga, enseñado como diff
  de su fichero: de una a tres mayúsculas y una cifra —`R5`, `C2`—, sin repetir entre secciones.

No edites esos ficheros: la numeración la aplica el owner, o la cambia. Hasta entonces `NORMAS` se
queda comentado en `kit.conf`, porque sin números `reglas.sh --normas` sale con 3. Con los números
puestos, descoméntalo y comprueba que `bash "${CLAUDE_PLUGIN_ROOT}/scripts/reglas.sh" --normas`
lista cada norma con su `fichero:línea`. Desde entonces el revisor responde de cada una, y
`rodaja.sh --revisada` no anota una ronda cuyo informe se deje alguna.

## 5. El CI que corre la misma verificación

La puerta de commit es local: se la salta `--no-verify`, y no existe en una máquina donde no se ha
corrido `/kit-verifica`. **Propón** el CI de `${CLAUDE_PLUGIN_ROOT}/plantillas/ci-kit-verifica.yml.ejemplo`,
rellenando lo que marca con «/kit-init»:
- `KIT_VERSION`, la de `${CLAUDE_PLUGIN_ROOT}/.claude-plugin/plugin.json`: el CI clona el kit en su
  tag, `ios-agent-kit--v<versión>`;
- la rama principal;
- `runs-on`: `macos-15` si `kit.conf` tiene pasos de iOS o de Xcode, y `ubuntu-latest` si no;
- con Gradle, `setup-java` con el JDK del `JAVA_HOME` de `kit.conf`. Con pasos de iOS o de Xcode,
  `setup-xcode` con la versión que fije el proyecto: un proyecto KMP con iOS lleva los dos, y uno
  sin Gradle, solo `setup-xcode`.

Si `kit.conf` fija `JAVA_HOME` sin mirar `CI`, propón también la línea del bloque KMP de la
plantilla, que en el CI deja la de `setup-java`. **Solo con el sí del owner** se escribe en
`.github/workflows/kit-verifica.yml`.

Que el CI **bloquee** no depende del fichero: depende de que la rama esté protegida y exija el check
`kit-verifica`. Averígualo solo leyendo. Nada de esto escribe en GitHub, y el endpoint
`…/branches/<rama>/protection` no se usa: sin ser administrador da 404, y su error no fija el texto.

```bash
command -v gh >/dev/null && gh auth status >/dev/null 2>&1 || echo "sin gh o sin sesión"
gh repo view --json nameWithOwner,visibility,defaultBranchRef
gh api "repos/<dueño>/<repo>/branches/<rama>" \
    --jq '{protected, exige: .protection.required_status_checks.contexts}'
```

- Rama protegida y `kit-verifica` entre lo que exige: el CI ya bloquea. Dilo, y no preguntes el plan.
- Repositorio público, o rama ya protegida: la protección está disponible. Camino A.
- Privado y sin proteger: **pregunta al owner** si su plan permite proteger ramas en privados. Según
  la referencia de la API de GitHub, está en los públicos con cualquier plan, y en los privados con
  Pro, Team o Enterprise: https://docs.github.com/en/rest/branches/branch-protection. No deduzcas el
  plan de un error.
- Sin `gh`, o sin sesión: pregunta.

**Camino A, con protección de rama.** Recomienda proteger `main`, exigir el check `kit-verifica` y
activar «Do not allow bypassing the above settings», para que tampoco se lo salten los
administradores. Lo hace el owner en GitHub, no el kit.

**Camino B, sin protección.** Dilo así: el CI marca en rojo cada push y cada pull request con algo
roto, pero no impide el merge ni el push. Lo que bloquea es la puerta `pre-commit` local, que se
salta con `git commit --no-verify` y no existe en una máquina donde no se ha corrido
`/kit-verifica`. Qué activar si el plan cambia está en `${CLAUDE_PLUGIN_ROOT}/docs/PIEZAS.md`, en
«La puerta de commit».

Si no sabes cuál toca, describe los dos y no des ninguno por hecho. **Nunca** protejas la rama ni
escribas nada en GitHub: es configuración del repositorio, pide ser administrador y la decide el
owner.

## 6. Las búsquedas, en Haiku

El `Explore` de serie de Claude Code corre en el modelo de la sesión, aunque solo busque. Un agente
llamado `Explore` en `.claude/agents/` del proyecto lo sustituye con su propio modelo; uno del
plugin no puede, porque va con su prefijo. **Propón** copiar
`${CLAUDE_PLUGIN_ROOT}/plantillas/Explore.md.ejemplo` tal cual a `.claude/agents/Explore.md`: solo
lee, corre en Haiku y no ejecuta comandos. Dilo con esas tres cosas, y que se quita borrando el
fichero. **Solo con el sí del owner** se escribe.

Si el proyecto ya tiene un agente llamado `Explore` —`.claude/agents/Explore.md`, u otro fichero de
esa carpeta con `name: Explore`—, no lo propongas ni lo toques: di que ya tiene uno y con qué
`model:`.

## Al terminar

Con todo escrito, **corre `/kit-verifica`**. Va al final porque se firma el árbol: verificar
antes de escribir el `.gitignore` deja la firma caducada y el primer commit pide verificar otra
vez. Stagear lo que ha escrito este comando puede ir antes o después de firmar —stagear lo ya
verificado no invalida la firma—, pero stagea **solo eso**: lo que ya hubiera cambiado en el
árbol no es suyo. Si no sale verde a la primera, el `kit.conf` está mal y hay que arreglarlo
ahora, no la primera vez que alguien intente commitear. Además deja instalada la puerta de
commit.

Di en tres líneas qué ha quedado montado —con el CI, qué camino toca—, qué comando verifica el
proyecto, y cuál es el siguiente paso real: `/openspec-propose "<lo que quieras construir>"`.
