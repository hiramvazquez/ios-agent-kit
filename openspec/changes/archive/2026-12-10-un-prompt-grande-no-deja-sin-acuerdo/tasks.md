# Tasks

## 1. Antes del arreglo

- [x] 1.1 Con `las-reglas-se-comprueban-al-escribir` ya commiteado, reproducir el fallo con el
      `inyecta-contexto.sh` del árbol, en un repositorio git temporal y con la entrada por stdin:

      ```bash
      python3 -c 'import json,sys; print(json.dumps({"hook_event_name":"UserPromptSubmit","prompt":"x"*int(sys.argv[1])}))' 1100000 \
        | bash scripts/inyecta-contexto.sh; echo "código $?"
      ```

      Verificación: con 900000 sale con 0 y emite `additionalContext`; con 1100000 y con 2000000
      sale con 126, sin salida y con `Argument list too long` en la salida de error. Los tres
      resultados, anotados aquí.

      Decisión del owner (2026-12-10): también con 6291456 (6 MiB), que no cabe en el segundo de
      la lectura: sale con 0 y declara `UserPromptSubmit`. Anotado aquí con los otros.

      Medido el 2026-12-10 con el kit en `6e6ac77`, sin cambios en `scripts/`, desde un
      repositorio git vacío del scratchpad:
      - 900000, `UserPromptSubmit`: código 0, emite `UserPromptSubmit` con 784 caracteres de
        `additionalContext`.
      - 1100000, `UserPromptSubmit`: código 126, sin salida, y en la de error `line 160:
        /opt/homebrew/bin/python3: Argument list too long`.
      - 2000000, `UserPromptSubmit`: lo mismo, código 126.
      - 6291456, `UserPromptSubmit`: código 0, emite `UserPromptSubmit` con sus 784 caracteres. La
        entrada no cabe en el segundo y la lectura queda vacía; el `BrokenPipeError` que sale es
        del `python3` que genera la entrada, al que el hook deja de leer.
      - 1100000, `SessionStart`: código 126, `Argument list too long`.

## 2. El arreglo

- [x] 2.1 `scripts/inyecta-contexto.sh`: el JSON de entrada llega a python por stdin
      (`printf '%s' "$ENTRADA" | DIGESTO="$L" python3 -c '…'`), y el programa pasa del heredoc a
      `-c`. Lo que emite no cambia. Verificación: las tres entradas de la 1.1 salen con 0 y emiten
      `UserPromptSubmit` con su `additionalContext`; una entrada de `SessionStart` de 1100000
      emite `SessionStart`; la de 6 MiB sale con 0 y declara `UserPromptSubmit`;
      `bash scripts/verifica-contexto.sh` en verde, sin casos nuevos;
      `shellcheck -x --severity=warning scripts/inyecta-contexto.sh` sin avisos. Las medidas,
      anotadas aquí.

      Medido el 2026-12-10 con el arreglo, igual que la 1.1:
      - `UserPromptSubmit` con 900000, 1100000, 2000000 y 6291456: código 0, emite
        `UserPromptSubmit` con 784 caracteres de `additionalContext`, sin salida de error.
      - `SessionStart` con 1100000 y con 2000000: código 0, emite `SessionStart`.
      - Lo que emite no cambia: con entradas normales de los dos eventos, vacía, no JSON, `{}` y
        sin entrada (`/dev/null`), la salida es idéntica byte a byte a la del script de `6e6ac77`.
      - `verifica-contexto.sh`: `✅ el hook cumple los 39 casos.`, sin casos nuevos.
      - `shellcheck`: sin avisos.

      Tras la ronda 1 del revisor, por decisión del owner (anotada al final): python lee la entrada
      en bytes y la decodifica en UTF-8, porque `sys.stdin.read()` seguía el locale y, con
      `PYTHONIOENCODING=ascii` o `LC_ALL=ja_JP.eucJP`, un `SessionStart` con `cwd` «/tmp/caña 日本»
      se declaraba `UserPromptSubmit`. Medido con `prueba-utf8.sh` en el scratchpad:
      - ese `SessionStart`, con `PYTHONIOENCODING=ascii`, `LC_ALL=ja_JP.eucJP`, `ja_JP.SJIS`,
        `C` y sin nada: `SessionStart` en `HEAD` y en el árbol;
      - 11 entradas (normales, con ñ y 日本, vacía, no JSON, `{}`, `[]`, `null`, BOM, CRLF) y
        `/dev/null`, en 4 entornos: 48 de 48 idénticas byte a byte a `6e6ac77`;
      - las grandes de arriba, otra vez: todas con 0 y su evento, sin salida de error.

      Tras la ronda 2 del revisor, por decisión del owner (anotada al final): el `📌` del programa
      de python va como `\U0001f4cc`. El programa viaja en `-c`, y en Linux python lee los
      argumentos con el locale: con uno como `ja_JP.EUC-JP`, el emoji haría que python no
      arrancara (hipótesis del revisor, no reproducida: aquí no hay Linux). Comprobado:
      - el programa entre las comillas de `-c` no tiene ningún carácter no ASCII (antes, solo
        el `📌`);
      - `prueba-utf8.sh` otra vez: 48 de 48 idénticas byte a byte a `6e6ac77`, el `📌` de la
        salida incluido; el `SessionStart` con ñ y 日本 en los cinco entornos; las grandes, igual;
      - `verifica-contexto.sh`: `✅ el hook cumple los 39 casos.`
