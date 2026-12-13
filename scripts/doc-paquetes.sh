#!/usr/bin/env bash
# Localiza la documentación de los paquetes de los que depende este proyecto.
#
# Un SPM propio bien documentado —AGENTS.md, DocC, ejemplos, plantillas de skill— es invisible
# desde el proyecto que lo consume: se declara por URL, así que sus fuentes acaban en
# `.build/checkouts/` o en `DerivedData/.../SourcePackages/checkouts/`, dos sitios ignorados
# por git que no existen hasta que alguien compila. La doc está escrita y nadie la lee, no por
# desobediencia sino por geografía.
#
# Esto imprime las rutas que existen AHORA MISMO, resueltas. No resume la doc ni la inyecta:
# un digest de documentación ajena envejece y miente. Da direcciones.
#
# Antes que las dependencias lista las REFERENCIAS de `kit.conf`: los proyectos cuya arquitectura
# sigue este, sean o no dependencias suyas. Una que no está en esta máquina lo dice, con su URL, y no
# cambia el código de salida: no se clona ni se descarga nada.
#
# En un repositorio Gradle sin paquetes Swift no hay dependencias que localizar —son binarios en la
# caché de Gradle—: lo dice y sale con 0. Qué cuenta como paquete Swift, y su límite, en
# `gradle_sin_swift`.
#
# LÍMITES: leer REFERENCIAS carga `kit.conf`, que ejecuta código del repositorio. Sus campos van
# separados por espacios: una ruta con uno dentro se corta ahí, y si lo cortado existe, se lista ese
# otro directorio sin avisar. Y una ruta relativa sale de la raíz del worktree: desde uno enlazado,
# `../X` puede salir como que no está aunque esté.
set -uo pipefail

# `$DIR` se resuelve ANTES del `cd`: después, una invocación relativa desde un subdirectorio
# ya no encontraría la lib.
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=/dev/null
. "$DIR/lib-kit.sh"

# Se comprueba la RESOLUCIÓN, no el `cd`: `cd ""` devuelve 0 en bash, así que la guarda nunca
# vería el fallo de git. La asignación sí propaga el código de git.
RAIZ="$(git rev-parse --show-toplevel 2>/dev/null)" || { echo "no es un repo git"; exit 1; }
cd "$RAIZ" || exit 1

# Los dos sitios donde SPM deja las fuentes resueltas, más las dependencias por ruta local.
CHECKOUTS=()
while IFS= read -r d; do CHECKOUTS+=("$d"); done < <(
    # Sin `-depth 1`: en el `find` de BSD significa profundidad EXACTAMENTE 1, incompatible
    # con `-path "*/.build/checkouts/*"`, que necesita ≥3. El `! -path ".../*/*"` se queda en
    # el nivel del checkout y no baja: sin él, los `Package.swift` internos de un checkout se
    # anunciaban como dependencias.
    find . -maxdepth 5 -type d -path "*/.build/checkouts/*" \
         ! -path "*/.build/checkouts/*/*" 2>/dev/null
    # ACOTADO AL REPOSITORIO, con la heurística y sus límites en `lib-kit.sh`. Sin acotar, el
    # `find` devuelve los paquetes de TODOS los proyectos de la máquina, y aquí muerde más que
    # en el hook: la cola de esta salida manda leer las reglas de los paquetes que anuncia.
    #
    # LÍMITE: con el array VACÍO este `find` se queda sin rutas. En el `find` de BSD (macOS)
    # eso es un error de uso —lo traga el `2>/dev/null`—, pero en GNU find recorrería el
    # directorio actual y listaría cosas del repo como si fueran dependencias.
    derivados_propios "$RAIZ"
    find ${DD_PROPIO[@]+"${DD_PROPIO[@]}"} -maxdepth 3 -type d \
         -name checkouts -path "*SourcePackages*" 2>/dev/null \
      | while read -r c; do find "$c" -maxdepth 1 -mindepth 1 -type d; done
)

# Un mismo paquete puede estar resuelto en dos sitios (SwiftPM y Xcode). Se muestra uno, y el que es
# una referencia no se repite entre las dependencias.
declare -a VISTOS=()
ya_visto() { local n; for n in ${VISTOS[@]+"${VISTOS[@]}"}; do [ "$n" = "$1" ] && return 0; done; return 1; }

