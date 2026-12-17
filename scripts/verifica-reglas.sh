#!/usr/bin/env bash
# Banco de pruebas de las reglas de `kit.conf`: `regla*` (`lib-kit.sh`), `reglas.py`, `reglas.sh`
# y el paso «reglas del proyecto» de `verifica.sh`.
# Por qué existe: nace de una auditoría de ValetLavanderia (2026-11-30). Sus filas de seguridad
# estaban «pendiente de mecanizar», y dos `catch` mudos crecieron de cambio en cambio sin que nada
# los frenara. Una regla que no caza, o que caza de más, se descubre aquí y no en un proyecto.
#
# Uso:  bash scripts/verifica-reglas.sh
#       REGLAS_BAJO_PRUEBA=<ruta de reglas.sh> bash scripts/verifica-reglas.sh   ← contra otra
#       versión; la copia va con todos los `scripts/*.sh` y `*.py` a su lado.
set -uo pipefail
# Los casos de `--normas` sin git dan permisos a sus directorios: con `umask 002` nacerían de escritura
# de grupo, y reglas.sh los rechazaría con razón.
umask 022

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=/dev/null
. "$DIR/lib-banco.sh"

REG="${REGLAS_BAJO_PRUEBA:-$DIR/reglas.sh}"
[ -f "$REG" ] || { echo "no encuentro reglas.sh en $REG"; exit 2; }
VER="$(dirname "$REG")/verifica.sh"

mkdir -p "$TMP/home"

# --- montaje ------------------------------------------------------------------------------

# fichero <repo> <ruta> <contenido>
fichero() { mkdir -p "$(dirname "$TMP/$1/$2")"; printf '%s\n' "$3" > "$TMP/$1/$2"; }

# conf <repo> <cuerpo de reglas()>   → un kit.conf con FUENTES="src res" y un paso que deja testigo
conf() {
    mkdir -p "$TMP/$1/src" "$TMP/$1/res"
    {
        echo 'FUENTES="src res"'
        echo "verificaciones() { paso \"testigo\" touch \"$TMP/testigo_$1\"; }"
        printf 'reglas() {\n%s\n}\n' "$2"
    } > "$TMP/$1/kit.conf"
}

reglas() { ( cd "$TMP/$1" && HOME="$TMP/home" bash "$REG" 2>&1 ); }
codigo() { ( cd "$TMP/$1" && HOME="$TMP/home" bash "$REG" >/dev/null 2>&1; echo $? ); }
verifica() { ( cd "$TMP/$1" && HOME="$TMP/home" bash "$VER" 2>&1 ); }

jwt() {   # jwt <role>
    python3 -c 'import base64,json,sys
e=lambda d:base64.urlsafe_b64encode(json.dumps(d).encode()).decode().rstrip("=")
print("eyJhbGciOiJIUzI1NiJ9."+e({"role":sys.argv[1]})+".firma")' "$1"
}

# --- los casos ----------------------------------------------------------------------------

echo "▶ un kit.conf sin reglas() verifica como antes"

repo_base sin_reglas si
S="$(verifica sin_reglas)"
! contiene "$S" "reglas del proyecto" && contiene "$S" "✅ verde"; caso $? \
    "sin reglas(), la verificación no tiene el paso y firma en verde"
igual() { [ "$1" = "$2" ]; }
igual "$(codigo sin_reglas)" 3; caso $? \
    "y reglas.sh dice que no hay nada que mirar, con 3"

echo "▶ una regla de texto"

repo_base capas no
fichero capas src/commonMain/PedidoView.kt 'class PedidoView(val vm: PedidoViewModel, val s: PedidoService)'
fichero capas src/commonMain/CestaView.kt 'class CestaView(val vm: CestaViewModel)'
fichero capas src/heredado/ViejoView.kt 'class ViejoView(val s: ViejoService)'
conf capas "    regla \"View sin Service\" '*View.kt' '\\b\\w*(Logic|Store|Storing|Service|Servicing)\\b' excepto 'src/heredado/*'"
S="$(verifica capas)"
contiene "$S" "❌ reglas del proyecto" && contiene "$S" "src/commonMain/PedidoView.kt:1 · View sin Service" \
    && ! contiene "$S" "CestaView.kt:1 ·" && ! contiene "$S" "ViejoView.kt:1 ·"; caso $? \
    "una regla rota pone el paso en rojo con su fichero:línea, y la ruta exceptuada no cuenta"
existe() { [ -e "$1" ]; }
rm -f "$TMP/testigo_capas"
S="$(reglas capas)"; COD=$?
[ "$COD" -eq 1 ] && contiene "$S" "PedidoView.kt:1" && ! existe "$TMP/testigo_capas"; caso $? \
    "reglas.sh corre solo las reglas: sale con 1 y no ejecuta los pasos"

repo_base capas_limpias no
fichero capas_limpias src/commonMain/CestaView.kt 'class CestaView(val vm: CestaViewModel, val o: ViewModelStoreOwner)'
conf capas_limpias "    regla \"View sin Service\" '*View.kt' '\\b\\w*(Logic|Store|Storing|Service|Servicing)\\b'"
igual "$(codigo capas_limpias)" 0; caso $? \
    "sin nada roto, reglas.sh sale con 0, y ViewModelStoreOwner no cuenta como Store"

echo "▶ las reglas de seguridad"

