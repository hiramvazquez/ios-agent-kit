// Los tests de arquitectura con Konsist: un módulo JVM aparte, como recomienda Konsist para KMP, que
// lee el código de todo el proyecto sin compilarlo ni depender de sus módulos.
// https://docs.konsist.lemonappdev.com/advanced/isolate-konsist-tests.md
//
// Lo monta /kit-init solo con el sí del owner: copia esta carpeta a `konsist/`, añade
// `include(":konsist")` a settings.gradle.kts, estas líneas a gradle/libs.versions.toml y
// `paso "arquitectura · konsist" ./gradlew :konsist:test` a verificaciones():
//
//   [versions]
//   konsist = "1.0.0-beta.1"
//   junit5 = "5.14.5"
//   [libraries]
//   konsist = { module = "com.lemonappdev:konsist", version.ref = "konsist" }
//   junit5-bom = { module = "org.junit:junit-bom", version.ref = "junit5" }
//   junit5-jupiter = { module = "org.junit.jupiter:junit-jupiter" }
//   junit5-launcher = { module = "org.junit.platform:junit-platform-launcher" }
//
// Con `junit5` y no `junit`: la plantilla de Android Studio ya declara `junit` (JUnit 4), y una clave
// repetida rompe el catálogo.
//
// Compilado el 2026-12-10 con Konsist 1.0.0-beta.1, JUnit 5.14.5, Kotlin 2.4.10 y Gradle 9.6.1, sobre
// una copia de ValetLavanderia. La primera ejecución baja Konsist, que trae su propio compilador de
// Kotlin; sin red funciona si ya está en la caché de Gradle. Corre con el JDK que corre Gradle.
plugins {
    // Sin versión: la del plugin de Kotlin que ya carga el proyecto.
    kotlin("jvm")
}

dependencies {
    testImplementation(libs.konsist)
    testImplementation(platform(libs.junit5.bom))
    testImplementation(libs.junit5.jupiter)
    testRuntimeOnly(libs.junit5.launcher)
}

tasks.test {
    useJUnitPlatform()
    // Lo que mira Konsist es el código de los demás módulos, que Gradle no cuenta como entrada de
    // esta tarea: sin esto la daría por al día aunque ese código hubiera cambiado.
    outputs.upToDateWhen { false }
}
