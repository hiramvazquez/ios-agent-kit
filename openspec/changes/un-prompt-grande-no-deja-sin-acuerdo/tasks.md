# Tasks

## 1. Antes del arreglo

- [ ] 1.1 Con `las-reglas-se-comprueban-al-escribir` ya commiteado, reproducir el fallo con el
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

## 2. El arreglo

- [ ] 2.1 `scripts/inyecta-contexto.sh`: el JSON de entrada llega a python por stdin
      (`printf '%s' "$ENTRADA" | DIGESTO="$L" python3 -c '…'`), y el programa pasa del heredoc a
      `-c`. Lo que emite no cambia. Verificación: las tres entradas de la 1.1 salen con 0 y emiten
      `UserPromptSubmit` con su `additionalContext`; una entrada de `SessionStart` de 1100000
      emite `SessionStart`; la de 6 MiB sale con 0 y declara `UserPromptSubmit`;
      `bash scripts/verifica-contexto.sh` en verde, sin casos nuevos;
      `shellcheck -x --severity=warning scripts/inyecta-contexto.sh` sin avisos. Las medidas,
      anotadas aquí.
- [ ] 2.2 `docs/PIEZAS.md`, en la sección de `inyecta-contexto.sh`: una línea que diga que lee
      entradas de cualquier tamaño, y que eso se probó dándole la entrada al script, no en una
      sesión real. Decisión del owner (2026-12-10): y que, con una que no cabe en el segundo de la
      lectura, declara `UserPromptSubmit`. Verificación: `grep -n 'cualquier tamaño'
      docs/PIEZAS.md` la da.

## 3. Cierre

- [ ] 3.1 `claude plugin validate --strict .`, `bash scripts/autocomprueba.sh` y
      `bash scripts/verifica.sh` del kit, en verde, con su última línea anotada aquí.
- [ ] 3.2 `/kit-revisa`, con el presupuesto declarado antes de la primera ronda.
- [ ] 3.3 `/kit-acepta`, una ronda, ceñida a la salida de los comandos de la 1.1 y la 2.1: el
      cambio toca `scripts/`.
- [ ] 3.4 `rodaja.sh --cierra`, justo antes de archivar.

## Workflow follow-up

- Archivar sincronizando las specs y commitear por la puerta.
- Sacar versión y empujar, solo si el owner lo pide.