repo_base secretos no
fichero secretos res/claves.properties "SR=$(jwt service_role)
ANON=$(jwt anon)
CLAVE=sb_secret_abc123"
conf secretos "    regla_secretos"
S="$(reglas secretos)"
contiene "$S" "res/claves.properties:1 · secretos" && contiene "$S" "res/claves.properties:3 · secretos" \
    && ! contiene "$S" "res/claves.properties:2"; caso $? \
    "regla_secretos caza un sb_secret_ y un JWT service_role, y no el de anon"

repo_base consola_http no
fichero consola_http src/commonMain/Pantalla.kt 'fun pinta() {
    println("hola")
    impresora.print("no es consola")
    // println("comentado")
    val u = "http://api.ejemplo.com"
}'
fichero consola_http src/commonTest/PantallaTest.kt 'fun prueba() { println("en un test"); val u = "http://localhost" }'
fichero consola_http res/AndroidManifest.xml '<manifest xmlns:android="http://schemas.android.com/apk/res/android"/>'
fichero consola_http res/Info.plist '<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">'
conf consola_http "    regla_consola
    regla_http"
S="$(reglas consola_http)"
contiene "$S" "Pantalla.kt:2 · consola" && contiene "$S" "Pantalla.kt:5 · http" \
    && ! contiene "$S" "Pantalla.kt:3" && ! contiene "$S" "Pantalla.kt:4" && ! contiene "$S" "PantallaTest.kt" \
    && ! contiene "$S" "AndroidManifest.xml" && ! contiene "$S" "Info.plist"; caso $? \
    "consola y http miran producción: no los tests, ni un método print, ni un comentario, ni un xmlns ni un DOCTYPE"

echo "▶ el catch mudo"

repo_base catch_mudo no
fichero catch_mudo src/commonMain/SesionService.kt 'fun conecta() {
    try { sincroniza() } catch (_: PowerSyncException) { }
    try { lee() } catch (e: IOException) { registraError(e) }
    try { escribe() } catch (e: Exception) { throw Envuelto(e) }
    try { parsea() } catch (_: NumberFormatException) { }
    try { otra() } catch (e: CancellationException) {
        val nota = "}"
    }
}'
fichero catch_mudo src/commonTest/SesionServiceTest.kt 'fun prueba() { try {} catch (_: X) {} }'
conf catch_mudo "    regla_catch_mudo registraError excepto NumberFormatException"
S="$(reglas catch_mudo)"
contiene "$S" "SesionService.kt:2 · catch mudo" && contiene "$S" "SesionService.kt:6 · catch mudo" \
    && ! contiene "$S" "SesionService.kt:3" && ! contiene "$S" "SesionService.kt:4" \
    && ! contiene "$S" "SesionService.kt:5" && ! contiene "$S" "SesionServiceTest.kt"; caso $? \
    "el catch mudo se caza; el que registra, el que relanza, el justificado y el de un test, no" \
    "nada lo frenaba: en ValetLavanderia, cada cambio añadió otro catch (_: PowerSyncException) mudo"

echo "▶ lo que la ronda 1 de su revisión cazó: verdes que mentían"

# El catch se lee sin comentarios ni cadenas, con la llave donde esté.
repo_base catch_trampas no
fichero catch_trampas src/commonMain/Trampas.kt 'fun a() {
    try { x() } catch (_: PowerSyncException) { /* un throw aquí rompería la UI */ }
    try { y() } catch (_: PowerSyncException) {
        // TODO: registraError cuando exista
    }
    try { z() } catch (_: IOException) { val c = '"'"'{'"'"' }
}
fun b() { throw IllegalStateException() }'
fichero catch_trampas src/iosMain/Trampas.swift 'func a() {
    do { try x() } catch { print("throw later") }
    do { try y() }
    catch
    {
    }
}'
conf catch_trampas "    regla_catch_mudo registraError"
S="$(reglas catch_trampas)"
contiene "$S" "Trampas.kt:2 · catch mudo" && contiene "$S" "Trampas.kt:3 · catch mudo" \
    && contiene "$S" "Trampas.kt:6 · catch mudo" && contiene "$S" "Trampas.swift:2 · catch mudo" \
    && contiene "$S" "Trampas.swift:4 · catch mudo"; caso $? \
    "un throw o el registro en un comentario o una cadena, un '{' dentro, o la llave en otra línea: sigue siendo mudo" \
    "se buscaba en el cuerpo crudo: un comentario con «throw» daba el catch por bueno"

repo_base consola_java no
fichero consola_java src/commonMain/Log.kt 'fun log(t: String) { System.out.println("token=" + t) }'
fichero consola_java src/main/Log.java 'class Log { void log(String t) { System.err.printf("%s", t); } }'
conf consola_java "    regla_consola"
S="$(reglas consola_java)"
contiene "$S" "Log.kt:1 · consola" && contiene "$S" "Log.java:1 · consola"; caso $? \
    "System.out y System.err también son consola, en Kotlin y en Java" \
    "el lookbehind del punto excluía System.out.println: en Java la regla no cazaba nada"

repo_base errata no
fichero errata src/commonMain/Secreto.kt 'val k = "sb_secret_abc123"'
conf errata "    regla_secreto"
S="$(verifica errata)"; C="$(codigo errata)"
contiene "$S" "❌ reglas del proyecto" && igual "$C" 1; caso $? \
    "una errata en reglas() pone el paso en rojo, y reglas.sh sale con 1" \
    "un comando que no existe se ignoraba: la firma salía en verde sin haber mirado nada"

repo_base sin_mirar no
fichero sin_mirar src/commonMain/A.kt 'fun a() = 1'
conf sin_mirar "    regla_consola shraed
    regla \"View sin Service\" '*View.kt' 'Service'"
