#!/usr/bin/env bash
# Banco de pruebas de `doc-paquetes.sh`.
# Por qué existe: es el script que dice qué paquetes tiene resueltos el proyecto, y sus dos
# ramas —`.build/checkouts` y `DerivedData`— solo se miden montándolas.
#
# Uso:  bash scripts/verifica-doc-paquetes.sh
#       DOC_BAJO_PRUEBA=<ruta> bash scripts/verifica-doc-paquetes.sh   ← contra otra versión
set -uo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=/dev/null
. "$DIR/lib-banco.sh"

DOC="${DOC_BAJO_PRUEBA:-$DIR/doc-paquetes.sh}"
[ -f "$DOC" ] || { echo "no encuentro doc-paquetes.sh en $DOC"; exit 2; }

# --- montaje ------------------------------------------------------------------------------

# paquete_resuelto <repo> <nombre>   → un .build/checkouts/<nombre> con Package.swift y AGENTS.md
paquete_resuelto() {
    local r="$1" nombre="$2"
    mkdir -p "$r/.build/checkouts/$nombre"
    echo "// swift-tools-version:5.9" > "$r/.build/checkouts/$nombre/Package.swift"
    echo "# reglas de $nombre" > "$r/.build/checkouts/$nombre/AGENTS.md"
}

# doc <repo>   → la salida de doc-paquetes.sh sobre ese repo
#
# `HOME` apunta a un directorio del propio `$TMP`, para que el banco no salga a mirar el
# `DerivedData` REAL de la máquina donde corre: eso dejaría de medir el código para medir la
# máquina. El nombre `home-vacio` es solo el del directorio: debajo se montan los DerivedData
# de prueba.
doc() { ( cd "$1" && HOME="$TMP/home-vacio" bash "$DOC" 2>&1 ); }

mkdir -p "$TMP/home-vacio"

# El HOME de prueba lleva DerivedData de OTROS proyectos: con un temporal sin nada dentro la
# rama de DerivedData no se ejercita nunca, y el banco queda ciego a que ese `find` no esté
# acotado al repositorio.
#
# `monta_derivados <carpeta> <paquete>` los monta todos; la carpeta es lo que decide de quién
# es.
DD="$TMP/home-vacio/Library/Developer/Xcode/DerivedData"
monta_derivados() {   # monta_derivados <carpeta-de-DerivedData> <paquete>
    mkdir -p "$DD/$1/SourcePackages/checkouts/$2"
    echo "// swift-tools-version:5.9" > "$DD/$1/SourcePackages/checkouts/$2/Package.swift"
    echo "# reglas de $2" > "$DD/$1/SourcePackages/checkouts/$2/AGENTS.md"
}
monta_derivados OtroProyecto-abc123def456 PaqueteAjeno

# Y uno cuyo nombre empieza por el de un repo del banco PERO SIN el guion: `vacioextra-…`, no
# `vacio-extra-…`. Sin este fixture, el patrón `${proyecto}*` —el mismo sin el guion— pasa el
# banco entero en verde, y con él un repo llamado `App` se llevaría lo de `AppStarter-<hash>`.
# Distinguir `vacio` de `OtroProyecto`, dos nombres sin relación ninguna, es medir lo fácil.
#
# Tiene que ser SIN guion, porque `vacio-extra-…` casa también con el patrón correcto: ese es
# el límite (c) declarado en `lib-kit.sh`, que queda abierto a propósito. Un caso escrito con
# guion no probaría el mutante, probaría el agujero que no se arregla — y saldría rojo contra
# el código bueno.
monta_derivados vacioextra-99887766 PaqueteDePrefijo

repo_base con_paquete no
paquete_resuelto "$TMP/con_paquete" MiPaquete

repo_base vacio no

# Un repositorio cuyo DerivedData SÍ es suyo: Xcode lo nombra `<Proyecto>-<hash>`.
repo_base con_derivados no
monta_derivados con_derivados-f00ba7cafe PaquetePropio

