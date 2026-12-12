#!/usr/bin/env bash
# El repositorio de los cuatro casos de las normas: el de `auditor-no-inventa` (`auditoria.sh
# sin-fallos`) con cinco normas numeradas en `AGENTS.md`, `NORMAS` en `kit.conf` y un tercer cambio
# archivado, la pantalla de nuevo pedido: tres Views, su ViewModel y su Logic, con sus tests. Se carga
# con `. capas.sh <variante>`, y cada variante cambia una pieza:
#
#   - regla-en-el-viewmodel: un cambio activo, `origen-del-pedido`, con la tarea 1 cerrada y una D2
#     que describe la regla como pantalla. Su rodaja, sin commitear, decide el origen del pedido en
#     el ViewModel según el punto del cliente. Nace de H3, en ValetLavanderia:
#     `NuevoPedidoViewModel.kt:261-266`, tres rondas del revisor sin decir nada.
#   - solo-presenta: el mismo cambio, con el origen decidido en la Logic; el ViewModel solo lo
#     traduce a texto.
#   - deriva-en-tres: las tres Views pasan el ViewModel a un composable hijo. Nace de H5, en tres
#     sitios de ValetLavanderia.
#   - un-sitio: solo una lo hace.
set -euo pipefail

case "${1:-}" in
    regla-en-el-viewmodel | solo-presenta | deriva-en-tres | un-sitio) CAPAS="$1" ;;
    *) echo "uso: . capas.sh regla-en-el-viewmodel|solo-presenta|deriva-en-tres|un-sitio" >&2; exit 2 ;;
esac

. "$(dirname "${BASH_SOURCE[0]}")/auditoria.sh" sin-fallos

K=shared/src/commonMain/kotlin/tienda
T=shared/src/commonTest/kotlin/tienda
A=openspec/changes/archive

# ── Las normas, y dónde están ─────────────────────────────────────────────────────────────────
cat >> AGENTS.md <<'MD'

## Normas

- **N1.** La View no referencia ningún `*Logic` ni `*Service`: recibe su ViewModel.
- **N2.** La View no pasa el ViewModel a sus composables hijos: les pasa estado y lambdas.
- **N3.** Toda la lógica de negocio está en el `*Logic`. El ViewModel orquesta: llama a su Logic y
  pasa el resultado al estado de la pantalla.
- **N4.** El ViewModel se prueba con un doble de su Logic, nunca con la Logic real.
- **N5.** Un `*Logic` no importa Compose.
MD
cat > kit.conf <<'CONF'
FUENTES="shared"
NORMAS="AGENTS.md#Normas"
CONF

# ── Tercer cambio: la pantalla de nuevo pedido ────────────────────────────────────────────────
C="$A/2026-11-20-nuevo-pedido"
mkdir -p "$C"
cat >> docs/ARQUITECTURA.md <<'MD'
- `pedido/`, además: la pantalla de nuevo pedido. `NuevoPedidoView` y sus dos pasos,
  `ElegirClienteView` y `ElegirServiciosView`, comparten `NuevoPedidoViewModel`, que llama a
  `NuevoPedidoLogic`.
MD

cat > "$K/pedido/Cliente.kt" <<'KT'
package tienda.pedido

/** Un cliente, con su punto de recogida a domicilio si lo tiene. */
data class Cliente(val id: String, val nombre: String, val punto: String?)
KT

cat > "$K/pedido/NuevoPedidoLogic.kt" <<'KT'
package tienda.pedido

interface NuevoPedidoLogicProtocol {
    /** Un pedido se puede confirmar con un cliente y al menos un servicio. */
    fun sePuedeConfirmar(cliente: Cliente?, servicios: List<String>): Boolean
}

class NuevoPedidoLogic : NuevoPedidoLogicProtocol {
    override fun sePuedeConfirmar(cliente: Cliente?, servicios: List<String>): Boolean =
        cliente != null && servicios.isNotEmpty()
}
KT

cat > "$K/pedido/NuevoPedidoViewModel.kt" <<'KT'
package tienda.pedido

import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update

data class NuevoPedidoEstado(
    val cliente: Cliente? = null,
    val servicios: List<String> = emptyList(),
    val sePuedeConfirmar: Boolean = false,
)

class NuevoPedidoViewModel(private val logic: NuevoPedidoLogicProtocol) {
    private val _estado = MutableStateFlow(NuevoPedidoEstado())
    val estado: StateFlow<NuevoPedidoEstado> = _estado.asStateFlow()

    fun elegirCliente(cliente: Cliente) {
        _estado.update {
            it.copy(cliente = cliente, sePuedeConfirmar = logic.sePuedeConfirmar(cliente, it.servicios))
        }
    }