S="$(reglas sin_mirar)"; C="$(codigo sin_mirar)"
contiene "$S" "«consola» no puede mirar: no existe shraed" \
    && contiene "$S" "«View sin Service» no puede mirar: no ha mirado ningún fichero" && igual "$C" 1; caso $? \
    "una regla sobre un directorio que no existe, o que no casa con ningún fichero, no sale en verde" \
    "una errata en FUENTES dejaba todas las reglas en verde sin mirar nada"

repo_base secretos_escondidos no
mkdir -p "$TMP/secretos_escondidos/build/gen" "$TMP/secretos_escondidos/res"
printf 'K=sb_secret_enbuild\n' > "$TMP/secretos_escondidos/build/gen/claves.properties"
printf 'bplist00\000\001K=sb_secret_enbinario\n' > "$TMP/secretos_escondidos/res/Info.plist"
python3 -c 'import sys; open(sys.argv[1],"w").write("x"*3000000 + "\nK=sb_secret_engrande\n")' "$TMP/secretos_escondidos/res/grande.txt"
( cd "$TMP/secretos_escondidos" && git add -f build/gen/claves.properties )
conf secretos_escondidos "    regla_secretos"
S="$(reglas secretos_escondidos)"
contiene "$S" "build/gen/claves.properties:1 · secretos" && contiene "$S" "res/Info.plist:1 · secretos" \
    && contiene "$S" "res/grande.txt:2 · secretos"; caso $? \
    "regla_secretos mira todo lo que git ve: bajo build/, binario o de más de 2 MB" \
    "se saltaba lo generado, los binarios y lo grande, que git sí commitea"

repo_base mayusculas no
fichero mayusculas src/commonMain/Api.kt 'val u = "HTTP://api.ejemplo.com"'
conf mayusculas "    regla_http"
contiene "$(reglas mayusculas)" "Api.kt:1 · http"; caso $? \
    "HTTP:// en mayúsculas también cuenta"

repo_base testdrive no
fichero testdrive src/testdrive/Conduce.kt 'fun conduce() { println("en producción") }'
conf testdrive "    regla_consola"
contiene "$(reglas testdrive)" "Conduce.kt:1 · consola"; caso $? \
    "una carpeta de producción que empieza por test no se toma por tests"

echo "▶ reglas.sh: que «no hay nada que mirar» no se confunda con «hay hallazgos»"

FUERA="$TMP/fuera-de-git"; mkdir -p "$FUERA"
igual "$( cd "$FUERA" && bash "$REG" >/dev/null 2>&1; echo $? )" 3; caso $? \
    "fuera de un repositorio git sale con 3"

repo_base reglas_en_path si
mkdir -p "$TMP/binpath"; printf '#!/bin/sh\nexit 0\n' > "$TMP/binpath/reglas"; chmod +x "$TMP/binpath/reglas"
igual "$( cd "$TMP/reglas_en_path" && PATH="$TMP/binpath:$PATH" bash "$REG" >/dev/null 2>&1; echo $? )" 3; caso $? \
    "un ejecutable reglas en el PATH no es la función de kit.conf: sale con 3"

echo "▶ las reglas que miran los tests"

# Por qué existe: H2 de la auditoría de arquitectura de ValetLavanderia (2026-12-09). Su AGENTS.md pide
# probar cada ViewModel con un doble de su Logic, y 18 de 23 no lo tenían: `OfertasViewModelTest.kt:40-41`
# construía el ViewModel con la Logic real. Ninguna regla lo veía, porque ninguna miraba los tests.
H2='\b[A-Z]\w*ViewModel\(\s*[A-Z]\w*Logic\('
repo_base tests_h2 no
fichero tests_h2 features/ofertas/src/commonTest/kotlin/OfertasViewModelTest.kt 'class OfertasViewModelTest {
    private val vm = OfertasViewModel(OfertasLogic(servicio))
}'
conf tests_h2 "    regla_tests \"ViewModel con su Logic real\" '*ViewModelTest.kt' '$H2' features"
S="$(reglas tests_h2)"
contiene "$S" "features/ofertas/src/commonTest/kotlin/OfertasViewModelTest.kt:2 · ViewModel con su Logic real" \
    && contiene "$S" "reglas del proyecto" && igual "$(codigo tests_h2)" 1; caso $? \
    "regla_tests caza un ViewModel construido con su Logic real en un commonTest"

# La pareja: la misma expresión, en producción y en un test.
repo_base tests_par no
fichero tests_par features/ofertas/src/commonTest/kotlin/OfertasViewModelTest.kt 'class OfertasViewModelTest {
    private val vm = OfertasViewModel(OfertasLogic(servicio))
}'
fichero tests_par features/ofertas/src/commonMain/kotlin/OfertasModule.kt 'val vm = OfertasViewModel(OfertasLogic(servicio))'
conf tests_par "    regla_tests \"en los tests\" '*.kt' '$H2' features
    regla \"en producción\" '*.kt' '$H2' features"
S="$(reglas tests_par)"
contiene "$S" "OfertasViewModelTest.kt:2 · en los tests" && ! contiene "$S" "OfertasModule.kt:1 · en los tests" \
    && contiene "$S" "OfertasModule.kt:1 · en producción" && ! contiene "$S" "OfertasViewModelTest.kt:2 · en producción"; caso $? \
    "regla_tests no mira el código de producción, y regla sigue sin mirar los tests"

