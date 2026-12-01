## 1. La firma

- [x] 1.1 `scripts/verifica.sh`: `paso_externo`, `--externos`, `.agent-kit/externos.txt` y la línea
      `externos:` en la cabecera y el informe (diseño §1-§3). Verificación: `bash -n`, shellcheck,
      y la 1.2.
      - `paso` y `paso_externo` comparten `corre_paso`, el cuerpo de siempre: la firma de siempre
        hace `paso` = corre y `paso_externo` = cuenta; `--externos`, `paso` mudo y `paso_externo`
        = cuenta y corre. Sin copia del cuerpo; el pipeline de duplicados de bash no da nada nuevo.
      - `--externos` sin ningún `paso_externo` sale con 3, «nada que mirar», y no apunta nada.
      - La huella de `externos.txt` es la de antes de ejecutar los pasos: el árbol que vieron.
      - Límite declarado en la cabecera del script y en PIEZAS: `--externos` corre
        `verificaciones()` con `paso` mudo, así que lo que haga fuera de un `paso` se ejecuta.
- [x] 1.2 `scripts/verifica-salidas.sh`: un caso por criterio de la propuesta. Verificación: en
      verde, también con `/bin/bash` 3.2; contra la versión anterior fallan los nuevos.
      - Medido: 123 de 123 con bash 5 y con `/bin/bash` 3.2. Contra `HEAD:scripts/verifica.sh`
        fallan 8 de los 10 nuevos; los otros 2 —sin `paso_externo` no hay línea, y la verificación
        de siempre no ejecuta el externo— la versión anterior también los cumple: sin
        `paso_externo` definido, la línea de `kit.conf` falla sin parar nada.

## 2. Quien lo lee

- [x] 2.1 `agents/reviewer.md` y `agents/aceptacion.md`: la línea `externos:` del informe, y decirlo
      cuando haya pasos sin ejecutar sobre este árbol.
      - Los dos, en su «Entrada»: si la línea no dice «verde, sobre este árbol», lo nombran. El
        juez añade que un criterio que dependa de esos pasos no tiene evidencia de este árbol.
- [x] 2.2 `plantillas/kit.conf.ejemplo`: un `paso_externo` comentado. Verificación: «variables
      pegadas», en verde.
      - En el bloque Swift, comentado con su explicación; en el KMP, con `##`, para que el `sed`
        que activa ese bloque no lo active a él: apunta a un script que el proyecto no tiene.
- [x] 2.3 `docs/PIEZAS.md` y `docs/FLUJO.md`, donde describen la firma.

## 3. Cierre

- [x] 3.1 `bash scripts/verifica.sh` del kit en verde.
      - Medido: los 13 pasos en verde y firmado; sin `paso_externo` en el `kit.conf` del kit, su
        cabecera no lleva `externos:`. `autocomprueba.sh` «kit sano»; `validate --strict` pasa.
- [x] 3.2 `/kit-revisa`, con el presupuesto declarado antes de la primera ronda.
      - Cuatro rondas: RED, AMBER, RED, AMBER; presupuesto 1 → 4 por decisiones del owner. Lo que se
        hizo con cada una, abajo.
- [x] 3.3 `/kit-acepta`, una ronda (el cambio toca `scripts/`).
      - Ronda 1: ACEPTADO, los siete criterios y los tres escenarios con evidencia. Opcionales
        suyos, sin tocar: el banco comprueba «última vez » pero no la fecha que va detrás, y el
        `resumen` del banco atribuye los rojos conocidos a `la-firma-solo-vale-por-lo-que-vio`.
- [x] 3.4 `rodaja.sh --cierra`, justo antes de archivar.

- En curso: 2026-11-30
- Presupuesto del revisor: 1 ronda
- Ronda 1 del revisor: RED · acuerdo e9dce40b
- Presupuesto del revisor: 2 rondas · decisión del owner, 2026-11-30: arreglar el RED (`MODO` en `kit.conf` hacía firmar en verde a `--externos`) y el AMBER (el árbol que cambia durante los pasos externos) de la ronda 1, y pasar una segunda ronda
- Arreglos de la ronda 1 (RED), por decisión del owner:
  - El RED, en su causa: el modo se miraba antes y después de cargar `kit.conf`, y una variable
    `MODO` suya lo cambiaba a medias. Ahora se llama `KIT_MODO_VERIFICA` y es `readonly`: si
    `kit.conf` la asigna, bash lo rechaza y el modo no cambia (probado con bash 5 y 3.2).
  - El AMBER: `--externos` toma la foto también al acabar; si difiere, o no se pudo tomar, apunta
    una huella que no cuadra con ningún árbol, avisa, y la firma dice «sobre otro árbol».
  - Casos de banco: `MODO` en `kit.conf` no hace firmar a `--externos` y `--comprueba` no
    encuentra firma; `--externos` no ejecuta los `paso` de siempre; un externo que cambia el
    árbol, con el árbol devuelto a como estaba, da «sobre otro árbol». Medido: 127 de 127 con bash
    5 y 3.2; contra la versión de la ronda 1 fallan 3 de los 4; el de los `paso` de siempre falla
    contra una copia con `paso` sin mudo en `--externos`, que es lo que fija.
  - `docs/PIEZAS.md`: lo que apunta `--externos` si el árbol cambia.

