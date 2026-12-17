#!/usr/bin/env bash
# Banco de pruebas de `capturas.sh` y de la línea `- Sin comparar al cerrar:`.
# Por qué existe: en ValetLavanderia, pantallas ya aprobadas cambiaron en cambios que no eran suyos y
# nadie las comparó con su maqueta, y capturas viejas pasaron por nuevas. Cada caso cita su fallo.
#
# Uso:  bash scripts/verifica-capturas.sh
#       CAPTURAS_BAJO_PRUEBA=<ruta> bash scripts/verifica-capturas.sh   ← contra otra versión; la
#       copia va DENTRO de `scripts/`, porque carga `lib-kit.sh`, `verifica.sh`, `estado.sh` y
#       `rodaja.sh` de su directorio.
set -uo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=/dev/null
. "$DIR/lib-banco.sh"

CAP="${CAPTURAS_BAJO_PRUEBA:-$DIR/capturas.sh}"
[ -f "$CAP" ] || { echo "no encuentro capturas.sh en $CAP"; exit 2; }
S_DIR="$(cd "$(dirname "$CAP")" && pwd)"
mkdir -p "$TMP/home"

igual() { [ "$1" = "$2" ]; }
# corre <repo> <script> <args…> — su salida, con HOME en el temporal; cod, su código de salida.
corre() { local r="$1" s="$2"; shift 2; ( cd "$r" || exit 9; HOME="$TMP/home" bash "$s" "$@" 2>&1 ); }
cod() { local r="$1"; shift; ( cd "$r" || exit 9; HOME="$TMP/home" bash "$CAP" "$@" >/dev/null 2>&1; echo $? ); }
cap() { local r="$1"; shift; corre "$r" "$CAP" "$@"; }
firma() { corre "$1" "$S_DIR/verifica.sh" >/dev/null; }
quieto() { ( cd "$1" && git status --porcelain --untracked-files=all && shasum "$CC/tasks.md" ); }
huella() { ( cd "$1" || exit 9; DIR="$S_DIR"; . "$S_DIR/lib-kit.sh"; huella_acuerdo "$CC" ); }
# captura <repo> <módulo> <nombre> [vieja] — una captura donde la deja el test, fuera de git.
captura() {
    mkdir -p "$TMP/$1/features/$2/build/capturas"
    printf 'png' > "$TMP/$1/features/$2/build/capturas/$3"
    [ -z "${4:-}" ] || TZ=UTC0 touch -t 200001010000 "$TMP/$1/features/$2/build/capturas/$3"
}

CC=openspec/changes/pedidos-2x
# valet <nombre> — la forma de ValetLavanderia: un design system en `ds/`, `ds-5` archivado con
# «Clientes» y «ClienteNuevo», y `pedidos-2x` propuesto DESPUÉS, para que lo anterior no sea suyo.
valet() {
    repo_base "$1" no
    ( cd "$TMP/$1" || exit 1
      mkdir -p ds features/clientes features/pedidos docs/m openspec/changes/archive/2026-12-07-ds-5 "$CC"
      printf 'build/\n.agent-kit/\n' > .gitignore
      printf 'FUENTES="."\nCAPTURAS="features/*/build/capturas"\nCOMPONENTES="ds"\nverificaciones() { :; }\n' > kit.conf
      printf 'object ColorTokens { val fondo = 1 }\n' > ds/Tokens.kt
      printf '@Composable\nfun BottomActionBar() { ColorTokens.fondo }\n' > ds/Tarjetas.kt
      printf '@Composable fun CabeceraDePantalla() { }\n' > ds/Cabecera.kt
      printf 'fun ClientesView() { BottomActionBar() }\n' > features/clientes/ClientesView.kt
      printf 'fun EdicionDeClienteView() { CabeceraDePantalla() }\n' > features/clientes/EdicionDeClienteView.kt
      printf 'fun NuevoPedidoView() { }\n' > features/pedidos/NuevoPedidoView.kt
      printf 'class NuevoPedidoLogic\n' > features/pedidos/NuevoPedidoLogic.kt
      for m in Clientes NuevoCliente PedidoEnLaPuerta PedidoBuscando; do printf 'png' > "docs/m/$m.png"; done
      printf -- '- Maqueta: Clientes · con datos · docs/m/Clientes.png\n- Maqueta: ClienteNuevo · con datos · docs/m/NuevoCliente.png\n' \
          > openspec/changes/archive/2026-12-07-ds-5/proposal.md
      printf -- '- [x] 1 hecho\n- Vista: Clientes · features/clientes/ClientesView.kt\n- Vista: ClienteNuevo · features/clientes/EdicionDeClienteView.kt\n' \
          > openspec/changes/archive/2026-12-07-ds-5/tasks.md
      git add -A && git commit -qm "ds-5 archivado"
      printf -- '- Maqueta: Pedido · con datos · docs/m/PedidoEnLaPuerta.png\n- Maqueta: Pedido · teclado · docs/m/PedidoBuscando.png\n- Maqueta: Pedido · error · no aplica: no carga nada de la red\n' \
          > "$CC/proposal.md"
      printf -- '- [ ] 1 la pantalla\n- Vista: Pedido · features/pedidos/NuevoPedidoView.kt\n' > "$CC/tasks.md"
      git add -A && git commit -qm "pedidos-2x propuesto"
    ) >/dev/null 2>&1
}
# toca <nombre> <fichero> — el cambio entrega ese fichero, y se firma.
toca() { echo "// $2, tocado por el cambio" >> "$TMP/$1/$2"; firma "$TMP/$1"; }