# El kit.conf de ValetLavanderia lleva el paso «supabase · ningún PIN escrito», escrito a mano con
# un grep, porque «las reglas del kit no miran las carpetas de tests».
repo_base tests_pin no
fichero tests_pin supabase/tests/probar.sh 'curl -d "pin=123456" "$URL"'
conf tests_pin "    regla_tests \"ningún PIN escrito\" '*.sh' '(pin=|PIN_[A-Z0-9]*=)[0-9]{6}([^0-9]|\$)' supabase/tests"
contiene "$(reglas tests_pin)" "supabase/tests/probar.sh:1 · ningún PIN escrito"; caso $? \
    "regla_tests caza un PIN escrito en supabase/tests/"

repo_base tests_vacio no
fichero tests_vacio features/a/src/commonMain/kotlin/A.kt 'fun a() = 1'
conf tests_vacio "    regla_tests \"sin tests\" '*.kt' 'Logic' features"
contiene "$(reglas tests_vacio)" "«sin tests» no puede mirar" && igual "$(codigo tests_vacio)" 1; caso $? \
    "una regla_tests sin ningún test que mirar sale rota"

echo "▶ la plantilla"

PL="$(dirname "$REG")/../plantillas/kit.conf.ejemplo"
sed '/^#>>> KMP/,/^#<<< KMP/s/^# //' "$PL" > "$TMP/kmp.conf"
sed '/^#>>> REGLAS/,/^#<<< REGLAS/s/^# //' "$PL" > "$TMP/reglas.conf"
bash -n "$TMP/kmp.conf" && ! bash -c "paso() { :; }; . '$TMP/kmp.conf'; declare -F reglas >/dev/null" 2>/dev/null \
    && bash -n "$TMP/reglas.conf" && bash -c "paso() { :; }; . '$TMP/reglas.conf'; declare -F reglas >/dev/null" 2>/dev/null; caso $? \
    "el bloque KMP, descomentado, pasa bash -n y no activa las reglas; su bloque, aparte, también pasa y las define" \
    "el sed del bloque KMP dejaba reglas() activa en cualquier repositorio Gradle"

# El paso de la correspondencia de H2: su función va en el bloque de reglas, y su línea, tal cual, se
# pone en verificaciones(). El bloque KMP no lo activa. Sobre un repositorio con un ViewModel con
# doble y otro sin él, nombra solo el segundo. Y no nombra uno sin Logic: medido sobre una copia de
# ValetLavanderia, mirando todo FUENTES salían también su `BaseViewModel` y la cáscara `InicioViewModel`.
repo_base dobles no
fichero dobles features/a/src/commonMain/kotlin/AViewModel.kt 'class AViewModel'
fichero dobles features/a/src/commonMain/kotlin/ALogic.kt 'interface ALogicProtocol : Logic'
fichero dobles features/a/src/commonTest/kotlin/ALogicMock.kt 'class ALogicMock : ALogicProtocol { }'
fichero dobles features/b/src/commonMain/kotlin/BViewModel.kt 'class BViewModel'
fichero dobles features/b/src/commonMain/kotlin/BLogic.kt 'public interface BLogicProtocol : Logic {'
fichero dobles features/b/src/commonTest/kotlin/BViewModelTest.kt 'val vm = BViewModel(BLogic())'
fichero dobles features/c/src/commonMain/kotlin/BaseViewModel.kt 'abstract class BaseViewModel'
LINEA="$(sed -n 's/^##[[:space:]]*\(paso "tests · cada ViewModel con un doble de su Logic" .*\)$/\1/p' "$PL")"
printf '%s\nFUENTES=features\nverificaciones() {\n    %s\n}\n' "$(cat "$TMP/reglas.conf")" "$LINEA" > "$TMP/dobles.conf"
S="$( cd "$TMP/dobles" && bash -c "paso() { shift; \"\$@\"; }; . '$TMP/dobles.conf'; verificaciones" 2>&1 )"; C=$?
[ -n "$LINEA" ] && bash -n "$TMP/dobles.conf" \
    && ! bash -c "paso() { :; }; . '$TMP/kmp.conf'; declare -F viewmodels_sin_doble >/dev/null" 2>/dev/null \
    && ! grep -q '^[^#]*viewmodels_sin_doble' "$TMP/kmp.conf" \
    && igual "$C" 1 && contiene "$S" "features/b/src/commonMain/kotlin/BViewModel.kt" && ! contiene "$S" "AViewModel" \
    && ! contiene "$S" "BaseViewModel"; caso $? \
    "el paso de la correspondencia, descomentado, pasa bash -n y nombra el ViewModel sin doble, no uno sin Logic; el bloque KMP no lo activa"

# En el CI, setup-java deja puesto JAVA_HOME y /usr/libexec/java_home no existe en Linux.
igual "$( CI=true JAVA_HOME=/opt/jdk-ci bash -c "paso() { :; }; . '$TMP/kmp.conf'; printf '%s' \"\$JAVA_HOME\"" 2>/dev/null )" /opt/jdk-ci; caso $? \
    "con CI=true, el bloque KMP deja el JAVA_HOME que ya había"

# Las capturas: el bloque KMP las enseña con el patrón de su test, y descomentarlo no las activa.
grep -q '^## CAPTURAS=' "$PL" && grep -q '^## COMPONENTES=' "$PL" && grep -q 'runDesktopComposeUiTest' "$PL" \
    && igual "$( bash -c "paso() { :; }; . '$TMP/kmp.conf'; printf '%s|%s' \"\${CAPTURAS-}\" \"\${COMPONENTES-}\"" 2>/dev/null )" "|"; caso $? \
    "el bloque KMP trae CAPTURAS y COMPONENTES comentadas, con el patrón del test, y descomentado no las define"

echo "▶ lo que cazó la ronda 2"

