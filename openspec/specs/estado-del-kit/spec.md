# estado-del-kit Specification

## Purpose

Poder preguntar «¿cómo estamos?» en cualquier momento y que conteste al instante, leyendo lo que el
kit ya escribe: sin compilar, sin red y sin tocar el árbol de trabajo. Lo que **no** pretende:
verificar ni bloquear nada; es una pregunta, no una puerta.

## Requirements

### Requirement: `/kit-estado` solo lee

`/kit-estado` SHALL responder sin ejecutar los pasos de verificación del proyecto, sin consultar la
red y sin escribir nada en el árbol de trabajo.

1. NO SHALL ejecutar las verificaciones de `kit.conf` ni ningún build o test.
2. NO SHALL crear, modificar ni borrar ningún fichero ni directorio del árbol de trabajo, tampoco
   dentro de `.agent-kit/`.
3. NO SHALL consultar ningún remoto.
4. SHALL salir con 0 siempre que haya podido mirar, aunque lo que cuente esté en rojo: es una
   pregunta, no una puerta.

**Límites declarados.** Carga el `kit.conf` del proyecto para saber dónde buscar duplicados, igual
que `/kit-duplicados`, y cargarlo ejecuta código del repositorio. Y git puede refrescar la caché de
su índice (`.git/index`) al calcular la huella de la firma: es el mismo cálculo que hacen la puerta
de commit en cada commit y el hook de contexto en cada turno, y evitarlo exigiría cambiar la huella.
Lo stageado no cambia.

#### Scenario: Un repositorio que nunca pidió el kit

- **WHEN** se invoca `/kit-estado` en un repositorio git sin `.agent-kit/`
- **THEN** responde
- **AND** el repositorio sigue sin `.agent-kit/` y `git status --porcelain` no cambia

#### Scenario: La última verificación salió en rojo

- **WHEN** se invoca sobre un repositorio cuya última verificación salió en rojo
- **THEN** lo dice
- **AND** sale con 0

### Requirement: Dice cuánto trabajo hay sin guardar

`/kit-estado` SHALL decir la rama, cuántos ficheros hay stageados, sin stagear y sin trackear, y
cuántos commits hay sin empujar y sin traer.

1. Los commits sin empujar y sin traer SHALL contarse contra la última copia conocida del remoto, y
   la salida SHALL decir que es respecto al último `fetch`.
2. Una rama sin rama remota asociada SHALL decirlo, en vez de contar cero.

#### Scenario: Una rama sin upstream

- **WHEN** la rama actual no sigue ninguna rama remota
- **THEN** dice que no tiene upstream
- **AND** no dice que haya cero commits sin empujar

### Requirement: Lista todos los cambios activos

`/kit-estado` SHALL listar todos los cambios OpenSpec activos, no solo el primero, y para cada uno
cuántas tareas lleva hechas de cuántas.

1. Un cambio sin lista de tareas NO SHALL llevar recuento: «0/0 hechas» se lee como «no queda
   nada por hacer».
2. Sin cambios activos SHALL decirlo, y en un repositorio sin `openspec/` SHALL decir que no usa
   OpenSpec.

#### Scenario: Dos cambios activos, uno sin lista de tareas

- **WHEN** hay dos cambios activos y solo uno tiene `tasks.md`
- **THEN** salen los dos
- **AND** solo el que tiene lista lleva recuento

### Requirement: El veredicto de firma es el de la puerta de commit

`/kit-estado` SHALL decir si la firma de verificación vale para el árbol actual con el mismo
veredicto que usa la puerta de commit, y SHALL añadir la fecha y el resultado de la última
verificación.

El mismo veredicto y no uno parecido: una firma de este árbol pero de una verificación en rojo no
vale para la puerta, y tampoco SHALL valer aquí.

#### Scenario: Firma de otro árbol

- **WHEN** la última verificación firmó un árbol distinto del actual
- **THEN** dice que la firma es de otro árbol
- **AND** dice cuándo fue esa verificación y con qué resultado

