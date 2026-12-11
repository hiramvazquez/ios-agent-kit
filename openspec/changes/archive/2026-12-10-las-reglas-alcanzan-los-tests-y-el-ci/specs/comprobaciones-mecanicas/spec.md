## ADDED Requirements

### Requirement: Una regla puede mirar solo los tests

`kit.conf` SHALL poder declarar `regla_tests`, con la forma de `regla`, que mire solo los tests:
lo que está bajo una carpeta `test`, `tests`, `test<Algo>` (como `testFixtures`), `*Test` o
`*Tests`, o se llama `*Test` o `*Tests`.
Cada hallazgo SHALL salir con su `fichero:línea`, y sin ningún test que mirar SHALL salir rota.
`regla` NO SHALL mirar los tests, como hoy.

**Límite declarado.** Mira líneas: no casa una llamada partida en dos, ni una correspondencia entre
ficheros.

#### Scenario: Un ViewModel probado con su Logic real

- **WHEN** un `*ViewModelTest.kt` de `commonTest` construye `OfertasViewModel(OfertasLogic(…))` y
  `kit.conf` lo prohíbe con una `regla_tests`
- **THEN** el paso «reglas del proyecto» sale en rojo con ese `fichero:línea`

#### Scenario: La misma expresión en producción

- **WHEN** esa construcción está en un fichero de `commonMain`
- **THEN** la `regla_tests` no la cuenta

#### Scenario: Un PIN escrito en los guiones de tests

- **WHEN** `supabase/tests/probar.sh` lleva `pin=123456` y una `regla_tests` sobre `supabase/tests`
  lo prohíbe
- **THEN** sale ese `fichero:línea`

#### Scenario: Sin tests que mirar

- **WHEN** una `regla_tests` mira un directorio sin ningún test
- **THEN** sale rota y lo dice
