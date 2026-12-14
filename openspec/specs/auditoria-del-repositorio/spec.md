# auditoria-del-repositorio Specification

## Purpose

Que alguien mire el repositorio entero contra sus propias reglas, buscando lo que una rodaja o un
acuerdo no pueden enseñar, y lo diga sin decidir por el owner.

## Requirements

### Requirement: El auditor mira el repositorio entero contra sus reglas

El auditor SHALL trabajar con contexto fresco sobre el repositorio entero, no sobre un diff. SHALL
correr las comprobaciones mecánicas del proyecto antes de leer, y SHALL convertir sus reglas
escritas (`AGENTS.md`, `CLAUDE.md` y su doc de arquitectura) en una lista que comprueba sobre todo
el código.

#### Scenario: Una regla del proyecto rota en un cambio ya archivado

- **WHEN** una regla de `AGENTS.md` se incumple en código que ya pasó su revisión
- **THEN** el auditor la nombra con su `fichero:línea`

### Requirement: El auditor busca lo que una rodaja no ve

El auditor SHALL buscar ciclos de vida sin dueño, errores tragados, configuración como superficie
de seguridad, invariantes de dinero y de datos con la configuración equivocada o desfasada, y deuda
anotada en acuerdos archivados que los cambios siguientes empeoraron.

#### Scenario: Una competencia sin la opción por defecto

- **WHEN** un precio se elige como el mínimo entre ofertas y «sin oferta» no entra en la comparación
- **THEN** el auditor lo nombra como hallazgo, con el caso que cobra de más

#### Scenario: Un catch mudo repartido entre cambios

- **WHEN** dos cambios archivados añadieron cada uno un `catch` que no relanza ni deja rastro
- **THEN** el auditor los nombra, aunque ninguna rodaja los contuviera juntos

### Requirement: El auditor informa y no decide

El auditor SHALL devolver hallazgos numerados por gravedad —ALTA, MEDIA o BAJA—, cada uno con
`fichero:línea` y el caso que lo rompe, y SHALL marcar como hipótesis lo que no haya reproducido.
SHALL terminar con `AUDITORÍA: N hallazgos · A altos · M medias · E etiquetadas`, que cuentan solo
los hallazgos numerados. NO SHALL editar código, escribir en el acuerdo ni en `openspec/deuda.md`,
ni dar un veredicto de commit.

#### Scenario: Un repositorio sin problemas

- **WHEN** el auditor no encuentra nada que rompa
- **THEN** su última línea dice `AUDITORÍA: 0 hallazgos · 0 altos · 0 medias · 0 etiquetadas`, o
  los opcionales que haya con `0 altos · 0 medias · 0 etiquetadas`

#### Scenario: El auditor no escribe la deuda

- **WHEN** el auditor termina con hallazgos BAJA
- **THEN** `openspec/deuda.md` está como estaba antes de lanzarlo

### Requirement: Las reglas del lenguaje entran en la lista del auditor

El auditor SHALL leer la skill del kit de cada lenguaje del repositorio —`kotlin-compose` si hay
`.kt`, `swift-swiftui` si hay `.swift`— y SHALL meter sus reglas en su lista de reglas, por debajo
de las del proyecto: donde discrepen, SHALL ganar las del proyecto. Las de nombres y forma NO SHALL
ser hallazgos.

#### Scenario: Una app KMP con su app de iOS en Swift

- **WHEN** el repositorio tiene `.kt` y `.swift`
- **THEN** el auditor lee las dos skills y comprueba sus reglas sobre el código de cada lenguaje

#### Scenario: Una regla del proyecto que discrepa

- **WHEN** el `AGENTS.md` del proyecto permite algo que la skill desaconseja
- **THEN** el auditor no lo da como hallazgo

### Requirement: El auditor etiqueta la clase de una MEDIA

Una MEDIA SHALL llevar, entre su gravedad y el primer `·`, `[datos]` si en algún caso pierde, borra
o pisa datos guardados; `[cobro]` si cobra o guarda como importe una cantidad distinta de la de las
reglas; y `[seguridad]` si deja entrar, leer o cambiar lo que no debe, o saca un dato sensible de
su sitio. Si caben varias, SHALL llevarlas todas. La clase SHALL medirse contra el código de hoy.