#### Scenario: Nada verificado

- **WHEN** nunca se ha verificado en este repositorio
- **THEN** dice que no hay nada verificado

### Requirement: Cuenta toda la lógica repetida

`/kit-estado` SHALL decir cuántos grupos de lógica repetida hay en las fuentes del proyecto —todos,
no solo los que toca el cambio en curso— y SHALL remitir a `/kit-duplicados` para verlos.

#### Scenario: Duplicados que ningún cambio toca

- **WHEN** el proyecto tiene grupos repetidos y el árbol no tiene cambios
- **THEN** los cuenta

### Requirement: Dice qué versión del kit corre

`/kit-estado` SHALL decir la versión del kit que ha cargado la conversación, leída del
manifiesto del plugin que ejecuta el comando, y NO SHALL compararla con nada ni dar consejo.

1. La línea SHALL salir siempre que el manifiesto sea legible; si no lo es, SHALL decirlo.
2. NO SHALL consultar la red ni leer ficheros internos de Claude Code para averiguar qué hay
   instalado.

#### Scenario: Se pregunta el estado

- **WHEN** se invoca `/kit-estado`
- **THEN** una línea dice la versión del kit que corre
- **AND** no hay ninguna otra línea sobre versiones

#### Scenario: El manifiesto no está

- **WHEN** el plugin no tiene un `plugin.json` legible junto a sus scripts
- **THEN** la línea dice que no encuentra el manifiesto

### Requirement: Dice en qué ronda va cada cambio y si el juez está indicado

Por cada cambio activo, `/kit-estado` SHALL decir las rondas del revisor contra su presupuesto,
las del juez con su último veredicto, y si el juez está indicado. Lo lee del acuerdo y lo mide
con la misma función que el resto del kit; no lo decide por su cuenta.

1. Las rondas del revisor SHALL salir como «ronda N de M» con el último veredicto, como «N
   rondas, sin presupuesto declarado», o como «sin rondas».
2. Si hay rondas del juez anotadas, SHALL decir cuántas y el último veredicto.
3. Si el juez no tiene rondas, SHALL decir si está indicado y por qué, con su medida, o que no
   lo está.
4. Un presupuesto alcanzado SHALL decirse como agotado.
5. SHALL seguir sin escribir nada: leer el acuerdo y medir el cambio no toca el árbol.

**Límite declarado.** Lo que no siga el formato de las líneas de ronda o de presupuesto no se
cuenta, y `/kit-estado` no avisa de una línea mal escrita.

#### Scenario: Un cambio con el presupuesto agotado

- **WHEN** un cambio activo declara 1 ronda de presupuesto y tiene anotada la ronda 1 del
  revisor con AMBER
- **THEN** `/kit-estado` dice ronda 1 de 1, agotado, con AMBER

#### Scenario: Un cambio grande sin juez

- **WHEN** un cambio activo entrega más de cinco ficheros fuera de `openspec/` y no tiene
  ninguna ronda del juez
- **THEN** `/kit-estado` dice que el juez está indicado y cuántos ficheros entrega

#### Scenario: Preguntar no cambia nada

- **WHEN** se invoca `/kit-estado` con cambios activos que tienen rondas anotadas
- **THEN** `git status --porcelain` no cambia

### Requirement: Enseña primero lo que espera del owner

`/kit-estado` SHALL empezar por lo que espera del owner, antes de la rama: las tareas del owner sin
contestar de cada cambio activo, con su cambio, su número y su dispositivo, y las líneas abiertas
de `openspec/pendientes-del-owner.md`, con su fecha y lo que bloquean. Sin nada, SHALL decirlo en
una línea. Lo que cuenta como contestado lo decide `pendientes-del-owner`.

#### Scenario: Una prueba pendiente y un pendiente suelto

- **WHEN** un cambio activo tiene `Owner, en iPhone:` sin resultado y el fichero tiene una línea
  abierta