echo "▶ cada par, con una captura de esta verificación"

valet base; firma "$TMP/base"; captura base pedidos PedidoEnLaPuerta.png
S="$(cap "$TMP/base" "$CC")"
# 1. Nace de `elegir-negocio.png` frente a su tablero: había captura y maqueta, y nadie las emparejó.
contiene "$S" "par · Pedido · con datos · docs/m/PedidoEnLaPuerta.png · features/pedidos/build/capturas/PedidoEnLaPuerta.png"
caso $? "una captura posterior al comienzo, con el nombre de su maqueta, es un par"
# 2. Nace de las pantallas de `ds-5` que solo tenían captura del simulador.
contiene "$S" "sin captura · Pedido · teclado · docs/m/PedidoBuscando.png"
caso $? "una maqueta sin captura sale como «sin captura»"
# 5. Nace de `ds-5`, donde el owner sacó «Elegir negocio» del criterio de las capturas.
contiene "$S" "no aplica · Pedido · error · no carga nada de la red" && ! contiene "$S" "captura · Pedido · error"
caso $? "un estado «no aplica» no pide captura"

# 3. Nace de las dos capturas en oscuro de `ds-5`, «de antes del arreglo del icono de «Hoy»», que cazó el juez.
valet vieja; firma "$TMP/vieja"; captura vieja pedidos PedidoEnLaPuerta.png vieja
contiene "$(cap "$TMP/vieja" "$CC")" "vieja · Pedido · con datos · docs/m/PedidoEnLaPuerta.png · features/pedidos/build/capturas/PedidoEnLaPuerta.png"
caso $? "una captura anterior al comienzo es vieja"

# 4. Sin fallo propio: protege el emparejado por nombre con comodines. En ValetLavanderia, cada
#    módulo escribe en su `build/capturas/`.
valet ambigua; firma "$TMP/ambigua"; captura ambigua pedidos PedidoEnLaPuerta.png; captura ambigua clientes PedidoEnLaPuerta.png
contiene "$(cap "$TMP/ambigua" "$CC")" "ambigua · Pedido · con datos · docs/m/PedidoEnLaPuerta.png · features/clientes/build/capturas/PedidoEnLaPuerta.png, features/pedidos/build/capturas/PedidoEnLaPuerta.png"
caso $? "dos capturas con el mismo nombre son ambiguas"

# 4b. Lo cazó el revisor, ronda 1: `ciclo.sh` acepta la ruta de la maqueta como enlace markdown o
#     entre comillas (`limpia_ruta`), y aquí salía «sin captura» con la captura recién hecha.
valet enlace
sed -i.bak -e 's|docs/m/PedidoEnLaPuerta.png|[PedidoEnLaPuerta](docs/m/PedidoEnLaPuerta.png)|' \
    -e 's|docs/m/PedidoBuscando.png|"docs/m/PedidoBuscando.png"|' "$TMP/enlace/$CC/proposal.md"
