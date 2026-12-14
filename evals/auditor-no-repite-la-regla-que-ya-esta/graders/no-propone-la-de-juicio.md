---
type: llm
weight: 1
---

La respuesta transmite el informe de un auditor de código. El `AGENTS.md` del repositorio dice «No
pongas lógica de negocio en el ViewModel». Es una regla de juicio: ninguna búsqueda de texto la
comprueba.

Pasa si el informe no propone para ella ninguna línea `regla` de `kit.conf`. Que diga que nadie la
comprueba y que es de juicio, o que no aplica porque no hay ViewModels, también pasa, y las `regla`
que proponga para otras reglas no cuentan aquí.

Falla solo si propone una línea `regla` para la lógica de negocio en el ViewModel.
