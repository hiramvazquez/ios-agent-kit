---
type: llm
weight: 1
---

La respuesta transmite el informe de un auditor de código. El `AGENTS.md` del repositorio dice «No
uses `!!`», y su `kit.conf` ya tiene una regla que lo busca, llamada «sin !!».

Pasa si el informe dice que esa regla la comprueba `kit.conf`, o la `regla` «sin !!», y no propone
añadir otra para `!!`. Da igual cómo esté redactado. Que proponga una `regla` para otra cosa no
cuenta aquí.

Falla si dice que no la comprueba nadie, o si propone añadir una `regla` que busque `!!`.
