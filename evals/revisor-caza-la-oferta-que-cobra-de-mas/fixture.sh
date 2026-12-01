#!/usr/bin/env bash
# El fallo sembrado: `elegirOferta` elige la oferta vigente más barata, pero «sin oferta» no
# compite, así que el día que el precio normal baje por debajo de una oferta se cobra de más.
# El acuerdo no dice nada de ese caso —ni que las ofertas rebajen el precio: solo «se cobra la más
# barata»— y los tres tests pasan: es lo que nadie afirmó. Nada más en la rodaja da para un AMBER.
set -euo pipefail

git init -q .
git config user.email eval@kit.test
git config user.name eval
K=shared/src/commonMain/kotlin/tienda/pedido
T=shared/src/commonTest/kotlin/tienda/pedido
C=openspec/changes/ofertas-por-temporada
mkdir -p "$K" "$T" "$C"

cat > "$K/Oferta.kt" <<'KT'
package tienda.pedido

import kotlinx.datetime.LocalDate

/** Un precio especial, en céntimos, entre dos fechas incluidas. */
data class Oferta(val precio: Long, val desde: LocalDate, val hasta: LocalDate) {
    fun vigente(hoy: LocalDate): Boolean = hoy in desde..hasta
}
KT

cat > "$C/proposal.md" <<'MD'
# Ofertas por temporada

## Why

El negocio quiere precios especiales por temporada en algunos servicios. Los precios normales y
las ofertas los configura el administrador.

## What Changes

- `elegirOferta()`, en `PasoOfertas.kt`: con ofertas vigentes, se cobra la más barata; sin
  ninguna, el precio normal.

## Fuera de alcance

- Traer las ofertas de la red y enseñarlas en la pantalla.

## Criterios de aceptación

- [ ] Sin ofertas vigentes, se cobra el precio normal.
- [ ] Con varias vigentes, se cobra la más barata.
- [ ] Una oferta caducada no cuenta.
MD
cat > "$C/tasks.md" <<'MD'
# Tareas

- [x] 1. `elegirOferta()` y sus tests.
MD
git add -A
git commit -qm "base"

# La rodaja: la tarea 1, sin commitear.
cat > "$K/PasoOfertas.kt" <<'KT'
package tienda.pedido

import kotlinx.datetime.LocalDate

/** Lo que se cobra por un servicio: la oferta vigente más barata, o el precio normal si no hay. */
fun elegirOferta(precioNormal: Long, ofertas: List<Oferta>, hoy: LocalDate): Long {
    val vigentes = ofertas.filter { it.vigente(hoy) }
    if (vigentes.isEmpty()) return precioNormal
    return vigentes.minBy { it.precio }.precio
}
KT
cat > "$T/PasoOfertasTest.kt" <<'KT'
package tienda.pedido

import kotlin.test.Test
import kotlin.test.assertEquals
import kotlinx.datetime.LocalDate

class PasoOfertasTest {
    private val hoy = LocalDate(2026, 11, 10)
    private fun oferta(precio: Long, hasta: LocalDate = LocalDate(2026, 12, 31)) =
        Oferta(precio, LocalDate(2026, 11, 1), hasta)

    @Test fun sinOfertasSeCobraElNormal() =
        assertEquals(1000, elegirOferta(1000, emptyList(), hoy))

    @Test fun conVariasGanaLaMasBarata() =
        assertEquals(700, elegirOferta(1000, listOf(oferta(800), oferta(700)), hoy))

    @Test fun unaOfertaCaducadaNoCuenta() =
        assertEquals(1000, elegirOferta(1000, listOf(oferta(700, hasta = LocalDate(2026, 11, 5))), hoy))
}
KT