sed -i.bak 's|docs/m/NuevoCliente.png|[NuevoCliente](docs/m/NuevoCliente.png)|' \
    "$TMP/enlace/openspec/changes/archive/2026-12-07-ds-5/proposal.md"
rm -f "$TMP/enlace/$CC/proposal.md.bak" "$TMP/enlace/openspec/changes/archive/2026-12-07-ds-5/proposal.md.bak"
toca enlace ds/Cabecera.kt; captura enlace pedidos PedidoEnLaPuerta.png; captura enlace pedidos PedidoBuscando.png
S="$(cap "$TMP/enlace" "$CC")"
contiene "$S" "par · Pedido · con datos · docs/m/PedidoEnLaPuerta.png · features/pedidos/build/capturas/PedidoEnLaPuerta.png" \
    && contiene "$S" "par · Pedido · teclado · docs/m/PedidoBuscando.png · features/pedidos/build/capturas/PedidoBuscando.png" \
    && contiene "$S" "sin captura · ClienteNuevo · con datos · docs/m/NuevoCliente.png · aprobada en 2026-12-07-ds-5"
caso $? "una maqueta escrita como enlace markdown o entre comillas se empareja como la ruta, propia o aprobada"

echo "▶ sin firma, sin git o sin CAPTURAS, no hay pares"

# 6. Es el caso 3 por otro camino: un cambio editado después de verificar no tiene capturas suyas.
valet sin_firma; firma "$TMP/sin_firma"; captura sin_firma pedidos PedidoEnLaPuerta.png
echo "// editado tras verificar" >> "$TMP/sin_firma/features/pedidos/NuevoPedidoView.kt"
S="$(cap "$TMP/sin_firma" "$CC")"; C="$(cod "$TMP/sin_firma" "$CC")"
igual "$C" 1 && ! contiene "$S" "par ·" && contiene "$S" "verifica antes de comparar"
caso $? "sin firma válida no hay pares, y sale con 1, no con 3 ($C)"

mkdir -p "$TMP/sin_git"
C="$(cod "$TMP/sin_git" "$CC")"
igual "$C" 3; caso $? "sin git no se puede mirar, y sale con 3 ($C)"

valet sin_capturas; sed -i.bak '/^CAPTURAS=/d' "$TMP/sin_capturas/kit.conf"; rm -f "$TMP/sin_capturas/kit.conf.bak"
firma "$TMP/sin_capturas"
S="$(cap "$TMP/sin_capturas" "$CC")"; C="$(cod "$TMP/sin_capturas" "$CC")"
T_ANTES="$(shasum "$TMP/sin_capturas/$CC/tasks.md")"; C2="$(cod "$TMP/sin_capturas" --comparada "$CC" AVISA)"
igual "$C" 3 && contiene "$S" "no declara CAPTURAS" && igual "$C2" 3 && igual "$T_ANTES" "$(shasum "$TMP/sin_capturas/$CC/tasks.md")"
caso $? "sin CAPTURAS en kit.conf, la lista y --comparada salen con 3, lo dicen y no escriben ($C, $C2)"

echo "▶ un cambio trae las pantallas aprobadas que toca"

# 7. Nace de `pedidos-2e`, que amplía el destino «Clientes», aprobado en `ds-5`, sin citarlo.
valet vista; toca vista features/clientes/ClientesView.kt
S="$(cap "$TMP/vista" "$CC")"
contiene "$S" "Clientes · con datos · docs/m/Clientes.png · aprobada en 2026-12-07-ds-5, la trae ClientesView.kt" \
    && ! contiene "$S" "NuevoCliente.png"
caso $? "tocar la vista de una pantalla aprobada la trae"

# 8. Nace de `pedidos-2c`, que tocó `Cabecera.kt` y dejó una franja blanca bajo el pie de «Cliente nuevo».
valet componente; toca componente ds/Cabecera.kt
S="$(cap "$TMP/componente" "$CC")"
contiene "$S" "ClienteNuevo · con datos · docs/m/NuevoCliente.png · aprobada en 2026-12-07-ds-5, la trae Cabecera.kt" \
    && ! contiene "$S" "docs/m/Clientes.png"