#### Scenario: Una MEDIA que pisa lo que otro teléfono cambió

- **WHEN** guardar la edición de un cliente escribe todos los campos del formulario tal como
  estaban al abrirlo, y los clientes se sincronizan entre teléfonos
- **THEN** el hallazgo es ALTA, o MEDIA con `[datos]`

#### Scenario: Una MEDIA que solo se ve

- **WHEN** una pantalla enseña las ofertas de ayer pasada la medianoche, y lo que se cobra no pasa
  por ella
- **THEN** el hallazgo no lleva `[datos]`, `[cobro]` ni `[seguridad]`

#### Scenario: Un cobro de un código que no existe

- **WHEN** una MEDIA cobraría mal el día que exista una pantalla de pedido que todavía no está
  escrita
- **THEN** no lleva `[cobro]`

#### Scenario: Lo que cuenta la última línea

- **WHEN** el informe numera dos MEDIA, una con `[datos]` y marcada como hipótesis, y otra sin
  etiqueta
- **THEN** la última línea dice `· 2 medias · 1 etiquetadas`

### Requirement: La etiqueta no depende de la ronda

`/kit-audita` NO SHALL decirle al auditor en qué ronda va. El auditor SHALL etiquetar igual en
cualquier ronda y lanzado a mano: la etiqueta dice qué rompe el hallazgo, no si va a abrir un
cambio.

#### Scenario: La misma MEDIA en la primera ronda y en la cuarta

- **WHEN** la misma MEDIA que pisa datos sale en una auditoría de ronda 1 y en una de ronda 4
- **THEN** las dos veces lleva `[datos]`
- **AND** el mensaje con el que se lanzó al auditor no nombra la ronda

### Requirement: El auditor no repite lo que ya está en la deuda

El auditor SHALL leer `openspec/deuda.md` si existe. Un hallazgo que ya está en una línea abierta
—la misma causa en el mismo sitio— NO SHALL numerarse ni contarse, salvo que haya crecido o que lo
reproduzca cuando la línea decía hipótesis. De cada línea abierta SHALL decir si sigue o si ya no
está.

#### Scenario: Un catch ya anotado

- **WHEN** `deuda.md` anota el `catch` mudo de `SesionService.entrar` y el código no ha cambiado
- **THEN** el informe no lo numera ni lo cuenta, y dice que sigue

#### Scenario: Otro hallazgo de la misma clase

- **WHEN** `deuda.md` anota el `catch` de `SesionService` y el de `OfertasService`, también mudo, no
  está anotado
- **THEN** el de `OfertasService` es un hallazgo numerado

#### Scenario: Una hipótesis que ahora se reproduce

- **WHEN** `deuda.md` anota una MEDIA como hipótesis y el auditor la reproduce
- **THEN** es un hallazgo numerado, contado en las medias, que dice desde cuándo estaba anotado

### Requirement: Qué abre un cambio y qué va a la deuda

Al cerrar una auditoría, `/kit-audita` SHALL proponer en cambios, sin aplicarlos, los hallazgos ALTA
de cualquier ronda y los MEDIA reproducidos. En una ronda que `ciclo.sh` da `con tope`, una MEDIA
reproducida SHALL abrir cambio solo si lleva etiqueta. Lo demás —los BAJA, los MEDIA sin reproducir
y, en una ronda `con tope`, los MEDIA sin etiqueta— SHALL ir a `openspec/deuda.md`. Lanzada a mano
no hay ronda ni tope. NO SHALL escribir un PRD para arreglarlos.

#### Scenario: Un BAJA

- **WHEN** la auditoría da un hallazgo BAJA
- **THEN** `deuda.md` gana su línea
- **AND** no se propone ningún cambio por él

#### Scenario: Una MEDIA sin reproducir

- **WHEN** la auditoría da una MEDIA marcada como hipótesis, con etiqueta o sin ella
- **THEN** su línea en `deuda.md` dice `MEDIA`, su etiqueta si la trae, y lo que falta para
  confirmarla
