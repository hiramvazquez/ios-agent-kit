## ADDED Requirements

### Requirement: El python de las reglas no ejecuta código del venv del proyecto

El python de las reglas, al escribir y al verificar, SHALL arrancar sin el directorio actual, sin
las variables `PYTHON*` y sin `site`: un `.pth` o un `sitecustomize.py` del venv del proyecto NO
SHALL ejecutarse, y los hallazgos y el código de salida SHALL ser los mismos que sin ellos. El
`kit.conf` del proyecto se sigue cargando como hasta ahora.

#### Scenario: Un sitecustomize del proyecto con su venv en el PATH

- **WHEN** el agente escribe un fichero que rompe una regla, con el venv del proyecto el primero en
  el PATH, un `.pth` de ese venv que añade la raíz y un `sitecustomize.py` en ella
- **THEN** el hook sale con 2 y nombra el hallazgo, como sin el `sitecustomize.py`
- **AND** el código de ese `sitecustomize.py` no se ejecuta, ni en el hook ni con
  `reglas.sh --fichero`

#### Scenario: Un proyecto sin kit.conf con su venv en el PATH

- **WHEN** el agente escribe un fichero de un proyecto sin `kit.conf`, con el mismo venv, `.pth` y
  `sitecustomize.py`
- **THEN** el hook sale con 0 y no escribe nada
- **AND** el código de ese `sitecustomize.py` no se ejecuta

#### Scenario: Un sitecustomize que escribe en la salida o termina el proceso

- **WHEN** el `sitecustomize.py` escribe en la salida estándar, o termina el proceso, y el fichero
  escrito rompe una regla
- **THEN** el hook sale con 2 y nombra el hallazgo

#### Scenario: Un proyecto sin ficheros .py en la raíz

- **WHEN** las reglas corren en un repositorio sin ningún `.py` en la raíz
- **THEN** la salida y el código de `reglas.sh`, de `reglas.sh --fichero` y del hook son los mismos
  que sin `-S`

Decisión del owner (2026-12-10), tras el juez: este escenario vale cuando `site` no ejecuta nada del
proyecto: sin su venv en el PATH, o con uno sin `.pth` que ejecuten código ni `sitecustomize.py`.
Con un `.pth` que ejecuta código, la salida cambia, y ese cambio es lo que pide el requisito.
