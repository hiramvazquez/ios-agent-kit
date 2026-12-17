## Context

El presupuesto del revisor ya sale del tipo: `rondas_del_tipo` (`lib-kit.sh`) lee la columna de
rondas de la tabla «Cuántas rondas merece esto» de `docs/FLUJO.md`, y `ciclo.sh`, `estado.sh` y
`rodaja.sh` la usan. El modelo de la sesión no lo decide nadie: es el que se abrió.

## Decisions

- **D1 · Una columna más en la tabla.** «modelo», entre las rondas y «qué toca». La función que hoy
  lee las rondas se generaliza para leer una columna por número, y las rondas y el modelo la usan
  los dos; no se escribe otra que recorra la tabla. Alternativa descartada: el modelo en `kit.conf`
  de cada proyecto, que duplicaría la tabla.
- **D2 · `- Toca:` manda sobre el tipo.** Una línea del `proposal.md`, `- Toca: seguridad`,
  `- Toca: dinero` o las dos separadas por coma, que escribe quien propone y el owner aprueba. Con
  ella, Opus. No mueve el presupuesto de rondas: es otro eje.
- **D3 · `ciclo.sh` la imprime en `aplica`**, en una línea debajo de la acción: `modelo recomendado:
  sonnet (dominio)`. No en las demás acciones: proponer, auditar y esperar no implementan.
- **D4 · La bitácora la anota con el modelo de la sesión.** El de la sesión lo dice el agente, que
  sabe con qué modelo corre. Si no lo sabe, `la sesión, no lo sé`.
- **D5 · El `Explore` es una plantilla, no un agente del plugin.** Según la documentación de Claude
  Code, un agente de plugin va con su prefijo (`ios-agent-kit:explore`) y no sustituye al de serie;
  uno llamado `Explore` en `.claude/agents/` del proyecto sí, con su `model:`. `/kit-init` la
  propone como propone el CI, y no pisa uno que ya exista. El texto de la plantilla es propio del
  kit: el prompt del de serie no se copia.
- **D6 · En `/loop`, la sesión no cambia de modelo entre vueltas.** La recomendación sirve para
  abrir la siguiente sesión; se dice en `/kit-ciclo` y no se hace nada más.

## Risks / Trade-offs

- **Un `- Toca:` olvidado** recomienda Sonnet para un cambio de seguridad. Es lo que se midió en
  `cuarta-1`: el revisor, en Opus, cazó el fallo, con una ronda más.
- **Haiku busca peor que Opus.** Solo hace búsquedas de lectura, y quien decide sigue siendo la
  sesión; si falla, se nota en lo que devuelve, no en lo que se escribe.
- **Una corrida por brazo** no dice la varianza: la recomendación es una cifra de partida, como las
  rondas.
