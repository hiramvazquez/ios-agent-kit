# Design

## Context

- `recuento_tareas` (`lib-kit.sh`) cuenta `- [ ]` y `- [x]`, y lo usan `estado.sh`, el digest de
  cada turno y `ciclo.sh`. No distingue de quién es una tarea.
- `juez_indicado` (`lib-kit.sh`) mide si merece la pena el juez: más de cinco ficheros, o el
  acuerdo movido tras la ronda 1. La norma vive en `/kit-acepta`, y `estado.sh` pinta la medida.
  `/kit-ciclo`, en `aplica`, ya pasa por `/kit-estado` antes del juez.
- `estado.sh` solo lee y no tiene banco. Lo que decide cada línea vive en `lib-kit.sh`, y
  `juez_indicado` se prueba en `verifica-rodaja.sh`.
- En ValetLavanderia, 29 de los 51 cambios archivados llevan alguna tarea con «owner» (medido con
  `grep` sobre `- [x]`). Casi todas dicen «Pedir al owner que…» o «avisar al owner», y se
  marcaban al pedir. El resultado, cuando lo hay, va en una nota debajo, con forma libre.

## Goals / Non-Goals

**Goals:**
- Una sola lectura de las tareas del owner, en `lib-kit.sh`, que usen `estado.sh` y `ciclo.sh`.
- Que `/kit-estado` conteste «¿qué espera del owner?» sin leer la bitácora.
- Que no se lance el juez para descubrir que falta una prueba.

**Non-Goals:**
- Decidir qué pruebas lleva un cambio: es `la-prueba-en-el-telefono-sale-del-cambio`.
- Un comando para que el owner escriba sus resultados.

## Decisions

### D1. La tarea empieza por `Owner`, y el dispositivo va tras «en»

`- [ ] 6.1 Owner, en iPhone · Release: entra y sale de «Precios» tres veces.` La expresión es
`^- \[[ x]\] ([0-9][0-9.]* )?Owner(, en ([^:]+))?: `, y el dispositivo es el tercer grupo. Una sola
expresión, en `lib-kit.sh`, como las de las rondas (`RE_RONDA_REVISOR`).

- **Por qué «Owner»:** es la palabra que el proyecto ya usa, y se lee en español sin marca.
- **Descartado:** una etiqueta `[owner · iPhone]`. Se lee peor, y el corchete compite con el de la
  casilla.
- **Descartado:** un emoji. El kit ya depende de emojis en `estado.sh` y lo declara como límite;
  no se añade otro.

### D2. El resultado, en una línea debajo, y manda el último

`      - Resultado: 2026-12-08 · iPhone 15 Pro · Release · bien`. Pertenece a la tarea de encima, hasta
la siguiente línea `- [`. El dispositivo es lo que va entre la fecha y el veredicto, y el veredicto
empieza por `bien`, `hecho` o `falla:`. Si hay varios resultados, vale el último: una falla
arreglada en el mismo cambio se vuelve a probar y se anota debajo.

- **Descartado:** el resultado en la misma línea de la tarea. La tarea la escribe quien propone y el
  resultado el owner: en líneas distintas, ninguno reescribe al otro.

### D3. El dispositivo se compara por palabras, y el simulador no vale por un teléfono

Cada palabra de la tarea («iPhone», «Release») tiene que estar en el resultado, sin distinguir
mayúsculas. Un resultado con «simulador» o «emulador» no vale si la tarea no los nombra.

- **Por qué dos reglas:** con la primera sola, «simulador iPhone 17 Pro» pasaría por «iPhone».
  Es el caso de `modulos-y-reglas-de-dependencia`.
- **Descartado:** un vocabulario cerrado de dispositivos. El Realme del owner no estaría.

### D4. Dos sitios para escribir, uno para mirar

- Lo que es de un cambio, en su `tasks.md`. Lo que no, en `openspec/pendientes-del-owner.md`.
  `/kit-estado` junta los dos al leer, en su primer bloque.
- **Descartado:** un fichero derivado de las tareas. Alguien tendría que regenerarlo, y
  `estado.sh` y `ciclo.sh` solo leen. Entre dos regeneraciones mentiría.
