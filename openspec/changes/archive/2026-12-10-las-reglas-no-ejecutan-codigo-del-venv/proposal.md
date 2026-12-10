# Proposal

- Origen: el juez de `el-hook-no-importa-codigo-del-proyecto` (2026-12-10), sobre su «Fuera de
  alcance», que daba por buenas estas dos llamadas por llevar `-I`. El owner pidió proponerlo.
- Decisión del owner (2026-12-10), antes de aprobar: entran también las llamadas a
  `busca-duplicados.py`, que solo usa la biblioteca estándar (`hashlib`, `os`, `re`, `sys`,
  `collections`, `pathlib`), y un caso de banco. El owner nombró `verifica.sh:203` y
  `estado.sh:178`; la tercera llamada, `commands/kit-duplicados.md:7`, apareció después, al buscar
  fuera de `scripts/`, y entra por ser la misma.
- Decisión del owner (2026-12-10), sobre el caso de banco: la regla de `openspec/config.yaml` pide
  que un caso nazca de un fallo que llegó a un proyecto real, nunca de una ronda de revisión. Este
  no ha llegado a ninguno: se midió en un repositorio temporal. El owner lo añade porque es un
  cambio propio y no una ronda de revisión.

## Why

El kit corre python en estos sitios con el proyecto como directorio actual:
- `scripts/reglas.sh:149`, que en el hook al escribir saca la ruta del JSON de entrada;
- `_reglas_py` en `scripts/lib-kit.sh:577`, que corre `reglas.py` por cada regla desde
  `verifica.sh`, `reglas.sh` y su hook;
- `busca-duplicados.py`, desde `verifica.sh:203`, `estado.sh:178` y `/kit-duplicados`.

Las dos primeras llevan `-I`, pero no `-S`; las del detector no llevan ninguno de los dos. Con el
venv del proyecto el primero en el PATH —direnv, un venv activado al abrir la sesión—, `site`
procesa sus `.pth`, y uno que añade la raíz del proyecto hace que se importe su `sitecustomize.py`.

Medido el 2026-12-10 con el kit en `947c9b4`, con el venv de `/usr/bin/python3` (3.9.6), un `.pth`
a la raíz y un `sitecustomize.py` en ella. Comparado el árbol con una copia que lleva `-I -S`
(`prueba-reglas-S.sh`, `prueba-reglas-S2.sh` y `prueba-dup-S.sh`, en el scratchpad de la sesión):

| el `sitecustomize.py` | hoy | con `-I -S` |
|---|---|---|
| escribe un testigo; el fichero rompe una regla | las reglas lo ejecutan 2 veces por escritura en el hook y 1 con `--fichero`; los hallazgos, los mismos | no se ejecuta; los mismos hallazgos |
| lo mismo, en un proyecto **sin** `kit.conf` | el hook calla, pero lo ejecuta en cada escritura | no se ejecuta |
| escribe en la salida estándar | el hook de reglas sale con 0 **sin el hallazgo**: el texto acaba dentro de la ruta | el hook sale con 2 con el hallazgo |
| termina el proceso (`raise SystemExit(0)`) | el hook de reglas sale con 0 **sin el hallazgo** | el hook sale con 2 con el hallazgo |
| escribe un testigo, imprime o termina, con el detector | lo ejecuta; el ruido entra en su salida; al terminar, `Fatal Python error` y sin resumen | no se ejecuta; la salida, idéntica a la limpia |

Con `reglas.sh --fichero`, los dos casos de en medio no pierden el hallazgo: el texto del
`sitecustomize.py` sale mezclado con él, y la regla que no llega a correr cuenta como rota. Con el
venv de Homebrew (3.14.6), su python trae su propio `sitecustomize` y el del proyecto no se ejecuta
ni hoy.

Sin `sitecustomize.py`, las salidas y los códigos son idénticos entre el árbol y la copia, con los
dos python3, y `verifica-reglas.sh` cumple sus 30 casos contra la copia.

Que el kit ejecute código del venv en un proyecto que no ha declarado reglas es lo que
`el-hook-no-importa-codigo-del-proyecto` cerró para el otro hook. Que el hook se calle con un
hallazgo delante va contra «una regla que no mira no sale en verde».

## What Changes

- `scripts/reglas.sh`: `python3 -I -c` pasa a `python3 -I -S -c`.
- `scripts/lib-kit.sh`, `_reglas_py`: `python3 -I "$KIT_SCRIPTS/reglas.py"` pasa a
  `python3 -I -S "$KIT_SCRIPTS/reglas.py"`.
- `scripts/verifica.sh:203`, `scripts/estado.sh:178` y `commands/kit-duplicados.md:7`:
  `python3 <ruta>/busca-duplicados.py` pasa a `python3 -I -S <ruta>/busca-duplicados.py`. Con `-I`,
  además, la carpeta del script deja de ir en `sys.path`: el detector no importa nada de ella.