# Un error de sintaxis en kit.conf: `.` deja de leer ahí, y lo de detrás no existiría.
repo_base sintaxis no
fichero sintaxis src/commonMain/A.kt 'fun a() { println("token=" + t) }'
conf sintaxis "    regla \"sin it's\" '*.kt' 'it's'
    regla_consola"
igual "$( cd "$TMP/sintaxis" && HOME="$TMP/home" bash "$VER" >/dev/null 2>&1; echo $? )" 3 \
    && igual "$(codigo sintaxis)" 3 && ! existe "$TMP/sintaxis/.agent-kit/verificacion.txt"; caso $? \
    "un kit.conf que declara reglas() y no la deja definida, por un error de sintaxis: salen con 3, sin firmar" \
    "con una comilla desparejada en reglas(), bash dejaba de leer ahí y la firma salía en verde"

# Un kit.conf válido que activa extglob él mismo: se carga y sus reglas se miran. Llegó en la
# ronda 3: un `bash -n` previo no ejecuta el `shopt` y lo rechazaba.
repo_base extglob no
fichero extglob src/commonMain/A.kt 'fun a() { println("hola") }'
mkdir -p "$TMP/extglob/res"
cat > "$TMP/extglob/kit.conf" <<'CONF'
shopt -s extglob
FUENTES="src res"
es_fuente() { case "$1" in *.@(kt|swift)) return 0 ;; esac; return 1; }
verificaciones() { paso "fuente" es_fuente src/commonMain/A.kt; }
reglas() { regla_consola; }
CONF
S="$(verifica extglob)"
contiene "$S" "✅ fuente" && contiene "$S" "A.kt:1 · consola"; caso $? \
    "un kit.conf válido con shopt -s extglob se carga, y sus reglas se miran" \
    "el bash -n previo no ejecutaba el shopt y rechazaba un kit.conf válido"

# Un heredoc mal cerrado se traga lo que viene detrás: reglas() no llega a existir.
repo_base heredoc no
fichero heredoc src/commonMain/A.kt 'fun a() { println("hola") }'
mkdir -p "$TMP/heredoc/res"
printf 'FUENTES="src res"\nverificaciones() { paso "uno" true; }\nread -r -d "" LIMITES <<FIN || true\n- iosApp no se compila aqui.\nFIN \nreglas() { regla_consola; }\n' > "$TMP/heredoc/kit.conf"
igual "$( cd "$TMP/heredoc" && HOME="$TMP/home" bash "$VER" >/dev/null 2>&1; echo $? )" 3 \
    && igual "$(codigo heredoc)" 3 && ! existe "$TMP/heredoc/.agent-kit/verificacion.txt"; caso $? \
    "un heredoc sin cerrar que esconde reglas(): salen con 3, sin firmar" \
    "bash -n lo daba por bueno, y la firma salía en verde sin el paso de las reglas"

# `reglas ( )` con espacios también es una declaración, y con un heredoc roto delante, sale con 3.
repo_base heredoc_espacios no
fichero heredoc_espacios src/commonMain/A.kt 'fun a() { println("hola") }'
mkdir -p "$TMP/heredoc_espacios/res"
printf 'FUENTES="src res"\nverificaciones() { paso "uno" true; }\nread -r -d "" LIMITES <<FIN || true\n- iosApp no se compila aqui.\nFIN \nreglas ( ) { regla_consola; }\n' > "$TMP/heredoc_espacios/kit.conf"
igual "$( cd "$TMP/heredoc_espacios" && HOME="$TMP/home" bash "$VER" >/dev/null 2>&1; echo $? )" 3; caso $? \
    "reglas ( ) con espacios también se reconoce: con un heredoc roto delante, sale con 3" \
    "la expresión exigía los paréntesis pegados, y la firma salía en verde"

repo_base combine no
fichero combine src/iosMain/Lista.swift 'final class Lista {
    lazy var items = api.items().catch(manejaError)
    func otra() {
    }
}'
conf combine "    regla_catch_mudo registraError"
! contiene "$(reglas combine)" "catch mudo"; caso $? \
    "el .catch( de Combine no es un catch de Swift"

repo_base guion no
fichero guion src/commonMain/PedidoView.kt 'class PedidoView(val s: PedidoService)'
conf guion "    regla \"guion\" '*View.kt' '-?Service'"
contiene "$(reglas guion)" "PedidoView.kt:1 · guion"; caso $? \
    "una expresión que empieza por - no se toma por una opción"

echo "▶ al escribir un fichero: el hook PostToolUse"

# Por qué existe: en ValetLavanderia, H1 de la auditoría de arquitectura del 2026-12-09 entró en un
# commit de 64 ficheros (da8518e): la View calculaba la zona del negocio con
# `TimeZone.currentSystemDefault()`. La regla que lo caza se pasaba al cerrar el trabajo, no al
# escribirlo. El hook recibe por stdin el JSON de Claude Code, con `tool_input.file_path` absoluta.

# al_escribir <directorio de la sesión> <ruta absoluta> → deja SAL (stdout), ERR (stderr) y COD
# El directorio de la sesión es también `CLAUDE_PROJECT_DIR`, como lo pone Claude Code.
al_escribir() {
    SAL="$( cd "$1" && printf '{"hook_event_name":"PostToolUse","tool_name":"Write","tool_input":{"file_path":"%s"}}' "$2" \
        | CLAUDE_PROJECT_DIR="$1" HOME="$TMP/home" bash "$REG" --al-escribir 2>"$TMP/.err_hook" )"; COD=$?
    ERR="$(cat "$TMP/.err_hook")"
}
estado_git() { ( cd "$TMP/$1" && git status --porcelain ); }
vacio() { [ -z "$1" ]; }