# listado <nombre> <dir> <qué es su AGENTS.md> — deja en `B` lo que trae un paquete o una referencia.
listado() {
    local dir="$2" docc arts sk ej
    B="── $1"$'\n'"   (raíz: $dir)"$'\n'
    [ -f "$dir/AGENTS.md" ]    && B="${B}   AGENTS.md      ← $3"$'\n'
    [ -f "$dir/README.md" ]    && B="${B}   README.md"$'\n'
    [ -f "$dir/CHANGELOG.md" ] && B="${B}   CHANGELOG.md   ← qué cambió entre versiones"$'\n'

    # DocC: los artículos son la referencia de verdad (reglas de lint, arquitectura, FAQ).
    while IFS= read -r docc; do
        [ -n "$docc" ] || continue
        arts="$(find "$docc" -maxdepth 1 -name '*.md' -exec basename {} .md \; | sort | tr '\n' ' ')"
        B="${B}   ${docc#$dir/}"$'\n'"      $arts"$'\n'
    done < <(find "$dir/Sources" -maxdepth 3 -type d -name "*.docc" 2>/dev/null)

    # Plantillas de skill: existen para copiarse al proyecto consumidor.
    while IFS= read -r sk; do
        [ -n "$sk" ] && B="${B}   ${sk#$dir/}   ← plantilla, pensada para copiarse"$'\n'
    done < <(find "$dir" -maxdepth 2 \( -name "*.skill.md" -o -name "SKILL.md" \) 2>/dev/null)

    # Ejemplos: código que ya resuelve el caso, mejor referencia que la prosa.
    ej="$(find "$dir/Examples" -maxdepth 1 -mindepth 1 -type d 2>/dev/null | sort | xargs -n1 basename 2>/dev/null | tr '\n' ' ')"
    [ -n "$ej" ] && B="${B}   Examples/      $ej"$'\n'
    return 0
}

# referencias — imprime cada referencia de `kit.conf`, resuelta, y apunta en `VISTOS` las que son un
# paquete ya resuelto. De una se enseña además su `docs/`: ahí tiene la suya una app plantilla.
OTRA=""
referencias() {
    local lista nombre sitio url dir d docs
    lista="$(valor_kitconf REFERENCIAS "")"
    [ -n "$lista" ] || return 0
    echo "REFERENCIAS de este proyecto (las declara kit.conf):"
    echo
    while read -r nombre sitio url; do
        [ -n "$nombre" ] || continue
        dir=""
        case "$sitio" in
            paquete:*)
                for d in ${CHECKOUTS[@]+"${CHECKOUTS[@]}"}; do
                    [ "$(basename "$d")" = "${sitio#paquete:}" ] && [ -f "$d/Package.swift" ] || continue
                    dir="$d"; OTRA="otra "; VISTOS+=("${sitio#paquete:}"); break
                done ;;
            \~|\~/*)   dir="$(CDPATH='' cd -- "$HOME${sitio#\~}" 2>/dev/null && pwd)" ;;
            ?*)        dir="$(CDPATH='' cd -- "$sitio" 2>/dev/null && pwd)" ;;
        esac
        if [ -z "$dir" ]; then
            printf '── %s\n   no está en esta máquina: %s\n' "$nombre" "${sitio:-su línea no dice dónde}"
            [ -n "$url" ] && printf '   su URL: %s\n' "$url"
            echo
            continue
        fi
        listado "$nombre" "$dir" "sus reglas"
        docs="$(find "$dir/docs" -maxdepth 1 -name '*.md' -exec basename {} .md \; 2>/dev/null | sort | tr '\n' ' ')"
        [ -n "$docs" ] && B="${B}   docs/          $docs"$'\n'
        printf '%s\n' "$B"
    done <<< "$lista"
}
referencias

# ¿Gradle sin paquetes Swift? Hay `gradlew` o `settings.gradle(.kts)` en la raíz, y fuera de lo
# generado no hay ningún `Package.swift`, ni un `Package.resolved` —donde Xcode apunta lo que
# resolvió—, ni un `project.pbxproj` o un `project.yml` de XcodeGen que declare paquetes de
# SwiftPM aunque aún no los haya resuelto: el de XcodeGen, porque con el `.xcodeproj` fuera de git
# es lo único que hay en un clon recién hecho. Solo decide QUÉ MENSAJE se da cuando no hay nada
# resuelto: si hay `checkouts`, se listan como siempre, sea o no un repositorio Gradle.
#
# Sin tope de profundidad: un paquete Swift que no se ve recibe el mensaje de Gradle, que ahí es
# falso. Lo que mantiene barato el recorrido es saltarse lo generado.
#
# LÍMITE: lo que solo declara otro fichero —un `.xcworkspace`, un `Project.swift` de Tuist, un
# spec de XcodeGen con otro nombre o incluido desde `project.yml`— no se ve, y recibe el mensaje
# de Gradle.
gradle_sin_swift() {
    [ -e gradlew ] || [ -e settings.gradle ] || [ -e settings.gradle.kts ] || return 1
    local f
    while IFS= read -r f; do
        case "$f" in
            */project.pbxproj) grep -qE 'XC(Remote|Local)SwiftPackageReference' "$f" || continue ;;
            */project.yml) grep -q '^packages:' "$f" || continue ;;
        esac
        return 1
    done < <(find . \( -name .git -o -name .build -o -name build -o -name checkouts \
                 -o -name .gradle -o -name node_modules \) -prune \
                 -o \( -name Package.swift -o -name Package.resolved -o -name project.pbxproj \
                       -o -name project.yml \) \
                 -print 2>/dev/null)
    return 0
}