- Junto a cada llamada de los scripts, una línea dice por qué lleva `-I -S` y remite a
  `inyecta-contexto.sh`, donde están el porqué completo y el límite del intérprete. Así la norma
  vive en un solo sitio. En `kit-duplicados.md`, el comando no lleva comentario.
- `scripts/verifica-reglas.sh`, un caso nuevo en la sección del hook: un proyecto con su venv el
  primero en el PATH, un `.pth` a la raíz y un `sitecustomize.py` en ella que escribe en la salida
  estándar. El hook sale con 2 con el hallazgo, y el texto del `sitecustomize.py` no aparece.

  **Límite declarado del caso.** Solo distingue un python que no trae su propio `sitecustomize`:
  el de Homebrew lo trae y tapa el del proyecto. El banco crea el venv con el primero que no lo
  traiga entre `/usr/bin/python3` y el `python3` del PATH. Si no hay ninguno, el caso lo dice en
  su descripción en cada corrida, en lugar de pasar como si hubiera probado algo.

## Capabilities

### New Capabilities

Ninguna.

### Modified Capabilities

- `comprobaciones-mecanicas`: un requisito nuevo, «el python de las reglas no ejecuta código del
  venv del proyecto». Ningún requisito de hoy cambia.
- `deteccion-de-duplicados`: un requisito nuevo, «el detector no ejecuta código del venv del
  proyecto». Ningún requisito de hoy cambia.

## Fuera de alcance

- La carga de `kit.conf`, que ejecuta código del proyecto a propósito y lo declara la cabecera de
  `reglas.sh`. `/kit-duplicados` también lo carga, para leer `FUENTES`.
- Qué intérprete se usa: el primer `python3` del PATH. Si es el del venv del proyecto, es del
  proyecto, y ningún flag lo evita. Está declarado en `inyecta-contexto.sh`.
- Los `python3` de los bancos y de `autocomprueba.sh`: corren dentro del kit, no en un proyecto.
  `verifica-duplicados.sh` sigue llamando al detector sin flags: prueba el detector, no cómo lo
  llama el kit.
- Cómo leen su entrada el hook y el detector, o cualquier otro cambio en ellos.

## Criterios de aceptación

- [ ] Con el venv de `/usr/bin/python3` el primero en el PATH, un `.pth` a la raíz y un
      `sitecustomize.py` que escribe un testigo, ni el hook, ni `reglas.sh --fichero`, ni el
      detector lo ejecutan, y dan la misma salida que sin él. Antes del arreglo, el testigo se
      escribe. Las dos medidas, anotadas en `tasks.md`.
- [ ] En un proyecto sin `kit.conf`, con el mismo venv, el hook sale con 0 sin escribir nada y el
      testigo no se escribe. Antes, se escribe.
- [ ] Con un `sitecustomize.py` que escribe en la salida estándar, y con otro que termina el
      proceso, el hook sale con 2 con el hallazgo y el detector da su resumen de siempre. Antes,
      el hook sale con 0 sin el hallazgo.
- [ ] Sin `sitecustomize.py`, la salida y el código de `reglas.sh`, de `reglas.sh --fichero`, del
      hook y del detector son idénticos byte a byte a los de `HEAD`, con `/usr/bin/python3` y con
      el de Homebrew. El detector se mide con un duplicado real delante.
- [ ] `bash scripts/verifica-reglas.sh` en verde, con el caso nuevo. Contra una copia de `HEAD`
      (`REGLAS_BAJO_PRUEBA`), el caso nuevo falla y los demás pasan.
- [ ] `verifica-duplicados.sh`, `verifica-salidas.sh` y `verifica-contexto.sh` en verde, sin casos
      nuevos.
- [ ] `bash scripts/verifica.sh` del kit en verde.

## Cómo se prueba en el kit

Con los tres scripts del scratchpad, cambiados para comparar el árbol con `HEAD`: un repositorio
git temporal con su venv, un `.pth` y un `sitecustomize.py` que escribe un testigo, imprime o
termina el proceso, y la comparación byte a byte sin él. Y con el caso nuevo del banco, que tiene
que fallar contra `HEAD`. No se mide en una sesión real: los scripts son los mismos y su entrada
no cambia.

## Impact

- `scripts/reglas.sh`, `scripts/lib-kit.sh`, `scripts/verifica.sh`, `scripts/estado.sh`: una
  llamada a python cada uno y su comentario.
- `commands/kit-duplicados.md`: la llamada al detector.
- `scripts/verifica-reglas.sh`: un caso nuevo.
- `openspec/specs/comprobaciones-mecanicas/spec.md` y `openspec/specs/deteccion-de-duplicados/spec.md`:
  un requisito nuevo en cada una al archivar.
- Toca `scripts/`, así que pasa una ronda del juez. El revisor da una ronda.

- Aprobado por el owner: 2026-12-10
