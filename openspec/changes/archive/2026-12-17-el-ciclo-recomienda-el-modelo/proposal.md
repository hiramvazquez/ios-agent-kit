# El ciclo recomienda el modelo de cada cambio

Depende de: nada. Usa la línea `- Tipo:` de `el-presupuesto-del-revisor-por-tipo-de-cambio` y la
tabla «Cuántas rondas merece esto» de `docs/FLUJO.md`.

## Why

Nadie elige el modelo según el cambio. La sesión que aplica hace todas las tareas con el modelo con
el que se abrió, y los cuatro agentes del kit (`reviewer`, `aceptacion`, `auditor`, `visual`) fijan
`model: opus` en su cabecera. Medido el 2026-12-17 en las transcripciones locales de Claude Code
(`~/.claude/projects`):

- **Las sesiones principales**, que son las que implementan, se llevan el 78,2 % de los tokens.
- **El `Explore` de serie, el 0,64 %**: 16 corridas, todas en Opus. Según la documentación de Claude
  Code, corre en el modelo de la sesión, no en Haiku. Un agente llamado `Explore` en
  `.claude/agents/` del proyecto lo sustituye y conserva su propio `model:`. Un plugin no puede
  hacerlo: sus agentes van con el prefijo del plugin y son los de menor prioridad.

La mayor parte del coste está, por tanto, en el modelo de la sesión que aplica, y eso lo decide el
tipo de cambio mejor que la costumbre.

## What Changes

- **`ciclo.sh`, en `aplica`, recomienda el modelo de la sesión** según el acuerdo:
  - `dominio` e `interfaz`: Sonnet;
  - `transversal`: Opus;
  - y Opus, sea cual sea el tipo, si el acuerdo dice que toca seguridad o dinero.

  Sin `- Tipo:`, no recomienda nada. La recomendación sale de una columna nueva de la tabla «Cuántas
  rondas merece esto», de donde ya sale el presupuesto: un solo sitio.
- **Seguridad y dinero no son tipos.** Lo dice una línea opcional del `proposal.md`, `- Toca:
  seguridad` o `- Toca: dinero`, que escribe quien propone y el owner aprueba con el resto. Es el
  mismo juicio que ya pide la plantilla de OpenSpec («si la propuesta toca dinero, permisos o
  borrado de datos…»).
- **`/kit-ciclo` la enseña y la deja en la bitácora**: `- modelo: recomendado sonnet (dominio) · la
  sesión, opus`. **Solo recomienda**: no cambia el modelo. Para seguirla, el owner abre la sesión
  que aplica con ese modelo.
- **Un `Explore` en Haiku, que propone `/kit-init`.** El kit trae la plantilla de un agente
  `Explore`, de solo lectura y con `model: haiku`. `/kit-init` propone copiarla a
  `.claude/agents/Explore.md` del proyecto, y solo la escribe con el sí del owner, como el CI.
- **Los cuatro agentes del kit siguen en Opus.**

## Lo que se midió

**Cómo.** Decisión del owner (2026-12-17): «Solo un cambio, tope 20 USD». Se midió un cambio real de
ValetLavanderia, `cuarta-1-sin-sesion-no-sube-y-peso-maximo` (dominio, 7 tareas), reconstruido en
una copia del scratchpad desde el padre de su commit (`eac480a~1`), sin remoto y sin el enlace a
Supabase. Se aplicó dos veces con el kit 2.8.2 y el mismo prompt: verificar, presupuesto de 2 rondas
y revisar hasta GREEN. Una vez con la sesión en Sonnet 5.5, la recomendación para su tipo, y otra en
Opus 5.5, como hoy. El revisor, en Opus en las dos. Gasto: 6,67 USD.

| brazo | coste | minutos | rondas del revisor | tokens de la sesión (caché leída · escrita) |
|---|---|---|---|---|
| Sonnet (con la recomendación) | 2,39 USD: 1,39 Sonnet + 1,00 el revisor | 8,5 | 2: RED, GREEN | 5,67 M · 131 k |
| Opus (sin ella) | 4,28 USD, todo Opus | 11,0 | 1: GREEN | 6,36 M · 153 k |

- **Con Sonnet, un 44 % menos de coste y 2,5 minutos menos**, aun con una ronda más del revisor.
- **La ronda de más fue un RED de corrección**: sin sesión, una respuesta de cero filas se seguía
  anotando y descartando, y el cambio se perdía. Opus lo hizo bien a la primera; el revisor lo cazó
  en Sonnet, y las dos versiones finales coinciden. En Valet, este cambio también tuvo RED y GREEN.
- **Ese fallo es de seguridad**, y `cuarta-1` («nada sube sin sesión») habría llevado `- Toca:
  seguridad`: la recomendación habría sido Opus. Lo medido es, por tanto, el coste de equivocarse
  de clase: una ronda más y un fallo que solo detuvo el revisor.