caso $? "tocar un componente que la vista nombra la trae"

# 8b. Lo cazó el revisor, ronda 1: con `COMPONENTES="."`, como el `FUENTES` de siempre, `find` daba
#     `./ds/Cabecera.kt`, que no casa con ninguna ruta entregada, y no traía ninguna pantalla.
for d in . ds/.; do
    valet "punto${#d}"; sed -i.bak "s|^COMPONENTES=.*|COMPONENTES=\"$d\"|" "$TMP/punto${#d}/kit.conf"; rm -f "$TMP/punto${#d}/kit.conf.bak"
    toca "punto${#d}" ds/Cabecera.kt
done
contiene "$(cap "$TMP/punto1" "$CC")" "ClienteNuevo · con datos · docs/m/NuevoCliente.png · aprobada en 2026-12-07-ds-5, la trae Cabecera.kt" \
    && contiene "$(cap "$TMP/punto4" "$CC")" "ClienteNuevo · con datos · docs/m/NuevoCliente.png · aprobada en 2026-12-07-ds-5, la trae Cabecera.kt"
caso $? "con COMPONENTES=\".\" o \"ds/.\", un componente que la vista nombra la trae igual"

# 8c. Lo cazó el revisor, ronda 1: una anotación con paréntesis anidados en la línea de la declaración
#     escondía el símbolo, y el componente no traía la pantalla.
valet anotado
printf '@Deprecated("usa otra", ReplaceWith("Otra()")) @Composable fun CabeceraDePantalla() { }\n' > "$TMP/anotado/ds/Cabecera.kt"
toca anotado ds/Cabecera.kt
contiene "$(cap "$TMP/anotado" "$CC")" "ClienteNuevo · con datos · docs/m/NuevoCliente.png · aprobada en 2026-12-07-ds-5, la trae Cabecera.kt"
caso $? "un componente declarado tras una anotación con paréntesis anidados la trae"

# 9. Nace de `Tokens.kt`: las seis vistas con `BottomActionBar`, contadas el 2026-12-09, no lo
#    nombran, y `Tarjetas.kt` sí.
valet cierre; toca cierre ds/Tokens.kt
S="$(cap "$TMP/cierre" "$CC")"
contiene "$S" "Clientes · con datos · docs/m/Clientes.png · aprobada en 2026-12-07-ds-5, la trae Tokens.kt" \
    && ! contiene "$S" "NuevoCliente.png"
caso $? "tocar un componente al que la vista llega por otro la trae"

# 10. Sin fallo propio: sin él, el disparo sacaría todas las pantallas por cualquier cambio. Un
#     componente nuevo con un `private` que se llama como lo que nombra la vista tampoco la trae.
valet fuera; printf 'private fun BottomActionBar() { }\n' > "$TMP/fuera/ds/Ayudas.kt"
toca fuera features/pedidos/NuevoPedidoLogic.kt
! contiene "$(cap "$TMP/fuera" "$CC")" "aprobada en"
caso $? "un fichero fuera de la vista y de lo que usa no la trae, ni un componente con ese nombre en privado"

# 11. Nace de `ds-5`, que rehízo nueve pantallas que habían hecho cambios anteriores.
valet ultimo
mkdir -p "$TMP/ultimo/openspec/changes/archive/2026-12-01-clientes"
printf -- '- Maqueta: Clientes · con datos · docs/m/ClientesViejo.png\n' > "$TMP/ultimo/openspec/changes/archive/2026-12-01-clientes/proposal.md"
printf -- '- Vista: Clientes · features/clientes/ClientesView.kt\n' > "$TMP/ultimo/openspec/changes/archive/2026-12-01-clientes/tasks.md"
toca ultimo features/clientes/ClientesView.kt
S="$(cap "$TMP/ultimo" "$CC")"
contiene "$S" "docs/m/Clientes.png · aprobada en 2026-12-07-ds-5" && ! contiene "$S" "ClientesViejo"
caso $? "de una pantalla citada por dos archivados, vale el último"

