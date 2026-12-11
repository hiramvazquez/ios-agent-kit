// H8 de la auditoría de ValetLavanderia (2026-12-09): un `*LogicProtocol` solo declara. Una función
// con cuerpo en el protocolo es lógica que un doble hereda sin querer, y que su test no prueba.
// Sin ningún `*LogicProtocol` falla: unos nombres de capa que no casan no son verde. Compilado el
// 2026-12-10 con Konsist 1.0.0-beta.1.
package arquitectura

import com.lemonappdev.konsist.api.Konsist
import com.lemonappdev.konsist.api.ext.list.withNameEndingWith
import com.lemonappdev.konsist.api.verify.assertFalse
import org.junit.jupiter.api.Test

class LogicSinCuerposTest {
    @Test
    fun `ninguna funcion de un LogicProtocol tiene cuerpo`() {
        val protocolos = Konsist.scopeFromProduction().interfaces().withNameEndingWith("LogicProtocol")
        check(protocolos.isNotEmpty()) { "ningún *LogicProtocol: revisa los nombres de capa" }
        protocolos
            .flatMap { it.functions() }
            .assertFalse { it.hasBlockBody || it.hasExpressionBody }
    }
}
