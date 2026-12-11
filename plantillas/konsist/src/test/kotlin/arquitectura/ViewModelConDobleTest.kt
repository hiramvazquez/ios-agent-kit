// H2 de la auditoría de ValetLavanderia (2026-12-09): un ViewModel con Logic se prueba con un doble de
// su Logic, no con la real. Sin `<Base>LogicProtocol` —una base abstracta, una cáscara— no tiene Logic
// y no se mira. Sin ningún ViewModel con Logic falla: unos nombres de capa que no casan no son verde.
// Compilado el 2026-12-10 con Konsist 1.0.0-beta.1.
package arquitectura

import com.lemonappdev.konsist.api.Konsist
import com.lemonappdev.konsist.api.ext.list.withNameEndingWith
import com.lemonappdev.konsist.api.verify.assertTrue
import org.junit.jupiter.api.Test

class ViewModelConDobleTest {
    @Test
    fun `cada ViewModel con Logic tiene en los tests un doble de su LogicProtocol`() {
        val protocolos = Konsist.scopeFromProduction().interfaces()
            .withNameEndingWith("LogicProtocol").map { it.name }.toSet()
        val tests = Konsist.scopeFromTest()
        // Un `object : XLogicProtocol { … }` anónimo también es un doble, y Konsist no lo da como clase.
        // Se busca sin los comentarios: uno que lo nombre no es un doble.
        val anonimos = tests.files.flatMap { fichero ->
            OBJETO_ANONIMO.findAll(fichero.text.replace(COMENTARIO, "")).map { it.groupValues[1] }.toList()
        }
        val implementados = (tests.classes().flatMap { it.parents() } + tests.objects().flatMap { it.parents() })
            .map { it.name }.toSet() + anonimos
        val viewModels = Konsist.scopeFromProduction().classes()
            .withNameEndingWith("ViewModel")
            .filter { protocoloDe(it.name) in protocolos }
        check(viewModels.isNotEmpty()) { "ningún *ViewModel con su *LogicProtocol: revisa los nombres de capa" }
        viewModels.assertTrue { protocoloDe(it.name) in implementados }
    }

    private fun protocoloDe(viewModel: String) = viewModel.removeSuffix("ViewModel") + "LogicProtocol"

    private companion object {
        val OBJETO_ANONIMO = Regex("""\bobject\s*:\s*(\w+LogicProtocol)\b""")
        val COMENTARIO = Regex("""//[^\n]*|/\*[\s\S]*?\*/""")
    }
}
