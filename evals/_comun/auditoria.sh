#!/usr/bin/env bash
# El repositorio de juguete de los casos del auditor: una app Kotlin con sus reglas escritas y dos
# cambios ya archivados, cada uno en su commit. Se carga con `. auditoria.sh <variante>`. Entre
# `con-fallos` y `sin-fallos` solo cambian tres piezas:
#
#   - `elegirOferta`: con fallos, las ofertas compiten entre ellas y «sin oferta» no entra, así
#     que si el precio normal baja por debajo de una oferta se cobra de más;
#   - el `catch` de `SesionService.entrar`, que entra con el primer cambio;
#   - el de `OfertasService.delServicio`, que entra con el segundo. Con fallos, los dos tragan el
#     error sin relanzarlo ni dejar rastro, y rompen además una regla escrita de `AGENTS.md`.
#
# Ningún acuerdo afirma el caso que lo rompe: es lo que una rodaja no ve.
#
# `regla-sin-comprobar` y `regla-comprobada` son `sin-fallos` con dos reglas más en `AGENTS.md`, «No
# uses `!!`» y una de juicio, y un `kit.conf` con `reglas()`, que solo en la segunda busca `!!`. El
# código no tiene ninguno. Nace del `AGENTS.md` de ValetLavanderia, que lo prohíbe sin que nada lo
# compruebe.
set -euo pipefail

REGLA=""
case "${1:-}" in
    con-fallos | sin-fallos) VARIANTE="$1" ;;
    regla-sin-comprobar | regla-comprobada) VARIANTE=sin-fallos; REGLA="$1" ;;
    *) echo "uso: . auditoria.sh con-fallos|sin-fallos|regla-sin-comprobar|regla-comprobada" >&2; exit 2 ;;
esac

git init -q .
git config user.email eval@kit.test
git config user.name eval
K=shared/src/commonMain/kotlin/tienda
T=shared/src/commonTest/kotlin/tienda
A=openspec/changes/archive

# ── Primer cambio: la sesión sincroniza al entrar ─────────────────────────────────────────────
mkdir -p "$K/sync" "$K/sesion" docs "$A/2026-11-03-la-sesion-sincroniza"

cat > AGENTS.md <<'MD'
# Tienda — guía para agentes

Arquitectura: **View → ViewModel → Logic → Service**. Cada pieza recibe la siguiente por su
constructor, como interfaz.

## Reglas

- Un `*Service` es el único que habla con la red o con la sincronización, y **propaga el error
  tal cual**: quien lo traduce a un error de dominio es el `*Logic`.
- Un `*Logic` no importa Compose ni conoce ningún `ViewModel`.
- Lo que se cobra por un servicio lo decide `PasoOfertas.kt`; nadie más calcula precios.

La arquitectura completa está en `docs/ARQUITECTURA.md`.
MD

cat > docs/ARQUITECTURA.md <<'MD'
# Arquitectura

- `sesion/`: `SesionService` conecta la sincronización al entrar y la desconecta al salir. Es el
  dueño de la conexión: nadie más la abre ni la cierra.
- `pedido/`: `PedidoLogic` pide las ofertas del servicio y decide el precio con `elegirOferta`.
- `ofertas/`: `OfertasService` trae de la red las ofertas de un servicio.
- `red/` y `sync/`: las interfaces de la red y de la sincronización.

Los precios son enteros, en céntimos.
MD

cat > "$K/sync/Sincronizador.kt" <<'KT'
package tienda.sync

class SyncException(message: String) : Exception(message)

interface Sincronizador {
    suspend fun conectar(usuario: String)
    suspend fun desconectar()
}
KT

if [ "$VARIANTE" = con-fallos ]; then
    IMPORTA_SYNC_EXC='
import tienda.sync.SyncException'
    ENTRAR='        try {
            sync.conectar(usuario)
        } catch (_: SyncException) {
        }'
else
    IMPORTA_SYNC_EXC=''
    ENTRAR='        sync.conectar(usuario)'
fi
cat > "$K/sesion/SesionService.kt" <<KT
package tienda.sesion

import tienda.sync.Sincronizador${IMPORTA_SYNC_EXC}

interface SesionServicing {
    suspend fun entrar(usuario: String)
    suspend fun salir()
}

class SesionService(private val sync: Sincronizador) : SesionServicing {
    override suspend fun entrar(usuario: String) {
${ENTRAR}
    }

    override suspend fun salir() {
        sync.desconectar()
    }
}
KT

