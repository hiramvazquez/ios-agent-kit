## ADDED Requirements

### Requirement: Dice cuántas peticiones quedan para el siguiente

`/kit-estado` SHALL decir, en cada cambio activo con alguna `- Para el siguiente:` sin flecha,
cuántas quedan sin proponer. Sin ninguna, NO SHALL decir nada de ellas.

#### Scenario: Dos sin proponer y una propuesta

- **WHEN** un cambio activo lleva tres `- Para el siguiente:` y solo una tiene flecha
- **THEN** su línea dice que quedan 2 sin proponer

#### Scenario: Ninguna

- **WHEN** ningún cambio activo lleva `- Para el siguiente:`
- **THEN** la salida es la de antes

- Decisión del owner (2026-12-17): cuenta también las que llevan flecha a un cambio que no existe,
  con la misma función que `rodaja.sh --cierra`: para los dos, esa no está propuesta.
