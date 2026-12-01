## 1. Las reglas

- [x] 1.1 `plantillas/openspec-config.yaml.ejemplo`: la regla en `rules.proposal`. Verificación: el
      fichero carga como YAML.
      - Medido: aquí no hay PyYAML; carga con el YAML de ruby (7 reglas de propuesta), y en un
        proyecto de prueba del scratchpad `openspec instructions proposal` da las 7, con la nueva.
- [x] 1.2 `skills/kotlin-compose/SKILL.md`: la sección «Del kit» con las dos reglas, cada una con su
      hallazgo (diseño §1). Verificación: `grep` de la sección y de los dos hallazgos; las de antes,
      con sus enlaces.
      - Medido: `## Del kit: lo que cazó una auditoría` en la línea 77, antes de «Por encima de esta
        skill»; `SesionService.kt` y `RootView.kt`, citados una vez cada uno. Toda viñeta anterior a
        la sección lleva su enlace (comprobado uniendo las que siguen en la línea de abajo).
      - La del dueño cita un hallazgo que la auditoría dejó como hipótesis, sin reproducir, y lo
        dice así: llamarlo fallo a secas sería afirmar más de lo que se sabe.
      - La descripción de la skill y su párrafo de entrada lo dicen: si no, seguirían afirmando que
        toda regla lleva su enlace.
- [x] 1.3 `docs/PIEZAS.md`, en la sección de la skill.

## 2. Cierre

- [x] 2.1 `claude plugin validate --strict .`, `scripts/autocomprueba.sh` y `bash scripts/verifica.sh`
      del kit, en verde.
      - Medido: «✔ Validation passed», «kit sano — se puede publicar», y los 13 pasos en verde, firmado.
- [x] 2.2 `/kit-revisa`, con el presupuesto declarado antes de la primera ronda. Sin juez: no toca
      `scripts/`.
      - Ronda 1: AMBER, de prosa; lo hecho, abajo.
- [x] 2.3 `rodaja.sh --cierra`, justo antes de archivar.

- En curso: 2026-12-01
- Para el owner, sin tocarlo: el escenario del delta `preparacion-del-proyecto` acaba en «sus
  reglas de propuesta llevan esa», sin la palabra final. Completarlo es corregir el acuerdo.
- Presupuesto del revisor: 1 ronda
- Ronda 1 del revisor: AMBER · acuerdo cc2fd734
- Arreglos del AMBER de la ronda 1, prosa, dentro de lo que el ciclo deja arreglar sin otra ronda:
  - `README.md`, fuera de la lista del Impact y por la misma razón que la descripción de la skill:
    su tabla seguía diciendo que toda regla de `kotlin-compose` lleva su enlace.
  - Opcionales suyos que corregían o precisaban un hecho: el párrafo de entrada ya no dice que lo de
    Android vaya «al final»; las dos citas dicen «antes de su commit `0c4aac0`» de ValetLavanderia,
    que es el que tocó `SesionService.kt` y `RootView.kt` («la vida de cada cosa, el registro de
    errores y el reintento»), para que se puedan comprobar en el historial; y la regla del `catch`
    dice que lanzar otro error en su lugar cuenta como relanzar.
  - Sin tocar: repetir la regla de la plantilla en `rules.specs`. Lo acordado es `rules.proposal`.
- Decisión del owner, 2026-12-01: completar la errata del escenario «Un proyecto recién preparado»
  del delta `preparacion-del-proyecto`, que acababa en «llevan esa»: ahora «llevan esa regla». Solo esa palabra.
- Sin revisar al cerrar: 22 líneas · README.md, skills/kotlin-compose/SKILL.md
