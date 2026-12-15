# Tasks

Empieza cuando `lo-que-espera-del-owner-en-un-sitio` esté archivado: usa su `tareas_del_owner`.

## 1. El cambio que espera al owner

- [x] 1.1 `scripts/ciclo.sh`: en el recorrido, un cambio que solo espera al owner (diseño D1) no
      puede ser el en curso y va a «esperan al owner:», con sus tareas. La acción `espera-owner`
      va después de `espera-aprobación` y antes de `espera-maqueta`, si existe, y `terminado` solo sale sin ninguno. Con un en curso con
      todo hecho, la línea de debajo de `aplica` (D2). La cabecera del script, al día: acciones,
      marcas y límites. Verificación: `bash -n`, shellcheck y la 1.2.
      - Hecho: `bash -n` con 5.3.20 y con `/bin/bash` 3.2.57, y shellcheck, limpios. Con aprobaciones
        pendientes manda `espera-aprobación` y la lista de los que esperan sale debajo, como dice D1
        (medido a mano, con un `[x]` del owner sin resultado y un `[ ] Owner:` sin dispositivo).
- [x] 1.2 `scripts/verifica-ciclo.sh`: `espera_owner_sigue_con_otro`,
      `espera_owner_con_tarea_del_agente`, `espera_owner_sin_nada_mas` y `todas_hechas_aplica`,
      cada uno con el fallo de ValetLavanderia del que nace en su comentario. El montaje `cambio`
      gana una forma de escribir tareas del owner con y sin resultado. Verificación:
      - en verde con bash 5 y con `/bin/bash` 3.2;
      - contra `HEAD:scripts/ciclo.sh` fallan `espera_owner_sigue_con_otro`,
        `espera_owner_sin_nada_mas` y `todas_hechas_aplica` (por su línea de debajo);
        `espera_owner_con_tarea_del_agente` ya pasa, porque fija que no se salta de más. Los de hoy
        siguen en verde. Anotar aquí las cifras.
      - Hecho: `cambio` gana `todas` (sus tareas del agente, todas cerradas) y, a su lado, `owner`
        escribe la prueba del owner con o sin resultado. 45 de 45 con bash 5 y con 3.2. Contra `HEAD`,
        con los dos bash, 37 de 45: fallan los tres que se esperaban, y `espera_owner_con_tarea_del_agente`
        pasa. Los 35 de antes, en verde.

## 2. La bitácora

- [x] 2.1 `scripts/ciclo.sh`: el array de acciones (D4); `--entrada <acción> [<resto>]` (D3), que
      sale con 1 y la lista ante una acción ajena; y el aviso de la última entrada de
      `openspec/ciclo.md` (D5), debajo de la acción. Verificación: la 2.2.
      - Hecho. El array lleva también `cierra-auditoría`: la da `ciclo.sh` desde
        `las-auditorias-saben-cuando-parar`, archivado después de escribir esta propuesta, y D4 son
        «las que da `ciclo.sh`». `espera-maqueta` y `aprueba` no, porque aún no existen.
      - `--entrada terminado`, sin resto, da `## <fecha> <hora> · terminado`: el aviso acepta la
        cabecera con o sin ` · <resto>`, y la acción es lo que va hasta el primer ` · `.
      - Medido sobre una copia de la bitácora de ValetLavanderia, tomando cada una de sus 130 entradas
        como la última: 27 avisos, iguales con bash 5 y 3.2 —16 sin hora; 9 de acción, «acuerdo» ×7,
        «aprueba» y «fuera del ciclo»; y los dos pares fuera de orden—. Con la bitácora entera, ninguno.
- [x] 2.2 `scripts/verifica-ciclo.sh`: `entrada_con_la_hora_del_reloj`,
      `entrada_rechaza_una_accion_desconocida`, `ultima_entrada_sin_hora`,
      `ultima_entrada_fuera_de_orden` e `historia_vieja_no_avisa`. El primero compara la hora con
      `date` del mismo minuto, o del anterior si cambió en medio, y comprueba que `--entrada` no
      cambia `git status --porcelain`. Verificación: en verde con bash 5 y 3.2, y anotar aquí
      cuáles fallan contra `HEAD`.
      - Hecho: en verde con los dos bash. Contra `HEAD` fallan los cuatro primeros, y
        `historia_vieja_no_avisa` pasa: `HEAD` no avisa de nada.

## 3. El PRD con secciones repetidas

- [x] 3.1 `scripts/ciclo.sh`: con `propone <prd>`, el aviso `⚠ el PRD repite secciones:` con los
      títulos (D6). Verificación: la 3.2, y sobre una copia del PRD 13 de antes de a8b8f53 (en un
      directorio temporal, nunca en ValetLavanderia) salen sus cinco títulos.
      - Hecho: la copia de `a8b8f53^` da sus cinco `##`, y la de `a8b8f53`, ninguno; los 30 PRDs de
        hoy, ninguno. El repetido lo saca el propio `awk` al verlo por segunda vez, y no
        `sort | uniq -d` como dice D6: es el mismo conjunto, en el orden del PRD.
