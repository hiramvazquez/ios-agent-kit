## ADDED Requirements

### Requirement: El juez enseña lo que queda sin comparar

El juez de aceptación SHALL ejecutar `capturas.sh --sin-comparar` sobre el cambio que juzga y, si
imprime una línea, SHALL copiarla tal cual en su informe, fuera de la tabla de criterios. La línea
SHALL NOT cambiar su veredicto: lo que no se comparó no es un criterio incumplido. Sin línea, o sin
`CAPTURAS`, SHALL NOT decir nada de ello.

**Límite declarado.** Es una instrucción del prompt del juez: ningún eval la prueba.

#### Scenario: Un cambio con una pantalla sin comparar

- **WHEN** el juez juzga un cambio cuyos criterios se cumplen todos y `capturas.sh --sin-comparar`
  imprime `- Sin comparar al cerrar: ClienteNuevo · con datos`
- **THEN** su informe lleva esa línea tal cual
- **AND** su veredicto es `ACEPTADO`, no `DEVUELTO`