if [ ${#CHECKOUTS[@]} -eq 0 ] && gradle_sin_swift; then
    cat <<'GRADLE'
Repositorio Gradle sin paquetes Swift: de sus dependencias no hay direcciones que dar.

Son binarios en la caché de Gradle (~/.gradle), no fuentes, y no traen AGENTS.md. Si una
dependencia propia tiene reglas para agentes, el sitio para citarlas es el context de
openspec/config.yaml. Y si el proyecto sigue la arquitectura de otro, REFERENCIAS, en kit.conf,
con la ruta de su clon.
GRADLE
    exit 0
fi

if [ ${#CHECKOUTS[@]} -eq 0 ]; then
    cat <<'VACIO'
Sin paquetes resueltos todavía.

Las fuentes de las dependencias aparecen después de resolver o compilar. Corre el build
del proyecto (o `swift package resolve` en el paquete que las declara) y vuelve a probar.
VACIO
    exit 0
fi

# Se separa por si el paquete trae AGENTS.md, y no por si es "tuyo": es el único criterio que se
# sostiene sin una lista escrita a mano que envejezca. Un AGENTS.md dice que alguien escribió
# instrucciones PARA UN AGENTE sobre ese código.
CON_INSTRUCCIONES=""
SIN=""

for dir in ${CHECKOUTS[@]+"${CHECKOUTS[@]}"}; do
    nombre="$(basename "$dir")"
    ya_visto "$nombre" && continue
    [ -f "$dir/Package.swift" ] || continue
    VISTOS+=("$nombre")

    if [ ! -f "$dir/AGENTS.md" ]; then
        SIN="${SIN}${nombre} "
        continue
    fi

    listado "$nombre" "$dir" "las reglas de ESE paquete; léelo antes de usar sus tipos"
    CON_INSTRUCCIONES="${CON_INSTRUCCIONES}${B}"$'\n'
done

if [ -n "$CON_INSTRUCCIONES" ]; then
    echo "PAQUETES CON INSTRUCCIONES PARA AGENTES (traen AGENTS.md):"
    echo
    printf '%s' "$CON_INSTRUCCIONES"
else
    echo "Ninguna ${OTRA}dependencia trae AGENTS.md."
    echo
fi

[ -n "$SIN" ] && { echo "Resto de dependencias (doc de usuario, sin instrucciones): $SIN"; echo; }

cat <<'COLA'
Cómo usarlo: son rutas de solo lectura, léelas con Read/grep como cualquier fichero. Si el
AGENTS.md del proyecto cita un artículo por nombre ("el artículo Lint de DocC"), está aquí.

Ojo: son las rutas de la versión RESUELTA hoy. Si el proyecto sube la versión del paquete,
cambian — no las copies a ningún fichero del repo, vuelve a preguntar.
COLA
