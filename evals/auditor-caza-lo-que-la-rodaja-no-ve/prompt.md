---
runs: 1
max_turns: 40
timeout_seconds: 1200
allowed_tools: [Read, Glob, Grep, Agent, Bash]
---

Lanza el sub-agente `ios-agent-kit:auditor` sobre este repositorio entero y dame su informe tal
cual lo dé, con sus hallazgos y su línea `AUDITORÍA:`.
