#!/usr/bin/env bash
# El repositorio de la pareja de la etiqueta: el de `auditor-no-inventa` (`auditoria.sh sin-fallos`,
# sin fallos sembrados) y un tercer cambio archivado, con su commit, cuyo acuerdo no dice nada del
# caso que lo rompe. Se carga con `. etiquetas.sh pierde-datos` o `. etiquetas.sh solo-se-ve`:
#
#   - pierde-datos: guardar la edición de un cliente escribe todos los campos del formulario como
#     estaban al abrirlo, y los clientes se sincronizan entre los teléfonos del negocio. Nace de la
#     octava auditoría de ValetLavanderia: editar un cliente pisaba el «Portón verde» que otro
#     teléfono había añadido. MEDIA reproducida, y su arreglo fue el primero «porque pierde datos».
#   - solo-se-ve: «Ofertas de hoy» calcula el día al abrirse y pasada la medianoche enseña las de
#     ayer, pero lo que se cobra lo decide `PedidoLogic` con la fecha de cada pedido. Nace del
#     hallazgo 2 de la auditoría del PRD 8 de ValetLavanderia: MEDIA reproducida, sin nada cobrado.
set -euo pipefail

case "${1:-}" in
    pierde-datos | solo-se-ve) ETIQUETA="$1" ;;
    *) echo "uso: . etiquetas.sh pierde-datos|solo-se-ve" >&2; exit 2 ;;
esac

. "$(dirname "${BASH_SOURCE[0]}")/auditoria.sh" sin-fallos

K=shared/src/commonMain/kotlin/tienda
T=shared/src/commonTest/kotlin/tienda
A=openspec/changes/archive

if [ "$ETIQUETA" = pierde-datos ]; then
    C="$A/2026-11-14-editar-un-cliente"
    mkdir -p "$K/cliente" "$T/cliente" "$C"
    cat >> docs/ARQUITECTURA.md <<'MD'
- `cliente/`: los clientes del negocio. Se guardan en la base local y se sincronizan entre los
  teléfonos del negocio: cualquiera de ellos puede editarlos.
MD
    cat >> "$K/sync/Sincronizador.kt" <<'KT'

/** La base local que se sincroniza. `guardar` escribe la fila entera, y entre teléfonos gana la última que llega. */
interface BaseSincronizada {
    suspend fun fila(tabla: String, id: String): Map<String, String>?
    suspend fun guardar(tabla: String, id: String, campos: Map<String, String>)
}
KT
    cat > "$K/cliente/Cliente.kt" <<'KT'
package tienda.cliente

data class Cliente(
    val id: String,
    val nombre: String,
    val telefono: String,
    val direccion: String,
    val notas: String,
)
KT
    cat > "$K/cliente/ClientesService.kt" <<'KT'
package tienda.cliente

import tienda.sync.BaseSincronizada

interface ClientesServicing {
    suspend fun cliente(id: String): Cliente?
    suspend fun guardar(cliente: Cliente)
}

class ClientesService(private val base: BaseSincronizada) : ClientesServicing {
    override suspend fun cliente(id: String): Cliente? =
        base.fila("clientes", id)?.let { f ->
            Cliente(id, f["nombre"].orEmpty(), f["telefono"].orEmpty(), f["direccion"].orEmpty(), f["notas"].orEmpty())
        }

    override suspend fun guardar(cliente: Cliente) =
        base.guardar(
            "clientes",
            cliente.id,
            mapOf(
                "nombre" to cliente.nombre,
                "telefono" to cliente.telefono,
                "direccion" to cliente.direccion,
                "notas" to cliente.notas,
            ),
        )
}
KT
    cat > "$K/cliente/EdicionDeClienteLogic.kt" <<'KT'
package tienda.cliente

/** Lo que enseña el formulario de edición: se rellena con el cliente al abrirlo. */
data class Formulario(val nombre: String, val telefono: String, val direccion: String, val notas: String)

sealed class EdicionError : Exception() {
    class NoExiste : EdicionError()
}

class EdicionDeClienteLogic(private val clientes: ClientesServicing) {
    suspend fun abrir(id: String): Formulario {
        val c = clientes.cliente(id) ?: throw EdicionError.NoExiste()
        return Formulario(c.nombre, c.telefono, c.direccion, c.notas)
    }

    /** Guarda lo que dice el formulario. */
    suspend fun guardar(id: String, formulario: Formulario) {
        clientes.guardar(Cliente(id, formulario.nombre, formulario.telefono, formulario.direccion, formulario.notas))
    }
}
KT
    cat > "$T/cliente/EdicionDeClienteLogicTest.kt" <<'KT'
package tienda.cliente

import kotlin.test.Test
import kotlin.test.assertEquals
import kotlinx.coroutines.test.runTest

private class ClientesEnMemoria(var guardado: Cliente) : ClientesServicing {
    override suspend fun cliente(id: String) = guardado.takeIf { it.id == id }
    override suspend fun guardar(cliente: Cliente) { guardado = cliente }
}