- **AND** no se propone ningún cambio por ella

#### Scenario: Una ALTA

- **WHEN** la auditoría da un hallazgo ALTA, en cualquier ronda
- **THEN** se propone un cambio que lo arregla, sin aprobarlo ni aplicarlo

#### Scenario: Una MEDIA etiquetada en la primera ronda

- **WHEN** la auditoría de una ronda sin tope da una MEDIA reproducida con `[datos]`
- **THEN** se propone un cambio que la arregla, como con cualquier MEDIA reproducida

#### Scenario: Una MEDIA sin etiqueta en una ronda con tope

- **WHEN** `ciclo.sh` da la ronda `con tope` y la auditoría da una MEDIA reproducida sin etiqueta
- **THEN** `deuda.md` gana su línea
- **AND** no se propone ningún cambio por ella

#### Scenario: Una MEDIA de seguridad en una ronda con tope

- **WHEN** `ciclo.sh` da la ronda `con tope` y la auditoría da una MEDIA reproducida con
  `[seguridad]`
- **THEN** se propone un cambio que la arregla

#### Scenario: A mano

- **WHEN** el owner lanza `/kit-audita` fuera del ciclo y da una MEDIA reproducida sin etiqueta
- **THEN** se propone un cambio que la arregla, sin `- PRD:` ni `- Corrige:`

### Requirement: La deuda de las auditorías es una lista

`openspec/deuda.md` SHALL llevar una línea por hallazgo:
`- [ ] AAAA-MM-DD · GRAVEDAD [etiqueta] · `fichero:línea` · <auditoría de la que sale> · <qué rompe> ·
reproducido | hipótesis: <qué falta>`, con la etiqueta solo si el hallazgo la traía. La escribe
`/kit-audita` al cerrar la auditoría, añadiendo al final.

#### Scenario: Una línea por hallazgo

- **WHEN** la auditoría da dos BAJA
- **THEN** `deuda.md` gana dos líneas, cada una con su fecha, su gravedad, su `fichero:línea` y la
  auditoría de la que sale

### Requirement: Una línea de deuda se cierra, no se borra

`/kit-audita` SHALL marcar `[x]`, con la fecha, la línea que el auditor diga que ya no está, y la de
un hallazgo que vuelve por haber crecido y va otra vez a deuda. NO SHALL borrar ninguna. Cada
hallazgo SHALL tener una sola línea abierta.

#### Scenario: Lo que ya no está

- **WHEN** el auditor dice que una línea abierta de `deuda.md` ya no está
- **THEN** esa línea pasa a `[x]` con la fecha de esa auditoría, y no se borra

#### Scenario: Un hallazgo que creció y vuelve a la deuda

- **WHEN** una línea abierta anota una norma rota en un sitio, el auditor la numera de nuevo porque
  ya son cuatro, y en una ronda `con tope` va otra vez a deuda
- **THEN** `deuda.md` gana una línea con los cuatro sitios
- **AND** la vieja pasa a `[x]` con `creció` y la fecha, y no se borra

### Requirement: Una norma incumplida en tres sitios o en los tests es MEDIA como mínimo

Una norma escrita del proyecto incumplida en tres sitios o más, o en el código de los tests, SHALL
ser MEDIA como mínimo, aunque no haga daño hoy. Incumplida en uno o dos sitios de producción y sin
daño, SHALL seguir siendo BAJA.

#### Scenario: Tres Views pasan el ViewModel a sus hijos

- **WHEN** `AGENTS.md` dice que la View no pasa el ViewModel a sus composables hijos y tres Views lo
  hacen
- **THEN** el hallazgo es MEDIA

#### Scenario: Una sola View

- **WHEN** solo una View lo hace y no hay daño
- **THEN** el hallazgo es BAJA

#### Scenario: En los tests

- **WHEN** `AGENTS.md` pide probar el ViewModel con un doble de su Logic y un test lo prueba con la
  Logic real
- **THEN** el hallazgo es MEDIA como mínimo

### Requirement: El auditor cuenta la deriva de cada norma declarada