- [x] 3.2 `scripts/verifica-ciclo.sh`: `prd_con_secciones_repetidas`, con un PRD que repite dos
      `##` y otro que no repite nada, este con un `##` dentro de un bloque de código repetido fuera.
      Verificación: en verde, y en rojo contra `HEAD`.
      - Hecho: en verde con los dos bash, y en rojo contra `HEAD`. Los dos PRDs llevan además un
        `### Criterios` repetido, que no avisa.

## 4. El comando y la doc

- [x] 4.1 `commands/kit-ciclo.md` (D7):
      - la acción `espera-owner`;
      - en `aplica`, el cierre sin archivar cuando solo quedan tareas del owner;
      - en `revisa-árbol`, el código de un cambio que espera;
      - en `propone`, qué hacer con el `⚠`;
      - en «La bitácora», la cabecera por `--entrada`, en una frase que no toque la que añade
        `lo-que-espera-del-owner-en-un-sitio`.

      Verificación: `grep -n 'espera-owner\|--entrada\|repite secciones' commands/kit-ciclo.md`.
      - Hecho: el `grep` da las líneas 35, 37, 104, 176 y 182. La parada de `propone` deja su
        entrada, como cualquier paso, con `resultado: sin proponer: repite secciones`, que entra en
        la lista de resultados junto a `espera al owner: <tareas>`.
- [x] 4.2 `docs/FLUJO.md`, «En ciclo»: un cambio que espera al owner no para la serie, y la
      bitácora lleva la hora del reloj. `docs/PIEZAS.md`, `ciclo.sh`: las acciones, `--entrada`, los
      avisos y sus límites. Verificación: los dos nombran `espera-owner` y `--entrada`.
      - Hecho: los dos los nombran. FLUJO dice además, en la fase 1, que un PRD con títulos
        repetidos no se propone, y que una prueba escrita a la antigua deja la serie esperando, como
        hoy (el riesgo que el diseño manda decir ahí).

## 5. Cierre

- [x] 5.1 `bash scripts/verifica.sh` del kit en verde, «ciclo de PRDs» incluido. Verificación:
      anotar aquí la última línea.
      - Hecho, con bash 5.3.20 y «✅ ciclo de PRDs»: «✅ verde · toolchain: Swift 6.4 · Xcode 27.0 ·
        firmado contra el árbol verificado — no dice nada de otros toolchains.»
- [x] 5.2 `claude plugin validate --strict .` y `bash scripts/autocomprueba.sh` en verde.
      Verificación: anotar aquí sus últimas líneas.
      - Hecho: «✔ Validation passed» y «✅ kit sano — se puede publicar.»

## 6. Tras la ronda 1 del revisor (RED)

Decisión del owner del 2026-12-15, en `proposal.md`. Sin casos de banco: nacen de la revisión, no de
un fallo de un proyecto.

- [x] 6.1 `scripts/ciclo.sh`: un cambio que vuelve del owner con todo hecho cede el turno a otro
      empezado, y al código sin commitear si alguno espera al owner. Cabecera y `docs/PIEZAS.md`, al
      día; el delta de spec gana el requisito «Un cambio que vuelve del owner no quita el turno».
      Verificación: los casos del revisor, con los dos bash, y el banco.
      - Hecho. Con 2b contestado y todo hecho, la primera línea es, con 5.3.20 y con 3.2.57:
        - 2c a medias con su código stageado (el RED): `aplica pedidos-2c`; antes, `aplica pedidos-2b`;
        - 2c con todo hecho, sin pruebas del owner y sin commitear: `aplica pedidos-2c`;
        - 2c esperando al owner con su código sin commitear: `revisa-árbol`; commiteado, `aplica pedidos-2b`;
        - solo 2b, con código sin commitear y nadie esperando: `aplica pedidos-2b`, como antes.
      - Banco: 45 de 45 con los dos bash.
- [x] 6.2 `commands/kit-ciclo.md`: en `revisa-árbol`, el código de un cambio que espera hace lo que
      falte de los pasos 2 a 4 de `aplica` antes del commit, con su RED arreglado y revisado otra
      vez; y en `aplica`, que ese tramo vuelve como `revisa-árbol`. `docs/FLUJO.md`: el que vuelve
      sale en cuanto no haya otro a medias. Verificación: leerlo.
      - Hecho.

## 7. Tras la ronda 2 del revisor (RED)

Decisión del owner del 2026-12-15, la segunda en `proposal.md`, y D9 en `design.md`. Tampoco aquí
hay casos de banco nuevos.