- Ronda 2 del revisor: AMBER · acuerdo e9dce40b
- Presupuesto del revisor: 3 rondas · decisión del owner, 2026-12-01: arreglar el AMBER 1 de la ronda 2 (`corre_paso` definido en `kit.conf` hacía firmar en verde), declarar el 2 (`--informe` no ve un `--externos` posterior hasta la siguiente verificación) y pasar una tercera ronda
- Arreglos de la ronda 2 (AMBER), por decisión del owner:
  - Hallazgo 1, en su causa: `corre_paso`, `paso`, `paso_externo` y el contador `EXTERNOS` se
    definen después de cargar `kit.conf`, así que una función o una variable suya con esos nombres
    no cambia cómo se ejecuta un paso. Ninguno de los cuatro `kit.conf` reales llama a `paso` al
    cargarse ni lo redefine (comprobado). Caso de banco: un `corre_paso` y un `EXTERNOS=1` del
    proyecto con un test en rojo dan rojo y ninguna línea `externos:`. Medido: 129 de 129 con bash
    5 y 3.2; contra la versión de la ronda 2 fallan los 2 nuevos.
  - Hallazgo 2, declarado: la línea `externos:` se escribe al firmar, así que un `--externos`
    posterior en rojo no se ve en `--informe` hasta la verificación siguiente. Es lo acordado
    («la siguiente verificación lo dice»); el límite, en `docs/PIEZAS.md`.
  - Opcional 4 (ningún caso fija el `readonly`): sin tocar; el caso de `MODO` fija el nombre propio,
    que es lo que tapa el accidente probable.

- Ronda 3 del revisor: RED · acuerdo e9dce40b
- Presupuesto del revisor: 4 rondas · decisión del owner, 2026-12-01: tras el RED de la ronda 3 —el arreglo de la ronda 2 fabricó el fallo siguiente—, restar: volver a definir `paso` y `paso_externo` antes de `kit.conf`, como en HEAD, con los nombres internos nuevos prefijados, y pasar una cuarta ronda
- Arreglos de la ronda 3 (RED), por decisión del owner: restar.
  - El arreglo de la ronda 2 se deshace: `paso` y `paso_externo` vuelven a definirse antes de
    cargar `kit.conf`, como en HEAD, así que un `paso` suelto al cargarse se ejecuta otra vez.
  - Lo interno que trajo E lleva prefijo del kit: `_kit_corre_paso` y `_KIT_EXTERNOS`. Un
    `corre_paso` o un `EXTERNOS` del proyecto son suyos, y el kit no los usa ni los pisa.
  - Casos de banco: el auxiliar usado en un `paso` y el `paso` al cargar dan rojo. Medido: 131 de
    131 con bash 5 y 3.2; contra la versión de la ronda 3 fallan los 2 nuevos; contra HEAD pasan
    los dos, que es lo que se quería recuperar.
  - Preexistente, fuera de alcance, visto por la ronda 3: un `CONF=…` en `kit.conf` se salta
    `reglas_sin_cargar` (pasa igual en HEAD), y `verificaciones()` puede pisar `FALLOS`, `INFORME`
    o `ANTES`. Es la misma clase —`kit.conf` comparte el shell con el kit—, y es del límite ya
    declarado de que cargar `kit.conf` ejecuta código del proyecto.

- Ronda 4 del revisor: AMBER · acuerdo e9dce40b
- Decisión del owner, 2026-12-01, sobre el AMBER de la ronda 4 (`EXTERNOS_TXT` sin prefijo): declararlo, sin quinta ronda, y seguir al juez
  - Corrección de lo anotado en la ronda 3: llevan prefijo `_kit_corre_paso` y `_KIT_EXTERNOS`, no
    todo lo interno de E. `EXTERNOS_TXT` —y `H`, `H2`, `LINEA_EXTERNOS`— siguen el patrón de
    `MARKER` y `ESTADO`. Declarado en el comentario de `verifica.sh` y en `docs/PIEZAS.md`.
  - Opcionales de la ronda 4, sin tocar: una `H` global en `verificaciones()` solo puede dar
    «sobre otro árbol», el lado seguro; un `paso_externo` suelto al cargar `kit.conf` corre antes
    de la foto, como ya pasa en HEAD con un `paso` suelto antes de `ANTES`.
- Ronda 1 del juez: ACEPTADO · comportamiento: no
- Sin revisar al cerrar: 14 líneas · docs/PIEZAS.md, scripts/verifica.sh