- [x] 2.2 `docs/PIEZAS.md`, en la sección de `inyecta-contexto.sh`: una línea que diga que lee
      entradas de cualquier tamaño, y que eso se probó dándole la entrada al script, no en una
      sesión real. Decisión del owner (2026-12-10): y que, con una que no cabe en el segundo de la
      lectura, declara `UserPromptSubmit`. Verificación: `grep -n 'cualquier tamaño'
      docs/PIEZAS.md` la da.

      `docs/PIEZAS.md:230`: «**Lee entradas de cualquier tamaño:** …», en la sección de
      `inyecta-contexto.sh`, con lo de más de unos 2,5 MiB y que se probó solo con el script.

## 3. Cierre

- [x] 3.1 `claude plugin validate --strict .`, `bash scripts/autocomprueba.sh` y
      `bash scripts/verifica.sh` del kit, en verde, con su última línea anotada aquí.

      - `✔ Validation passed`
      - `✅ kit sano — se puede publicar.`
      - `✅ verde · toolchain: Swift 6.4 · Xcode 27.0 · firmado contra el árbol verificado — no dice
        nada de otros toolchains.`
- [x] 3.2 `/kit-revisa`, con el presupuesto declarado antes de la primera ronda.

      Dos rondas, las dos AMBER (anotadas al final). La 1 encontró la lectura de la entrada con el
      locale; la 2 confirmó ese arreglo —88 salidas idénticas a `HEAD` en 11 entornos de macOS y
      dos python3— y encontró el `📌` en `-c`. Ese último arreglo no lo ha visto ningún revisor, por
      decisión del owner: se declara con `rodaja.sh --cierra` (tarea 3.4).
- [x] 3.3 `/kit-acepta`, una ronda, ceñida a la salida de los comandos de la 1.1 y la 2.1: el
      cambio toca `scripts/`.

      ACEPTADO: todos los criterios cumplidos con evidencia. Rehízo la 1.1 contra el script de
      `HEAD` y el del árbol, y probó además `SessionStart` con 2400000 y 2621440 (declara
      `SessionStart`) y con 4000000 (declara `UserPromptSubmit`). Sin arreglos después.
- [x] 3.4 `rodaja.sh --cierra`, justo antes de archivar.

      Declara «Sin revisar al cerrar: 7 líneas · scripts/inyecta-contexto.sh»: el `\U0001f4cc` y
      su comentario, por decisión del owner.

## Workflow follow-up

- Archivar sincronizando las specs y commitear por la puerta.
- Sacar versión y empujar, solo si el owner lo pide.
- Presupuesto del revisor: 1 ronda
- Ronda 1 del revisor: AMBER · acuerdo 7f52f5ab
- Decisión del owner (2026-12-10), después de la ronda 1 del revisor: se arregla la lectura de la entrada para que sea UTF-8 sea cual sea el entorno, y el revisor lo ve en una segunda ronda. Lo del `json.py` en la raíz, que ya pasaba antes, va en un cambio aparte.
- Presupuesto del revisor: 2 rondas
- Ronda 2 del revisor: AMBER · acuerdo 7f52f5ab
- Decisión del owner (2026-12-10), después de la ronda 2 del revisor: el 📌 del programa de python se escribe como `\U0001f4cc`, para que el programa que va en `-c` sea ASCII puro en cualquier locale. Se aplica sin otra ronda y se declara con `rodaja.sh --cierra`.
- Ronda 1 del juez: ACEPTADO · comportamiento: no
- Sin revisar al cerrar: 7 líneas · scripts/inyecta-contexto.sh
