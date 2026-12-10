# Tasks

Empieza cuando `lo-que-espera-del-owner-en-un-sitio` esté archivado: usa su `tareas_del_owner`.

## 1. El cambio que espera al owner

- [ ] 1.1 `scripts/ciclo.sh`: en el recorrido, un cambio que solo espera al owner (diseño D1) no
      puede ser el en curso y va a «esperan al owner:», con sus tareas. La acción `espera-owner`
      va después de `espera-aprobación` y antes de `espera-maqueta`, si existe, y `terminado` solo sale sin ninguno. Con un en curso con
      todo hecho, la línea de debajo de `aplica` (D2). La cabecera del script, al día: acciones,
      marcas y límites. Verificación: `bash -n`, shellcheck y la 1.2.
- [ ] 1.2 `scripts/verifica-ciclo.sh`: `espera_owner_sigue_con_otro`,
      `espera_owner_con_tarea_del_agente`, `espera_owner_sin_nada_mas` y `todas_hechas_aplica`,
      cada uno con el fallo de ValetLavanderia del que nace en su comentario. El montaje `cambio`
      gana una forma de escribir tareas del owner con y sin resultado. Verificación:
      - en verde con bash 5 y con `/bin/bash` 3.2;
      - contra `HEAD:scripts/ciclo.sh` fallan `espera_owner_sigue_con_otro`,
        `espera_owner_sin_nada_mas` y `todas_hechas_aplica` (por su línea de debajo);
        `espera_owner_con_tarea_del_agente` ya pasa, porque fija que no se salta de más. Los de hoy
        siguen en verde. Anotar aquí las cifras.

## 2. La bitácora

- [ ] 2.1 `scripts/ciclo.sh`: el array de acciones (D4); `--entrada <acción> [<resto>]` (D3), que
      sale con 1 y la lista ante una acción ajena; y el aviso de la última entrada de
      `openspec/ciclo.md` (D5), debajo de la acción. Verificación: la 2.2.
- [ ] 2.2 `scripts/verifica-ciclo.sh`: `entrada_con_la_hora_del_reloj`,
      `entrada_rechaza_una_accion_desconocida`, `ultima_entrada_sin_hora`,
      `ultima_entrada_fuera_de_orden` e `historia_vieja_no_avisa`. El primero compara la hora con
      `date` del mismo minuto, o del anterior si cambió en medio, y comprueba que `--entrada` no
      cambia `git status --porcelain`. Verificación: en verde con bash 5 y 3.2, y anotar aquí
      cuáles fallan contra `HEAD`.

## 3. El PRD con secciones repetidas

- [ ] 3.1 `scripts/ciclo.sh`: con `propone <prd>`, el aviso `⚠ el PRD repite secciones:` con los
      títulos (D6). Verificación: la 3.2, y sobre una copia del PRD 13 de antes de a8b8f53 (en un
      directorio temporal, nunca en ValetLavanderia) salen sus cinco títulos.
- [ ] 3.2 `scripts/verifica-ciclo.sh`: `prd_con_secciones_repetidas`, con un PRD que repite dos
      `##` y otro que no repite nada, este con un `##` dentro de un bloque de código repetido fuera.
      Verificación: en verde, y en rojo contra `HEAD`.

## 4. El comando y la doc

- [ ] 4.1 `commands/kit-ciclo.md` (D7):
      - la acción `espera-owner`;
      - en `aplica`, el cierre sin archivar cuando solo quedan tareas del owner;
      - en `revisa-árbol`, el código de un cambio que espera;
      - en `propone`, qué hacer con el `⚠`;
      - en «La bitácora», la cabecera por `--entrada`, en una frase que no toque la que añade
        `lo-que-espera-del-owner-en-un-sitio`.

      Verificación: `grep -n 'espera-owner\|--entrada\|repite secciones' commands/kit-ciclo.md`.
- [ ] 4.2 `docs/FLUJO.md`, «En ciclo»: un cambio que espera al owner no para la serie, y la
      bitácora lleva la hora del reloj. `docs/PIEZAS.md`, `ciclo.sh`: las acciones, `--entrada`, los
      avisos y sus límites. Verificación: los dos nombran `espera-owner` y `--entrada`.

## 5. Cierre

- [ ] 5.1 `bash scripts/verifica.sh` del kit en verde, «ciclo de PRDs» incluido. Verificación:
      anotar aquí la última línea.
- [ ] 5.2 `claude plugin validate --strict .` y `bash scripts/autocomprueba.sh` en verde.
      Verificación: anotar aquí sus últimas líneas.

## Workflow follow-up

- `/kit-revisa`, con el presupuesto declarado antes de la primera ronda.
- `/kit-acepta`, una ronda: el cambio toca `scripts/`.
- Cerrar con `rodaja.sh --cierra`, archivar sincronizando las specs y commitear por la puerta.
- Sacar versión y empujar, solo si el owner lo pide.