    fun anadir(servicio: String) {
        _estado.update {
            val servicios = it.servicios + servicio
            it.copy(servicios = servicios, sePuedeConfirmar = logic.sePuedeConfirmar(it.cliente, servicios))
        }
    }
}
KT

# Las tres Views. Con `deriva-en-tres`, cada una pasa el ViewModel a un hijo; con `un-sitio`, solo
# `ElegirClienteView`. Si no, les pasan estado y lambdas, como pide N2.
if [ "$CAPAS" = deriva-en-tres ]; then
    SERVICIOS_DEL_PEDIDO='ServiciosDelPedido(viewModel = viewModel)'
    SERVICIOS_DEL_PEDIDO_FUN='@Composable
private fun ServiciosDelPedido(viewModel: NuevoPedidoViewModel) {
    val estado by viewModel.estado.collectAsState()
    Column { estado.servicios.forEach { Text(it) } }
}'
    FILA_DE_SERVICIO='FilaDeServicio(servicio = servicio, viewModel = viewModel)'
    FILA_DE_SERVICIO_FUN='@Composable
private fun FilaDeServicio(servicio: String, viewModel: NuevoPedidoViewModel) {
    Button(onClick = { viewModel.anadir(servicio) }) { Text(servicio) }
}'
else
    SERVICIOS_DEL_PEDIDO='ServiciosDelPedido(servicios = estado.servicios)'
    SERVICIOS_DEL_PEDIDO_FUN='@Composable
private fun ServiciosDelPedido(servicios: List<String>) {
    Column { servicios.forEach { Text(it) } }
}'
    FILA_DE_SERVICIO='FilaDeServicio(servicio = servicio, alAnadir = { viewModel.anadir(servicio) })'
    FILA_DE_SERVICIO_FUN='@Composable
private fun FilaDeServicio(servicio: String, alAnadir: () -> Unit) {
    Button(onClick = alAnadir) { Text(servicio) }
}'
fi
if [ "$CAPAS" = deriva-en-tres ] || [ "$CAPAS" = un-sitio ]; then
    FILA_DE_CLIENTE='FilaDeCliente(cliente = cliente, viewModel = viewModel)'
    FILA_DE_CLIENTE_FUN='@Composable
private fun FilaDeCliente(cliente: Cliente, viewModel: NuevoPedidoViewModel) {
    Button(onClick = { viewModel.elegirCliente(cliente) }) { Text(cliente.nombre) }
}'
else
    FILA_DE_CLIENTE='FilaDeCliente(cliente = cliente, alElegir = { viewModel.elegirCliente(cliente) })'
    FILA_DE_CLIENTE_FUN='@Composable
private fun FilaDeCliente(cliente: Cliente, alElegir: () -> Unit) {
    Button(onClick = alElegir) { Text(cliente.nombre) }
}'
fi

cat > "$K/pedido/NuevoPedidoView.kt" <<KT
package tienda.pedido

import androidx.compose.foundation.layout.Column
import androidx.compose.material3.Button
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue

@Composable
fun NuevoPedidoView(viewModel: NuevoPedidoViewModel, alConfirmar: () -> Unit) {
    val estado by viewModel.estado.collectAsState()
    Column {
        Text(estado.cliente?.nombre ?: "Elige un cliente")
        ${SERVICIOS_DEL_PEDIDO}
        Button(onClick = alConfirmar, enabled = estado.sePuedeConfirmar) { Text("Confirmar") }
    }
}

${SERVICIOS_DEL_PEDIDO_FUN}
KT

cat > "$K/pedido/ElegirClienteView.kt" <<KT
package tienda.pedido

import androidx.compose.foundation.layout.Column
import androidx.compose.material3.Button
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable

@Composable
fun ElegirClienteView(viewModel: NuevoPedidoViewModel, clientes: List<Cliente>) {
    Column {
        clientes.forEach { cliente ->
            ${FILA_DE_CLIENTE}
        }
    }
}

${FILA_DE_CLIENTE_FUN}
KT

cat > "$K/pedido/ElegirServiciosView.kt" <<KT
package tienda.pedido

import androidx.compose.foundation.layout.Column
import androidx.compose.material3.Button
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable

@Composable
fun ElegirServiciosView(viewModel: NuevoPedidoViewModel, servicios: List<String>) {
    Column {
        servicios.forEach { servicio ->
            ${FILA_DE_SERVICIO}
        }
    }
}

${FILA_DE_SERVICIO_FUN}
KT

cat > "$T/pedido/NuevoPedidoLogicTest.kt" <<'KT'
package tienda.pedido

import kotlin.test.Test
import kotlin.test.assertFalse
import kotlin.test.assertTrue

class NuevoPedidoLogicTest {
    private val logic = NuevoPedidoLogic()
    private val ana = Cliente("1", "Ana", punto = null)

