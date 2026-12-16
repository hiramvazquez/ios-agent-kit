# Tasks

## 1. `ciclo.sh`: las maquetas y el design system

- [x] 1.1 `scripts/ciclo.sh`: leer `DESIGN_SYSTEM` con `valor_kitconf` (una o varias rutas, diseño
      D4) y, de cada PRD, `Pantallas:` y `- Maqueta:` (diseño D1-D3). Una función que diga, de un
      PRD sin cambio, si está listo para proponerse o qué le falta. Verificación: `bash -n` y
      shellcheck en verde.
      - Hecho: `falta_maqueta`. `bash -n` con bash 5 y 3.2, y `shellcheck -S warning`, que es como lo
        corre `verifica.sh`, limpios.
- [x] 1.2 En el recorrido de PRDs, los que no están listos van a `ESPERAN_MAQUETA` con su motivo, y
      `PRIMER_SIN_CAMBIO` es el primero listo. La acción `espera-maqueta <prd>…` va entre
      `espera-aprobación` y `terminado`, y la lista «esperan maqueta:» sale debajo de cualquier
      acción (diseño D5). Verificación: los casos 1, 9 y 10 de la 1.4.
      - En verde. `espera-maqueta` va después de `espera-owner`, por la decisión del owner del
        2026-12-16, con su caso.
- [x] 1.3 `deps_pendientes` suma las rutas de `DESIGN_SYSTEM` a las de `Depende de:` en un PRD con
      pantallas que no es una de ellas. Una ruta fuera de `PRDS` cuenta como resuelta si existe
      (diseño D4, D6). Verificación: el caso 8 de la 1.4, y su variante con el design system fuera
      de la serie.
      - En verde, con el design system de la serie, uno de fuera que existe y uno de fuera que no.
- [x] 1.4 `scripts/verifica-ciclo.sh`: los diez casos de la propuesta («Cómo se prueba en el kit»),
      con helpers de montaje para `Pantallas:`, `- Maqueta:` con un PNG vacío en disco y
      `DESIGN_SYSTEM` en `kit.conf`. Cada caso cita en un comentario el fallo de ValetLavanderia del
      que nace. Verificación:
      - todos en verde, con bash 5 y con `/bin/bash` 3.2;
      - los casos de hoy, sin tocarlos, en verde;
      - contra `HEAD:scripts/ciclo.sh` (`CICLO_BAJO_PRUEBA`) fallan los nuevos que piden parar, y se
        anota aquí cuáles pasan ya y por qué.
      - 81 de 81 con bash 5 y con `/bin/bash` 3.2: los 70 de antes, que el diff no toca (solo
        añade líneas), y 11 nuevos, los diez de la propuesta y el de `espera-owner`.
      - Contra `HEAD:scripts/ciclo.sh` fallan 10 de los 11. Pasa «con cada estado en disco, o «no
        aplica» con motivo, se propone»: HEAD propone cualquier PRD sin cambio, así que esa mitad ya
        se cumplía.
      - Además, 18 mutantes del código nuevo, uno por regla y el orden con `espera-owner`: los 18
        cazados, cada uno por su caso.
      - Corrección (2026-12-16, ronda 1 del revisor): no era uno por regla. Tres reglas no tenían
        caso que las distinguiera —el design system no se espera a sí mismo, su maqueta tiene que
        existir y una pantalla espera a todas las rutas de `DESIGN_SYSTEM`—, y sus mutantes pasaban.
        Ahora tienen caso, y con los dos arreglos de esa ronda son 23 mutantes, todos cazados.
- [x] 1.5 La cabecera de `ciclo.sh`: la acción nueva, las marcas `Pantallas:` y `- Maqueta:`,
      `DESIGN_SYSTEM`, el orden con su paso, y en «LÍMITES DECLARADOS» que no lee la imagen, que solo
      mira al proponer y que «no aplica» es texto. Verificación: `grep -n 'espera-maqueta'
      scripts/ciclo.sh` da la cabecera y el código.
      - Da la línea 24, de la cabecera, y la 138 y la 528, del código.

## 2. El comando y las plantillas

- [x] 2.1 `commands/kit-ciclo.md`:
      - la acción `espera-maqueta`: enseña la lista de `ciclo.sh`, dice cómo se completa (el PNG en
        disco y su línea, o «no aplica: motivo») y para; en `/loop`, deja de programar vueltas;
      - en `propone`, copiar las líneas `- Maqueta:` de las pantallas del cambio y un criterio por
        pantalla y estado con maqueta;
      - en «Lo que el ciclo no hace nunca», dibujar maquetas y escribir `- Maqueta:` o «no aplica»
        sin que el owner lo pida nombrando el PRD;
      - en la bitácora, `resultado: esperando al owner: maqueta`.

      Verificación: `bash scripts/autocomprueba.sh` en verde.
      - Anotado en la 4.1, que lo corre.
