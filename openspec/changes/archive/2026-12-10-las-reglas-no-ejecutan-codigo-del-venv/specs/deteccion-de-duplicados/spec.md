## ADDED Requirements

### Requirement: El detector no ejecuta código del venv del proyecto

El detector, desde la verificación, el estado y `/kit-duplicados`, SHALL arrancar sin la carpeta
del script, sin las variables `PYTHON*` y sin `site`: un `.pth` o un `sitecustomize.py` del venv
del proyecto NO SHALL ejecutarse, y lo que informa SHALL ser lo mismo que sin ellos.

#### Scenario: Un sitecustomize del proyecto con su venv en el PATH

- **WHEN** el detector corre con el venv del proyecto el primero en el PATH, un `.pth` de ese venv
  que añade la raíz y un `sitecustomize.py` en ella que escribe en la salida estándar o termina el
  proceso
- **THEN** su salida es la misma que sin el `sitecustomize.py`
- **AND** el código de ese `sitecustomize.py` no se ejecuta

#### Scenario: Un proyecto sin ficheros .py en la raíz

- **WHEN** el detector corre en un repositorio sin ningún `.py` en la raíz
- **THEN** su salida es la misma que sin `-I -S`

Decisión del owner (2026-12-10), tras el juez: este escenario vale cuando `site` no ejecuta nada del
proyecto: sin su venv en el PATH, o con uno sin `.pth` que ejecuten código ni `sitecustomize.py`.
Con un `.pth` que ejecuta código, la salida cambia, y ese cambio es lo que pide el requisito. Y vale con un
locale UTF-8, sin locale o con `LC_ALL=C`. Con uno que no es UTF-8, `-I` deja de obedecer
`PYTHONUTF8` y `PYTHONIOENCODING`, y el detector falla a la vista al imprimir, sin falso verde.
