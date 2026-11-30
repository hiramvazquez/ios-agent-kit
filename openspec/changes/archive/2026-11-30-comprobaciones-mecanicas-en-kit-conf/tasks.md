## 1. El motor

- [x] 1.1 El motor de las reglas, en Python, según el diseño (§2, §3, §4), con su cabecera de
      límites. Verificación: `python3 -I -m py_compile`, y la 1.3.
      *(2026-11-30: `scripts/reglas.py`, con `expresion`, `secretos`, `consola`, `http` y
      `catch-mudo`. Al probarlo contra ValetLavanderia (2.3), todas las reglas pasan a mirar solo
      producción, también `regla`: el diseño §2 lo dice ahora, con fecha.)*
- [x] 1.2 `scripts/verifica.sh`: `regla`, las cuatro con nombre y el paso «reglas del proyecto» si
      `reglas()` existe; `scripts/reglas.sh` (diseño §1). Verificación: `bash -n`, shellcheck, y la
      1.3.
      *(2026-11-30: las funciones viven en `lib-kit.sh`, que cargan `verifica.sh` y `reglas.sh`, con
      el valor por defecto de `FUENTES` en un solo sitio, `FUENTES_POR_DEFECTO`. `bash -n` y
      shellcheck, limpios.)*
- [x] 1.3 Banco: un caso por criterio de la propuesta, más los de hoy en verde. Verificación: en
      verde, también con `/bin/bash` 3.2; contra la versión anterior fallan los nuevos.
      *(2026-11-30: `scripts/verifica-reglas.sh`, «✅ reglas.sh cumple los 8 casos.», también con
      `/bin/bash` 3.2, y en los pasos de `kit.conf` del kit. Contra la versión anterior fallan los
      seis de comportamiento; los dos de «sin `reglas()`» pasan con las dos, porque son guardas.
      `verifica-salidas.sh`, 113 casos en verde.)*
      *(2026-11-30, tras la ronda 1 del revisor, AMBER, por decisión del owner con segunda ronda, un
      arreglo y un caso de banco por cada hallazgo:*
      *- el `catch` se lee sin comentarios ni cadenas, con un `'{'` dentro y la llave en otra línea;*
      *- `consola` caza `System.out` y `System.err`;*
      *- una errata en `reglas()` y una regla que no puede mirar —directorio que no existe, ningún
        fichero— cuentan como rotas;*
      *- `secretos` mira todo lo que git ve, sin topes;*
      *- las reglas de la plantilla van en su propio bloque, que el `sed` del KMP no activa, y sin
        `excepto CancellationException`;*
      *- y los opcionales baratos: `declare -F`, `HTTP://` en mayúsculas, una carpeta `testdrive/`
        de producción, y salida 3 fuera de git o con un `reglas` del PATH.*
      *18 casos, también con `/bin/bash` 3.2; contra la versión de la ronda 1 fallan los diez nuevos.
      Spec y diseño, al día por escrito. Sobre ValetLavanderia, las cuatro de capa siguen en 0.)*
      *(2026-11-30, tras la ronda 2 del revisor, AMBER, por decisión del owner con tercera ronda: un
      error de sintaxis en `kit.conf` —una comilla desparejada en `reglas()`— dejaba la firma en
      verde, porque `.` deja de leer ahí y `reglas()` no llegaba a existir. Ahora `verifica.sh` y
      `reglas.sh` pasan `bash -n` antes de cargarlo, y salen con 3. Más tres opcionales: el `.catch(`
      de Combine no es un `catch`, el aviso del trap va a stderr y una expresión que empieza por `-`
      llega con `--expr=`. 21 casos, también con `/bin/bash` 3.2; contra la versión de la ronda 2
      fallan los tres nuevos de comportamiento.)*
      *(2026-11-30, tras la ronda 3 del revisor, AMBER, por decisión del owner con cuarta ronda: el
      `bash -n` rechazaba un `kit.conf` válido que activa `shopt -s extglob`, y no veía un heredoc
      mal cerrado que esconde `reglas()`. Restando: fuera el `bash -n`; si el texto declara
      `reglas()` y, cargado, no existe, sale con 3 sin firmar. 23 casos, también con `/bin/bash`
      3.2; contra la versión de la ronda 3 fallan los dos nuevos.)*
      *(2026-11-30, tras la ronda 4 del revisor, AMBER, por decisión del owner sin más rondas: `reglas ( )`
      con espacios no se reconocía; arreglado, con un caso que caza el mutante de los paréntesis
      pegados. Y un `unset -f reglas` antes de cargar, para que una función del entorno no la tape.
      Declarados como límite, en `reglas_sin_cargar`, `PIEZAS.md` y la spec: una declaración que no
      empieza la línea no se reconoce, y una línea de texto que empieza por `reglas()` en un heredoc
      bloquea la firma. 24 casos, también con `/bin/bash` 3.2.)*

