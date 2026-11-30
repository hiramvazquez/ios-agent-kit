# comprobaciones-mecanicas Specification

## Purpose

Que las reglas de un proyecto que se pueden comprobar buscando texto las compruebe la verificación,
y no la memoria de un revisor.

## Requirements

### Requirement: Un proyecto declara sus reglas en kit.conf

`kit.conf` SHALL poder declarar reglas con `regla "<nombre>" <ficheros> <expresión> [excepto
<rutas>]` dentro de una función `reglas()`. Si `reglas()` existe, la verificación SHALL correrla
como un paso, «reglas del proyecto», en rojo con cualquier regla rota, y cada hallazgo SHALL salir
con su `fichero:línea`. Sin `reglas()`, la verificación SHALL ser la de antes.

#### Scenario: Una regla de capa rota

- **WHEN** un `*View.kt` nombra un `*Service` y `kit.conf` lo prohíbe con una `regla`
- **THEN** el paso «reglas del proyecto» sale en rojo con ese `fichero:línea`

#### Scenario: Un kit.conf de antes

- **WHEN** `kit.conf` no define `reglas()`
- **THEN** la verificación no tiene ese paso y firma como antes

### Requirement: Una regla que no mira no sale en verde

Una regla que no puede mirar —un directorio que no existe, ningún fichero que mirar, una expresión
inválida— y un comando de `reglas()` que falla SHALL contar como rotos. Un `kit.conf` que declara
`reglas()` y, cargado, no la deja definida —un error de sintaxis, un heredoc sin cerrar— SHALL
hacer salir la verificación con «no pude mirar», sin firmar.

**Límite declarado.** La declaración se reconoce al principio de una línea, no detrás de otra orden
en la misma. Y una línea de texto que empiece por `reglas()` dentro de un heredoc o una cadena
cuenta como declaración: sin una de verdad, bloquea la firma en vez de darla.

#### Scenario: Una errata en reglas()

- **WHEN** `reglas()` llama a `regla_secreto`, que no existe
- **THEN** el paso sale en rojo, en vez de firmar en verde sin haber mirado nada

#### Scenario: Un directorio que no existe

- **WHEN** una regla mira un directorio que no existe
- **THEN** sale rota y lo dice

### Requirement: El kit trae hechas las reglas de seguridad

El kit SHALL traer `regla_secretos`, `regla_consola` y `regla_http`. Las dos últimas SHALL mirar
solo el código de producción, sin los tests; `regla_consola` SHALL contar también `System.out` y
`System.err`, y `regla_http` NO SHALL contar un `xmlns`. `regla_secretos` SHALL mirar todo lo que
git ve, sin saltarse lo generado, lo binario ni lo grande, SHALL cazar un `sb_secret_` y un JWT
cuya carga diga `service_role`, y NO SHALL cazar uno con otro `role`.

#### Scenario: Un JWT de la clave anónima

- **WHEN** el código lleva un JWT cuya carga dice `"role": "anon"`
- **THEN** `regla_secretos` no lo cuenta

### Requirement: El kit trae hecha la regla del catch mudo

`regla_catch_mudo` SHALL cazar un `catch` del código de producción cuyo bloque no relanza ni llama
a la función del registro de errores que se le da, y NO SHALL contar los de la lista de
justificadas. El bloque SHALL leerse sin comentarios ni cadenas: un `throw` escrito en un
comentario no lo salva.

#### Scenario: Un catch mudo

- **WHEN** un fichero de producción tiene `catch (_: PowerSyncException) { }`
- **THEN** `regla_catch_mudo` lo nombra con su `fichero:línea`

### Requirement: Las reglas se corren sin compilar

`scripts/reglas.sh` SHALL correr solo las reglas de `kit.conf`, sin ningún otro paso, y SHALL
salir con 0 sin hallazgos y con 1 con alguno.

#### Scenario: Antes de leer el código

- **WHEN** alguien corre `reglas.sh` en un proyecto con `reglas()`
- **THEN** salen sus hallazgos sin que se compile nada