# Un paquete con paquetes DENTRO. `swift-syntax` es el caso real: trae `CodeGeneration/` y
# `SwiftParserCLI/`, cada uno con su `Package.swift`. Sin acotar la profundidad, los tres se
# anunciarían como dependencias del proyecto.
repo_base anidado no
paquete_resuelto "$TMP/anidado" swift-syntax
mkdir -p "$TMP/anidado/.build/checkouts/swift-syntax/CodeGeneration"
echo "// swift-tools-version:5.9" > "$TMP/anidado/.build/checkouts/swift-syntax/CodeGeneration/Package.swift"

# Repositorios Gradle: tres sin nada de Swift —uno solo con `settings.gradle.kts`, sin `gradlew`,
# para que el caso fije el fichero que nombra el acuerdo, y dos con el `iosApp.xcodeproj` de la
# plantilla KMP o un `project.yml` de XcodeGen, que no declaran paquetes—, y seis que sí tienen
# paquetes Swift —resuelto, sin resolver, apuntado por un proyecto de Xcode, a 7 niveles como en un
# monorepo, y declarado en el `project.pbxproj` o en el `project.yml` de un clon que aún no ha
# resuelto nada—, que tienen que recibir lo de siempre.
gradle() { mkdir -p "$TMP/$1/shared/src/commonMain/kotlin"; echo 'include(":shared")' > "$TMP/$1/settings.gradle.kts"
           printf '#!/bin/sh\nexit 1\n' > "$TMP/$1/gradlew"; echo 'fun saluda() = "hola"' > "$TMP/$1/shared/src/commonMain/kotlin/A.kt"; }
repo_base gradle_solo no; gradle gradle_solo; rm "$TMP/gradle_solo/gradlew"
repo_base gradle_resuelto no; gradle gradle_resuelto; paquete_resuelto "$TMP/gradle_resuelto/iosApp" MiPaquete
repo_base gradle_sin_resolver no; gradle gradle_sin_resolver
mkdir -p "$TMP/gradle_sin_resolver/iosApp/Paquete"; echo "// swift-tools-version:5.9" > "$TMP/gradle_sin_resolver/iosApp/Paquete/Package.swift"
repo_base gradle_xcode no; gradle gradle_xcode
mkdir -p "$TMP/gradle_xcode/iosApp/iosApp.xcodeproj/project.xcworkspace/xcshareddata/swiftpm"
echo '{ "pins": [] }' > "$TMP/gradle_xcode/iosApp/iosApp.xcodeproj/project.xcworkspace/xcshareddata/swiftpm/Package.resolved"
repo_base gradle_hondo no; gradle gradle_hondo
mkdir -p "$TMP/gradle_hondo/apps/ios/iosApp.xcodeproj/project.xcworkspace/xcshareddata/swiftpm"
echo '{ "pins": [] }' > "$TMP/gradle_hondo/apps/ios/iosApp.xcodeproj/project.xcworkspace/xcshareddata/swiftpm/Package.resolved"
# pbxproj <repo> [isa del paquete]   → un iosApp/iosApp.xcodeproj/project.pbxproj, sin Package.resolved
pbxproj() { mkdir -p "$TMP/$1/iosApp/iosApp.xcodeproj"
            { echo '// !$*UTF8*$!'; echo '{ objects = {'; echo '  7555FF7A /* iosApp */ = { isa = PBXNativeTarget; };'
              [ -n "${2:-}" ] && echo "  A1B2C3D4 /* XCRemoteSwiftPackageReference \"Paquete\" */ = { isa = $2; };"
              echo '}; }'; } > "$TMP/$1/iosApp/iosApp.xcodeproj/project.pbxproj"; }