## 2. Arrancar con ellas

- [x] 2.1 `plantillas/kit.conf.ejemplo`: las reglas, comentadas, en el bloque KMP. Verificación: el
      bloque descomentado pasa `bash -n`; «variables pegadas», en verde.
      *(2026-11-30: hecho, con la cáscara —`shared`, `androidApp`, `iosApp`— fuera de las de capa,
      como dice el encargo. Descomentado, `bash -n` limpio; «variables pegadas», ninguna.)*
      Decisión del owner (2026-11-30), tras la ronda 1 del revisor: no en el bloque KMP, sino en un
      bloque propio, «REGLAS», que su `sed` no activa; el banco lo fija.
- [x] 2.2 `commands/kit-init.md`: proponerlas cuando haya esas capas.
      *(2026-11-30: propone, prueba con `reglas.sh` y no tapa con una excepción lo que encuentre
      una de seguridad o la del `catch` mudo: la deja comentada y se lo dice al owner.)*
- [x] 2.3 ValetLavanderia, de solo lectura: `reglas.sh` con las cuatro de capa y sus módulos, desde
      un `kit.conf` temporal fuera de su árbol. Verificación: 0 hallazgos, con la salida aquí.
      *(2026-11-30, sobre una copia de su árbol de trabajo sin lo generado, con un `kit.conf` temporal
      y las cuatro de capa tal cual las trae la plantilla: «✅ reglas del proyecto: ninguna rota.»
      La primera corrida, con `regla` mirando también los tests y sin la cáscara fuera, dio 30
      falsos positivos: resolver del contenedor es lo que hacen sus tests y `RootView.kt`, que es
      la cáscara. Por eso se cambiaron el motor y la plantilla. Para información, y fuera de este
      criterio: secretos, consola y `http` salen limpios, y la del `catch` mudo encuentra 10 en
      producción, entre ellos los dos `catch (_: PowerSyncException)` de `SesionService.kt:185` y
      `:195`, el hallazgo 4 de la auditoría.)*

## 3. Cierre

- [x] 3.1 `docs/PIEZAS.md` y `docs/FLUJO.md`, donde describen `kit.conf`.
      *(2026-11-30: `PIEZAS.md`, una sección para `reglas.sh` y `reglas.py`, y la fila de `/kit-init`;
      `FLUJO.md`, en el paso de `/kit-verifica`.)*
- [x] 3.2 `bash scripts/verifica.sh` del kit en verde.
      *(2026-11-30: los 13 pasos en verde, con «reglas de kit.conf» nuevo, `verificado:
      2026-11-30T14:38:54Z`. La duplicación de bash entre ficheros, a mano: las 9 de antes.)*
- [x] 3.3 `/kit-revisa`, con el presupuesto declarado antes de la primera ronda.
      *(2026-11-30: cuatro rondas, el presupuesto subido por el owner tras cada una: AMBER, AMBER,
      AMBER, AMBER. Lo que cazaron y su arreglo, en la 1.3. Tras la cuarta, por decisión del owner,
      sin quinta: lo arreglado después lo declara `--cierra`.)*
- [x] 3.4 `/kit-acepta`, una ronda (el cambio toca `scripts/`).
      *(2026-11-30: ACEPTADO, cada criterio ejecutado por el juez, con 14 mutantes del motor que ponen
      su caso en rojo. Dejó dicho que la expresión inválida no tiene caso de banco propio, y que el
      `/kit-init` es prosa y no se ejecutó.)*
- [x] 3.5 `rodaja.sh --cierra`, justo antes de archivar.
      *(2026-11-30: «29 líneas sin revisar · docs/PIEZAS.md, scripts/lib-kit.sh, scripts/reglas.sh,
      scripts/verifica-reglas.sh, scripts/verifica.sh». Son los arreglos de la ronda 4, que el owner
      decidió no pasar por una quinta: la expresión con espacios, el `unset -f`, su caso y los
      límites escritos. Las vio el juez.)*
- En curso: 2026-11-30
- Presupuesto del revisor: 1 ronda
- Ronda 1 del revisor: AMBER · acuerdo 5ecbf3a1
- Presupuesto del revisor: 2 rondas
- Ronda 2 del revisor: AMBER · acuerdo 8a74a1c4
- Presupuesto del revisor: 3 rondas
- Ronda 3 del revisor: AMBER · acuerdo 83a32d60
- Presupuesto del revisor: 4 rondas
- Ronda 4 del revisor: AMBER · acuerdo d01ac186
- Ronda 1 del juez: ACEPTADO · comportamiento: sí
- Sin revisar al cerrar: 29 líneas · docs/PIEZAS.md, scripts/lib-kit.sh, scripts/reglas.sh, scripts/verifica-reglas.sh, scripts/verifica.sh
