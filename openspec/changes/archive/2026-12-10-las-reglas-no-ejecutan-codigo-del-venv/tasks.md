## 1. Antes del arreglo

- [x] 1.1 Reproducir el fallo con el kit de `HEAD`, sin cambios en los scripts, con un repositorio
      git temporal con el venv de `/usr/bin/python3` el primero en el PATH, un `.pth` a la raíz y un
      `sitecustomize.py` en ella (`prueba-reglas-S.sh`, `prueba-reglas-S2.sh` y `prueba-dup-S.sh`,
      cambiados para comparar `HEAD` con el árbol). Verificación: el testigo se escribe 2 veces por
      escritura en el hook, 1 con `--fichero` y 1 con el detector; en un proyecto sin `kit.conf` el
      hook lo ejecuta; con un `sitecustomize.py` que imprime o que termina el proceso, el hook sale
      con 0 sin el hallazgo y el detector pierde su resumen o lo mezcla con el ruido. Anotado aquí.

      Medido el 2026-12-10 con el kit de `HEAD` (`947c9b4`, extraído con `git archive`) y
      `mide-venv.sh` en el scratchpad, que junta los tres scripts y mide los sitios por donde el kit
      corre python, con el venv de `/usr/bin/python3` (3.9.6):
      - Sin `sitecustomize.py`: el hook sale con 2 con el hallazgo, `--fichero` con 1, y el
        detector da «❌ 1 cuerpo(s) repetido(s)» en `estado.sh` y en `/kit-duplicados`.
      - Con uno que escribe un testigo: se ejecuta 2 veces en el hook, 1 con `--fichero`, 1 en
        `estado.sh`, 2 en `verifica.sh` (reglas y detector) y 1 en `/kit-duplicados`.
      - En un proyecto sin `kit.conf`: el hook sale con 0 sin salida, y el testigo se escribe.
      - Con uno que imprime: el hook sale con 0 sin el hallazgo; el ruido entra en el informe de
        `verifica.sh` y en `/kit-duplicados` (`estado.sh` lo filtra).
      - Con uno que termina el proceso: el hook sale con 0 sin el hallazgo; `estado.sh`,
        `verifica.sh` y `/kit-duplicados` pierden el resumen del detector, y el informe trae
        `Fatal Python error`.

## 2. El arreglo

- [x] 2.1 `scripts/reglas.sh`: `python3 -I -c` pasa a `python3 -I -S -c`, y el comentario de encima
      dice en una línea por qué, remitiendo a `inyecta-contexto.sh`.
- [x] 2.2 `scripts/lib-kit.sh`, `_reglas_py`: `python3 -I "$KIT_SCRIPTS/reglas.py"` pasa a
      `python3 -I -S "$KIT_SCRIPTS/reglas.py"`, con la misma línea de comentario.
- [x] 2.3 `scripts/verifica.sh:203` y `scripts/estado.sh:178`: `python3 -I -S` delante de
      `busca-duplicados.py`, con la misma línea de comentario; `commands/kit-duplicados.md:7`, el
      mismo cambio en el comando, sin comentario.
- [x] 2.4 `scripts/verifica-reglas.sh`, el caso nuevo del hook, con su límite declarado en el
      comentario: el venv del primer python sin `sitecustomize` propio entre `/usr/bin/python3` y el
      `python3` del PATH, un `.pth` a la raíz y un `sitecustomize.py` que escribe en la salida
      estándar. El hook sale con 2 con el hallazgo y sin ese texto. Sin un python así, la
      descripción del caso dice que no distingue.
- [x] 2.5 Repetir la 1.1 con el árbol, y la comparación byte a byte sin `sitecustomize.py` contra
      `HEAD` con `/usr/bin/python3` y el de Homebrew: reglas en los dos modos y el detector con un
      duplicado real. Verificación: los criterios de aceptación de las pruebas, cumplidos y
      anotados aquí; `verifica-reglas.sh` en verde con el caso nuevo, y con
      `REGLAS_BAJO_PRUEBA` apuntando a una copia de `HEAD` el caso nuevo falla y los demás pasan;
      `verifica-duplicados.sh`, `verifica-salidas.sh` y `verifica-contexto.sh` en verde;
      `shellcheck -x --severity=warning` de los scripts tocados, sin avisos.

      Medido el 2026-12-10 con `mide-venv.sh`, el árbol contra `HEAD` (`947c9b4`):
      - Venv de `/usr/bin/python3` (3.9.6), con el árbol: el testigo no se ejecuta en ningún sitio
        (hook 0, `--fichero` 0, `estado.sh` 0, `verifica.sh` 0, `/kit-duplicados` 0; con `HEAD`,
        2, 1, 1, 2 y 1). Sin `kit.conf`, el hook sale con 0, sin salida y sin ejecutarlo (con
        `HEAD`, lo ejecuta). Con un `sitecustomize.py` que imprime y con uno que termina el
        proceso, el hook sale con 2 con el hallazgo y sin el ruido (con `HEAD`, 0 sin él), y el
        detector da en `estado.sh`, en `verifica.sh` y en `/kit-duplicados` lo mismo que sin
        `sitecustomize.py` (con `HEAD`, el ruido o `Fatal Python error` entran en el informe).
      - Venv de Homebrew (3.14.6): con `HEAD` y con el árbol, lo mismo que el árbol con
        `/usr/bin/python3`, porque su `sitecustomize` tapa el del proyecto.
      - Sin `sitecustomize.py`, con los dos venvs: las seis salidas del árbol, idénticas a las de
        `HEAD` (hook, `--fichero`, hook sin `kit.conf`, y el detector en `estado.sh`, en la
        sección de lógica repetida del informe de `verifica.sh` y en `/kit-duplicados`), con un
        duplicado real delante, «❌ 1 cuerpo(s) repetido(s)». Las rutas temporales, normalizadas.
      - `verifica-reglas.sh`: 31 casos. Contra `HEAD` completo (`REGLAS_BAJO_PRUEBA`), falla solo el
        caso nuevo: «❌ 1 de 31 caso(s) fallan». En una copia del banco que solo encuentra el python
        de Homebrew, el caso pasa con «— NO DISTINGUE: no hay un python3 sin sitecustomize propio»
        en su descripción. Esa copia, como una sin tocar, enseña además en 🔴 el caso de la
        plantilla KMP, que lee `plantillas/` y la copia no la lleva.
      - `verifica-duplicados.sh` 26, `verifica-salidas.sh` 131, `verifica-contexto.sh` 39,
        `verifica-rodaja.sh` 45, `verifica-ciclo.sh` 21 y `verifica-doc-paquetes.sh` 16 casos, sin
        casos nuevos. `shellcheck` de `reglas.sh`, `lib-kit.sh`, `verifica.sh`, `estado.sh` y
        `verifica-reglas.sh`: sin avisos.

