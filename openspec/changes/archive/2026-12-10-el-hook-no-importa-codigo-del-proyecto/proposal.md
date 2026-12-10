# Proposal

- Origen: la ronda 1 del revisor de `un-prompt-grande-no-deja-sin-acuerdo` (2026-12-10). El owner
  pidió proponerlo aparte, porque aquel acuerdo dejaba fuera «cualquier otro cambio en el hook».

## Why

`inyecta-contexto.sh` corre su `python3 -c` en la raíz del proyecto de la sesión, y sin `-I`
python pone el directorio actual el primero en `sys.path`. Un `json.py`, `os.py` o `sys.py` en esa
raíz se importa en lugar del de la biblioteca estándar: se ejecuta en cada turno y en cada
compactación, sin que nadie lo pida, y el hook se queda sin acuerdo.

Decisión del owner (2026-12-10), después de la ronda 1 del revisor: `os.py` y `sys.py` no se llegaban a importar:
`sys` va dentro del intérprete y `os` ya lo ha cargado python al arrancar. Medido con el hook de
`c1173aa`: un `json.py` lo rompe con los dos python3 de la máquina; `re.py`, `enum.py` y
`functools.py`, con `/usr/bin/python3`. Y con el venv del proyecto en el PATH, `-I` no basta: un
`sitecustomize.py` del proyecto se sigue ejecutando, porque `-I` no desactiva `site`.

Medido el 2026-12-10 con el kit en `c1173aa`, desde un repositorio git con un `json.py` de una
línea que escribe un testigo (`prueba-json-py.sh` en el scratchpad de la sesión):

| | código | salida | `json.py` |
|---|---|---|---|
| el hook de hoy (`python3 -c`) | 1 | ninguna, y un traceback en la de error | ejecutado |
| una copia con `python3 -I -c` | 0 | el acuerdo, `UserPromptSubmit` | no ejecutado |

Sin el `json.py`, la copia con `-I` emite lo mismo, byte a byte, que el hook de hoy. Antes de
`un-prompt-grande-no-deja-sin-acuerdo` el hook corría `python3 -` (programa por stdin) y pasaba lo
mismo: no lo trajo aquel cambio.

Un proyecto Python con un módulo `json.py` en la raíz no es raro, y en ese caso el kit no inyecta
nada en ningún turno. `scripts/reglas.sh` ya corre python con `-I` por la misma razón.

## What Changes

- `scripts/inyecta-contexto.sh`: `python3 -c` pasa a `python3 -I -c`. `-I` saca de `sys.path` el
  directorio actual y el sitio del usuario, e ignora las variables `PYTHON*`. Lo que emite no
  cambia: el programa solo usa `json`, `os` y `sys` de la biblioteca estándar, y `DIGESTO` sigue
  llegando en el entorno, que `-I` no toca.
- Un comentario junto a la llamada dice por qué lleva `-I`.

  Decisión del owner (2026-12-10), después de la ronda 1 del revisor: `python3 -I -S -c`. `-S` no carga `site`, que con
  el venv del proyecto en el PATH procesa sus `.pth` e importa su `sitecustomize.py`. El programa
  no usa nada de site-packages.

## Capabilities

### New Capabilities

Ninguna.

### Modified Capabilities

- `contexto-inyectado`: un requisito nuevo, «el hook no importa código del proyecto». Ningún
  requisito de hoy cambia.

## Fuera de alcance

- Los demás `python3` del kit. Se miraron con `grep -n 'python3' scripts/*.sh`: o corren un `.py`
  por su ruta, y entonces lo primero de `sys.path` es la carpeta del script, que es del kit; o ya
  llevan `-I` (`lib-kit.sh` con `reglas.py`); o corren dentro del kit y de sus bancos.
- Cualquier otro cambio en el hook: qué inyecta, cuándo, o cómo lee su entrada.
- Un caso de banco. La regla del repo no deja crearlo desde una ronda de revisión: se prueba a mano.

## Criterios de aceptación

- [ ] Desde un repositorio con un `json.py` en la raíz que escribe un testigo, el hook sale con 0,
      emite `UserPromptSubmit` con su `additionalContext` y el testigo no se escribe. Antes del
      arreglo, la misma prueba sale con 1, sin salida y con el testigo escrito. Las dos medidas,
      anotadas en `tasks.md`.
- [ ] Sin `json.py`, lo que emite el hook es idéntico byte a byte a lo que emitía antes del
      arreglo, con entradas de `UserPromptSubmit`, de `SessionStart`, vacía y sin entrada.
- [ ] `bash scripts/verifica-contexto.sh` en verde, sin casos nuevos.
- [ ] `bash scripts/verifica.sh` del kit en verde.

## Cómo se prueba en el kit

Con un script en el scratchpad, como `prueba-json-py.sh`: un repositorio git temporal con un
`json.py` que escribe un testigo, el hook del árbol contra el de `HEAD`, y la comparación byte a
byte sin el `json.py`. No se mide en una sesión real: el hook es el mismo script y su entrada no
cambia.

## Impact

- `scripts/inyecta-contexto.sh`: la llamada a python y su comentario.
- `openspec/specs/contexto-inyectado/spec.md`: un requisito nuevo al archivar.
- Toca `scripts/`, así que pasa una ronda del juez. El revisor da una ronda.

- Aprobado por el owner: 2026-12-10
