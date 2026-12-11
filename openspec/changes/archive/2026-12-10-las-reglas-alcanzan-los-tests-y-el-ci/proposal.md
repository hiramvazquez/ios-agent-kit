# Las reglas alcanzan los tests y el CI

Depende de: ninguno de esta serie. Comparte `scripts/reglas.py`, `scripts/lib-kit.sh` y
`scripts/verifica-reglas.sh` con `las-reglas-se-comprueban-al-escribir`: con los dos aplicados,
una `regla_tests` también avisa al escribir un test. Corrige una frase del D4 de
`las-reglas-del-proyecto-tienen-tope`, que dice que una regla sobre tests tiene que ser un `paso`:
con éste, puede ser una `regla_tests`. Comparte `commands/kit-init.md` y
`plantillas/kit.conf.ejemplo` con los demás, en otra sección.

## Why

El owner lo pide así: con tres personas en un proyecto, las reglas no pueden depender de que cada
uno se acuerde de verificar, ni descubrirse semanas después. Se obliga el resultado, en un sitio que
nadie se salte.

En ValetLavanderia, medido el 2026-12-09 sin cambiar el repositorio:

- **La norma que, rota, esconde las demás es de tests, y ninguna regla mira los tests.** H2 de la
  auditoría de arquitectura: `AGENTS.md` pide probar cada ViewModel con un `XxxLogicMock`, y 18 de
  los 23 ViewModels de `features/` no tienen doble de su Logic. Empezó en `negocio-2` (a2233d6,
  2026-11-30), y con la Logic real dentro del test, ningún test ve dónde vive una regla: H2
  escondía H3 y H10.
- **El proyecto ya lo sufrió.** Su `kit.conf` tiene dos `paso` escritos a mano, «supabase · ningún
  PIN escrito» y «maestro · ningún PIN escrito», con este comentario: «Es un paso y no una regla de
  texto, porque las reglas del kit no miran las carpetas de tests».
- **El texto llega a una parte.** La expresión `ViewModel(` seguido de `Logic(` en los
  `*ViewModelTest.kt` da 21 líneas en 5 de los 12 ficheros. Otras 8 construcciones parten la
  llamada en dos líneas, y algunas Logic se construyen en un ayudante. Lo que pide H2 es una
  correspondencia: cada ViewModel con un doble en sus tests. Eso no es una expresión sobre una
  línea.
- **Nada corre fuera de la máquina de quien commitea.** ValetLavanderia no tiene `.github/`. La
  puerta de commit frena el olvido, no a quien la salta: `--no-verify`, un merge o un rebase pasan
  sin firma (`docs/PIEZAS.md`, «La puerta de commit»). Con tres personas, el que commitea sin
  verificar no lo ve nadie.

## What Changes

- **`regla_tests`**: como `regla`, pero mira solo los tests. Usa el mismo motor y lo que el kit ya
  reconoce como test: carpetas `test`, `tests`, `*Test` (`commonTest`, `jvmTest`), `*Tests`, y
  ficheros `*Test` o `*Tests` (diseño D1).
- **La correspondencia, como `paso` de la plantilla**: en el bloque KMP, comentado, el bucle de la
  auditoría que nombra cada ViewModel sin doble de su Logic en sus tests. Dio 18 aciertos y 0
  falsos positivos en ValetLavanderia (D2).
- **Tests de arquitectura con Konsist, propuestos por `/kit-init`** en un proyecto Gradle. Si el
  owner dice que sí, monta un módulo JVM `konsist/` a partir de `plantillas/konsist/`, con tres
  tests de ejemplo (H2, H5 y H8 de la auditoría), y añade `paso "arquitectura · konsist"`. El kit no
  añade la dependencia sin ese sí, y no instala nada (D3, D4).
- **Una plantilla de CI para GitHub Actions**, `plantillas/ci-kit-verifica.yml.ejemplo`. Corre la
  misma verificación que firma, `verifica.sh`, con el kit fijado a una versión. Falla con «rojo» y
  con «no pude mirar». `/kit-init` la propone (D5).
