# Un paso falla igual con cualquier bash

Depende de: ninguno. Va antes de `el-estado-del-ciclo-se-comprueba` por orden, no por código: hasta
que se arregle, el propio kit no se puede firmar con el `bash` del PATH de esta máquina.

## Why

`verifica.sh` ejecuta cada paso dentro de la condición de un `if`
(`if out=$("$@" 2>&1); then`, línea 119). Dentro de una condición, bash 5 apaga `set -e` y el
`trap ERR` también en lo que corre la sustitución de comandos; bash 3.2, el de macOS, no. Así que un
paso que se apoya en cualquiera de los dos falla con 3.2 y **sale en verde con 5**.

Medido el 2026-12-14, con un repositorio de prueba y los dos bash (3.2.57 y 5.3.20):

| `kit.conf` | bash 3.2 | bash 5 |
|---|---|---|
| `reglas()` llama a `regla_secreto`, que no existe | rojo, salida 1 | **verde, firma** |
| un paso es una función con `set -e` y su primer comando falla | rojo, salida 1 | **verde, firma** |
| lo mismo, con `paso_externo` y `--externos` | rojo | **verde** |

1. **Es la firma que el kit promete no dar.** La spec `comprobaciones-mecanicas` ya exige que una
   errata en `reglas()` salga en rojo, «en vez de firmar en verde sin haber mirado nada». Con bash 5
   no se cumple.
2. **A quién alcanza.** A cualquiera con un bash 5 antes que `/bin` en el PATH: el de Homebrew, o el
   de un runner de Linux. En esta máquina, desde el 2026-12-14. ValetLavanderia declara `reglas()` y
   está expuesta; no consta que tenga una errata. AppStarter no: no declara `reglas()`, y sus pasos
   con `set -e` van en `bash -c`, que es otro proceso.
3. **El kit no se puede firmar.** El caso «una errata en reglas() pone el paso en rojo» de
   `verifica-reglas.sh` sale rojo con bash 5 (43 de 44), y `lo-que-espera-del-owner-en-un-sitio`
   hubo que firmarlo forzando 3.2.

Una regla que existe y se rompe se detecta bien con los dos: el fallo es solo el del comando que no
llega a mirar nada.

## What Changes

- **`verifica.sh` ejecuta el paso fuera de la condición** y mira su código de salida después. Un paso
  que falla con un bash falla con los dos. Vale para `paso`, para `paso_externo` y para el paso
  «reglas del proyecto», porque los tres pasan por la misma función.
- **Un `kit.conf` con `set -e` sigue dando su informe.** Sin la condición, un paso en rojo mataría
  ahí la verificación, sin informe. Se guarda y se repone la opción alrededor del paso.
- **El límite que queda, declarado**: si el `kit.conf` llama a `paso` dentro de un `if` o delante de
  un `||` o un `&&`, la condición es la suya, y con bash 5 el `set -e` de una función sigue apagado.
- **Los límites de la firma del propio kit** dicen que los bancos corren con el `bash` del PATH, y
  que con el otro no se han probado.

## Capabilities

### New Capabilities

Ninguna.

### Modified Capabilities

- `verificacion-firmada`: dos requisitos nuevos. Que el resultado de un paso no dependa de la versión
  de bash, y que un paso en rojo no corte la verificación, que ya es así y no estaba escrito.

`comprobaciones-mecanicas` no cambia: su escenario «Una errata en reglas()» ya pide el rojo; lo que
falla es el código.

## Fuera de alcance

- Que la firma del kit corra los bancos con los dos bash. Costaría otro tanto de lo que tarda hoy,
  1 min 50 s. Aquí se declara el límite.
- Que la firma de un proyecto diga con qué bash corrió.
- Publicar versión. Los proyectos usan la 2.8.2 instalada, que lleva el fallo: les llega al publicar.

## Criterios de aceptación

1. Con bash 5 y con 3.2, los tres `kit.conf` de la tabla salen en rojo, con salida 1 y sin firma
   válida.
2. Con los dos, un `kit.conf` con `set -e` y un paso en rojo da el informe completo, con los pasos
   que van detrás.
3. Con los dos, todos los bancos del kit salen en verde, y `verifica.sh` firma el kit con el `bash`
   del PATH.

## Cómo se prueba en el kit

- El banco no gana casos. El de `verifica-reglas.sh`, «una errata en reglas() pone el paso en rojo»,
  ya fija el fallo: con bash 5 está rojo hoy y sale verde con el arreglo.
- La función con `set -e` y el `kit.conf` con `set -e` se miden a mano con los dos bash y se anotan
  en `tasks.md`: no consta ningún proyecto en el que hayan fallado.

## Decisiones del owner

- Decisión del owner (2026-12-14), tras la ronda 1 del revisor: arreglar los dos hallazgos de código
  —un `trap 'return 1' ERR` del `kit.conf`, que pasaba a firmar en verde, y el informe que se perdía
  con `set -e` al buscar duplicados— y pasar una segunda ronda. Y escribir como límite que un
  `[[ … ]]` o un `(( … ))` que falla se trata distinto en 3.2 y en 5: «Un paso que falla con un bash
  falla con los dos» vale con esa excepción.
- Decisión del owner (2026-12-14), tras la ronda 2 del revisor: apartar el `trap … ERR` del proyecto
  del código del kit y reponerlo dentro del paso, en vez de contar el paso por adelantado, y una
  tercera ronda corta sobre esas líneas. Queda como límite un trap que convierte el fallo en éxito.

## Impact

- **Cambia**: `scripts/verifica.sh` (la función que corre un paso), `docs/PIEZAS.md` (una frase en
  sus límites) y `kit.conf` (una línea en `LIMITES`).
- **No cambia**: `lib-kit.sh`, `reglas.sh` —que ya corre las reglas fuera de una condición—, la
  plantilla de `kit.conf`, el formato de la firma ni el del informe.
- **Quien usa el kit**: con bash 3.2, nada. Con bash 5, un paso que salía en verde sin haberse
  completado puede salir en rojo; es el fallo que se quiere ver.
- **Juez**: toca `scripts/`, así que pasa una ronda.

- Aprobado por el owner: 2026-12-14