- [x] 7.1 `scripts/ciclo.sh`: la marca `- Espera al owner:`, leída de `HEAD`, en vez de la regla de
      D8; cabecera, `docs/PIEZAS.md` y el requisito del delta, al día. Verificación: los casos de las
      dos rondas, con los dos bash, y el banco.
      - Hecho. Con 2b de vuelta y su marca en `HEAD`, la primera línea es, con 5.3.20 y 3.2.57:
        - 2c a medias con su código stageado (el RED de la ronda 1): `aplica pedidos-2c`;
        - 2c con todo hecho, sin owner y sin commitear: `aplica pedidos-2c`;
        - 2c con su prueba del owner contestada a mitad, o antes del commit (el RED de la ronda 2):
          `aplica pedidos-2c`; y con 2b aún esperando, también;
        - 2c esperando sin marca, con su código sin commitear: `revisa-árbol`; commiteado con su
          marca, `aplica pedidos-2b`;
        - solo 2b, con código sin commitear: `aplica pedidos-2b`, como antes;
        - 2b esperando, con la marca escrita sin commitear y código sucio: `revisa-árbol`.
      - Banco: 45 de 45 con los dos bash. La marca se lee con un `grep` sin `-q`, que con `pipefail`
        cortaría la tubería.
- [x] 7.2 `commands/kit-ciclo.md`: la marca, en el commit del cambio que espera; y la línea «todas
      sus tareas hechas», que no dice verificado ni revisado: fuera de un cambio que vuelve del owner,
      se sigue por el 2 (el AMBER de la ronda 2). Verificación: leerlo.
      - Hecho.

## 8. Tras la ronda 3 del revisor (RED)

Decisión del owner del 2026-12-15, la tercera en `proposal.md`, y D10 en `design.md`. Sin casos de
banco nuevos.

- [x] 8.1 `scripts/ciclo.sh`: vuelve del owner solo con todo hecho, y la marca cuenta con las tareas
      del agente como en `HEAD`; cabecera, `docs/PIEZAS.md` y el requisito del delta, al día.
      Verificación: los casos de las tres rondas, con los dos bash, y el banco.
      - Hecho. Los 13 casos de las tres rondas dan lo esperado con 5.3.20 y 3.2.57. Los de la ronda 3,
        con 2c ya esperado con su marca y reabierto por una falla:
        - con la 3.1 abierta y su código sin commitear, con 2b esperando o de vuelta: `aplica
          pedidos-2c` (la versión de la ronda 3 daba `aplica pedidos-2b` con 2b de vuelta);
        - con la 3.1 cerrada y esperando otra vez, sin commitear: `revisa-árbol` (antes, `aplica
          pedidos-2b`); commiteado con su `tasks.md`, `aplica pedidos-2b`.
      - Los de las rondas 1 y 2 y los de 7.1, sin cambios. Banco: 45 de 45 con los dos bash.
- [x] 8.2 `commands/kit-ciclo.md`: una marca de una espera anterior vale con su `tasks.md` en el
      commit, y una falla arreglada en el mismo cambio entra como tarea del agente. Verificación:
      leerlo.
      - Hecho.

## 9. Tras la ronda 4 del revisor (RED)

Decisión del owner del 2026-12-15, la cuarta en `proposal.md`, y D11 en `design.md`: se revoca la
decisión 6. Deshace lo de 6.1, 7.1 y 8.1 en `scripts/ciclo.sh`.

- [x] 9.1 `scripts/ciclo.sh`: fuera la marca `- Espera al owner:` y el turno del que vuelve del
      owner; mientras uno espera al owner no se aplica uno sin empezar, que sale en «bloqueados:».
      `scripts/verifica-ciclo.sh`: `espera_owner_sigue_con_otro` pasa a
      `espera_owner_no_empieza_otro`. Cabecera, `docs/PIEZAS.md` y el delta, al día. Verificación:
      el banco con los dos bash, y el caso nuevo contra la versión de la ronda 4.
      - Hecho. Banco: 45 de 45 con 5.3.20 y con 3.2.57. Contra la versión de la ronda 4 falla solo
        `espera_owner_no_empieza_otro`, que allí daba `aplica` sobre el otro.
- [x] 9.2 `commands/kit-ciclo.md` y `docs/FLUJO.md`: mientras espera no se empieza otro; fuera la
      marca. Verificación: leerlo, y `grep` sin restos de la marca ni de «sigue con otro» en
      `commands/`, `docs/` y `scripts/`.
      - Hecho: el `grep` no da nada.

## 10. Tras la ronda 5 del revisor (AMBER)

Decisión del owner del 2026-12-15, la quinta en `proposal.md`, y D12 en `design.md`.

