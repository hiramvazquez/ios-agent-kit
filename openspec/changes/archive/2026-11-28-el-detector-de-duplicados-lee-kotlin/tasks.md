## 1. El detector

- [x] 1.1 `scripts/busca-duplicados.py`, según el diseño:
      - Kotlin: `fun` con receptor y firma en varias líneas, `= … {` y getters.
      - `build/`, `.gradle/` y `.kotlin/` ignorados.
      - La huella incluye el lenguaje.
      - Recuento por lenguaje; sin nada que mirar, aviso sin `✅` y salida 3.
      - Nota en los grupos de `actual`.
      - Extensiones Kotlin solo de tipos declarados en `FUENTES`.

      La cabecera declara sus límites: `= expresión` sin llave, strings con paréntesis o llaves en
      la firma, y que los `.kts` quedan fuera. Verificación: `python3 -I -m py_compile` limpio, y
      la 1.2.
      *(2026-11-28: hecho. La parte de Swift no cambia, ni su huella. La `fun interface` se
      salta por su palabra, y la firma se descarta además si entre `fun` y su `(` hay `{`, `=`, `;` o
      un salto de línea. `python3 -I -m py_compile`: limpio.)*
- [x] 1.2 `scripts/verifica-duplicados.sh`: un caso por criterio de la propuesta: dos `.kt`,
      `= when {`, `@Composable` en varias líneas, `fun interface`, `actual`, código generado, extensión de un tipo
      propio y de `Modifier`, Swift frente a Kotlin, recuento por lenguaje, y nada que mirar con
      salida 3. Verificación: banco en verde, también con `/bin/bash` 3.2, con los casos Swift de
      antes intactos.
      *(2026-11-28: `✅ el detector cumple los 22 casos.`, también con `/bin/bash` 3.2: los 10 de
      antes más 12 nuevos, uno por criterio. Contra el detector anterior fallan 8. Contra tres
      mutantes de una línea —huella sin el lenguaje, sin ignorar `build/`, extensiones de cualquier
      tipo— falla 1 cada uno, el suyo. El de `fun interface` NO lo rompe quitar las dos guardas
      explícitas: el filtro del nombre también la descarta, y no he encontrado un Kotlin realista
      en el que una `fun interface` dé un cuerpo falso. El caso fija el resultado, no una guarda
      concreta.)*
      *(Tras las rondas 1 a 3 del revisor, `✅ el detector cumple los 26 casos.`, también con
      `/bin/bash` 3.2: cuatro casos más, de los arreglos que pidió el acuerdo corregido. Contra el
      detector anterior a este cambio fallan 12; contra el de la ronda 1, 3; contra el de la ronda
      2, 2. Cada uno, en los casos que su arreglo vino a cubrir.)*

## 2. Quien lee su salida

- [x] 2.1 `scripts/verifica.sh` y `scripts/estado.sh`: el aviso de «nada que mirar» sale tal cual,
      sin `✅`, sin la cabecera de lógica repetida y sin mandar a `/kit-duplicados`. Verificación:
      en este repositorio, que no tiene `.swift` ni `.kt`, la salida de `bash scripts/estado.sh` y
      la de `/kit-verifica` lo muestran así (se anotan aquí); y `scripts/verifica-salidas.sh` en
      verde.
      *(2026-11-28: en este repositorio, `bash scripts/estado.sh` da «⚠️  no he mirado nada: en
      scripts no hay ficheros .swift ni .kt.», sin `✅` y sin «→ la lista». La salida de
      `/kit-verifica`, en la 4.1. `verifica-salidas.sh`: 105 casos; `verifica-contexto.sh`: 39.)*
- [x] 2.2 AppStarter: la salida del detector antes y después, con su `FUENTES`. Verificación: el
      `diff` solo toca la línea del recuento, y se anota aquí.
      *(2026-11-28: con `FUENTES="App Packages AppTests AppSnapshotTests"`, la salida del detector
      anterior y la de este es idéntica byte a byte: los mismos dos grupos, `8389af4e6c` (23 líneas,
      3 copias) y `1f074820d8` (7 líneas, 2 copias). No cambia ni la línea del recuento, porque con
      grupos no se imprime.)*

## 3. Documentación

- [x] 3.1 `docs/PIEZAS.md`, la sección de `busca-duplicados.py`: qué lee de cada lenguaje, qué
      ignora, el aviso sin nada que mirar, los `actual` y las extensiones en Kotlin, con sus
      límites. Y el `kit.conf` del kit: el comentario de `FUENTES` y la línea de `LIMITES` sobre
      el detector, que ahora sí avisa.
      *(2026-11-28: `PIEZAS.md` y el `kit.conf` del kit, hechos.)*

## 4. Cierre

