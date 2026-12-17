---
description: Cómo estamos — lo que queda sin guardar, los cambios activos con sus rondas y si toca juez, la firma, los duplicados y la versión del kit. Al instante, sin compilar.
allowed-tools: Bash
---

```bash
bash "${CLAUDE_PLUGIN_ROOT}/scripts/estado.sh"
```

Enseña la salida tal cual. No compila, no toca la red ni escribe en tu árbol, y tarda menos de un
segundo: úsalo cuando alguien pregunte en qué punto está, en vez de juntarlo a mano.

Reglas al leerla:

- **Empieza por lo que espera del owner**: sus tareas sin contestar de cada cambio activo, con la
  primera línea de su texto y por qué no cuentan, y las líneas abiertas de
  `openspec/pendientes-del-owner.md`. Los formatos están en `${CLAUDE_PLUGIN_ROOT}/docs/FLUJO.md`,
  «Lo que espera del owner»: lo escrito de otra forma no sale. Si el owner te da un resultado en el
  chat, anótalo debajo de su tarea, con sus palabras; si es una falla sin un `→` a otro cambio
  que existe, `/ios-agent-kit:kit-telefono <cambio>` abre el cambio que la arregla.
- **Un `⚠️` de maquetas** es un cambio que cita alguna `- Maqueta:` con ruta y no tiene ninguna tarea
  del owner en un dispositivo: sus pantallas solo se han visto en el simulador. La escribe
  `/ios-agent-kit:kit-telefono <cambio>`, entero: con el cambio detrás, el nombre corto no existe.
  Dice que no hay ninguna, no cuál falta.
- **No es una puerta.** Sale con 0 aunque algo esté en rojo. Cada línea en rojo se arregla con su
  comando: la firma con `/kit-verifica`, los duplicados con `/kit-duplicados`.
- **«Sin empujar» y «sin traer» son respecto al último `fetch`.** Si importa, haz `git fetch`
  primero.
- **Cada cambio activo trae dos líneas más**: en qué ronda del revisor va contra su presupuesto
  —«agotado» quiere decir que decide el owner— y, si el juez no ha pasado, si está indicado y
  por qué, medido como dice `/kit-acepta`. Si la del juez empieza por «espera al owner», no se lanza
  hasta que esas tareas estén contestadas. Lo lee del acuerdo: una línea de ronda o de
  presupuesto escrita a mano con otro formato no se cuenta.
- **«para el siguiente: N sin proponer»** son peticiones del owner anotadas a mitad, sin un `→` a un
  cambio que existe. Cada una se propone antes de cerrar, como dice
  `${CLAUDE_PLUGIN_ROOT}/docs/FLUJO.md`, «Archivar»; hasta entonces, `rodaja.sh --cierra` no cierra.
- **La línea de la firma dice su alcance**: con qué toolchain se verificó y si el proyecto
  declara límites. Sale incluso cuando la firma ya no vale, que es cuando se pregunta.
- **Lo que sí toca, dicho:** carga el `kit.conf` del proyecto para saber dónde buscar duplicados y
  qué doc de arquitectura medir —en un repositorio clonado de fuera, eso es ejecutar código que no
  has leído—, y al comprobar la firma git puede refrescar la caché de su índice (`.git/index`). Por
  parte del kit, tu árbol y lo stageado no cambian.
