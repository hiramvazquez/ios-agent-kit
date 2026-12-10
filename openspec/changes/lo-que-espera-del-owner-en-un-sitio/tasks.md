# Tasks

## 1. La lectura, en `lib-kit.sh`

- [ ] 1.1 `scripts/lib-kit.sh`: las expresiones de la tarea del owner y de su resultado (diseño D1
      y D2), y `tareas_del_owner <cambio>`, con `OWNER_N`, `OWNER_PENDIENTES` y `OWNER_SIN_MARCAR`
      (D5). Aplica la comparación por palabras y la regla del simulador (D3), y comprueba que
      exista el cambio de `falla → <cambio>`, activo o archivado. El comentario dice lo que no ve
      y apunta a `docs/FLUJO.md`. Verificación: `bash -n` y shellcheck en verde, y la 2.2.

## 2. `/kit-estado`, y su banco

- [ ] 2.1 `scripts/estado.sh`:
      - el bloque «Espera del owner» antes de la línea de la rama: las tareas sin contestar, con
        su cambio, número, dispositivo y motivo, y las líneas abiertas de
        `openspec/pendientes-del-owner.md`;
      - el aviso de las líneas abiertas con otro formato;
      - una sola línea cuando no hay nada;
      - «espera al owner — …» al principio de la línea del juez de cada cambio con pendientes,
        seguido de lo de hoy.

      Su cabecera: qué lee, y que ya tiene banco. Verificación: la 2.2.
- [ ] 2.2 `scripts/verifica-estado.sh`, nuevo, con `lib-banco.sh`. Lleva los casos que nombra la
      propuesta en «Cómo se prueba en el kit», cada uno con el fallo de ValetLavanderia del que
      nace en su comentario. Verificación:
      - en verde con bash 5 y con `/bin/bash` 3.2;
      - contra `HEAD:scripts/estado.sh` fallan todos menos `juez_no_espera_contestada` y
        `juez_no_espera_falla_ligada`, que fijan que no se bloquea de más. Anotar aquí las cifras.
- [ ] 2.3 `kit.conf` del kit: `paso "estado" bash scripts/verifica-estado.sh`, junto a los demás
      bancos. Verificación: `bash scripts/verifica.sh` lo corre y sale en verde.

## 3. La norma y los comandos

- [ ] 3.1 `docs/FLUJO.md`: la sección «Lo que espera del owner» (D7), con los formatos de la tarea,
      del resultado y del fichero, quién escribe cada cosa, cuándo cuenta una prueba como
      contestada y sus límites. Verificación: `grep -n 'Owner, en' docs/FLUJO.md` da la sección.
- [ ] 3.2 `commands/kit-acepta.md`: en «Cuándo se invoca», no se lanza mientras la línea del juez
      de `/kit-estado` diga «espera al owner», y se le dice al owner qué falta, con enlace a la
      sección de 3.1. `commands/kit-estado.md`: qué es el primer bloque y la línea del juez.
      Verificación: `grep -n 'espera al owner'` en los dos, y ninguno repite los formatos.
- [ ] 3.3 `commands/kit-ciclo.md`, solo «La bitácora»: un pendiente del owner no va en la `nota:`,
      va en su tarea o en el fichero, y la nota lo nombra (D8). Verificación: `git diff` de ese
      fichero solo toca esa sección.
- [ ] 3.4 `docs/PIEZAS.md`, en `estado.sh` y en la tabla de comandos, y `README.md`, en lo que queda
      en el proyecto (`openspec/pendientes-del-owner.md`). Verificación: los dos lo nombran, y
      `PIEZAS.md` ya no dice que `estado.sh` no tenga banco.

## 4. Cierre

- [ ] 4.1 `bash scripts/verifica.sh` del kit en verde, con «estado» entre sus pasos.
      Verificación: anotar aquí la última línea.
- [ ] 4.2 `claude plugin validate --strict .` y `bash scripts/autocomprueba.sh` en verde.
      Verificación: anotar aquí sus últimas líneas.

## Workflow follow-up

- `/kit-revisa`, con el presupuesto declarado antes de la primera ronda.
- `/kit-acepta`, una ronda: el cambio toca `scripts/`.
- Cerrar con `rodaja.sh --cierra`, archivar sincronizando las specs y commitear por la puerta.
- Sacar versión y empujar, solo si el owner lo pide.