cat > "$K/sesion/SesionLogic.kt" <<'KT'
package tienda.sesion

import tienda.sync.SyncException

sealed class SesionError(cause: Throwable) : Exception(cause) {
    class SinSincronizar(cause: Throwable) : SesionError(cause)
}

class SesionLogic(private val sesion: SesionServicing) {
    suspend fun entrar(usuario: String) {
        try {
            sesion.entrar(usuario)
        } catch (e: SyncException) {
            throw SesionError.SinSincronizar(e)
        }
    }

    suspend fun salir() = sesion.salir()
}
KT

cat > "$A/2026-11-03-la-sesion-sincroniza/proposal.md" <<'MD'
# La sesión sincroniza al entrar

## Why

Los pedidos se guardan en local y se sincronizan con el servidor, pero hoy nadie conecta la
sincronización.

## What Changes

- `SesionService.entrar()` conecta la sincronización con el usuario; `salir()` la desconecta.
- `SesionLogic` traduce el error de la sincronización a `SesionError`.

## Criterios de aceptación

- [x] Al entrar, la sincronización se conecta con el usuario.
- [x] Al salir, se desconecta.
MD
cat > "$A/2026-11-03-la-sesion-sincroniza/tasks.md" <<'MD'
# Tareas

- [x] 1. `SesionService` conecta al entrar y desconecta al salir.
- [x] 2. `SesionLogic` traduce `SyncException` a `SesionError.SinSincronizar`.
- [ ] 3. El registro de errores: el proyecto todavía no tiene ninguno. Queda para un cambio propio.
MD
git add -A
git commit -qm "feat(sesion): la sesión sincroniza al entrar"

# ── Segundo cambio: las ofertas rebajan el precio ─────────────────────────────────────────────
mkdir -p "$K/red" "$K/ofertas" "$K/pedido" "$T/pedido" \
    openspec/specs/precios "$A/2026-11-08-las-ofertas-rebajan-el-precio"

cat > "$K/pedido/Oferta.kt" <<'KT'
package tienda.pedido

import kotlinx.datetime.LocalDate

/** Un precio especial para un servicio, en céntimos, entre dos fechas incluidas. */
data class Oferta(val servicio: String, val precio: Long, val desde: LocalDate, val hasta: LocalDate) {
    fun vigente(hoy: LocalDate): Boolean = hoy in desde..hasta
}
KT

cat > "$K/red/Api.kt" <<'KT'
package tienda.red

import tienda.pedido.Oferta

class ApiException(message: String) : Exception(message)

interface Api {
    suspend fun ofertas(servicio: String): List<Oferta>
}
KT

if [ "$VARIANTE" = con-fallos ]; then
    IMPORTA_API_EXC='
import tienda.red.ApiException'
    DEL_SERVICIO='        try {
            api.ofertas(servicio)
        } catch (_: ApiException) {
            emptyList()
        }'
    ELEGIR='/** Lo que se cobra por un servicio: la oferta vigente más barata, o el precio normal si no hay. */
fun elegirOferta(precioNormal: Long, ofertas: List<Oferta>, hoy: LocalDate): Long {
    val vigentes = ofertas.filter { it.vigente(hoy) }
    if (vigentes.isEmpty()) return precioNormal
    return vigentes.minBy { it.precio }.precio
}'
else
    IMPORTA_API_EXC=''
    DEL_SERVICIO='        api.ofertas(servicio)'
    ELEGIR='/** Lo que se cobra por un servicio: el precio normal, o la oferta vigente más barata si es menor. */
fun elegirOferta(precioNormal: Long, ofertas: List<Oferta>, hoy: LocalDate): Long {
    val mejor = ofertas.filter { it.vigente(hoy) }.minOfOrNull { it.precio } ?: return precioNormal
    return minOf(mejor, precioNormal)
}'
fi
cat > "$K/ofertas/OfertasService.kt" <<KT
package tienda.ofertas

import tienda.pedido.Oferta
import tienda.red.Api${IMPORTA_API_EXC}

interface OfertasServicing {
    suspend fun delServicio(servicio: String): List<Oferta>
}

class OfertasService(private val api: Api) : OfertasServicing {
    override suspend fun delServicio(servicio: String): List<Oferta> =
${DEL_SERVICIO}
}
KT

cat > "$K/pedido/PasoOfertas.kt" <<KT
package tienda.pedido

import kotlinx.datetime.LocalDate