- **Dos caminos, según se pueda proteger la rama o no.** `/kit-init` no supone cuál es el del
  proyecto (D6):
  - **con protección de rama**: se protege `main` y se exige el check del job del kit. Entonces el
    CI bloquea;
  - **sin ella**: el CI avisa en cada push, pero no impide nada. Lo que bloquea es la puerta
    `pre-commit` local, con su límite: se salta con `--no-verify`, y no existe en una máquina donde
    nadie ha corrido `/kit-verifica`.
- **El kit no adivina el plan.** `/kit-init` lee, sin escribir nada en GitHub, si el repositorio es
  público y si la rama ya está protegida con el check del kit. Si el repositorio es privado y la rama
  no está protegida, pregunta al owner si su plan lo permite. Nunca protege la rama: lo hace el owner
  (D6).
- **`docs/PIEZAS.md`**: en «La puerta de commit», los dos caminos, lo que el kit no puede hacer y
  la lista de qué activar al pasar a un plan con protección de rama. **`README.md`**: su fila.

## Capabilities

### New Capabilities

### Modified Capabilities
- `comprobaciones-mecanicas`: `regla_tests`.
- `preparacion-del-proyecto`: la correspondencia en la plantilla, Konsist propuesto por `/kit-init`,
  la plantilla de CI y la recomendación de proteger la rama.

## Fuera de alcance

- Escribir las reglas de tests, los tests de Konsist o el CI de ValetLavanderia. Son del proyecto.
- Reglas propias de detekt. Se compararon y se descartan (D3).
- Correr `paso_externo` en el CI: necesitan red, credenciales o un dispositivo.
- Proteger la rama desde el kit, o cambiar la configuración de un repositorio.
- CI que no sea GitHub Actions.
- Un CI para el propio kit.

## Criterios de aceptación

- [ ] `scripts/verifica-reglas.sh` en verde con los casos nuevos (abajo). Contra el código de hoy,
      salen en rojo.
- [ ] Sobre una copia de ValetLavanderia, `regla_tests` con la expresión de H2 da las 21 líneas de
      los 5 ficheros, y con la expresión del PIN da lo mismo que su `paso` de `supabase/tests`. Las
      salidas, en `tasks.md`.
- [ ] El `paso` de la correspondencia, descomentado sobre la copia, da los 18 ViewModels de la
      auditoría.
- [ ] Sobre la copia, con el sí del owner, el módulo `konsist/` montado desde la plantilla compila,
      y `./gradlew :konsist:test` falla con los tres casos de la auditoría y pasa cuando se quita la
      causa de cada uno. Se anota en `tasks.md` con la versión de Konsist y el tiempo.
- [ ] La plantilla de CI pasa `actionlint`, si está instalado. Copiada a un repositorio de prueba
      que dé el owner, el job sale en verde con el árbol limpio y en rojo con una regla rota. Las
      dos ejecuciones, enlazadas en `tasks.md`.
- [ ] `commands/kit-init.md` propone Konsist y el CI, y describe los dos caminos: con protección de
      rama y sin ella. Dice cómo lee el estado de la rama sin escribir en GitHub, que pregunta el plan
      cuando no lo puede saber y que no protege la rama. `docs/PIEZAS.md` describe los dos caminos en
      «La puerta de commit», con el límite de la puerta local, y trae la lista de qué activar al pasar
      a un plan con protección. `/kit-init` y la plantilla de CI remiten a esa lista.
- [ ] `claude plugin validate --strict .`, `bash scripts/autocomprueba.sh` y `bash scripts/verifica.sh`
      del kit, en verde.

## Cómo se prueba en el kit

- **Banco, `scripts/verifica-reglas.sh`**, grupo «las reglas que miran los tests». Cada caso cita el
  fallo de ValetLavanderia del que nace:
  - «`regla_tests` caza un ViewModel construido con su Logic real en un `commonTest`»: H2,
    `OfertasViewModelTest.kt:40-41`;
  - «`regla_tests` no mira el código de producción, y `regla` sigue sin mirar los tests»: la
    pareja. La misma expresión en un `commonMain` no sale;
  - «`regla_tests` caza un PIN escrito en `supabase/tests/`»: el `paso` que el proyecto escribió a
    mano porque las reglas no miraban ahí;
  - «una `regla_tests` sin ningún test que mirar sale rota»: lo mismo que ya pasa con `regla`;
  - el caso «la plantilla» comprueba también que el `paso` de la correspondencia, descomentado,
    pasa `bash -n`, y que el bloque KMP no lo activa.
