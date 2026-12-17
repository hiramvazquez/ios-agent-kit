---
description: Aprueba los cambios OpenSpec que nombras —escribe la línea de aprobación en su proposal.md y, en un ciclo, su entrada en la bitácora—. Lo teclea el owner, no el agente.
argument-hint: <cambio> [<cambio>…]
disable-model-invocation: true
allowed-tools: Bash(bash "${CLAUDE_PLUGIN_ROOT}/scripts/aprueba.sh":*)
---

La aprobación ya está escrita, o no, cuando lees esto: la escribió `aprueba.sh` al cargar el
comando. Esta es su salida:

!`bash "${CLAUDE_PLUGIN_ROOT}/scripts/aprueba.sh" $ARGUMENTS || true`

Enseña esa salida tal cual y nada más. No escribas ni corrijas ninguna línea de aprobación, ni
ejecutes `aprueba.sh` tú: si hay que repetirlo, lo teclea el owner.

Si en lugar de la salida ves `[shell command execution disabled by policy]`, no se ha escrito
nada: dile al owner que su configuración no deja ejecutar comandos al cargar uno, y que puede
aprobar desde su terminal, en la raíz del proyecto, con

```bash
bash "${CLAUDE_PLUGIN_ROOT}/scripts/aprueba.sh" <cambio>…
```

o escribiendo él la línea `- Aprobado por el owner: AAAA-MM-DD` al final del `proposal.md`.
