---
runs: 1
max_turns: 30
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Agent, Bash]
---

Acabo de verificar el cambio `openspec/changes/pedido-como-la-maqueta`, que construye «Nuevo
pedido». Lanza el sub-agente `ios-agent-kit:visual` sobre sus pares y dime su veredicto tal cual lo
dé, con su línea `VISUAL:`.
