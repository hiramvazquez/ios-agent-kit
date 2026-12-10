# Tasks

## 1. Antes del arreglo

- [x] 1.1 Reproducir el fallo con el `inyecta-contexto.sh` del árbol, desde un repositorio git
      temporal con un `json.py` en la raíz que escribe un testigo, y la entrada
      `{"hook_event_name":"UserPromptSubmit","prompt":"hola"}` por tubería. Verificación: sale con
      1, sin salida, con un traceback en la de error y el testigo escrito. Anotado aquí.

      Medido el 2026-12-10 con el kit en `c1173aa`, sin cambios en el script, con
      `prueba-I.sh` en el scratchpad: código 1, sin salida, el testigo con una línea, y en la de
      error `AttributeError: module 'json' has no attribute 'dumps'` desde la línea 10 del
      programa de `-c`.

## 2. El arreglo

- [x] 2.1 `scripts/inyecta-contexto.sh`: `python3 -c` pasa a `python3 -I -c`, con una línea en el
      comentario de la llamada que diga por qué. Verificación:
      - la prueba de la 1.1 sale con 0, emite `UserPromptSubmit` con su `additionalContext`, y el
        testigo no se escribe;
      - sin el `json.py`, con entradas de `UserPromptSubmit`, de `SessionStart`, vacía y sin
        entrada (`/dev/null`), la salida es idéntica byte a byte a la del script de `HEAD`;
      - `bash scripts/verifica-contexto.sh` en verde, sin casos nuevos;
      - `shellcheck -x --severity=warning scripts/inyecta-contexto.sh` sin avisos.

      Las medidas, anotadas aquí.

      Medido el 2026-12-10 con `prueba-I.sh`, igual que la 1.1:
      - con el `json.py`: código 0, `UserPromptSubmit` con 789 caracteres de `additionalContext`,
        sin salida de error, y el testigo sin ninguna línea;
      - sin el `json.py`: 4 de 4 salidas idénticas byte a byte a las del script de `c1173aa`
        (`UserPromptSubmit`, `SessionStart`, vacía y `/dev/null`);
      - `verifica-contexto.sh`: `✅ el hook cumple los 39 casos.`, sin casos nuevos;
      - `shellcheck`: sin avisos.

      Decisión del owner (2026-12-10), después de la ronda 1 del revisor: la llamada pasa a `python3 -I -S -c`, y el
      escenario de la spec que nombraba `os.py` y `sys.py` pasa a «sin ningún `.py` en la raíz»;
      gana otro, el del `sitecustomize.py`. Lo medido con `-I -S`, debajo de lo medido con `-I`.

      Y como `-I` también ignora las variables `PYTHON*`, la prueba de locales del cambio anterior
      (`prueba-utf8.sh`, contra `6e6ac77`): 48 de 48 idénticas, el `SessionStart` con ñ y 日本
      sigue siendo `SessionStart` en los cinco entornos (`PYTHONIOENCODING=ascii` incluido), y las
      entradas grandes salen con 0 y su evento.

      Con `-I -S`, medido el 2026-12-10 con `prueba-IS.sh` en el scratchpad, contra `c1173aa`, con
      `/usr/bin/python3` (3.9.6) y el de Homebrew (3.14.6) primero en el PATH:
      - `json.py` en la raíz: con `HEAD`, código 1 y ejecutado con los dos; con el árbol, código 0,
        `UserPromptSubmit` y no ejecutado.
      - `re.py`, `enum.py` y `functools.py`: con `HEAD` y `/usr/bin/python3`, código 1 y
        ejecutados (con Homebrew no rompían); con el árbol, código 0 y no ejecutados con los dos.
      - Sin ningún `.py` en la raíz: 5 de 5 salidas idénticas a `HEAD` con cada python3
        (`UserPromptSubmit`, `SessionStart`, vacía, no JSON y `/dev/null`).
      - El venv del proyecto primero en el PATH, con un `.pth` que añade la raíz y un
        `sitecustomize.py` en ella: con el venv de `/usr/bin/python3`, `HEAD` lo ejecuta y el árbol
        no; con el de Homebrew no se ejecuta en ninguno (su python trae su propio
        `sitecustomize`). Con `-I` solo, el script del revisor lo vio ejecutarse.
      - `prueba-utf8.sh` otra vez: 48 de 48, el `SessionStart` con ñ y 日本 en los cinco entornos,
        y las grandes con 0 y su evento. `verifica-contexto.sh`: 39 casos. `shellcheck`: sin avisos.

## 3. Cierre

- [x] 3.1 `claude plugin validate --strict .`, `bash scripts/autocomprueba.sh` y
      `bash scripts/verifica.sh` del kit, en verde, con su última línea anotada aquí.

      - `✔ Validation passed`
      - `✅ kit sano — se puede publicar.`
      - `✅ verde · toolchain: Swift 6.4 · Xcode 27.0 · firmado contra el árbol verificado — no dice
        nada de otros toolchains.`
- [x] 3.2 `/kit-revisa`, con el presupuesto declarado antes de la primera ronda.

      Ronda 1, AMBER: `-I` no desactiva `site`, y con el venv del proyecto en el PATH su
      `sitecustomize.py` se ejecutaba; además, el acuerdo nombraba `os.py` y `sys.py`, que no se
      importaban. Arreglado por decisión del owner (anotada al final) con `-S` y con el acuerdo
      corregido por escrito. Ronda 2, GREEN: `-S` no cambia lo que emite el hook (168 de 168
      casos idénticos contra una copia con solo `-I`, en tres intérpretes y siete entornos), y no
      queda otro camino a código del proyecto dentro de lo que el hook controla. Sus dos
      opcionales, en el comentario de la llamada, sin tocar el código: nombra también los `.pth`,
      y declara el límite de que el intérprete es el primer `python3` del PATH.
- [x] 3.3 `/kit-acepta`, una ronda, ceñida a la salida de los comandos de la 1.1 y la 2.1: el
      cambio toca `scripts/`.

      ACEPTADO: todos los criterios y los tres escenarios cumplidos con evidencia; repitió la 1.1
      con el script de `HEAD` y corrió las tres pruebas del scratchpad. Sin arreglos después.
      Señala, fuera de alcance, que `scripts/reglas.sh:149` y `scripts/lib-kit.sh:577` llevan
      `-I` sin `-S`, y que el «Fuera de alcance» de la propuesta los da por buenos por llevar
      `-I`, algo que la ronda 1 del revisor dejó corto. Lo decide el owner.
- [x] 3.4 `rodaja.sh --cierra`, justo antes de archivar.

      Declara «Sin revisar al cerrar: 4 líneas · scripts/inyecta-contexto.sh»: el comentario de la
      llamada, con los `.pth` y el límite del intérprete, tras la ronda 2. Solo prosa.

## Workflow follow-up

- Archivar sincronizando las specs y commitear por la puerta.
- Sacar versión y empujar, solo si el owner lo pide.
- Presupuesto del revisor: 1 ronda
- Ronda 1 del revisor: AMBER · acuerdo 7e16babb
- Decisión del owner (2026-12-10), después de la ronda 1 del revisor: la llamada pasa a `python3 -I -S -c`, para que tampoco se ejecute un `sitecustomize.py` del proyecto con su venv en el PATH, y el revisor lo ve en una segunda ronda. Los módulos que nombra el acuerdo se corrigen por escrito.
- Presupuesto del revisor: 2 rondas
- Ronda 2 del revisor: GREEN · acuerdo 5de4e4f5
- Ronda 1 del juez: ACEPTADO · comportamiento: no
- Sin revisar al cerrar: 4 líneas · scripts/inyecta-contexto.sh