- [x] 10.1 `scripts/ciclo.sh`: `revisa-árbol` también con `openspec/changes/archive/` u
      `openspec/specs/` sin commitear; cabecera y límite al día. `scripts/verifica-ciclo.sh`:
      `archiva` commitea, como un proyecto. El delta gana el requisito modificado. Verificación:
      el banco con los dos bash, contra `HEAD`, y los montajes de la ronda 5.
      - Hecho. Sin commitear en `archiva`, 23 de 45 casos fallaban, todos con archivados sueltos.
        Commiteando: 45 de 45 con 5.3.20 y con 3.2.57, y contra `HEAD` fallan los mismos 8.
      - Montajes de la ronda 5, con los dos bash: F5 da `revisa-árbol` con el archivado y la spec
        listados. Tras commitearlos con su PRD, `aplica pedidos-2d`; commiteando solo el archivado,
        `audita docs/prd/PRD1.md`, que es lo que toca (medido por el revisor en la ronda 6). F1 a F4, F6 y F7 dan lo mismo que antes:
        lo suyo es de prosa.
      - Hoy ni ValetLavanderia, leído sin bloqueos, ni el kit tienen nada sin commitear en esas
        rutas: la comprobación nueva no salta en ninguno.
- [x] 10.2 `commands/kit-ciclo.md` y `docs/FLUJO.md`: la falla se arregla con una tarea del agente,
      aparcar uno que ya esperó para la serie, y con código sin commitear se sigue por el 2. Los
      opcionales: el objetivo revocado en `design.md`, `espera-aprobación` antes de `espera-owner` en
      FLUJO, y la historia fuera del comentario del banco. Verificación: leerlo.
      - Hecho. Queda para `un-prd-con-pantallas-trae-su-maqueta`, que es otro acuerdo: su `design.md`
        cita «bloqueados por una dependencia:», que ahora es «bloqueados:».

## 11. Tras la ronda 6 del revisor (AMBER)

Sin decisión nueva: es prosa, dentro del presupuesto.

- [x] 11.1 `commands/kit-ciclo.md` y `docs/FLUJO.md`: la tarea del arreglo de una falla lleva la
      fecha de su resultado, y con ella ya cerrada solo se espera la prueba nueva, sin añadir otra
      en cada vuelta. La parada al aparcar uno que ya esperó es de esa vuelta: dicho en `/kit-ciclo`
      y en FLUJO, y límite en `scripts/ciclo.sh` y `docs/PIEZAS.md`. La cabecera de `revisa-árbol`
      nombra el archivado. Verificación: leerlo; el banco, sin cambios de código.
      - Hecho. En G1, la falla del 2026-12-10 con su `- [x] 3.1` cerrada, la prosa ya no pide otra
        tarea.

## Workflow follow-up

- `/kit-revisa`, con el presupuesto declarado antes de la primera ronda.
- `/kit-acepta`, una ronda: el cambio toca `scripts/`.
- Cerrar con `rodaja.sh --cierra`, archivar sincronizando las specs y commitear por la puerta.
- Sacar versión y empujar, solo si el owner lo pide.

- Presupuesto del revisor: 1 ronda
- Ronda 1 del revisor: RED · acuerdo 3f7b8f39
- Presupuesto del revisor: 2 rondas · decisión del owner, 2026-12-15: arreglar el RED (dos cambios empezados a la vez) y el AMBER (un corte antes de revisar) y que el revisor mire esos arreglos
- Ronda 2 del revisor: RED · acuerdo 05ccf9b5
- Presupuesto del revisor: 3 rondas · decisión del owner, 2026-12-15: sustituir la regla de D8 por una marca commiteada, «- Espera al owner:», y que el revisor mire ese arreglo
- Ronda 3 del revisor: RED · acuerdo 703123c3
- Presupuesto del revisor: 4 rondas · decisión del owner, 2026-12-15: remendar la marca, que cuente solo con todo hecho y con las tareas del agente como en HEAD, y que el revisor mire ese arreglo
- Ronda 4 del revisor: RED · acuerdo 45c9d000
- Presupuesto del revisor: 5 rondas · decisión del owner, 2026-12-15: revocar la decisión 6 —mientras un cambio espera al owner no se empieza otro—, quitar la marca y D8-D10, y que el revisor mire esa resta
- Ronda 5 del revisor: AMBER · acuerdo 2fb748d4
- Presupuesto del revisor: 6 rondas · decisión del owner, 2026-12-15: arreglar el AMBER de la ronda 5 —1, 2 y 4 en la prosa, y el 3 en ciclo.sh: revisa-árbol con un archivado sin commitear— y que el revisor mire ese arreglo
- Ronda 6 del revisor: AMBER · acuerdo 26d73c58
- Ronda 1 del juez: ACEPTADO · comportamiento: no
- Sin revisar al cerrar: 30 líneas · commands/kit-ciclo.md, docs/FLUJO.md, docs/PIEZAS.md, scripts/ciclo.sh