- **Descartado:** todo a mano en el fichero. Cada prueba estaría en su tarea y en el fichero, y la
  copia que se olvide es la que miente.
- El fichero vive en `openspec/`, fuera de la firma, como `ciclo.md`: escribirlo no la invalida.
- Formato: `- [ ] AAAA-MM-DD · <qué> · bloquea: <qué, o nada>`. Una línea `- [ ]` que no lo siga se
  cuenta y se avisa. No se calla, que es justo lo que el fichero existe para evitar.

### D5. La comprobación previa vive en `lib-kit.sh`, la pinta `estado.sh` y la obedece `/kit-acepta`

`tareas_del_owner <cambio>` imprime una línea por tarea del owner (número, dispositivo y estado:
`contestada`, `sin-resultado`, `otro-dispositivo` o `falla`). Deja puestas tres variables:
- `OWNER_N`;
- `OWNER_PENDIENTES`, las que no cuentan como contestadas;
- `OWNER_SIN_MARCAR`, las que siguen `[ ]`, para que `ciclo.sh` sepa si a un cambio solo le
  quedan tareas del owner.

`estado.sh` la usa para el primer bloque y para la línea del juez. `/kit-acepta` dice que no se
lanza mientras esa línea diga «espera al owner». `/kit-ciclo` ya pasa por `/kit-estado` antes del
juez.

- **Descartado:** meterlo en `juez_indicado`. Esa función dice si el juez merece la pena, y esto
  dice «todavía no». Mezclarlas cambiaría `coste-del-juicio` sin necesidad.
- **Descartado:** un modo nuevo en `rodaja.sh`. Sería otra superficie que mantener para la misma
  medida.
- **Descartado:** que lo diga el juez. Lanzarlo para que pare en la primera lectura sigue costando
  su arranque, y es lo que se quiere evitar.

### D6. `estado.sh` gana banco: `scripts/verifica-estado.sh`

Lo que se prueba es su salida: que el bloque del owner sale primero y la línea del juez. Eso no lo
cubre probar la función suelta. Va como paso de `kit.conf`, junto a los demás bancos, y la cabecera
de `estado.sh` deja de decir que no lo tiene.

### D7. La norma, en `docs/FLUJO.md`

Una sección nueva, «Lo que espera del owner», con los tres formatos y quién escribe cada cosa.
`/kit-acepta`, `/kit-estado` y `/kit-ciclo` enlazan ahí y no repiten los formatos. El comentario de
las expresiones en `lib-kit.sh` también apunta ahí.

### D8. En `/kit-ciclo`, solo la sección de la bitácora

Una frase: un pendiente del owner no va en la `nota:`, va en su tarea o en el fichero, y la nota
lo nombra. Las otras secciones de `/kit-ciclo` las tocan `el-estado-del-ciclo-se-comprueba` y
`la-prueba-en-el-telefono-sale-del-cambio`.

## Risks / Trade-offs

- **[Un formato distinto no se ve]** → Una tarea del owner mal escrita cuenta como del agente. Se
  declara en el comando y en `docs/PIEZAS.md`.
- **[Un resultado vago pasa]** → «bien» no dice qué se comparó, como en `catalogo-2`. Que la tarea
  diga qué tiene que verse es trabajo de quien la escribe (la propuesta 7). El juez lo sigue viendo.
- **[Un resultado anterior a un arreglo sigue valiendo]** → El caso de `design-system-2`. Comparar
  fechas con commits pediría saber qué commit toca qué pantalla. Se declara.
- **[El primer bloque alarga `/kit-estado`]** → Una línea por pendiente. Si no hay nada, una sola.

## Migration Plan

- Nada en el kit: sin tareas del owner, `/kit-estado` dice que no hay nada, y la línea del juez es
  la de hoy.
- En ValetLavanderia, las pruebas pendientes de los cambios activos (`pedidos-2b`, `2c`, `2d` y
  `2e`) se reescriben a mano como tareas `Owner, en …:`, y lo pendiente fuera de cambios pasa al
  fichero. Es del proyecto; el kit no lo migra.