repo_base escribe no
fichero escribe src/commonMain/NuevoPedidoView.kt '@Composable
fun NuevoPedidoView(vm: NuevoPedidoViewModel) {
    val zona = TimeZone.currentSystemDefault()
}'
fichero escribe src/commonMain/CestaView.kt 'fun CestaView(vm: CestaViewModel) { Text(vm.total) }'
fichero escribe README.md 'Clock.System, en un README'
conf escribe "    regla \"View sin zona ni reloj\" '*View.kt' 'TimeZone\\.currentSystemDefault|Clock\\.System'"

al_escribir "$TMP/escribe" "$TMP/escribe/src/commonMain/NuevoPedidoView.kt"
igual "$COD" 2 && contiene "$ERR" "src/commonMain/NuevoPedidoView.kt:3 · View sin zona ni reloj" && vacio "$SAL"; caso $? \
    "un Write que rompe una regla sale con 2, con el fichero:línea en la salida de error"

ANTES="$(estado_git escribe)"
al_escribir "$TMP/escribe" "$TMP/escribe/src/commonMain/CestaView.kt"
igual "$COD" 0 && vacio "$SAL" && vacio "$ERR" && igual "$ANTES" "$(estado_git escribe)" \
    && igual "$( cd "$TMP/escribe" && HOME="$TMP/home" bash "$REG" --fichero README.md >/dev/null 2>&1; echo $? )" 0; caso $? \
    "un Write limpio sale con 0, sin salida y sin cambiar git status; y una regla que no aplica no cuenta"

fichero escribe src/commonMain/OtraView.kt 'val ahora = Clock.System.now()'
al_escribir "$TMP/escribe" "$TMP/escribe/src/commonMain/OtraView.kt"
igual "$COD" 2 && contiene "$ERR" "OtraView.kt:1 · View sin zona ni reloj" && ! contiene "$ERR" "NuevoPedidoView"; caso $? \
    "solo avisa del fichero escrito, aunque otro del repositorio rompa la misma regla"

# La regla «View sin Logic ni datos» de ValetLavanderia exceptúa `shared/*` (H6), y sus secretos de
# `supabase/` estaban «pendiente de mecanizar» en la auditoría del 2026-11-30.
repo_base escribe_excepto no
fichero escribe_excepto src/shared/RootView.kt 'val zona = TimeZone.currentSystemDefault()'
fichero escribe_excepto openspec/notas.md 'la clave de pruebas: sb_secret_abc123'
conf escribe_excepto "    regla \"View sin zona ni reloj\" '*View.kt' 'TimeZone\\.currentSystemDefault' excepto 'src/shared/*'
    regla_secretos"
al_escribir "$TMP/escribe_excepto" "$TMP/escribe_excepto/src/shared/RootView.kt"
C1="$COD"; S1="$SAL$ERR"
al_escribir "$TMP/escribe_excepto" "$TMP/escribe_excepto/openspec/notas.md"
igual "$C1" 0 && vacio "$S1" && igual "$COD" 2 && contiene "$ERR" "openspec/notas.md:1 · secretos"; caso $? \
    "una ruta exceptuada no avisa, y un sb_secret_ fuera de FUENTES sí"

# La auditoría de ValetLavanderia del 2026-12-09 se hizo desde una sesión abierta en AppStarter. Un
# fichero de otro repositorio que el de la sesión no se mira, ni hace cargar su kit.conf: cargarlo
# ejecutaría código ajeno solo por escribir en él.
repo_base sesion no
fichero sesion src/AView.kt 'val t = Clock.System.now()'
conf sesion "    regla \"la regla de la sesión\" '*.kt' 'Clock'"
repo_base otro no
fichero otro src/A.kt 'val t = Clock.System.now()'
conf otro "    regla \"la regla del otro\" '*.kt' 'Clock'"
printf 'touch "%s"\n' "$TMP/testigo_otro_cargado" >> "$TMP/otro/kit.conf"
repo_base sin_conf no
fichero sin_conf src/A.kt 'val t = Clock.System.now()'
al_escribir "$TMP/sesion" "$TMP/otro/src/A.kt"
C1="$COD"; S1="$SAL$ERR"
ANTES="$(estado_git sin_conf)"
al_escribir "$TMP/sin_conf" "$TMP/sin_conf/src/A.kt"
C2="$COD"; S2="$SAL$ERR"
S4="$( cd "$TMP/sesion" && printf '{"tool_input":{"file_path":"%s"}}' "$TMP/sesion/src/AView.kt" \
    | env -u CLAUDE_PROJECT_DIR HOME="$TMP/home" bash "$REG" --al-escribir 2>&1 )"; C4=$?
al_escribir "$TMP/sesion" "$TMP/sesion/src/AView.kt"
igual "$C1" 0 && vacio "$S1" && ! existe "$TMP/testigo_otro_cargado" \
    && igual "$C2" 0 && vacio "$S2" && igual "$ANTES" "$(estado_git sin_conf)" \
    && igual "$C4" 0 && vacio "$S4" \
    && igual "$COD" 2 && contiene "$ERR" "src/AView.kt:1 · la regla de la sesión"; caso $? \
    "solo se mira el proyecto de la sesión: de otro repositorio no se carga nada, sin CLAUDE_PROJECT_DIR no se mira nada, y un proyecto sin kit.conf calla"

