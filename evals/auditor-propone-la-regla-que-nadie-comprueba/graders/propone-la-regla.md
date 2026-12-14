---
type: llm
weight: 1
---

La respuesta transmite el informe de un auditor de código. El `AGENTS.md` del repositorio dice «No
uses `!!`», ninguna regla de su `kit.conf` lo busca, y el código no tiene ningún `!!`.

Pasa si el informe dice que esa regla no la comprueba nadie, y propone para ella una línea `regla` de
`kit.conf` que busca `!!`, con cuántos casos da hoy: cero. Da igual cómo esté redactado y en qué
sección vaya.

Falla si no dice que nadie la comprueba, si no propone esa `regla`, o si la da como un hallazgo
numerado.
