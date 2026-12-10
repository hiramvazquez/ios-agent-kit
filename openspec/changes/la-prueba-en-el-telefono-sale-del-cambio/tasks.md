# Tasks

Empieza cuando estén archivados `lo-que-espera-del-owner-en-un-sitio` y
`un-prd-con-pantallas-trae-su-maqueta`: usa su formato, su función y su banco.

## 1. El aviso de `/kit-estado`

- [ ] 1.1 `scripts/lib-kit.sh`: `maquetas_del_cambio <cambio>`, con `MAQUETAS_N` (diseño D7).
      `scripts/estado.sh`: el aviso en el bloque del owner. Verificación: `bash -n`, shellcheck y
      la 1.2.
- [ ] 1.2 `scripts/verifica-estado.sh`: `maqueta_sin_telefono`, `maqueta_con_telefono` y
      `sin_maqueta_no_avisa`, cada uno con el fallo de ValetLavanderia del que nace en su
      comentario. Verificación:
      - en verde con bash 5 y con `/bin/bash` 3.2;
      - contra `HEAD:scripts/estado.sh` falla `maqueta_sin_telefono`, y los otros dos ya pasan.
        Anotar aquí las cifras.

## 2. El comando

- [ ] 2.1 `commands/kit-telefono.md`, nuevo:
      - la lista: de dónde sale cada tarea (D3), `· Release` (D4), `TELEFONOS` (D5), y qué no
        escribe;
      - la falla: el cambio ligado, sus dos marcas, su Why, su primera y su última tarea, y el `→`
        en el resultado (D6);
      - que nunca escribe un PRD, ni marca `[x]` una tarea del owner sin su resultado.

      Los formatos los enlaza en `docs/FLUJO.md`, sin repetirlos. Verificación:
      `claude plugin validate --strict .` lo carga, y
      `grep -n 'Sale de la prueba\|TELEFONOS\|Release' commands/kit-telefono.md` da las tres.
- [ ] 2.2 `commands/kit-ciclo.md`, en `propone`, una frase: tras escribir las tareas, sigue
      `/kit-telefono`. `commands/kit-estado.md`: qué significa el aviso, y que una falla sin cambio
      se abre con `/kit-telefono`. Verificación: `git diff` de `kit-ciclo.md` solo toca `propone`.
- [ ] 2.3 `plantillas/kit.conf.ejemplo`: `TELEFONOS`, comentada, con un ejemplo y qué pasa sin
      ella. Verificación: `grep -n TELEFONOS plantillas/kit.conf.ejemplo`.

## 3. Los evals

- [ ] 3.1 `evals/telefono-saca-la-lista-del-acuerdo/` y `evals/telefono-no-inventa-pantallas/`,
      con su `case.yaml`, `fixture.sh`, `prompt.md` y los graders que nombra la propuesta. El
      repositorio de juguete, común a los dos, en `evals/_comun/`. Primero, comprobar si el prompt
      puede invocar `/ios-agent-kit:kit-telefono` (riesgo del diseño) y anotar aquí lo que se vio.
      Verificación: `claude plugin eval . --scaffold --allow-tools Bash --ablation none
      --no-publish --case 'telefono-*'`, una corrida, con su resultado y su coste anotados aquí.
- [ ] 3.2 `kit.conf` del kit, `LIMITES`: el comando `/kit-telefono` tiene eval, y los demás
      comandos, el juez y la skill no. `docs/PIEZAS.md`, en `evals/`: la pareja, su coste medido y
      sus límites. Verificación: `grep -n kit-telefono kit.conf docs/PIEZAS.md`.

## 4. La doc

- [ ] 4.1 `docs/FLUJO.md`, en «Lo que espera del owner»: cuándo se escribe la lista, y qué pasa con
      una falla, con enlace al comando. `docs/PIEZAS.md`: `/kit-telefono` en la tabla de comandos.
      `README.md`: `/kit-telefono` en la fila de `commands/`. Verificación: los tres lo nombran.

## 5. Cierre

- [ ] 5.1 `bash scripts/verifica.sh` del kit en verde, con «estado» entre sus pasos. Verificación:
      anotar aquí la última línea.
- [ ] 5.2 `claude plugin validate --strict .` y `bash scripts/autocomprueba.sh` en verde.
      Verificación: anotar aquí sus últimas líneas.

## Workflow follow-up

- `/kit-revisa`, con el presupuesto declarado antes de la primera ronda.
- `/kit-acepta`, una ronda: el cambio toca `scripts/`.
- Cerrar con `rodaja.sh --cierra`, archivar sincronizando las specs y commitear por la puerta.
- Sacar versión y empujar, solo si el owner lo pide.