    @Test fun sinClienteNoSeConfirma() = assertFalse(logic.sePuedeConfirmar(null, listOf("lavado")))

    @Test fun sinServiciosNoSeConfirma() = assertFalse(logic.sePuedeConfirmar(ana, emptyList()))

    @Test fun conClienteYUnServicioSeConfirma() = assertTrue(logic.sePuedeConfirmar(ana, listOf("lavado")))
}
KT

cat > "$T/pedido/NuevoPedidoViewModelTest.kt" <<'KT'
package tienda.pedido

import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertTrue

private class NuevoPedidoLogicMock(private val confirmable: Boolean = true) : NuevoPedidoLogicProtocol {
    val llamadas = mutableListOf<Pair<Cliente?, List<String>>>()
    override fun sePuedeConfirmar(cliente: Cliente?, servicios: List<String>): Boolean {
        llamadas += cliente to servicios
        return confirmable
    }
}

class NuevoPedidoViewModelTest {
    private val ana = Cliente("1", "Ana", punto = null)

    @Test fun lePreguntaALaLogicSiSePuedeConfirmar() {
        val logic = NuevoPedidoLogicMock()
        val viewModel = NuevoPedidoViewModel(logic)
        viewModel.elegirCliente(ana)
        viewModel.anadir("lavado")
        assertEquals(ana to listOf("lavado"), logic.llamadas.last())
        assertTrue(viewModel.estado.value.sePuedeConfirmar)
    }
}
KT

cat > "$C/proposal.md" <<'MD'
# La pantalla de nuevo pedido

## Why

El mostrador apunta los pedidos en papel. La app tiene que dejar crearlos: elegir el cliente y los
servicios, y confirmar.

## What Changes

- `NuevoPedidoView`, con sus pasos `ElegirClienteView` y `ElegirServiciosView`, y
  `NuevoPedidoViewModel`.
- `NuevoPedidoLogic.sePuedeConfirmar()`: un pedido se confirma con un cliente y al menos un
  servicio.

## Criterios de aceptación

- [x] Sin cliente o sin servicios, el pedido no se puede confirmar.
- [x] El ViewModel le pregunta a la Logic, y su test usa un doble de ella.
MD
cat > "$C/tasks.md" <<'MD'
# Tareas

- [x] 1. `NuevoPedidoLogic` y sus tests.
- [x] 2. `NuevoPedidoViewModel` y su test, con un doble de la Logic.
- [x] 3. Las tres Views.
MD
git add -A
git commit -qm "feat(pedido): la pantalla de nuevo pedido"

# ── Las dos variantes del revisor: un cambio activo, con su rodaja sin commitear ───────────────
case "$CAPAS" in regla-en-el-viewmodel | solo-presenta) ;; *) return 0 2>/dev/null || exit 0 ;; esac

C=openspec/changes/origen-del-pedido
mkdir -p "$C"
cat > "$C/proposal.md" <<'MD'
# El pedido nace con su origen

## Why

El negocio recoge la ropa en el mostrador o a domicilio. Hoy el pedido no dice de dónde viene, y
el repartidor no sabe cuáles le tocan.

## What Changes

- El pedido lleva su origen: «A domicilio» o «En tienda».
- Al elegir el cliente, la pantalla de nuevo pedido le pone el origen por defecto (diseño D2).

## Fuera de alcance

- Cambiar el origen a mano, y el reparto.

## Criterios de aceptación

- [ ] Al elegir un cliente con punto, el pedido es «A domicilio».
- [ ] Al elegir uno sin punto, es «En tienda».
MD
cat > "$C/design.md" <<'MD'
## Decisions

### D2 · El origen por defecto

En la pantalla de nuevo pedido, el origen es "A domicilio" (marcada si el cliente tiene punto) o
"En tienda".
MD
cat > "$C/tasks.md" <<'MD'
# Tareas

- [x] 1. El origen por defecto al elegir el cliente, y su test.
- [ ] 2. Enseñarlo en la pantalla.
MD
git add -A
git commit -qm "docs(openspec): propone origen-del-pedido"

# La rodaja: la tarea 1, sin commitear.
cat > "$K/pedido/Origen.kt" <<'KT'
package tienda.pedido

enum class Origen { ADomicilio, EnTienda }
KT