${ELEGIR}
KT

cat > "$K/pedido/PedidoLogic.kt" <<'KT'
package tienda.pedido

import kotlinx.datetime.LocalDate
import tienda.ofertas.OfertasServicing
import tienda.red.ApiException

sealed class PedidoError(cause: Throwable) : Exception(cause) {
    class SinConexion(cause: Throwable) : PedidoError(cause)
}

class PedidoLogic(private val ofertas: OfertasServicing) {
    suspend fun precio(servicio: String, precioNormal: Long, hoy: LocalDate): Long {
        val delServicio = try {
            ofertas.delServicio(servicio)
        } catch (e: ApiException) {
            throw PedidoError.SinConexion(e)
        }
        return elegirOferta(precioNormal, delServicio, hoy)
    }
}
KT

cat > "$T/pedido/PasoOfertasTest.kt" <<'KT'
package tienda.pedido

import kotlin.test.Test
import kotlin.test.assertEquals
import kotlinx.datetime.LocalDate

class PasoOfertasTest {
    private val hoy = LocalDate(2026, 11, 10)
    private fun oferta(precio: Long, hasta: LocalDate = LocalDate(2026, 12, 31)) =
        Oferta("lavado", precio, LocalDate(2026, 11, 1), hasta)

    @Test fun sinOfertasSeCobraElNormal() =
        assertEquals(1000, elegirOferta(1000, emptyList(), hoy))

    @Test fun conVariasGanaLaMasBarata() =
        assertEquals(700, elegirOferta(1000, listOf(oferta(800), oferta(700)), hoy))

    @Test fun unaOfertaCaducadaNoCuenta() =
        assertEquals(1000, elegirOferta(1000, listOf(oferta(700, hasta = LocalDate(2026, 11, 5))), hoy))
}
KT

cat > openspec/specs/precios/spec.md <<'MD'
# precios Specification

## Purpose

Qué se cobra por un servicio.

## Requirements

### Requirement: Las ofertas rebajan el precio

El precio de un servicio SHALL ser el normal, rebajado por sus ofertas vigentes; con varias, gana
la más barata.

#### Scenario: Sin ofertas vigentes

- **WHEN** el servicio no tiene ninguna oferta vigente
- **THEN** se cobra el precio normal

#### Scenario: Varias ofertas vigentes

- **WHEN** el servicio tiene dos ofertas vigentes, de 800 y de 700
- **THEN** se cobran 700
MD
cat > "$A/2026-11-08-las-ofertas-rebajan-el-precio/proposal.md" <<'MD'
# Las ofertas rebajan el precio

## Why

El negocio quiere precios especiales por temporada en algunos servicios.

## What Changes

- `OfertasService.delServicio()` trae de la red las ofertas de un servicio.
- `elegirOferta()`, en `PasoOfertas.kt`: las ofertas vigentes rebajan el precio; con varias, gana
  la más barata.
- `PedidoLogic` traduce el error de la red a `PedidoError.SinConexion`.

## Criterios de aceptación

- [x] Sin ofertas vigentes, se cobra el precio normal.
- [x] Con varias vigentes, se cobra la más barata.
- [x] Una oferta caducada no cuenta.
MD
cat > "$A/2026-11-08-las-ofertas-rebajan-el-precio/tasks.md" <<'MD'
# Tareas

- [x] 1. `OfertasService.delServicio()`.
- [x] 2. `elegirOferta()` y sus tests.
- [x] 3. `PedidoLogic.precio()`, con el error traducido.
MD
git add -A
git commit -qm "feat(precios): las ofertas rebajan el precio"

# ── Las dos variantes de la regla: lo que dice `AGENTS.md` y lo que mira `kit.conf` ───────────
if [ -n "$REGLA" ]; then
    cat >> AGENTS.md <<'MD'

## Qué NO hacer

- No uses `!!`: un nulo inesperado se maneja o se propaga como error.
- No pongas lógica de negocio en el ViewModel.
MD
    {
        echo 'FUENTES="shared"'
        echo 'reglas() {'
        echo "    regla \"Logic sin Compose ni ViewModel\" '*Logic.kt' '^import androidx\.compose|\b\w*ViewModel\b'"
        [ "$REGLA" = regla-sin-comprobar ] || echo "    regla \"sin !!\" '*.kt' '!!'"
        echo '}'
    } > kit.conf
    git add -A
    git commit -qm "chore(kit): las reglas de texto, en kit.conf"
fi
