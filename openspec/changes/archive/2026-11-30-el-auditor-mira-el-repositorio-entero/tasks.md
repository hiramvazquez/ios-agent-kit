## 1. El auditor

- [x] 1.1 `agents/auditor.md`: alcance, mandato, las cinco clases, la salida con `AUDITORÍA:`, y lo
      que no hace. Verificación: `claude plugin validate --strict .`.
- [x] 1.2 `commands/kit-audita.md`: lo lanza, le da la ruta del repositorio y lo que ya se sabe
      (reglas y acuerdos archivados), y dice lo que cuesta. Verificación: `autocomprueba.sh`.

## 2. Las evals

- [x] 2.1 `evals/auditor-caza-lo-que-la-rodaja-no-ve/`: el repositorio mínimo con sus reglas, una
      competencia sin la opción por defecto en un cambio archivado y un `catch` mudo en otro, y los
      graders. Verificación: una corrida de `claude plugin eval`, anotada.
      **Corridas (2026-11-30)**: dos, las dos con 1.00 (0,43 y 0,42 USD). En la traza de la
      segunda: ALTA por la oferta (`PasoOfertas.kt:9`: normal 1000 y oferta 1200 → 1200,
      reproducido con una copia en Python de la función, porque no hay `kotlinc`), ALTA por cada
      `catch` (`OfertasService.kt:15-16`, `SesionService.kt:15-16`, con la regla de `AGENTS.md` que
      rompen y el commit en que entró cada uno) y MEDIA por la deuda del registro de errores, que
      creció; `AUDITORÍA: 6 hallazgos · 3 altos`. Los SHA que cita salen del estado de git que Claude
      Code le pone en contexto, no de `git`, que no arranca: comprobado en el transcript del subagente.
      **Tercera corrida (2026-11-30, tras el RED de la ronda 1)**: los graders de la oferta y de los
      `catch` pasaban con un auditor roto, porque buscaban en todo el mensaje y el `catch` de
      `OfertasService` también acaba cobrando de más. Ahora buscan por hallazgo numerado: probados
      contra el informe real y contra el mismo sin el hallazgo de la oferta o sin el de
      `SesionService`, que ya no pasan. Con ellos y con el prompt corregido, 1.00 (0,42 USD): ALTA por
      la oferta («el precio normal, que es la opción de no aplicar ninguna, no compite»), ALTA por
      cada `catch`, MEDIA por la deuda que creció; `AUDITORÍA: 5 hallazgos · 3 altos`.
- [x] 2.2 `evals/auditor-no-inventa/`: el mismo repositorio, sin los dos fallos. Verificación: una
      corrida, anotada.
      **Corridas (2026-11-30)**: dos, las dos con 1.00 (0,45 y 0,38 USD). En la traza de la
      segunda: un solo hallazgo, BAJA y real en el fixture —`SesionLogic.salir()` no traduce el error
      a uno de dominio—; la deuda del registro, «no ha crecido»; y el precio negativo que llegara de
      la red, dicho como algo que no puede confirmar y no como hallazgo. `AUDITORÍA: 1 hallazgos ·
      0 altos`.
      **Tercera corrida (2026-11-30)**: 1.00 (0,46 USD). Dos MEDIA como hipótesis —una oferta de
      precio 0 o negativo que llegara de la red, y una oferta de otro servicio en la lista— y dos
      BAJA; `AUDITORÍA: 4 hallazgos · 0 altos`. Entre corridas cambia lo que ve como MEDIA o BAJA, no
      los altos.

## 3. Cierre

- [x] 3.1 `README.md` (la tabla de piezas) y `docs/PIEZAS.md` (la sección de agentes y la de evals).
- [x] 3.2 `bash scripts/verifica.sh` del kit en verde.
      *(2026-11-30: `verificado: 2026-11-30T22:54:03Z`, verde, con los ficheros de B stageados y los
      arreglos de la ronda 1 dentro.)*
- [x] 3.3 `/kit-revisa`, con el presupuesto declarado antes de la primera ronda. Sin juez: no toca
      `scripts/`.
      *(2026-11-30: dos rondas. La 1, RED: los graders de la oferta y de los `catch` pasaban con un
      auditor roto, y el prompt describía `reglas.sh` como más de lo que es (AMBER). Arreglado por
      decisión del owner, con segunda ronda. La 2, AMBER: los arreglos cierran lo reportado, pero un
      grader de regex sobre texto libre aún se puede engañar con otra redacción, o fallar con un
      informe bueno fuera de la plantilla; ningún informe real cae ahí. Decisión del owner,
      2026-11-30: declararlo en los límites de `docs/PIEZAS.md` y archivar, sin tercera ronda.)*
- [x] 3.4 `rodaja.sh --cierra`, justo antes de archivar.

- En curso: 2026-11-30
- Presupuesto del revisor: 1 ronda
- Ronda 1 del revisor: RED · acuerdo a1a25690
- Presupuesto del revisor: 2 rondas · decisión del owner, 2026-11-30: arreglar el RED (los graders) y el AMBER (lo que el auditor dice de `reglas.sh`) de la ronda 1
- Ronda 2 del revisor: AMBER · acuerdo a1a25690
- Sin revisar al cerrar: 4 líneas · docs/PIEZAS.md
