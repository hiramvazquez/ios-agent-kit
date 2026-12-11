// H5 de la auditoría de ValetLavanderia (2026-12-09): en un `*View.kt`, solo el composable que da
// nombre al fichero recibe el ViewModel; los hijos reciben datos y lambdas. Una regla de texto no lo
// ve cuando la firma ocupa varias líneas. Sin ningún `*View.kt` falla: unos nombres de capa que no
// casan no son verde. Compilado el 2026-12-10 con Konsist 1.0.0-beta.1.
package arquitectura

import com.lemonappdev.konsist.api.Konsist
import com.lemonappdev.konsist.api.verify.assertFalse
import org.junit.jupiter.api.Test

class HijosSinViewModelTest {
    @Test
    fun `en un View solo el composable que le da nombre recibe el ViewModel`() {
        val vistas = Konsist.scopeFromProduction().files.filter { it.name.endsWith("View") }
        check(vistas.isNotEmpty()) { "ningún *View.kt: revisa los nombres de capa" }
        vistas
            .flatMap { fichero ->
                fichero.functions().filter { it.hasAnnotationWithName("Composable") && it.name != fichero.name }
            }
            .assertFalse { funcion -> funcion.parameters.any { it.type.name.removeSuffix("?").endsWith("ViewModel") } }
    }
}