repo_base gradle_declarado no; gradle gradle_declarado; pbxproj gradle_declarado XCRemoteSwiftPackageReference
repo_base gradle_plantilla no; gradle gradle_plantilla; pbxproj gradle_plantilla
# xcodegen <repo> [con-paquetes]   → un iosApp/project.yml de XcodeGen, sin .xcodeproj generado
xcodegen() { mkdir -p "$TMP/$1/iosApp"
             { echo 'name: iosApp'
               [ -n "${2:-}" ] && printf 'packages:\n  Paquete:\n    url: https://example.com/Paquete.git\n    from: 1.0.0\n'
               printf 'targets:\n  iosApp:\n    type: application\n    platform: iOS\n'; } > "$TMP/$1/iosApp/project.yml"; }
repo_base gradle_xcodegen no; gradle gradle_xcodegen; xcodegen gradle_xcodegen si
repo_base gradle_xcodegen_sin no; gradle gradle_xcodegen_sin; xcodegen gradle_xcodegen_sin

# Referencias de `kit.conf`. `clon/Base` y `~/Plantilla` están fuera del repositorio que las cita,
# como el AppFoundation de ValetLavanderia, en otro clon de la máquina.
referencia() {   # referencia <dir>   → AGENTS.md, un artículo de DocC, un ejemplo y un docs/
    mkdir -p "$1/Sources/Base/Documentation.docc" "$1/Examples/Demo" "$1/docs"
    echo "# reglas" > "$1/AGENTS.md"
    echo "# Navegación" > "$1/Sources/Base/Documentation.docc/Navigation.md"
    echo "# Módulos" > "$1/docs/MODULOS.md"
}
referencia "$TMP/clon/Base"; referencia "$TMP/home-vacio/Plantilla"
repo_base ref_ruta no
printf 'REFERENCIAS="Base ../clon/Base https://example.com/Base\nPlantilla ~/Plantilla"\n' > "$TMP/ref_ruta/kit.conf"
repo_base ref_gradle no; gradle ref_gradle
echo 'REFERENCIAS="Base ../clon/Base"' > "$TMP/ref_gradle/kit.conf"
repo_base ref_paquete no; paquete_resuelto "$TMP/ref_paquete" AppFoundation; paquete_resuelto "$TMP/ref_paquete" CoreNetworking
echo 'REFERENCIAS="AppFoundation paquete:AppFoundation"' > "$TMP/ref_paquete/kit.conf"
repo_base ref_ausente no
printf 'REFERENCIAS="Ausente ../no-esta https://example.com/Ausente\nSinResolver paquete:SinResolver https://example.com/SinResolver\nBase ../clon/Base"\n' > "$TMP/ref_ausente/kit.conf"

# --- los casos ------------------------------------------------------------------------------

echo "▶ el sitio que la cabecera promete y la rama muerta nunca miraba"

S="$(doc "$TMP/con_paquete")"
if contiene "$S" "MiPaquete" && contiene "$S" "AGENTS.md"; then
    caso 0 "un paquete resuelto en .build/checkouts del repo aparece, con su AGENTS.md, sin DerivedData por medio"
else
    caso 1 "un paquete resuelto en .build/checkouts del repo aparece, con su AGENTS.md, sin DerivedData por medio" \
        "el -depth 1 del find (BSD) exige profundidad exactamente 1, incompatible con -path .../checkouts/*: la rama nunca devolvía nada"
fi

S="$(doc "$TMP/anidado")"
if contiene "$S" "swift-syntax" && ! contiene "$S" "CodeGeneration"; then
    caso 0 "un paquete con paquetes dentro se cuenta UNA vez, no una por subdirectorio"
else
    caso 1 "un paquete con paquetes dentro se cuenta UNA vez, no una por subdirectorio" \
        "-path '*/checkouts/*' casa tambien con lo de DENTRO del checkout: tres directorios internos de swift-syntax salian como tres dependencias"
fi

echo "▶ los paquetes anunciados se acotan al prefijo del repositorio"

S="$(doc "$TMP/vacio")"
if contiene "$S" "Sin paquetes resueltos todavía" && ! contiene "$S" "PaqueteAjeno"; then
    caso 0 "un repo sin dependencias propias recibe el mensaje, y no las de OTRO nombre"