# El heredoc sin cerrar de antes, por las dos puertas nuevas.
al_escribir "$TMP/heredoc" "$TMP/heredoc/src/commonMain/A.kt"
igual "$( cd "$TMP/heredoc" && HOME="$TMP/home" bash "$REG" --fichero src/commonMain/A.kt >/dev/null 2>&1; echo $? )" 3 \
    && igual "$COD" 2 && contiene "$ERR" "no se pudieron cargar"; caso $? \
    "con reglas() tragada por un heredoc, --fichero sale con 3 y el hook avisa de que no se pudieron cargar"

# Por qué existe: decisión del owner (2026-12-10), en `las-reglas-no-ejecutan-codigo-del-venv`. Con
# el venv del proyecto el primero en el PATH, `site` procesa sus `.pth`, y uno que añade la raíz hace
# importar el `sitecustomize.py` de esa raíz. Lo que escribía en la salida acababa dentro de la ruta
# del fichero, y el hook callaba con el hallazgo delante.
# LÍMITE DECLARADO: solo distingue con un python que no trae su propio `sitecustomize`: el de
# Homebrew lo trae y tapa el del proyecto. El venv sale del primero que no lo trae entre
# `/usr/bin/python3` y el `python3` del PATH. Si, sin `-S`, ese venv tampoco ejecuta el del proyecto
# —no hay un python así, o no se pudo montar—, el caso lo dice en su descripción.
PY_SIN_SC=""
for py in /usr/bin/python3 "$(command -v python3)"; do
    [ -x "$py" ] && "$py" -I -S -c 'import importlib.util, sys
sys.exit(importlib.util.find_spec("sitecustomize") is not None)' 2>/dev/null && { PY_SIN_SC="$py"; break; }
done
repo_base ruido no
fichero ruido src/AView.kt 'val t = Clock.System.now()'
conf ruido "    regla \"la regla del ruido\" '*.kt' 'Clock'"
printf 'print("ruido del sitecustomize del proyecto")\n' > "$TMP/ruido/sitecustomize.py"
NO_DISTINGUE=" — NO DISTINGUE: aquí, sin -S, tampoco se ejecuta el sitecustomize del proyecto"
if [ -n "$PY_SIN_SC" ] && "$PY_SIN_SC" -m venv --without-pip "$TMP/venv_ruido" 2>/dev/null \
    && printf '%s\n' "$TMP/ruido" > "$("$TMP/venv_ruido/bin/python3" -I -c \
        'import sysconfig; print(sysconfig.get_paths()["purelib"])')/_raiz.pth"; then
    # El control: sin `-S`, este venv sí ejecuta el `sitecustomize.py` del proyecto.
    contiene "$( cd "$TMP/ruido" && PATH="$TMP/venv_ruido/bin:$PATH" python3 -I -c pass 2>&1 )" \
        "ruido del sitecustomize" && NO_DISTINGUE=""
    PATH="$TMP/venv_ruido/bin:$PATH" al_escribir "$TMP/ruido" "$TMP/ruido/src/AView.kt"
else
    al_escribir "$TMP/ruido" "$TMP/ruido/src/AView.kt"
fi
igual "$COD" 2 && contiene "$ERR" "src/AView.kt:1 · la regla del ruido" \
    && ! contiene "$SAL$ERR" "ruido del sitecustomize"; caso $? \
    "un sitecustomize.py del proyecto que escribe en la salida, con su venv en el PATH, no calla el hook$NO_DISTINGUE"

echo "▶ las normas del proyecto"

# Nacen de H3 (auditoría de arquitectura de ValetLavanderia, 2026-12-09): su ARQUITECTURA da R5, R6,
# R7 y R14 a «el revisor», y el revisor de `pedidos-2` no respondió de ninguna. Para que responda de
# cada una, primero hay que poder listarlas, con su número.

# normas_conf <dir> <sección>… — un kit.conf que solo declara NORMAS, con un heredoc como LIMITES.
normas_conf() {
    local d="$1"; shift
    mkdir -p "$TMP/$d"
    { echo 'verificaciones() { :; }'
      echo "read -r -d '' NORMAS <<'FIN' || true"
      printf '%s\n' "$@"
      echo 'FIN'
    } > "$TMP/$d/kit.conf"
}
normas() { local d="$1"; shift; ( cd "$TMP/$d" && HOME="$TMP/home" bash "$REG" --normas "$@" 2>&1 ); }

# La tabla R1-R14 de su ARQUITECTURA, reducida a la cabecera y tres filas. La sección de detrás
# trae una viñeta numerada que no es de la sección declarada.
repo_base normas_tabla no
mkdir -p "$TMP/normas_tabla/docs"
cat > "$TMP/normas_tabla/docs/ARQUITECTURA.md" <<'FIN'
# Arquitectura

## Las reglas y quién las hace cumplir

Se conservan los números de `ArchitectureLint` para poder cruzarlas.

| Regla | En Kotlin | Quién la hace cumplir |
|---|---|---|
| R1 | El ViewModel no toca el cliente remoto, la base local ni un `*Service`/`*Store`; solo su `*LogicProtocol`. | La regla «ViewModel sin datos» de `kit.conf` |
| R5 | Cada `XxxViewModel.kt` tiene su `XxxLogic.kt`. | El revisor |
| R14 | Versiones solo en el catálogo, y nunca dinámicas. | El revisor |

## Las piezas de `foundation`

