---
description: Prepara este proyecto para el kit — kit.conf, OpenSpec y las reglas del proyecto.
allowed-tools: Bash, Read, Write, Edit, Glob, Grep
---

Prepara ESTE proyecto. Son cuatro pasos y ninguno se hace a ciegas: mira el repo antes de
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
  comentada, y se le dice al owner qué encontró. Solo se activan las que salen en verde.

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

## Al terminar

Con todo escrito, **corre `/kit-verifica`**. Va al final porque se firma el árbol: verificar
antes de escribir el `.gitignore` deja la firma caducada y el primer commit pide verificar otra
vez. Stagear lo que ha escrito este comando puede ir antes o después de firmar —stagear lo ya
verificado no invalida la firma—, pero stagea **solo eso**: lo que ya hubiera cambiado en el
árbol no es suyo. Si no sale verde a la primera, el `kit.conf` está mal y hay que arreglarlo
ahora, no la primera vez que alguien intente commitear. Además deja instalada la puerta de
commit.

Di en tres líneas qué ha quedado montado, qué comando verifica el proyecto, y cuál es el
siguiente paso real: `/openspec-propose "<lo que quieras construir>"`.
