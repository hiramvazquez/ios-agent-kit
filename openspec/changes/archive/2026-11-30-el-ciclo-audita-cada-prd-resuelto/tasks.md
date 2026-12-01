## 1. El paso

- [x] 1.1 `scripts/ciclo.sh`: `audita` y `espera-auditoría`, con sus marcas y en su sitio del orden
      (diseño §1-§3); su cabecera, al día. Verificación: `bash -n`, shellcheck, y la 1.2.
- [x] 1.2 `scripts/verifica-ciclo.sh`: un caso por criterio de la propuesta. Verificación: en verde,
      también con `/bin/bash` 3.2; contra la versión anterior fallan los nuevos.
      - Medido: 20 de 20 con bash 5 y con `/bin/bash` 3.2. Contra `HEAD:scripts/ciclo.sh` fallan 5
        de los 8 nuevos; los otros 3 —0 altos sigue, con la línea del owner sigue, un cambio en curso
        antes— son los que fijan que el ciclo no se para de más, y la versión anterior ya los cumple.
      - Dos casos de antes (`dependencia_resuelta`, `todo_hecho`) ganan `- Auditado: … 0 altos` en
        sus PRDs resueltos: sin ella, ahora dan `audita`, que es justo lo acordado.
      - Una decisión de implementación, fijada por un caso: una `- Auditado:` cuyos altos no se leen
        cuenta como con altos y espera al owner; contarla como sin auditar volvería a pedir la misma
        auditoría en cada vuelta.
      - `espera-auditoría` nombra todos los PRDs con altos sin ver, como `audita`: una auditoría
        escribe la misma línea en varios.

## 2. El comando

- [x] 2.1 `commands/kit-ciclo.md`: qué hacer en `audita` —`/kit-audita`, la línea `- Auditado:` en
      cada PRD y la entrada de la bitácora— y en `espera-auditoría`. `docs/FLUJO.md`, donde describe
      el ciclo. Verificación: `autocomprueba.sh`.
      - Medido: `autocomprueba.sh` → «kit sano — se puede publicar».
      - La entrada `audita` de la bitácora lleva una línea por hallazgo ALTA: es lo que enseña
        `espera-auditoría`, aunque la vuelta sea en otra sesión.
      - Fuera de la lista del Impact, y por la misma razón: `docs/PIEZAS.md` describía las
        respuestas de `ciclo.sh`, la fila de `/kit-ciclo` y el «Cuándo» del auditor —«a mano»—, y
        habrían quedado falsos.
      - Para el owner, sin tocarlo: el escenario «Nada pendiente» de la spec principal
        `ciclo-de-prds` («todos archivados o aparcados → `terminado`») no dice «y auditados». Con
        este cambio, un PRD resuelto sin `- Auditado:` da `audita`, como pide el requisito nuevo.
        Ajustarlo es renegociar el acuerdo, no aplicarlo.

## 3. Cierre

- [x] 3.1 `bash scripts/verifica.sh` del kit en verde.
      - Medido: los 13 pasos en verde, «ciclo de PRDs» incluido; firmado contra el árbol verificado.
- [x] 3.2 `/kit-revisa`, con el presupuesto declarado antes de la primera ronda.
      - Ronda 1: AMBER. Lo que se hizo con cada hallazgo, al final, en la decisión del owner.
- [x] 3.3 `/kit-acepta`, una ronda (el cambio toca `scripts/`).
      - Ronda 1: DEVUELTO por un NO CUMPLIDO de prosa: el camino de error de `audita` se cerraba sin
        entrada en la bitácora, contra «Cada paso de `/kit-ciclo` SHALL añadir una entrada». Arreglado
        en `commands/kit-ciclo.md`: ese camino deja su entrada con `resultado: sin auditar: <por qué>`
        y no escribe `- Auditado:`. Sin segunda ronda del juez: es la única que se acordó.
      - Nota del juez, para el owner: `/kit-ciclo` y `docs/FLUJO.md` dejan que el agente escriba
        `- Auditoría vista por el owner:` cuando el owner se lo pide en el chat nombrando los PRDs,
        como con la aprobación; el acuerdo solo dice «que escribe el owner».
- [x] 3.4 `rodaja.sh --cierra`, justo antes de archivar.

- En curso: 2026-11-30
- Presupuesto del revisor: 1 ronda
- Ronda 1 del revisor: AMBER · acuerdo 0577a1ba
- Decisión del owner, 2026-11-30, sobre el AMBER de la ronda 1: arreglar y archivar, sin segunda ronda.
  - Hallazgo 1 (un corte entre la marca y la bitácora pierde los ALTA): en `audita`, la bitácora va
    antes que `- Auditado:`; en `espera-auditoría`, si no hay entrada con sus ALTA, se dice y se
    propone `/kit-audita`. Prosa en `commands/kit-ciclo.md`; `ciclo.sh` no cambia.
  - Opcionales: un caso de banco fija `revisa-árbol` antes de `audita` (medido: con las dos ramas
    intercambiadas en una copia, ese caso cae y los otros 20 siguen en verde); `commands/kit-audita.md`
    ya no dice que no se marca en ningún sitio.
  - Hallazgo 2 (la spec principal se contradecía): MODIFIED en el delta de los requisitos «Nada se
    aplica sin la aprobación del owner» y «La serie deja bitácora», que ahora cuentan con los PRDs
    por auditar. Renegociado por escrito: decisión del owner.
  - Opcional de los ALTA en la bitácora commiteada: se quedan, y se declara el límite en el
    comando y en `docs/PIEZAS.md`.
- Ronda 1 del juez: DEVUELTO · comportamiento: no
- Decisión del owner, 2026-11-30, sobre el DEVUELTO de la ronda 1 del juez: archivar con el arreglo
  de prosa sin segunda ronda, declarado por `--cierra`. Y la línea del owner se queda como la de
  aprobación: el agente la escribe solo cuando el owner se lo pide en el chat nombrando los PRDs.
- Sin revisar al cerrar: 39 líneas · commands/kit-audita.md, commands/kit-ciclo.md, docs/PIEZAS.md, scripts/verifica-ciclo.sh