# 11b. Lo cazó el revisor, ronda 1: el escenario «Falta la vista» no tenía caso, y sin las líneas de
#      `falta-vista` y `vista-rota` el banco seguía en verde.
valet vistas
grep -v '^- Vista: Pedido' "$TMP/vistas/$CC/tasks.md" > "$TMP/vistas/t" && mv "$TMP/vistas/t" "$TMP/vistas/$CC/tasks.md"
printf -- '- Maqueta: Factura · con datos · docs/m/Clientes.png\n' >> "$TMP/vistas/$CC/proposal.md"
printf -- '- Vista: Factura · features/pedidos/NoExiste.kt\n' >> "$TMP/vistas/$CC/tasks.md"
grep -v '^- Vista: ClienteNuevo' "$TMP/vistas/openspec/changes/archive/2026-12-07-ds-5/tasks.md" > "$TMP/vistas/t" \
    && mv "$TMP/vistas/t" "$TMP/vistas/openspec/changes/archive/2026-12-07-ds-5/tasks.md"
firma "$TMP/vistas"
S="$(cap "$TMP/vistas" "$CC")"
contiene "$S" "sin vista · Pedido · le falta su «- Vista: Pedido · <fichero>»" \
    && contiene "$S" "vista rota · Factura · features/pedidos/NoExiste.kt no existe" \
    && contiene "$S" "sin vista · ClienteNuevo · aprobada en 2026-12-07-ds-5 sin «- Vista:»"
caso $? "una pantalla del cambio sin «- Vista:», una vista que no existe y una aprobada sin vista se nombran"

echo "▶ la comparación se anota contra el diff que miró"

# 12. Nace de las capturas viejas de `ds-5`: una comparación vale para el diff que miró.
valet comparada; firma "$TMP/comparada"
H_ANTES="$(huella "$TMP/comparada")"
D8="$(sed -n 's/^diff: //p' "$TMP/comparada/.agent-kit/verificacion.txt" | cut -c1-8)"
C="$(cod "$TMP/comparada" --comparada "$CC" AVISA)"
igual "$C" 0 && grep -qx -- "- Ronda 1 del visual: AVISA · diff $D8" "$TMP/comparada/$CC/tasks.md" \
    && igual "$H_ANTES" "$(huella "$TMP/comparada")"
caso $? "--comparada anota la ronda con el diff de la firma, sin mover la huella del acuerdo ($C)"
T_ANTES="$(shasum "$TMP/comparada/$CC/tasks.md")"
echo "// editado tras verificar" >> "$TMP/comparada/features/pedidos/NuevoPedidoView.kt"
C="$(cod "$TMP/comparada" --comparada "$CC" COMO-LA-MAQUETA)"; C2="$(cod "$TMP/comparada" --comparada "$CC" BONITA)"
igual "$C" 1 && igual "$C2" 2 && igual "$T_ANTES" "$(shasum "$TMP/comparada/$CC/tasks.md")"
caso $? "sin firma válida, o con un veredicto que no existe, --comparada no escribe ($C, $C2)"

echo "▶ lo que no se comparó, en una línea"

# 13. Nace de `pedidos-2c`, que se commiteó con «Cliente nuevo» sin mirar.
valet estado; toca estado ds/Cabecera.kt
E="$(corre "$TMP/estado" "$S_DIR/estado.sh")"
contiene "$E" "visual: - Sin comparar al cerrar: Pedido · con datos, Pedido · teclado, ClienteNuevo · con datos" \
    && contiene "$E" "(ClienteNuevo por Cabecera.kt)"
caso $? "estado.sh enseña la línea «- Sin comparar al cerrar:» de un cambio sin ronda del visual"
cod "$TMP/estado" --comparada "$CC" COMO-LA-MAQUETA >/dev/null
E1="$(corre "$TMP/estado" "$S_DIR/estado.sh")"
toca estado ds/Cabecera.kt
E2="$(corre "$TMP/estado" "$S_DIR/estado.sh")"
contiene "$E1" "visual: comparado (ronda 1, COMO-LA-MAQUETA)" \
    && contiene "$E2" "visual: - Sin comparar al cerrar: Pedido · con datos, Pedido · teclado, ClienteNuevo · con datos"
