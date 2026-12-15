# Design

## Context

Los tres tipos de paso pasan por `_kit_corre_paso`, en `scripts/verifica.sh`. El comentario de
`reglas_del_proyecto`, en `lib-kit.sh`, ya avisa de que no se llame dentro de un `if` o de un `||`, y
`reglas.sh` lo cumple; `_kit_corre_paso` es el único sitio que no.

## Goals / Non-Goals

**Goals:** el mismo resultado con bash 3.2 y con 5, sin cambiar lo que ve un proyecto con 3.2.

**Non-Goals:** detectar qué bash corre, o exigir uno.

## Decisions

### D1. La salida se guarda fuera de la condición

```bash
    local _kit_r _kit_e=+e
    case $- in *e*) _kit_e=-e ;; esac
    set +e; out=$("$@" 2>&1); _kit_r=$?; set "$_kit_e"
    if [ "$_kit_r" -eq 0 ]; then
```

- **Por qué el `set +e`.** La condición protegía de un `kit.conf` con `set -e`. Medido: quitándola
  sin más, un paso en rojo acaba la verificación con salida 1 y sin una línea de informe, con los dos
  bash. Con `set +e` alrededor, el informe sale entero. Se repone porque la opción es del proyecto:
  un comando suelto de `verificaciones()` que falle después de un paso sigue cortando, como hoy.
- **No cambia lo que ve el paso.** Una sustitución de comandos empieza sin `set -e` aunque quien la
  llama lo tenga, en las dos versiones. Medido.
- **Los nombres llevan prefijo**, como pide el comentario de esa zona: en bash, una función de
  `kit.conf` ve las variables locales de quien la llama, y un `r` o un `e` suyos quedarían tapados.

- **Tras la ronda 1 del revisor, dos líneas más.** El paso se cuenta en `FALLOS` antes de ejecutarlo
  y se descuenta si acaba bien, porque un `trap … ERR` del `kit.conf` con `return` salía de la función
  antes de contarlo. Y `set +e; trap - ERR` después del último paso, donde acaba lo del proyecto. No
  antes: un comando suelto de `verificaciones()` que falla con `set -e` debe seguir cortando.
- **Tras la ronda 2, el trap se aparta en vez de contar por adelantado.** Contar el paso antes de
  ejecutarlo hacía que uno que lee `FALLOS` viera un fallo de más, y no cubría un trap que acaba en
  `return 0`. La causa común es que el `trap … ERR` del proyecto seguía activo en el código del kit:
  se guarda con `trap -p ERR`, se quita, y se repone dentro de la sustitución, para que siga
  actuando en las funciones del paso, y otra vez al salir. Sustituye a la cuenta previa.

Alternativas descartadas:

- **Ejecutar el paso en segundo plano y recogerlo con `wait`.** Dentro de una condición, el segundo
  plano tampoco se para: medido, falla con los dos bash, y 3.2 ahí hoy va bien.
- **Que `reglas_del_proyecto` no use el `trap ERR`.** Arregla las reglas y deja sin arreglar la
  función con `set -e`, que es la misma causa.

### D2. El límite se declara donde lo lee quien escribe un paso

El comentario de `_kit_corre_paso` dice por qué no va en la condición, en dos o tres líneas. Lo que
el proyecto no debe hacer va en `docs/PIEZAS.md`, en los límites de `verifica.sh`. Un `paso` dentro de
una condición no tiene uso —siempre devuelve 0—, así que no se añade un aviso en tiempo de ejecución.

## Risks / Trade-offs

- **Un proyecto con bash 5 ve en rojo un paso que firmaba en verde.** → Es el fallo que se busca, y el
  informe enseña las últimas líneas del paso.
- **El kit se prueba con un solo bash en cada firma.** Quien lo instala en macOS suele tener 3.2. → Se
  declara en `LIMITES`; este cambio se mide con los dos.