- [x] 2.2 `plantillas/prd.md.ejemplo` (diseño D8), y en `plantillas/kit.conf.ejemplo`,
      `DESIGN_SYSTEM` comentado junto a `PRDS`, con dos líneas que dicen qué activa. Verificación:
      - `grep -c '^- Maqueta:' plantillas/prd.md.ejemplo` da 5 y `grep -n '^Pantallas:'` da una;
      - `bash scripts/verifica-reglas.sh` en verde, con su caso de la plantilla: el bloque KMP
        descomentado sigue pasando `bash -n`.
      - 5 y la línea 10. `verifica-reglas.sh`: 44 de 44. Además, copiada a una serie con
        `DESIGN_SYSTEM`, `ciclo.sh` da `espera-maqueta` con las cuatro rutas que faltan y, con sus
        PNG, `propone`.

## 3. La documentación

- [x] 3.1 `docs/FLUJO.md`, «Cuando partes de un PRD»: la fila «pantallas y su maqueta en cada
      estado → las líneas `- Maqueta:` y un criterio por cada una» en la tabla, y un párrafo con la
      plantilla, los cinco estados, dónde guardar las maquetas y el design system primero. En «En
      ciclo», el paso de `espera-maqueta` y la dependencia del design system. Verificación: el enlace
      a la plantilla resuelve (`ls plantillas/prd.md.ejemplo`).
      - Resuelve: `../plantillas/prd.md.ejemplo` desde `docs/`.
- [x] 3.2 `docs/PIEZAS.md`, sección `ciclo.sh`: las marcas nuevas, la acción, `DESIGN_SYSTEM` y los
      límites de la 1.5. Verificación: `grep -n 'espera-maqueta' docs/PIEZAS.md docs/FLUJO.md
      commands/kit-ciclo.md` da una línea al menos en cada uno.
      - 2, 1 y 1.

## 4. Cierre

- [x] 4.1 `bash scripts/verifica.sh` del kit. Verificación: verde, con la última línea de cada banco
      y de `claude plugin validate --strict .` anotadas aquí.
      - `✅ verde · toolchain: Swift 6.4.4 · Xcode 27.3 · firmado contra el árbol verificado`.
      - Cada banco, igual con bash 5 y con `/bin/bash` 3.2: ciclo 81, contexto 39, doc-paquetes 20,
        duplicados 26, estado 9, reglas 44, rodaja 55, salidas 135 («✅ … cumple los N casos.»).
      - `claude plugin validate --strict .`: «✔ Validation passed». `autocomprueba.sh`: «✅ kit sano —
        se puede publicar.»

## Workflow follow-up

- `/kit-revisa`, una ronda. Toca `scripts/`, así que el juez pasa una ronda ceñida a los casos de
  banco.
- Cerrar con `rodaja.sh --cierra`, archivar sincronizando `ciclo-de-prds` y commitear por la
  puerta.
- Sacar versión y empujar, solo si el owner lo pide.

## Notas al aplicar

- 2026-12-16 · El MODIFIED «La serie deja bitácora» se escribió sobre el texto de la spec anterior a
  `a7599fa`. Se rebasa sobre el de hoy, como prevé la propuesta («el que se aplique después rebasa
  sobre los otros»): lo único que añade es «y ninguno que espere su maqueta».
- 2026-12-16 · Decisión del owner sobre el orden con `espera-owner`, escrita en la propuesta, en D5 y
  en el delta, con un escenario más.

- Presupuesto del revisor: 1 ronda
- Ronda 1 del revisor: AMBER · acuerdo f31472e2
- Decisión del owner (2026-12-16): tras el AMBER de la ronda 1, se arreglan en el código el `Pantallas:` vacío que contaba como «ninguna» y la ruta de `DESIGN_SYSTEM` que no existe, con un aviso que no cambia el paso; el banco gana los tres casos que no distinguían el código roto y uno por arreglo; y pasa una segunda ronda del revisor, corta, solo sobre esa rodaja, fuera del presupuesto.
- Ronda 2 del revisor: AMBER · acuerdo 15bd3bd3
- Decisión del owner (2026-12-16): tras el AMBER de la ronda 2, una ruta de `DESIGN_SYSTEM` se clasifica por su texto, como dice D4: un `.md` del primer nivel de `PRDS` es de la serie aunque el disco la encuentre con otras mayúsculas. Se avisa de una así que no sea ninguno de los PRDs, y de una que no sea un fichero. Se quitan las barras dobles, el banco gana sus casos y el orden inverso de dos rutas, y pasa una tercera ronda del revisor, corta, solo sobre esa rodaja.
- Ronda 3 del revisor: AMBER · acuerdo 39aa9e48
- Decisión del owner (2026-12-16): tras el AMBER de la ronda 3, si una ruta es de la serie se decide sin distinguir mayúsculas, también en la carpeta y la extensión, y el «tal cual» lo sigue decidiendo la lista exacta de PRDs, que avisa. Una ruta absoluta o con `./` en medio queda como límite declarado. El banco gana la carpeta y la extensión en mayúsculas, y pasa una cuarta ronda del revisor, corta, solo sobre esa rodaja.
- Ronda 4 del revisor: GREEN · acuerdo 39aa9e48
- Ronda 1 del juez: ACEPTADO · comportamiento: no
- Al cerrar (2026-12-16): las medidas de las tareas son las de antes de las rondas 2 a 4. Al cerrar, el banco del ciclo tiene 85 casos (70 + 15), en verde con bash 5 y con 3.2; las líneas que cita la 1.5 son hoy la 144 (ACCIONES) y la 546 (`espera-maqueta`).