- **Sin eval**: nada de esto es juicio.
- **Lo que el kit no puede correr se mide a mano**, y queda anotado en `tasks.md`. Konsist necesita
  Gradle y red la primera vez; el CI necesita GitHub. Por eso las plantillas llevan en la cabecera
  con qué versión se comprobaron y cuándo.
- **Prosa** (`plantillas/`, `commands/`, `docs/`): `claude plugin validate --strict .`,
  `scripts/autocomprueba.sh` y `grep` de `regla_tests`, `konsist` y `verifica.sh` en los ficheros
  que los nombran. Los dos caminos de la rama se comprueban con `grep` en `commands/kit-init.md` y
  `docs/PIEZAS.md`: los dos aparecen, y la puerta local va con `--no-verify` como límite.
- **La lectura del estado de la rama** no se puede probar en un banco, porque necesita GitHub. Se
  midió el 2026-12-09 con `gh api` y solo con GET, sin escribir nada (diseño D6), y al aplicar se
  repite sobre un repositorio que dé el owner.

## Decisiones del owner

1. **¿Konsist o detekt?** Propuesta: Konsist. Lee todos los source sets de un proyecto KMP desde un
   módulo JVM aparte, y sus tests son tests de arquitectura. Las reglas propias de detekt necesitan
   un módulo de reglas propio, registrado con `detektPlugins`, y en KMP analizan `commonMain` sin
   resolución de tipos (D3).
   Decisión del owner (2026-12-09): sí a la propuesta, Konsist.
2. **¿El CI en macOS?** Propuesta: sí, si `kit.conf` tiene pasos de iOS, que solo corren ahí; si
   no, Linux. Un minuto de macOS cuesta más (D5).
   Decisión del owner (2026-12-09): sí a la propuesta, macOS solo con pasos de iOS.
3. **¿`JAVA_HOME` en el CI?** La plantilla de `kit.conf` lo fija con `/usr/libexec/java_home`, que
   no existe en Linux. Propuesta: que la plantilla use el `JAVA_HOME` que da `setup-java` cuando
   `CI=true`, y el de `java_home` si no (D5).
   Decisión del owner (2026-12-09): sí a la propuesta, el `JAVA_HOME` de `setup-java` con `CI=true`.
4. **¿El plan de ValetLavanderia permite proteger ramas?** Pendiente del plan del owner; el cambio
   cubre los dos casos. ValetLavanderia es un repositorio privado. Según la documentación de GitHub,
   en un privado las ramas protegidas son de GitHub Pro, Team y Enterprise. Si el plan lo permite, se
   protege `main` y se exige el CI. Si es Free, el CI solo avisa y la puerta local es la defensa
   (D6).
   Decisión del owner (2026-12-09): «Free, confirmado por el 403: el CI solo avisa y la puerta local
   es la defensa. El cambio 13 deja escrito qué activar si paso a Pro.»

   El cambio sigue describiendo los dos caminos para cualquier proyecto: el kit no supone el plan.
   Qué activar al pasar a un plan con protección queda en `docs/PIEZAS.md`, en «La puerta de
   commit». `/kit-init`, en el camino B, y la cabecera de la plantilla de CI remiten ahí (D6).

## Impact

- **Cambia**: `scripts/reglas.py`, `scripts/lib-kit.sh`, `scripts/verifica-reglas.sh`,
  `plantillas/kit.conf.ejemplo`, `plantillas/konsist/` (nuevo), `plantillas/ci-kit-verifica.yml.ejemplo`
  (nuevo), `commands/kit-init.md`, `docs/PIEZAS.md`, `README.md`.
- Toca `scripts/`, así que pasa una ronda del juez. El revisor da una ronda.
- **Quien usa el kit**: nada cambia hasta que escriba una `regla_tests` o acepte lo que propone
  `/kit-init`. Konsist añade una dependencia y un módulo al proyecto, solo con su sí. El CI gasta
  minutos de GitHub Actions.

- Aprobado por el owner: 2026-12-09