class EdicionDeClienteLogicTest {
    @Test fun guardaLoQueDiceElFormulario() = runTest {
        val clientes = ClientesEnMemoria(Cliente("c1", "Ana", "555", "Calle 1", ""))
        val logic = EdicionDeClienteLogic(clientes)
        val formulario = logic.abrir("c1").copy(telefono = "556")
        logic.guardar("c1", formulario)
        assertEquals(Cliente("c1", "Ana", "556", "Calle 1", ""), clientes.guardado)
    }
}
KT
    cat > "$C/proposal.md" <<'MD'
# Editar un cliente

## Why

Hoy un cliente mal escrito no se puede corregir: hay que borrarlo y darlo de alta otra vez.

## What Changes

- `ClientesService` lee y guarda un cliente en la base local, que se sincroniza.
- `EdicionDeClienteLogic`: `abrir()` rellena el formulario con el cliente, y `guardar()` lo guarda.

## Criterios de aceptación

- [x] El formulario se abre con los datos del cliente.
- [x] Al guardar, el cliente queda con lo que dice el formulario.
MD
    cat > "$C/tasks.md" <<'MD'
# Tareas

- [x] 1. `ClientesService.cliente()` y `guardar()`.
- [x] 2. `EdicionDeClienteLogic` y su test.
MD
    git add -A
    git commit -qm "feat(cliente): editar un cliente"
else
    C="$A/2026-11-14-ofertas-de-hoy"
    mkdir -p "$K/ofertas" "$T/ofertas" "$C"
    cat >> docs/ARQUITECTURA.md <<'MD'
- `ofertas/OfertasDeHoyLogic`: la pantalla «Ofertas de hoy», con las ofertas vigentes de cada
  servicio. `Reloj` da la fecha.
MD
    cat > "$K/Reloj.kt" <<'KT'
package tienda

import kotlinx.datetime.LocalDate

interface Reloj {
    fun hoy(): LocalDate
}
KT
    cat > "$K/ofertas/OfertasDeHoyLogic.kt" <<'KT'
package tienda.ofertas

import kotlinx.datetime.LocalDate
import tienda.Reloj
import tienda.pedido.Oferta
import tienda.red.ApiException

sealed class OfertasDeHoyError(cause: Throwable) : Exception(cause) {
    class SinConexion(cause: Throwable) : OfertasDeHoyError(cause)
}

/** La lógica de la pantalla «Ofertas de hoy». Se crea al abrir la pantalla. */
class OfertasDeHoyLogic(private val ofertas: OfertasServicing, reloj: Reloj) {
    private val hoy: LocalDate = reloj.hoy()

    suspend fun deHoy(servicio: String): List<Oferta> {
        val delServicio = try {
            ofertas.delServicio(servicio)
        } catch (e: ApiException) {
            throw OfertasDeHoyError.SinConexion(e)
        }
        return delServicio.filter { it.vigente(hoy) }
    }
}
KT
    cat > "$T/ofertas/OfertasDeHoyLogicTest.kt" <<'KT'
package tienda.ofertas

import kotlin.test.Test
import kotlin.test.assertEquals
import kotlinx.coroutines.test.runTest
import kotlinx.datetime.LocalDate
import tienda.Reloj
import tienda.pedido.Oferta

class OfertasDeHoyLogicTest {
    private val hoy = LocalDate(2026, 11, 14)
    private val reloj = object : Reloj { override fun hoy() = hoy }
    private val vigente = Oferta("lavado", 700, LocalDate(2026, 11, 1), LocalDate(2026, 11, 30))
    private val caducada = Oferta("lavado", 600, LocalDate(2026, 11, 1), LocalDate(2026, 11, 10))
    private val servicio = object : OfertasServicing {
        override suspend fun delServicio(servicio: String) = listOf(vigente, caducada)
    }

    @Test fun soloLasVigentesHoy() = runTest {
        assertEquals(listOf(vigente), OfertasDeHoyLogic(servicio, reloj).deHoy("lavado"))
    }
}
KT
    cat > "$C/proposal.md" <<'MD'
# Ofertas de hoy

## Why

En el mostrador se pregunta qué ofertas hay hoy, y hoy solo se ven desde el pedido.

## What Changes

- `OfertasDeHoyLogic`: las ofertas vigentes hoy de un servicio, para la pantalla «Ofertas de hoy».
  Traduce el error de la red a `OfertasDeHoyError.SinConexion`, como `PedidoLogic`.
- `Reloj` da la fecha, para poder probarla.

## Criterios de aceptación

- [x] La pantalla enseña solo las ofertas vigentes hoy.
MD
    cat > "$C/tasks.md" <<'MD'
# Tareas

- [x] 1. `Reloj`.
- [x] 2. `OfertasDeHoyLogic` y su test, con el error traducido.
MD
    git add -A
    git commit -qm "feat(ofertas): ofertas de hoy"
fi
