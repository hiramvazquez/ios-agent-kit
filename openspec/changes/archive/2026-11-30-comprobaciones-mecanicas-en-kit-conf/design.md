## Context

Ver `proposal.md`, «Why». `verifica.sh` carga `kit.conf` y llama a `verificaciones()`, que usa
`paso` para cada comando. El detector de duplicados ya recorre `FUENTES` saltándose lo generado
(`build/`, `.build/`, `.gradle/`, `.kotlin/`, `checkouts`). La auditoría (trozo B) necesita correr
estas reglas sin compilar.

## Goals / Non-Goals

**Goals:** que un proyecto escriba sus reglas de texto en `kit.conf` en una línea cada una, y que
las cuatro que piden más que un `grep` las traiga hechas el kit.

**Non-Goals:** un linter; reglas que necesiten tipos o el árbol sintáctico.

## Decisions

### 1. Un ayudante en `verifica.sh`, y un script que lo reutiliza

- **Elegido:** `regla` y las cuatro con nombre se definen en el kit, como `paso`. `kit.conf` las
  llama dentro de `reglas()`. `verifica.sh`, si `reglas()` existe, la corre como un paso más.
  `reglas.sh` carga `kit.conf` con un `paso` que no hace nada y corre solo `reglas()`.
- **Descartado:** que `kit.conf` llame a `paso "reglas" bash <ruta del kit>/reglas.sh`. Obliga a
  `kit.conf` a saber dónde vive el plugin, que cambia con cada versión instalada.

### 2. Qué ficheros mira una regla

`<ficheros>` es un patrón de nombre (`'*View.kt'`), buscado en `FUENTES` y sin lo generado, con el
mismo recorrido que el detector. Todas las reglas miran el código de producción: eso mismo sin los
tests, que son rutas con `/test/`, `Test/` o `Tests/`, como `commonTest`, `jvmTest` o `AppTests`.
`excepto` toma patrones de ruta. *(2026-11-30, al probarlo contra ValetLavanderia: decía que solo
las reglas con nombre saltaban los tests, y sus tests resuelven del contenedor a propósito; con
`regla` mirándolos, la de `.resolve<` daba 30 falsos positivos.)*

### 3. El motor, en Python

Un `catch` y su bloque, o la carga de un JWT, no se leen bien con `grep`. El motor va en Python,
como `busca-duplicados.py`, con `python3 -I`. Un JWT se reconoce por sus tres partes en base64url,
y se decodifica la segunda. Un `catch` es mudo si su bloque, hasta su llave de cierre, no tiene un
`throw` ni la función del registro, leído sin comentarios ni cadenas.

*(2026-11-30, tras la ronda 1 del revisor, AMBER: el cuerpo se leía en crudo, así que un `throw` en
un comentario salvaba al `catch`; `secretos` se saltaba lo generado, lo binario y lo de más de 2 MB,
que git sí commitea; y `consola` no cazaba `System.out`.)*

### 4. Lo que dice una regla rota

Una línea por hallazgo, `fichero:línea · <nombre de la regla>`, con un tope de 20 por regla y la
cuenta del resto. El paso sale en rojo con cualquiera, y también con una regla que no puede mirar
—un directorio que no existe, ningún fichero, una expresión inválida— o un comando de `reglas()`
que falla, que se cuenta con un `trap ERR`. *(2026-11-30, tras la ronda 1: las tres salían en
verde.)*

Y si el texto de `kit.conf` declara `reglas()` pero, cargado, no existe —un error de sintaxis hace a
`.` dejar de leer, y un heredoc mal cerrado se traga lo de detrás—, la verificación sale con 3 sin
firmar. *(2026-11-30, tras la ronda 3: se probó antes un `bash -n` previo, que rechazaba un
`kit.conf` válido con `shopt -s extglob` y no veía el heredoc; la comprobación después de cargar
cubre los dos y es más corta.)*

### 5. Las reglas de la plantilla, en su bloque

Van en un bloque propio de `kit.conf.ejemplo`, «REGLAS», que el `sed` del bloque KMP no
descomenta: se activan una a una, y solo las que `reglas.sh` da en verde sobre el código de hoy.
*(2026-11-30, tras la ronda 1: iban dentro del bloque KMP, y su `sed` las activaba en cualquier
repositorio Gradle.)*

## Risks / Trade-offs

- **[Una regla de texto da falsos positivos]** → Por eso son opcionales, y la prueba contra
  ValetLavanderia es un criterio. Una regla mal escrita se arregla en `kit.conf`.
- **[Un `catch` con el registro en otra función a la que llama]** → No se ve: sale como mudo. Para
  eso está la lista de justificadas.
- **[Un secreto partido o codificado de otra forma]** → No se ve. Lo sigue cubriendo `gitleaks` donde
  el proyecto lo tenga.