- [x] 4.1 `/kit-verifica` del kit en verde.
      *(2026-11-28: con el `scripts/verifica.sh` de esta versión, que es el que trae el aviso:
      `verificado: 2026-11-28T19:38:31Z`, verde, 12 pasos; la última, tras las rondas del revisor
      y del juez, `verificado: 2026-11-28T21:00:10Z`, verde. La línea de duplicados sale «⚠️  no he
      mirado nada: en scripts no hay ficheros .swift ni .kt.», sin `✅` y sin la cabecera de lógica
      repetida. La duplicación de bash, a mano: las 9 líneas de antes.)*
- [x] 4.2 `/kit-revisa`, con el presupuesto declarado antes de la primera ronda.
      *(2026-11-28: tres rondas, AMBER, AMBER y GREEN, cada una marcada al recibirla; el owner
      amplió el presupuesto de 1 a 2 y de 2 a 3. Hallazgos y arreglos, todos en el código y con
      caso de banco:*
      *(Ronda 1) Un test con nombre entre comillas invertidas se descartaba en silencio y daba
      verde: el `(` de la firma se busca ahora fuera de las comillas. Una `override fun get() {`
      salía con el doble de copias: la arreglé con una regla sobre el texto anterior.*
      *(Ronda 2) Esa regla perdía un getter con un comentario terminado en punto encima, y daba
      verde: el arreglo de la ronda 1 fabricó el fallo. En su causa: el lector de getters se salta
      el `get()` cuyo `(` es el de una `fun` ya leída. La regla del texto desaparece, y de paso se
      arregla `inline fun <reified T> get()`.*
      *(Ronda 3) GREEN: en 917 `.kt` reales extrae lo mismo que la ronda 2, y AppStarter sigue
      idéntico. Opcionales atendidos en prosa: los dos límites que no estaban escritos —una `fun` con
      la `{` en la línea siguiente, y una llamada `x.get() { … }` leída como getter— en la cabecera,
      en `PIEZAS.md` y en el diseño. No atendidos: una línea del arreglo sin caso propio, y el número
      de línea de un getter con un comentario que acaba en «fun», que es cosmético.)*
- [x] 4.3 `/kit-acepta`, una ronda, ceñida a los criterios con evidencia de banco o de comando
      (regla del repositorio: el cambio toca `scripts/`).
      *(2026-11-28: ronda 1 del juez, **ACUERDO-ROTO**. Trece de los catorce criterios se cumplen
      con evidencia. Lo roto era el acuerdo, no el código, que sigue al diseño.*
      *(1) La spec decía «la llave en la misma línea que el `=`», y el diseño, desde la
      propuesta, «la primera `{` de la línea del `)`». Además, la spec no declaraba el límite de
      la `{` en la línea siguiente. Decisión del owner: manda el diseño. La spec se corrige por
      escrito y con fecha, y los límites pasan a un requisito propio. El código no cambia.*
      *(2) El caso de la `fun interface` no distinguía nada: con la entrada del criterio, `bar` no
      tiene cuerpo. Se cambió su contenido por uno que sí distingue: un método con cuerpo dentro de
      la interfaz. El mutante del juez sin las tres defensas sale ahora en rojo ahí y en ningún
      otro. Uno que quita solo una o dos sigue en verde, porque las otras lo cubren.*
      *(3) El recuento con `--tocados`, que es el que imprime `/kit-verifica`, no lo fijaba ningún
      caso. Se amplió el caso del recuento, y el mutante del juez sale en rojo.*
      *(4) El diseño daba por aceptado que `x.get() { … }` se lee como getter antes de que el owner
      lo aceptara. Lo aceptó el 2026-11-28 y queda declarado en la spec.*
      *Sin casos nuevos: los dos arreglos de prueba cambian casos que ya existían. El banco pasa
      26 de 26, también con `/bin/bash` 3.2.)*

## Workflow follow-up

- Paso `aplica` de `/kit-ciclo`: antes de tocar nada, la línea `- En curso: AAAA-MM-DD`.
- Archivar y commit por la puerta, con la entrada de la bitácora. El push y la versión los decide
  el owner.
- En curso: 2026-11-28
- Presupuesto del revisor: 1 ronda
- Ronda 1 del revisor: AMBER · acuerdo 2659ec6c
- Presupuesto del revisor: 2 rondas · decisión del owner, 2026-11-28: arreglar en el código los dos hallazgos de la ronda 1
- Ronda 2 del revisor: AMBER · acuerdo f6b5926c
- Presupuesto del revisor: 3 rondas · decisión del owner, 2026-11-28: arreglar en su causa el hallazgo de la ronda 2
- Ronda 3 del revisor: GREEN · acuerdo 7becdbcb
- Ronda 1 del juez: ACUERDO-ROTO · comportamiento: no