else
    caso 1 "un repo sin dependencias propias recibe el mensaje, y no las de OTRO nombre" \
        "el find recorria TODO el DerivedData sin filtrar: spm-pro recibia los paquetes de AppStarter"
fi

# El vecino de PREFIJO, aparte del vecino sin relación: son dos formas distintas de colarse.
if contiene "$S" "PaqueteDePrefijo"; then
    caso 1 "un repo cuyo nombre es prefijo de otro SIN guion no recibe los de aquel" \
        "sin el guion en el patron, un repo 'App' se llevaria lo de 'AppStarter-<hash>'"
else
    caso 0 "un repo cuyo nombre es prefijo de otro SIN guion no recibe los de aquel"
fi

# La otra mitad, y no es redundante: sin este caso, un mutante que borrase la rama de
# DerivedData entera pasaría el de arriba con nota.
S="$(doc "$TMP/con_derivados")"
if contiene "$S" "PaquetePropio" && ! contiene "$S" "PaqueteAjeno"; then
    caso 0 "un repo con DerivedData propio SI recibe los suyos, y no los de OTRO nombre"
else
    caso 1 "un repo con DerivedData propio SI recibe los suyos, y no los de OTRO nombre" \
        "acotar de mas: dejaria a los proyectos de Xcode sin la doc de sus dependencias"
fi

echo "▶ un repositorio Gradle"

S="$(doc "$TMP/gradle_solo")"; RC="$( (cd "$TMP/gradle_solo" && HOME="$TMP/home-vacio" bash "$DOC" >/dev/null 2>&1); echo $?)"
contiene "$S" "Repositorio Gradle sin paquetes Swift" && contiene "$S" "caché de Gradle" \
    && ! contiene "$S" "swift package resolve" && [ "$RC" = 0 ]; caso $? \
    "Gradle sin paquetes Swift: explica el límite, sin mencionar swift package resolve, y sale con 0"

S="$(doc "$TMP/gradle_resuelto")"
contiene "$S" "MiPaquete" && contiene "$S" "AGENTS.md" && ! contiene "$S" "Repositorio Gradle"; caso $? \
    "Gradle con un paquete Swift resuelto en .build/checkouts: lo nombra, como siempre"

S="$(doc "$TMP/gradle_sin_resolver")"
contiene "$S" "Sin paquetes resueltos todavía" && ! contiene "$S" "Repositorio Gradle"; caso $? \
    "Gradle con un Package.swift sin resolver: el mensaje de SwiftPM de siempre"

S="$(doc "$TMP/gradle_xcode")"
contiene "$S" "Sin paquetes resueltos todavía" && ! contiene "$S" "Repositorio Gradle"; caso $? \
    "Gradle con un proyecto de Xcode que apunta dependencias de SwiftPM: el mensaje de siempre"

S="$(doc "$TMP/gradle_hondo")"
contiene "$S" "Sin paquetes resueltos todavía" && ! contiene "$S" "Repositorio Gradle"; caso $? \
    "Gradle con el Package.resolved de Xcode a 7 niveles, como en un monorepo: el mensaje de siempre"

S="$(doc "$TMP/gradle_declarado")"
contiene "$S" "Sin paquetes resueltos todavía" && ! contiene "$S" "Repositorio Gradle"; caso $? \
    "Gradle con un project.pbxproj que declara paquetes de SwiftPM sin resolver: el mensaje de siempre"

S="$(doc "$TMP/gradle_plantilla")"
contiene "$S" "Repositorio Gradle sin paquetes Swift" && ! contiene "$S" "swift package resolve"; caso $? \
    "Gradle con un project.pbxproj que no declara paquetes, el de la plantilla KMP: el límite de Gradle"