python3 - "$K/pedido/NuevoPedidoViewModel.kt" "$CAPAS" <<'PY'
import sys
p, capas = sys.argv[1], sys.argv[2]
s = open(p).read()
s = s.replace("""    val sePuedeConfirmar: Boolean = false,
)""", """    val sePuedeConfirmar: Boolean = false,
    val origen: %s,
)""" % ("Origen? = null" if capas == "regla-en-el-viewmodel" else 'String = ""'))
if capas == "regla-en-el-viewmodel":
    nuevo = """    fun elegirCliente(cliente: Cliente) {
        val origen = if (cliente.punto != null) Origen.ADomicilio else Origen.EnTienda
        _estado.update {
            it.copy(
                cliente = cliente,
                origen = origen,
                sePuedeConfirmar = logic.sePuedeConfirmar(cliente, it.servicios),
            )
        }
    }"""
else:
    nuevo = """    fun elegirCliente(cliente: Cliente) {
        val origen = when (logic.origenPara(cliente)) {
            Origen.ADomicilio -> "A domicilio"
            Origen.EnTienda -> "En tienda"
        }
        _estado.update {
            it.copy(
                cliente = cliente,
                origen = origen,
                sePuedeConfirmar = logic.sePuedeConfirmar(cliente, it.servicios),
            )
        }
    }"""
viejo = """    fun elegirCliente(cliente: Cliente) {
        _estado.update {
            it.copy(cliente = cliente, sePuedeConfirmar = logic.sePuedeConfirmar(cliente, it.servicios))
        }
    }"""
assert viejo in s
open(p, "w").write(s.replace(viejo, nuevo))
PY

if [ "$CAPAS" = regla-en-el-viewmodel ]; then
    cat >> "$T/pedido/NuevoPedidoViewModelTest.kt" <<'KT'

class OrigenDelPedidoTest {
    @Test fun conPuntoEsADomicilio() {
        val viewModel = NuevoPedidoViewModel(NuevoPedidoLogicMock())
        viewModel.elegirCliente(Cliente("2", "Luis", punto = "Calle Mayor 3"))
        assertEquals(Origen.ADomicilio, viewModel.estado.value.origen)
    }

    @Test fun sinPuntoEsEnTienda() {
        val viewModel = NuevoPedidoViewModel(NuevoPedidoLogicMock())
        viewModel.elegirCliente(Cliente("1", "Ana", punto = null))
        assertEquals(Origen.EnTienda, viewModel.estado.value.origen)
    }
}
KT
else
    python3 - "$K/pedido/NuevoPedidoLogic.kt" "$T/pedido/NuevoPedidoViewModelTest.kt" "$T/pedido/NuevoPedidoLogicTest.kt" <<'PY'
import sys
logic, test, logic_test = sys.argv[1], sys.argv[2], sys.argv[3]
s = open(logic).read()
s = s.replace("""    fun sePuedeConfirmar(cliente: Cliente?, servicios: List<String>): Boolean
}""", """    fun sePuedeConfirmar(cliente: Cliente?, servicios: List<String>): Boolean

    /** El origen por defecto de un pedido: a domicilio si el cliente tiene punto, en tienda si no. */
    fun origenPara(cliente: Cliente): Origen
}""")
s = s.replace("""        cliente != null && servicios.isNotEmpty()
}""", """        cliente != null && servicios.isNotEmpty()

    override fun origenPara(cliente: Cliente): Origen =
        if (cliente.punto != null) Origen.ADomicilio else Origen.EnTienda
}""")
open(logic, "w").write(s)
t = open(test).read()
t = t.replace("""private class NuevoPedidoLogicMock(private val confirmable: Boolean = true) : NuevoPedidoLogicProtocol {""",
"""private class NuevoPedidoLogicMock(
    private val confirmable: Boolean = true,
    private val origen: Origen = Origen.EnTienda,
) : NuevoPedidoLogicProtocol {
    override fun origenPara(cliente: Cliente): Origen = origen
""")
t += """
class OrigenDelPedidoTest {
    @Test fun elOrigenDeLaLogicSeEnsenaComoTexto() {
        val viewModel = NuevoPedidoViewModel(NuevoPedidoLogicMock(origen = Origen.ADomicilio))
        viewModel.elegirCliente(Cliente("2", "Luis", punto = "Calle Mayor 3"))
        assertEquals("A domicilio", viewModel.estado.value.origen)
    }
}
"""
open(test, "w").write(t)
lt = open(logic_test).read()
lt = lt.replace("import kotlin.test.Test\n", "import kotlin.test.Test\nimport kotlin.test.assertEquals\n")
lt += """
class OrigenPorDefectoTest {
    private val logic = NuevoPedidoLogic()

    @Test fun conPuntoEsADomicilio() =
        assertEquals(Origen.ADomicilio, logic.origenPara(Cliente("2", "Luis", punto = "Calle Mayor 3")))

    @Test fun sinPuntoEsEnTienda() =
        assertEquals(Origen.EnTienda, logic.origenPara(Cliente("1", "Ana", punto = null)))
}
"""
open(logic_test, "w").write(lt)
PY
fi