**Límites.**
- Un solo cambio y una corrida por brazo: no hay varianza medida.
- Los dos brazos corrieron a la vez y compartieron el simulador de iOS. Los dos tuvieron una
  primera verificación en rojo que no se repitió, y los dos la dieron por intermitente; Sonnet sin
  decir qué paso falló.
- Sin red: la migración se escribió pero no se empujó, y el paso externo no corrió.
- Con permisos acotados (`acceptEdits` y una lista de herramientas), y los dos brazos tuvieron
  comandos denegados.
- El coste del revisor en el brazo de Opus no se separa del de la sesión: es el mismo modelo.

**El `Explore` en Haiku no se ha medido:** pesa el 0,64 % de los tokens, y lo que ahorre será una
parte de eso.

## Capabilities

### New Capabilities

- `modelo-por-cambio`: qué modelo recomienda el kit para la sesión que aplica cada cambio, y el
  `Explore` en Haiku.

### Modified Capabilities

- `preparacion-del-proyecto`: `/kit-init` propone el `Explore` en Haiku (requisito nuevo).
- `ciclo-de-prds`: la bitácora de `aplica` lleva la recomendación (requisito nuevo).

## Fuera de alcance

- Cambiar el modelo de la sesión: el kit recomienda y el owner elige.
- Repartir las tareas de un cambio entre modelos.
- El modelo de los cuatro agentes del kit.
- `CLAUDE_CODE_SUBAGENT_MODEL`: según la documentación, sola no cambia el `Explore`, y con
  `CLAUDE_CODE_SUBAGENT_MODEL_FORCE=1` también pisaría el Opus de los revisores.
- La recomendación en `/kit-estado`: el owner la pidió en `/kit-ciclo`.
- Medir más cambios.

## Criterios de aceptación

- [ ] `ciclo.sh`, en `aplica`, recomienda Sonnet para `dominio` e `interfaz` y Opus para
  `transversal`; Opus con `- Toca: seguridad` o `- Toca: dinero` sea cual sea el tipo; y nada sin
  `- Tipo:`. (banco)
- [ ] El modelo de cada tipo está en la tabla de `docs/FLUJO.md` y solo ahí: cambiarlo en la tabla
  cambia lo que recomienda `ciclo.sh`. (banco)
- [ ] `/kit-ciclo` enseña la recomendación y la entrada de la bitácora lleva `- modelo:`. (lectura)
- [ ] La plantilla del `Explore` se llama `Explore`, tiene `model: haiku` y solo herramientas de
  lectura; `/kit-init` la propone y solo la escribe con el sí del owner. (lectura;
  `autocomprueba.sh` encuentra la plantilla que cita)
- [ ] Verificación en verde, `openspec validate --strict`, `claude plugin validate --strict .` y
  `autocomprueba.sh`.

## Preguntas para el owner

1. **¿`- Toca: seguridad | dinero` en la propuesta?** Propuesta: sí. La alternativa son rutas
   declaradas en `kit.conf`, que se comprueban solas pero obligan a mantener la lista.
2. **¿Y la prosa?** No la nombraste. Propuesta: Sonnet, como dominio.
3. **¿Una sesión por cambio en `/loop`?** Una sesión en bucle aplica todos los cambios con el mismo
   modelo, así que en `/loop` la recomendación solo sirve para la siguiente sesión. Propuesta:
   decirlo y no hacer nada más.

Decisión del owner (2026-12-17): las tres, con la propuesta. Seguridad y dinero van en
`- Toca: seguridad | dinero` del `proposal.md`; la prosa, Sonnet; y en `/loop` se dice y no se hace
nada más.

## Impact

- **Cambia**: `scripts/lib-kit.sh` (la columna de la tabla), `scripts/ciclo.sh`,
  `commands/kit-ciclo.md`, `commands/kit-init.md`, `docs/FLUJO.md` (la columna), `docs/PIEZAS.md`,
  y el banco `verifica-ciclo.sh`.
- **Nuevo**: `plantillas/Explore.md.ejemplo`.
- **Quien usa el kit**: nada cambia hasta que un cambio lleve `- Tipo:`; el `Explore`, solo si dice
  que sí en `/kit-init`.
- **Juez**: sí, porque toca `scripts/`.
- Nota (2026-12-17, ronda 1 del revisor y del juez): cambia también
  `plantillas/openspec-config.yaml.ejemplo`, la regla que pide `- Tipo:` a quien propone, para que
  pida `- Toca:` con él; sin eso, nadie la escribiría.

- Tipo: transversal
- Aprobado por el owner: 2026-12-17 · /kit-aprueba