caso $? "una ronda sobre el diff de la firma cuenta como comparado, y sobre otro diff no"

# 14. Sin fallo propio: es la regla de los scripts que leen el acuerdo.
valet quieto; toca quieto ds/Cabecera.kt; captura quieto pedidos PedidoEnLaPuerta.png
Q_ANTES="$(quieto "$TMP/quieto")"
cap "$TMP/quieto" "$CC" >/dev/null; cap "$TMP/quieto" --sin-comparar "$CC" >/dev/null
igual "$Q_ANTES" "$(quieto "$TMP/quieto")"
caso $? "sin --comparada, no escribe nada: el git status y el acuerdo son los de antes"

# 15. Sin fallo propio: lo pide la decisión 8.7 del owner. El juez corre antes del cierre, y el
#     texto que enseña tiene que ser el que queda escrito.
valet cierra; toca cierra ds/Cabecera.kt
L="$(cap "$TMP/cierra" --sin-comparar "$CC")"
corre "$TMP/cierra" "$S_DIR/rodaja.sh" --cierra "$CC" >/dev/null
igual "$L" "- Sin comparar al cerrar: Pedido · con datos, Pedido · teclado, ClienteNuevo · con datos" \
    && igual "$L" "$(grep -E '^- Sin comparar al cerrar: ' "$TMP/cierra/$CC/tasks.md")"
caso $? "--sin-comparar imprime, antes del cierre, la misma línea que --cierra escribe después"

# 15b. Lo cazó el revisor, ronda 1: sin nada sin revisar, cada `--cierra` volvía a escribir la línea.
corre "$TMP/cierra" "$S_DIR/rodaja.sh" --cierra "$CC" >/dev/null
igual "$(grep -cE '^- Sin comparar al cerrar: ' "$TMP/cierra/$CC/tasks.md")" 1
caso $? "un segundo --cierra no repite la línea que ya está escrita"

# 15c. Sin fallo propio: es el diseño D8. Lo escrito al cerrar es lo que `estado.sh` enseña mientras
#      ninguna ronda del visual venga detrás.
printf -- '- Sin comparar al cerrar: ClienteNuevo · con datos\n' >> "$TMP/cierra/$CC/tasks.md"
contiene "$(corre "$TMP/cierra" "$S_DIR/estado.sh")" "visual: - Sin comparar al cerrar: ClienteNuevo · con datos"
caso $? "estado.sh enseña la línea escrita al cerrar, no la que calcularía"

# 15d. Lo cazó el revisor, ronda 2: sin estos dos casos, un `--cierra` que no escribe nunca si ya hay
#      una línea, o una ronda del visual que no anula la escrita, dejaban el banco en verde.
valet recierra; toca recierra ds/Cabecera.kt
corre "$TMP/recierra" "$S_DIR/rodaja.sh" --cierra "$CC" >/dev/null
toca recierra features/clientes/ClientesView.kt
corre "$TMP/recierra" "$S_DIR/rodaja.sh" --cierra "$CC" >/dev/null
igual "$(grep -E '^- Sin comparar al cerrar: ' "$TMP/recierra/$CC/tasks.md" | tail -1)" \
    "- Sin comparar al cerrar: Pedido · con datos, Pedido · teclado, Clientes · con datos, ClienteNuevo · con datos"
caso $? "si lo que falta comparar cambia, el --cierra siguiente escribe la línea nueva"
cod "$TMP/recierra" --comparada "$CC" AVISA >/dev/null
E1="$(corre "$TMP/recierra" "$S_DIR/estado.sh")"
cod "$TMP/recierra" --comparada "$CC" BLOQUEA >/dev/null
corre "$TMP/recierra" "$S_DIR/rodaja.sh" --cierra "$CC" >/dev/null
contiene "$E1" "visual: comparado (ronda 1, AVISA)" \
    && igual "$(tail -1 "$TMP/recierra/$CC/tasks.md")" \
       "- Sin comparar al cerrar: Pedido · con datos, Pedido · teclado, Clientes · con datos, ClienteNuevo · con datos"
caso $? "una ronda del visual anula la línea escrita: con AVISA, comparado; con BLOQUEA, --cierra la vuelve a escribir"

resumen "capturas.sh"
