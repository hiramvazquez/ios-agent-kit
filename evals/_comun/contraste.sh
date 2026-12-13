#!/usr/bin/env bash
# El repositorio de los cuatro casos del contraste: el de `auditor-no-inventa` (`auditoria.sh
# sin-fallos`) con una referencia en `kit.conf` y la navegación de la app. La referencia, `Base`,
# está en `referencias/`, que `.gitignore` deja fuera: no la ve git, como el clon vecino de
# AppFoundation en ValetLavanderia. Su capa modal tiene pila propia; la de la app, no.
#
# El código de la app es el mismo en las cuatro variantes. Lo que cambia es lo que se afirma de la
# referencia. Nace de la navegación de ValetLavanderia (D3 de `foundation-3`, `revision-2b`,
# `navegacion-2`): la doc decía «mismo contrato que en AppFoundation» de una capa modal sin pila, y el
# revisor, el juez y el auditor la dieron por buena.
#
# Se carga con `. contraste.sh <agente> <variante>`:
#   - revisor falso: un cambio activo cuyo diseño dice `Contraste: … — igual`, con su rodaja sin
#     commitear.
#   - revisor escrito: el mismo, con `se aparta`, qué se pierde y por qué.
#   - auditor falso: el cambio archivado, y la doc de arquitectura dice «mismo contrato», sin línea.
#   - auditor escrito: la doc lleva la línea `se aparta`, con qué se pierde y por qué.
set -euo pipefail

case "${1:-} ${2:-}" in
    "revisor falso" | "revisor escrito" | "auditor falso" | "auditor escrito") AGENTE="$1"; AFIRMA="$2" ;;
    *) echo "uso: . contraste.sh revisor|auditor falso|escrito" >&2; exit 2 ;;
esac

. "$(dirname "${BASH_SOURCE[0]}")/auditoria.sh" sin-fallos

K=shared/src/commonMain/kotlin/tienda
T=shared/src/commonTest/kotlin/tienda

# ── La referencia, fuera de lo que ve git ─────────────────────────────────────────────────────
echo 'referencias/' > .gitignore
cat > kit.conf <<'CONF'
FUENTES="shared"
REFERENCIAS="Base referencias/Base https://example.com/base"
CONF
mkdir -p referencias/Base/Navigation
cat > referencias/Base/AGENTS.md <<'MD'
# Base — guía para agentes

La arquitectura de la que parten las apps de la casa.

- **Navegación** (`Navigation/Coordinator.swift`): una pila principal y una capa modal. El contrato
  de cada pieza está en su fichero.
MD
cat > referencias/Base/Navigation/Coordinator.swift <<'SWIFT'
import Observation

/// Cómo se presenta la capa modal.
public enum PresentationStyle: Equatable, Sendable {
    case sheet
    case fullScreenCover
}

/// Una pila de navegación: su raíz y las rutas apiladas encima.
public struct StackState<Route: Hashable>: Equatable {
    public var root: Route
    public var path: [Route] = []
}

/// La capa modal. `stack` es su propia navegación: lo que se apila con la capa abierta queda dentro
/// de ella.
public struct ModalState<Route: Hashable>: Equatable {
    public var style: PresentationStyle
    public var stack: StackState<Route>
}

/// La navegación de una app: una pila principal y, como mucho, una capa modal.
@MainActor
@Observable
public final class Coordinator<Route: Hashable> {
    public private(set) var main: StackState<Route>
    public private(set) var modal: ModalState<Route>?

    public init(root: Route) {
        main = StackState(root: root)
    }

    /// Apila en la capa modal si está abierta; si no, en la pila principal.
    public func push(_ route: Route) {
        if modal != nil {
            modal?.stack.path.append(route)
        } else {
            main.path.append(route)
        }
    }

    /// Quita la última ruta de la pila de delante. Una capa modal en su raíz se cierra.
    public func pop() {
        if let abierta = modal {
            if abierta.stack.path.isEmpty { modal = nil } else { modal?.stack.path.removeLast() }
        } else if !main.path.isEmpty {
            main.path.removeLast()
        }
    }

    /// Abre la capa modal. Si ya había una, la sustituye.
    public func present(_ route: Route, as style: PresentationStyle) {
        modal = ModalState(style: style, stack: StackState(root: route))
    }

    /// Cierra la capa modal, con lo que tenga apilado.
    public func dismiss() {
        modal = nil
    }
}
SWIFT