## 3. Cierre

- [x] 3.1 `claude plugin validate --strict .`, `bash scripts/autocomprueba.sh` y
      `bash scripts/verifica.sh` del kit, en verde, con su última línea anotada aquí.

      - `✔ Validation passed`
      - `✅ kit sano — se puede publicar.`
      - `✅ verde · toolchain: Swift 6.4 · Xcode 27.0 · firmado contra el árbol verificado — no dice
        nada de otros toolchains.`
- [x] 3.2 `/kit-revisa`, con el presupuesto declarado antes de la primera ronda.

      Ronda 1, GREEN. Midió de nuevo 1.1 y 2.5 con `mide-venv.sh` y obtuvo las mismas cifras.
      `reglas.py` y `busca-duplicados.py` no usan nada que dependa de `site`. No queda ninguna
      llamada a python del kit con el proyecto como directorio actual sin `-I -S`, salvo lo
      declarado fuera de alcance. Sus observaciones:
      - El detector, con `-I`, ignora `PYTHONIOENCODING` y `PYTHONUTF8`. Con un locale que no es
        UTF-8 (`en_US.ISO8859-1`, `en_US.US-ASCII`) más `PYTHONUTF8=1` o
        `PYTHONIOENCODING=utf-8`, `HEAD` imprime el resumen y el árbol falla al imprimir `✅`
        (`UnicodeEncodeError`, código 1). No da un falso verde: `verifica.sh` lo enseña como
        «⚠️ lógica repetida (mírala, no bloquea)» y `estado.sh` dice «no reconozco el resumen». Al
        revés, con `PYTHONIOENCODING=ascii` en un locale UTF-8, `HEAD` falla y el árbol no. Con
        `LANG` UTF-8, sin `LANG` y con `LC_ALL=C`, la salida es idéntica. El escenario «su salida
        es la misma que sin `-I -S`» de `specs/deteccion-de-duplicados/spec.md` no se cumple al pie
        de la letra en ese entorno. Pendiente del owner: no se ha tocado el acuerdo.
      - Opcional, arreglado después de la ronda y solo en el banco: el caso nuevo daba por
        distinguible el entorno sin comprobarlo, y vaciaba la etiqueta aunque fallara la escritura
        del `.pth`. Ahora lleva un control: solo la vacía si, sin `-S`, el venv sí ejecuta el
        `sitecustomize.py` del proyecto; si no, dice «aquí, sin -S, tampoco se ejecuta el
        sitecustomize del proyecto». Contra el árbol pasa (31 casos); contra `HEAD`, falla solo él;
        en una copia que solo encuentra el python de Homebrew, pasa con esa etiqueta.
      - Opcional, fuera de alcance: el «Uso:» de `busca-duplicados.py:21` y el ejemplo de
        `docs/PIEZAS.md:526` siguen sin `-I -S`. Son ejemplos para correrlo a mano, no llamadas del
        kit.
- [x] 3.3 `/kit-acepta`, una ronda, ceñida a la salida de los comandos de la 1.1 y la 2.5: el
      cambio toca `scripts/`.

      ACUERDO-ROTO, por la redacción y no por el código. Los siete criterios del proposal se
      cumplen, con las cifras de la 1.1 y la 2.5 reproducidas. El diff son los seis ficheros
      acordados. Lo roto eran los dos escenarios «sin ningún `.py` en la raíz»: esa condición no
      es la que decide. Sin ningún `.py`, un `.pth` del venv con `import` ya hace distinta la
      salida, y esa diferencia es el propio arreglo. En el del detector, además, el locale
      (anotado en la 3.2). Decisión del owner (2026-12-10): se acotan los dos por escrito, con la
      frase original intacta y la condición que sí decide debajo. El código no se toca.
      Dos errores de hecho que señaló en esta lista, sin efecto sobre el código:
      - La etiqueta «NO DISTINGUE» que cita la 2.5 es la de entonces. La de hoy está en la 3.2.
      - Las seis salidas de la 2.5 no incluyen `reglas.sh` sin opción. Lo midió él: es igual.
- [x] 3.4 `rodaja.sh --cierra`, justo antes de archivar.

      Declara «Sin revisar al cerrar: 15 líneas · scripts/verifica-reglas.sh»: el control positivo
      del caso nuevo, añadido tras la ronda del revisor. Solo código de banco; el juez lo vio.
- Presupuesto del revisor: 1 ronda
- Ronda 1 del revisor: GREEN · acuerdo b33f1a94
- Ronda 1 del juez: ACUERDO-ROTO · comportamiento: no
- Sin revisar al cerrar: 15 líneas · scripts/verifica-reglas.sh