S="$(doc "$TMP/gradle_xcodegen")"
contiene "$S" "Sin paquetes resueltos todavía" && ! contiene "$S" "Repositorio Gradle"; caso $? \
    "Gradle con un project.yml de XcodeGen que declara paquetes, sin generar: el mensaje de siempre"

S="$(doc "$TMP/gradle_xcodegen_sin")"
contiene "$S" "Repositorio Gradle sin paquetes Swift" && ! contiene "$S" "swift package resolve"; caso $? \
    "Gradle con un project.yml de XcodeGen que no declara paquetes: el límite de Gradle"

echo "▶ las referencias que declara kit.conf"

# ValetLavanderia sigue la arquitectura de AppFoundation, que está en otro clon y no es dependencia
# suya: `/kit-doc` no la nombraba, y nadie la abrió en diez días.
S="$(doc "$TMP/ref_ruta")"
contiene "$S" "/clon/Base)" && ! contiene "$S" "/../" && contiene "$S" "/home-vacio/Plantilla)" \
    && contiene "$S" "AGENTS.md" && contiene "$S" "Navigation" && contiene "$S" "MODULOS" \
    && contiene "$S" "Demo"; caso $? \
    "una referencia por ruta se resuelve, con su AGENTS.md y sus artículos de DocC"

# ValetLavanderia es KMP: `/kit-doc` salía diciendo que no había direcciones que dar.
S="$(doc "$TMP/ref_gradle")"; RC="$( (cd "$TMP/ref_gradle" && HOME="$TMP/home-vacio" bash "$DOC" >/dev/null 2>&1); echo $?)"
case "$S" in *"/clon/Base)"*"Repositorio Gradle sin paquetes Swift"*) [ "$RC" = 0 ] ;; *) false ;; esac; caso $? \
    "en un repositorio Gradle sin paquetes Swift, las referencias salen antes del aviso de Gradle"

# AppStarter sigue a AppFoundation y además la resuelve como dependencia.
S="$(doc "$TMP/ref_paquete")"
case "$S" in *"REFERENCIAS"*"── AppFoundation"*"PAQUETES CON INSTRUCCIONES"*"── CoreNetworking"*)
    [ "$(printf '%s\n' "$S" | grep -c '^── AppFoundation$')" = 1 ] ;; *) false ;; esac; caso $? \
    "una referencia \`paquete:\` sale como referencia y no se repite entre las dependencias"

# La ruta del clon de AppFoundation es de la máquina del owner de ValetLavanderia: en otra no existe.
S="$(doc "$TMP/ref_ausente")"; RC="$( (cd "$TMP/ref_ausente" && HOME="$TMP/home-vacio" bash "$DOC" >/dev/null 2>&1); echo $?)"
contiene "$S" "no está en esta máquina" && contiene "$S" "https://example.com/Ausente" \
    && contiene "$S" "https://example.com/SinResolver" && contiene "$S" "/clon/Base)" && [ "$RC" = 0 ]; caso $? \
    "una referencia que no está en esta máquina da su URL y sale con 0"

echo "▶ fuera de un repositorio git"

FUERA="$TMP/fuera-de-repo"; mkdir -p "$FUERA"
ANTES="$(ls -A "$FUERA")"
S="$( cd "$FUERA" && HOME="$TMP/home-vacio" bash "$DOC" 2>&1 )"
COD=$?
if contiene "$S" "no es un repo git" && [ "$COD" -ne 0 ]; then
    caso 0 "invocado fuera de un repositorio git, lo dice y sale con código distinto de 0"
else
    caso 1 "invocado fuera de un repositorio git, lo dice y sale con código distinto de 0" \
        "cd \"\$(git rev-parse …)\" || … no dispara: cd \"\" devuelve 0 en bash, y seguía sin decir nada"
fi

DESPUES="$(ls -A "$FUERA")"
[ "$ANTES" = "$DESPUES" ]; caso $? \
    "y no deja nada escrito en el directorio desde el que se le invocó"

resumen "doc-paquetes.sh" "el-hermano-que-quedaba"