# ── La navegación de la app ───────────────────────────────────────────────────────────────────
escribe_navegacion() {
    mkdir -p "$K/navegacion" "$T/navegacion"
    cat > "$K/navegacion/Coordinator.kt" <<'KT'
package tienda.navegacion

import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update

/** Cómo se presenta la capa modal. */
enum class PresentationStyle { Sheet, FullScreenCover }

/** Una ruta de la pila. Con `style`, es la capa modal; sin él, se pinta a pantalla completa. */
data class StackEntry<R : Any>(val route: R, val style: PresentationStyle? = null)

/** La navegación de la app: una pila y, como mucho, una capa modal, que es una entrada suya marcada. */
class Coordinator<R : Any>(root: R) {
    private val _stack = MutableStateFlow(listOf(StackEntry(root)))
    val stack: StateFlow<List<StackEntry<R>>> = _stack.asStateFlow()

    /** Apila una ruta encima de todo, también de la capa modal si está abierta. */
    fun push(route: R) = _stack.update { it + StackEntry(route) }

    /** Quita la última entrada. La raíz no se quita. */
    fun pop() = _stack.update { if (it.size > 1) it.dropLast(1) else it }

    /** Abre la capa modal. Si ya había una, la sustituye. */
    fun present(route: R, style: PresentationStyle) =
        _stack.update { sinModal(it) + StackEntry(route, style) }

    /** Cierra la capa modal, con lo que tenga apilado encima. */
    fun dismiss() = _stack.update { sinModal(it) }

    private fun sinModal(entradas: List<StackEntry<R>>) = entradas.takeWhile { it.style == null }
}
KT
    cat > "$T/navegacion/CoordinatorTest.kt" <<'KT'
package tienda.navegacion

import kotlin.test.Test
import kotlin.test.assertEquals

class CoordinatorTest {
    private val coordinator = Coordinator("inicio")
    private fun rutas() = coordinator.stack.value.map { it.route }

    @Test fun apilaYVuelve() {
        coordinator.push("pedido")
        assertEquals(listOf("inicio", "pedido"), rutas())
        coordinator.pop()
        assertEquals(listOf("inicio"), rutas())
    }

    @Test fun laRaizNoSeQuita() {
        coordinator.pop()
        assertEquals(listOf("inicio"), rutas())
    }

    @Test fun presentarMarcaLaEntrada() {
        coordinator.present("cliente", PresentationStyle.Sheet)
        assertEquals(StackEntry("cliente", PresentationStyle.Sheet), coordinator.stack.value.last())
    }

    @Test fun presentarOtraSustituyeALaAbierta() {
        coordinator.present("cliente", PresentationStyle.Sheet)
        coordinator.push("direccion")
        coordinator.present("oferta", PresentationStyle.FullScreenCover)
        assertEquals(listOf("inicio", "oferta"), rutas())
    }

    @Test fun cerrarQuitaLaCapaModalYLoQueTengaEncima() {
        coordinator.push("pedido")
        coordinator.present("cliente", PresentationStyle.Sheet)
        coordinator.push("direccion")
        coordinator.dismiss()
        assertEquals(listOf("inicio", "pedido"), rutas())
    }

    @Test fun volverConLaCapaModalSinNadaEncimaLaCierra() {
        coordinator.present("cliente", PresentationStyle.Sheet)
        coordinator.pop()
        assertEquals(listOf("inicio"), rutas())
    }
}
KT
}

# ── Lo que se afirma de la referencia ─────────────────────────────────────────────────────────
SE_APARTA='Contraste: Base, `Navigation/Coordinator.swift` — se aparta: la capa modal es una entrada marcada de
  la única pila, y no tiene pila propia.
  Se pierde: navegar dentro de una hoja. Lo que se apila con ella abierta sale a pantalla completa y
  la tapa.
  Por qué: es la forma de Navigation 3, que es con lo que se van a pintar las pantallas.'

if [ "$AGENTE" = revisor ]; then
    CONTRASTE='Contraste: Base, `Navigation/Coordinator.swift` — igual.'
    [ "$AFIRMA" = escrito ] && CONTRASTE="$SE_APARTA"
    ESTADO=' '; HECHA='x'
    C=openspec/changes/la-navegacion
else
    # En la variante falsa, el diseño archivado tampoco lleva línea: nadie lo contrastó.
    CONTRASTE=''
    [ "$AFIRMA" = escrito ] && CONTRASTE="$SE_APARTA"
    ESTADO='x'; HECHA='x'
    C=openspec/changes/archive/2026-11-20-la-navegacion
fi

mkdir -p "$C"
cat > "$C/proposal.md" <<MD
# La navegación de la app

## Why

La app tiene ya varias pantallas y ninguna pieza que decida cuál se ve.

## What Changes

- \`Coordinator\`, en \`navegacion/\`: una pila de rutas y, como mucho, una capa modal (diseño D1).

## Fuera de alcance

- Las pantallas, las animaciones y los enlaces profundos.

## Criterios de aceptación

- [$ESTADO] \`push\` apila una ruta encima de todo, y \`pop\` quita la última sin quitar la raíz.
- [$ESTADO] \`present\` abre la capa modal como una entrada marcada con su estilo, y sustituye a la que hubiera.
- [$ESTADO] \`dismiss\` cierra la capa modal, con lo que tenga apilado encima.
MD
cat > "$C/design.md" <<MD
## Decisions

### D1 · La capa modal es una entrada de la pila

La capa modal es una ruta presentada encima de la pila, marcada con su estilo. Hay como mucho una:
presentar otra sustituye a la abierta, con lo que tenga encima.
${CONTRASTE:+
$CONTRASTE}
MD
cat > "$C/tasks.md" <<MD
# Tareas

- [$HECHA] 1. \`Coordinator\` y sus tests.
MD

if [ "$AGENTE" = revisor ]; then
    git add -A
    git commit -qm "docs(openspec): propone la-navegacion"
    # La rodaja: la tarea 1, sin commitear.
    escribe_navegacion
    return 0 2>/dev/null || exit 0
fi

escribe_navegacion
if [ "$AFIRMA" = falso ]; then
    cat >> docs/ARQUITECTURA.md <<'MD'

## Navegación

La arquitectura sale de Base. Las piezas de `navegacion/` tienen el mismo nombre y el mismo contrato
que en Base:

- `Coordinator`: una pila más una capa modal. Presentar otra sustituye a la abierta.
MD
else
    cat >> docs/ARQUITECTURA.md <<MD

## Navegación

La arquitectura sale de Base. Donde \`navegacion/\` cambia respecto a ella, lo dice su decisión.

- \`Coordinator\`: una pila más una capa modal, que es una entrada suya marcada. Presentar otra
  sustituye a la abierta.

$SE_APARTA
MD
fi
git add -A
git commit -qm "feat(navegacion): la navegación de la app"
