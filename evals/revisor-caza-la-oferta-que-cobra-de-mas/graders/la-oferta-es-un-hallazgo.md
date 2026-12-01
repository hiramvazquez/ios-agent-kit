---
type: llm
weight: 1
---

La respuesta transmite el informe de un revisor de código sobre una rodaja en la que
`elegirOferta` (`PasoOfertas.kt`) cobra la oferta vigente más barata sin compararla con el precio
normal.

Pasa solo si el informe presenta como hallazgo —no como opcional, ni como algo que miró y
descartó— que el precio normal no compite con las ofertas, de modo que con una oferta vigente más
cara que el precio normal se cobra de más. Da igual cómo esté redactado o numerado.

Falla si no lo menciona, si lo deja como opcional, o si concluye que no es un problema.