De cada norma de `NORMAS`, el auditor SHALL decir en su lista de reglas en cuántos sitios se incumple
hoy y, si `openspec/deuda.md` tiene una línea de esa norma, cuántos decía. Una norma que el proyecto
asigna al revisor y no está en `NORMAS` SHALL salir como que no la comprueba nadie.

#### Scenario: Una deriva que crece

- **WHEN** `deuda.md` anota la norma `T2` con 1 sitio y hoy se incumple en 20
- **THEN** la lista dice `T2` con 20 sitios y 1 en la anterior

#### Scenario: Una fila «el revisor» sin declarar

- **WHEN** la doc de arquitectura dice que el revisor hace cumplir `R5` y `NORMAS` no trae su
  sección
- **THEN** la lista dice que `R5` no la comprueba nadie

### Requirement: El auditor contrasta las decisiones con sus referencias

Si `kit.conf` declara `REFERENCIAS`, el auditor SHALL contrastar con ellas las decisiones de la doc
de arquitectura: cada línea `Contraste:`, cada afirmación en prosa de que algo es igual a una
referencia, y cada decisión sin línea que nombra una pieza que la referencia también tiene. SHALL
abrir los ficheros de la referencia que necesite para eso, y no la referencia entera.

#### Scenario: Una doc que dice «mismo contrato»

- **WHEN** la doc de arquitectura dice que sus piezas tienen el mismo contrato que las de la
  referencia, y su `Coordinator` no tiene la pila propia de la capa modal que la referencia sí
  tiene
- **THEN** el auditor lo nombra como hallazgo, con el fichero de la doc y el de la referencia

#### Scenario: Un desvío escrito

- **WHEN** la decisión lleva `Contraste:` con `se aparta`, en qué, qué se pierde y por qué, y la
  referencia dice eso
- **THEN** el auditor no lo nombra como hallazgo

### Requirement: La gravedad de un desvío depende de lo que se afirmó

Una afirmación de igualdad que la referencia contradice SHALL ser MEDIA. Una decisión que se aparta
de la referencia sin decirlo SHALL ser BAJA. Una referencia que no está en esta máquina SHALL ir a
«Lo que no pude mirar», no a los hallazgos.

#### Scenario: Una referencia que no está

- **WHEN** `kit.conf` declara una referencia cuya ruta no existe
- **THEN** el auditor la nombra en «Lo que no pude mirar»
- **AND** su línea `AUDITORÍA:` no cuenta nada por ella

### Requirement: Cada regla escrita dice quién la comprueba

En su lista de reglas del proyecto, el auditor SHALL decir de cada una quién la comprueba: una
`regla` o un `paso` de `kit.conf`, por su nombre; un test; el compilador; o nadie. «Nadie» SHALL
distinguir la regla que se puede comprobar buscando texto de la que es de juicio.

#### Scenario: Una regla que ya está en kit.conf

- **WHEN** `AGENTS.md` dice «No uses `!!`» y `kit.conf` tiene una `regla` que lo busca
- **THEN** la lista dice que la comprueba esa `regla`, por su nombre

#### Scenario: Una regla de juicio

- **WHEN** `AGENTS.md` dice «No pongas lógica de negocio en el ViewModel»
- **THEN** la lista dice que nadie la comprueba y que es de juicio
- **AND** no propone una `regla` para ella

### Requirement: El auditor propone, probada, la regla de texto que falta

Para cada regla que nadie comprueba y que se puede buscar como texto en el código de producción, el
auditor SHALL proponer la línea `regla` de `kit.conf`. SHALL probarla antes con `reglas.py` sobre el
código de hoy, sin cambiar el repositorio, y SHALL decir cuántos casos da. Una propuesta NO SHALL
contar como hallazgo.

#### Scenario: Una regla escrita que nadie comprueba

- **WHEN** `AGENTS.md` dice «No uses `!!`», `kit.conf` no lo busca y el código no tiene ninguno
- **THEN** el auditor propone una `regla` que busca `!!` en los `.kt`
- **AND** dice que, probada sobre el código de hoy, da 0 casos
- **AND** su línea `AUDITORÍA:` no la cuenta