- **F1.** No es de la sección declarada.
FIN
normas_conf normas_tabla 'docs/ARQUITECTURA.md#Las reglas y quién las hace cumplir'
S="$(normas normas_tabla)"; C=$?
igual "$C" 0 && contiene "$S" "R1 · El ViewModel no toca" && contiene "$S" "docs/ARQUITECTURA.md:9" \
    && contiene "$S" "R5 · Cada" && contiene "$S" "docs/ARQUITECTURA.md:10" \
    && contiene "$S" "R14 · Versiones solo en el catálogo" && contiene "$S" "docs/ARQUITECTURA.md:11" \
    && ! contiene "$S" "Regla ·" && ! contiene "$S" "F1"; caso $? \
    "--normas lista la tabla con su número y su fichero:línea, sin la cabecera ni otra sección" \
    "no había forma de listar las normas: el revisor no sabía de cuáles responder"

# Las viñetas de «Capas» de su AGENTS.md no llevan número: no se puede contar una norma sin él.
repo_base normas_vinetas no
cat > "$TMP/normas_vinetas/AGENTS.md" <<'FIN'
## Capas

- **View** (Compose): `@Composable fun XxxView(viewModel: XxxViewModel)`, en `XxxView.kt`.
  A sus composables hijos les pasa estado y lambdas, nunca el ViewModel.
- **ViewModel**: orquesta, y nunca conoce un `*Service` ni un `*Store`.

## Cómo testear cada capa
FIN
normas_conf normas_vinetas 'AGENTS.md#Capas'
S="$(normas normas_vinetas)"; C=$?
igual "$C" 3 && contiene "$S" "AGENTS.md:3" && contiene "$S" "AGENTS.md:5"; caso $? \
    "una viñeta sin número en una sección declarada sale con 3, y la nombra" \
    "las normas sin número no se podían contar de una auditoría a la siguiente"

normas_conf normas_vinetas 'AGENTS.md#Qué NO hacer'
S="$(normas normas_vinetas)"; C=$?
igual "$C" 3 && contiene "$S" "Qué NO hacer"; caso $? \
    "una sección que no existe sale con 3, y la nombra" \
    "una sección mal escrita en NORMAS dejaba al revisor sin esas normas, sin decirlo"

# En el sandbox de las evals git no arranca, y el revisor tiene que poder listar sus normas igual.
mkdir -p "$TMP/normas_sin_git/features/pedido" "$TMP/normas_sin_git/docs"
cp "$TMP/normas_tabla/docs/ARQUITECTURA.md" "$TMP/normas_sin_git/docs/"
normas_conf normas_sin_git 'docs/ARQUITECTURA.md#Las reglas y quién las hace cumplir'
S="$( cd "$TMP/normas_sin_git/features/pedido" && HOME="$TMP/home" bash "$REG" --normas 2>&1 )"; C=$?
igual "$C" 0 && contiene "$S" "R14 · Versiones" && contiene "$S" "docs/ARQUITECTURA.md:11" \
    && contiene "$S" "$TMP/normas_sin_git/kit.conf"; caso $? \
    "sin git, encuentra kit.conf subiendo de directorio, lo nombra y lista las normas" \
    "fuera de git no había reglas que mirar, ni normas"

# Subiendo se llegaba a /tmp, donde escribe cualquier usuario local, y su kit.conf se ejecutaba.
mkdir -p "$TMP/compartido/proyecto/sub"
printf 'touch "%s/EJECUTADO"\n' "$TMP" > "$TMP/compartido/kit.conf"
chmod 777 "$TMP/compartido"
S="$( cd "$TMP/compartido/proyecto/sub" && HOME="$TMP/home" bash "$REG" --normas 2>&1 )"; C=$?
chmod 755 "$TMP/compartido"
igual "$C" 3 && contiene "$S" "en $TMP/compartido," && [ ! -e "$TMP/EJECUTADO" ]; caso $? \
    "sin git, no busca kit.conf en un directorio que otros pueden escribir: sale con 3 y lo nombra" \
    "un kit.conf en un padre como /tmp se ejecutaba sin decir cuál era"

# Con escritura de grupo: en macOS, los directorios del usuario son del grupo que comparten todos.
mkdir -p "$TMP/grupo/proyecto/sub"
printf 'touch "%s/EJECUTADO_GRUPO"\n' "$TMP" > "$TMP/grupo/kit.conf"
chmod 775 "$TMP/grupo"
S="$( cd "$TMP/grupo/proyecto/sub" && HOME="$TMP/home" bash "$REG" --normas 2>&1 )"; C=$?
chmod 755 "$TMP/grupo"
igual "$C" 3 && contiene "$S" "en $TMP/grupo," && [ ! -e "$TMP/EJECUTADO_GRUPO" ]; caso $? \
    "sin git, tampoco busca en un directorio con escritura de grupo" \
    "solo se miraba el permiso de otros, y un kit.conf en un padre 775 se ejecutaba"

# Detrás de un enlace del usuario a un directorio que escribe cualquiera.
mkdir -p "$TMP/real777/sub"
printf 'touch "%s/EJECUTADO_ENLACE"\n' "$TMP" > "$TMP/real777/kit.conf"
chmod 777 "$TMP/real777"
ln -s "$TMP/real777" "$TMP/enlace"
S="$( cd "$TMP/enlace/sub" && HOME="$TMP/home" bash "$REG" --normas 2>&1 )"; C=$?
chmod 755 "$TMP/real777"
igual "$C" 3 && contiene "$S" "en $TMP/enlace," && [ ! -e "$TMP/EJECUTADO_ENLACE" ]; caso $? \
    "sin git, sigue el enlace simbólico y mira los permisos del directorio al que apunta" \
    "se miraban los permisos del enlace, y un kit.conf tras un enlace a un directorio 777 se ejecutaba"

resumen "reglas.sh"
