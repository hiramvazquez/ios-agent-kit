## ADDED Requirements

### Requirement: Las reglas se comprueban al escribir un fichero

Un hook `PostToolUse` del kit, para `Edit`, `Write` y `MultiEdit`, SHALL correr las reglas de
`kit.conf` sobre el fichero recién escrito. Si rompe una, SHALL salir con 2 y escribir en su salida
de error cada hallazgo con su `fichero:línea` y qué hacer. Si no, SHALL salir con 0 y callar.

**Límite declarado.** Avisa, no deshace. Lo escrito por `Bash`, un generador o un editor no pasa
por aquí.

#### Scenario: Un Write que rompe una regla

- **WHEN** el agente escribe un `*View.kt` con `TimeZone.currentSystemDefault()` y `kit.conf` lo
  prohíbe en las Views con una `regla`
- **THEN** el hook sale con 2
- **AND** su salida de error nombra la regla con ese `fichero:línea`

#### Scenario: Un Write limpio

- **WHEN** el agente escribe un `*View.kt` que no rompe ninguna regla
- **THEN** el hook sale con 0 y no escribe nada en ninguna salida

### Requirement: Al escribir, solo cuenta el fichero escrito

El hook SHALL mirar solo el fichero de la entrada, y solo si es del repositorio del proyecto de la
sesión (`CLAUDE_PROJECT_DIR`), con su `kit.conf`; de otro repositorio NO SHALL cargar nada. Una
`regla` SHALL aplicarse si el fichero está en sus directorios, casa con su patrón y no está
exceptuado; si no, NO SHALL decir nada. `regla_secretos` SHALL mirarlo si git lo ve, aunque esté
fuera de `FUENTES`. El hook NO SHALL correr ningún `paso`, ni compilar, ni guardar estado.

#### Scenario: Hallazgos en otros ficheros

- **WHEN** el repositorio tiene reglas rotas en otros ficheros y el agente escribe uno limpio
- **THEN** el hook sale con 0 sin nombrar ninguno de los otros

#### Scenario: Una ruta exceptuada

- **WHEN** el agente escribe un fichero bajo una ruta que la regla exceptúa
- **THEN** esa regla no dice nada de él

#### Scenario: Un secreto fuera de FUENTES

- **WHEN** el agente escribe un `sb_secret_` en un fichero de `openspec/` y `reglas()` llama a
  `regla_secretos`
- **THEN** el hook sale con 2 y nombra ese `fichero:línea`

#### Scenario: Un fichero de otro repositorio

- **WHEN** la sesión está abierta en un repositorio y el agente escribe un fichero de otro
- **THEN** el hook sale con 0, sin salida
- **AND** el `kit.conf` de ese otro repositorio no se carga

### Requirement: El hook calla donde no hay reglas que mirar

Fuera del repositorio de la sesión, sin `CLAUDE_PROJECT_DIR`, sin `kit.conf`, sin `reglas()`, con
el fichero fuera de un repositorio git o con una entrada que no trae ruta, el hook SHALL salir con 0 sin escribir nada, ni en las salidas ni en disco. SHALL leer su
entrada con un tope de un segundo. Un `kit.conf` que declara `reglas()` y no la deja definida, y una
regla que no puede mirar el fichero, SHALL avisar como un hallazgo.

#### Scenario: Un repositorio sin kit.conf

- **WHEN** el agente escribe un fichero en un repositorio sin `kit.conf`
- **THEN** el hook sale con 0, sin salida
- **AND** `git status` de ese repositorio no cambia

#### Scenario: Una entrada que no se cierra

- **WHEN** el hook recibe un pipe abierto que nunca cierra
- **THEN** sale con 0 en menos de dos segundos

#### Scenario: Un kit.conf roto

- **WHEN** `kit.conf` declara `reglas()` y un heredoc sin cerrar se la traga
- **THEN** el hook sale con 2 y dice que las reglas no se pudieron cargar

### Requirement: Las reglas de un fichero se corren a mano

`reglas.sh --fichero <ruta>` SHALL correr las reglas de `kit.conf` sobre ese fichero solo, con las
mismas reglas de aplicación que el hook y la salida de `reglas.sh`, y SHALL salir con 0 sin
hallazgos, con 1 con alguno y con 3 si el fichero no existe o las reglas no se pudieron cargar. Una
regla que no aplica a ese fichero NO SHALL contar como «no pude mirar».

#### Scenario: Un fichero al que no aplica ninguna regla

- **WHEN** se corre `reglas.sh --fichero` sobre un `README.md` con reglas que solo miran `*.kt`
- **THEN** sale con 0
