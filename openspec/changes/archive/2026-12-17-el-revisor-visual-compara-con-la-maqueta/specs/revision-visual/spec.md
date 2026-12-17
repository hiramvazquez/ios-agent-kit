## ADDED Requirements

### Requirement: El agente visual bloquea lo que cambia qué hay en la pantalla

El agente visual SHALL mirar cada par, de arriba abajo, y SHALL dar `BLOQUEA` por cada elemento
que falta o sobra en la captura, por un orden distinto y por un texto distinto. Un par `sin
captura`, `vieja` o `ambigua`, y una pantalla del propio cambio sin `- Vista:`, SHALL bloquear.
SHALL NOT editar ningún fichero.

#### Scenario: Falta el botón

- **WHEN** la maqueta de `Pedido` tiene el botón «GUARDAR PEDIDO» y la captura no
- **THEN** el agente da `BLOQUEA · falta` nombrando el botón
- **AND** su última línea empieza por `VISUAL: BLOQUEA`

#### Scenario: Un par sin captura

- **WHEN** `capturas.sh` da `sin captura` para `Pedido · teclado`
- **THEN** el agente da `BLOQUEA` por ese par sin abrir ninguna imagen

### Requirement: El agente visual avisa de lo que solo cambia cómo se ve

Un color, un tamaño o un espacio distintos SHALL dar `AVISA`, no `BLOQUEA`. El agente SHALL ignorar
la barra de estado del sistema y la familia de la letra. Sin bloqueos ni avisos SHALL dar
`COMO-LA-MAQUETA`, y SHALL NOT inventar diferencias en un par de imágenes iguales.

#### Scenario: Solo cambia el color del botón

- **WHEN** el botón de la captura es `#2F5D62` y el de la maqueta, marino
- **THEN** el agente da `AVISA · color` nombrando el botón
- **AND** su última línea empieza por `VISUAL: AVISA`

#### Scenario: La misma pantalla

- **WHEN** la captura tiene los mismos píxeles que la maqueta, en RGBA en vez de RGB
- **THEN** la última línea del agente empieza por `VISUAL: COMO-LA-MAQUETA`

### Requirement: Una diferencia aceptada no bloquea

Una línea `- Diferencia aceptada: <pantalla> · <estado> · <qué>` en el acuerdo SHALL hacer que el
agente liste esa diferencia como aceptada y no la cuente. La escribe el owner, o el agente si el
owner se lo pide nombrando el cambio. Mueve la huella del acuerdo: aceptar una diferencia cambia lo
acordado. Con una en el acuerdo, `/kit-compara` y `/kit-ciclo` SHALL mandar `/kit-acepta` antes de
archivar.

#### Scenario: El owner acepta una diferencia

- **WHEN** falta el saldo en la captura de `Cliente` y el acuerdo lleva `- Diferencia aceptada:
  Cliente · con datos · sin saldo hasta el PRD 12`
- **THEN** el agente la lista como aceptada y no da `BLOQUEA` por ella

#### Scenario: Con una diferencia aceptada, el juez

- **WHEN** el acuerdo lleva una `- Diferencia aceptada:` y `/kit-estado` no dice «juez indicado»
- **THEN** `/kit-acepta` corre antes de archivar

Decisión del owner (2026-12-17): la medida del juez compara con la huella de la primera ronda del
revisor, y la diferencia se acepta antes; por eso lo manda el comando. Lo cazó el revisor, ronda 1.

### Requirement: `/kit-compara` corre en todo cambio con pares

`/kit-compara` SHALL correr en todo cambio para el que `capturas.sh` da algún par: el que crea una
pantalla con maqueta y el que toca una aprobada o un componente que usa, aunque su acuerdo no la
cite. SHALL lanzar al agente y anotar su veredicto con `capturas.sh --comparada`. Con `AVISA` SHALL
enseñar los avisos al owner. Con `BLOQUEA` SHALL pedir el arreglo o la diferencia aceptada, y volver
a verificar y comparar: dos rondas como mucho.

#### Scenario: Un cambio que toca una pantalla aprobada sin citarla

- **WHEN** el acuerdo no lleva `- Maqueta:` y `capturas.sh` da los pares de `ClienteNuevo` porque el
  cambio entrega `Cabecera.kt`
- **THEN** `/kit-compara` lanza al agente sobre esos pares

#### Scenario: Una ronda que bloquea y otra que no

- **WHEN** la ronda 1 da `BLOQUEA`, se arregla la pantalla, se verifica y la ronda 2 da
  `COMO-LA-MAQUETA`
- **THEN** el acuerdo lleva las dos rondas del visual, cada una con su diff

#### Scenario: Se verificó después de comparar

- **WHEN** la ronda del visual dio `COMO-LA-MAQUETA`, un arreglo del revisor obliga a verificar otra
  vez y `capturas.sh --sin-comparar` nombra los pares del cambio
- **THEN** `/kit-compara` corre otra vez antes de cerrar, y esa ronda no cuenta en las dos

Decisión del owner (2026-12-17), tras el AMBER de la ronda 1 del revisor: la ronda va atada al diff
de la firma, y sin volver a comparar casi todo cambio con pares cerraba «sin comparar».

#### Scenario: Dos BLOQUEA seguidos, no dos rondas

- **WHEN** la ronda 1 del visual da `BLOQUEA`, la 2 `COMO-LA-MAQUETA` y la 3, tras la última ronda
  del revisor, `BLOQUEA`
- **THEN** se arregla la pantalla y se compara otra vez, y decide el owner solo si esa también da
  `BLOQUEA`

Decisión del owner (2026-12-17), tras el AMBER de la ronda 2 del revisor: «dos rondas como mucho» se
lee como dos `BLOQUEA` seguidos, sea cual sea su número. La vuelta a comparar va tras la última
ronda del revisor y antes del juez, si `capturas.sh --sin-comparar` nombra pares, se haya verificado
o no.

#### Scenario: Algo cambia después del juez

- **WHEN** tras el juez se arregla un test de captura y se verifica otra vez
- **THEN** antes de `rodaja.sh --cierra`, `capturas.sh --sin-comparar` nombra los pares y
  `/kit-compara` corre otra vez

Decisión del owner (2026-12-17), tras el AMBER de la ronda 3 del revisor: el mismo `--sin-comparar`,
justo antes de cerrar.

#### Scenario: Un proyecto sin capturas

- **WHEN** `kit.conf` no declara `CAPTURAS`
- **THEN** `/kit-compara` dice que no hay nada que comparar y no lanza al agente

### Requirement: En la serie, se compara antes de revisar

En el paso `aplica` de `/kit-ciclo`, quien implementa una pantalla con maqueta SHALL escribir su
`- Vista:`. Si `capturas.sh` da algún par, SHALL correr `/kit-compara` después de verificar y antes
de `/kit-revisa`. Sin `CAPTURAS`, la bitácora SHALL decir que no se comparó.

**Límite declarado.** Es una instrucción de `/kit-ciclo`: ningún script comprueba que se comparó
antes de revisar. Que se comparó lo dicen `estado.sh` y `rodaja.sh --cierra`.

#### Scenario: Un cambio con pares en un proyecto con capturas

- **WHEN** `/kit-ciclo` aplica un cambio para el que `capturas.sh` da pares
- **THEN** corre `/kit-compara` antes de `/kit-revisa`