- **THEN** las dos salen en el primer bloque, antes de la línea de la rama
- **AND** la prueba sale con su cambio, su número y «iPhone»

#### Scenario: Una línea cerrada del fichero

- **WHEN** el fichero solo tiene líneas `[x]`
- **THEN** ninguna sale, y el bloque dice que no hay nada

#### Scenario: Una línea abierta mal escrita

- **WHEN** el fichero tiene una línea `- [ ]` sin fecha o sin `bloquea:`
- **THEN** el bloque avisa de cuántas líneas abiertas no sigue el formato, en vez de callarlas

### Requirement: La línea del juez dice si espera al owner

Por cada cambio activo con alguna tarea del owner sin contestar, la línea del juez de `/kit-estado`
SHALL empezar por «espera al owner», con esas tareas y por qué no cuentan —sin resultado, otro
dispositivo, falla sin cambio—, y SHALL seguir diciendo después lo de hoy: sus rondas, o si está
indicado y por qué.

#### Scenario: La prueba de Android sin hacer

- **WHEN** un cambio entrega siete ficheros y su `Owner, en Android:` no tiene resultado
- **THEN** la línea del juez dice «espera al owner» con esa tarea
- **AND** sigue diciendo que el juez está indicado, por los siete ficheros

#### Scenario: Todo contestado

- **WHEN** todas las tareas del owner de un cambio cuentan como contestadas
- **THEN** la línea del juez es la de hoy, sin «espera al owner»

### Requirement: Dice el tipo de cada cambio activo

Si el `proposal.md` de un cambio activo lleva `- Tipo:`, la línea del revisor de `/kit-estado`
SHALL decir el tipo y, cuando no hay presupuesto declarado o es otro, la cifra de la tabla para ese
tipo. SHALL leerlos con la misma función y la misma tabla que `rodaja.sh --revisada`, y SHALL
seguir sin escribir nada.

**Límite declarado.** Una línea de tipo con otra forma no se reconoce, y `/kit-estado` no avisa.

#### Scenario: Un cambio con tipo y sin presupuesto

- **WHEN** un cambio activo lleva `- Tipo: interfaz` y ninguna línea de presupuesto
- **THEN** `/kit-estado` dice el tipo y que la tabla le da 3 rondas
- **AND** `git status --porcelain` no cambia

#### Scenario: Un presupuesto distinto del de su tipo

- **WHEN** un cambio activo lleva `- Tipo: transversal`, `- Presupuesto del revisor: 2 rondas` y
  la ronda 1 anotada
- **THEN** `/kit-estado` dice ronda 1 de 2, el tipo y que la tabla le da 4

#### Scenario: Un cambio sin tipo

- **WHEN** un cambio activo no lleva `- Tipo:`
- **THEN** la línea del revisor es la de antes de este requisito

### Requirement: Avisa de un cambio con maquetas y sin prueba en el teléfono

En el bloque de lo que espera del owner, `/kit-estado` SHALL avisar de cada cambio activo cuyo
`proposal.md` cita alguna `- Maqueta:` con ruta y cuyo `tasks.md` no tiene ninguna tarea del owner
con dispositivo, con `/ios-agent-kit:kit-telefono <cambio>` para escribirla. Una `- Maqueta:` con
«no aplica» no cuenta.

**Límite declarado.** Dice que no hay ninguna prueba en el teléfono, no que falte la de una
pantalla o la de un teléfono.

#### Scenario: Nueve pantallas vistas solo en el simulador

- **WHEN** un cambio cita `- Maqueta: Pedido · con datos · <ruta>` y no tiene tareas `Owner, en`
- **THEN** el bloque del owner avisa de ese cambio, con `/ios-agent-kit:kit-telefono <ese cambio>`

#### Scenario: Con su prueba

- **WHEN** el mismo cambio tiene `Owner, en iPhone · Release:`
- **THEN** no avisa

#### Scenario: Sin maquetas

- **WHEN** un cambio no cita ninguna `- Maqueta:` y no tiene tareas del owner
- **THEN** no avisa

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
