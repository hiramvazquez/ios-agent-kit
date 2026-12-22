# Tareas

- [x] 1.1 `aprueba.sh` escribe la marca y el resultado de la bitácora con el nombre entero, y sus
      casos de banco lo exigen. Verificar: `verifica-ciclo.sh` en verde con bash 5 y 3.2, y rojo con
      el `aprueba.sh` de antes.
      - Hecho (2026-12-19): 97 casos con los dos; con los scripts de antes, cuatro en rojo, tres de
        ellos por la marca y la bitácora.
- [x] 1.2 Un cambio aprobado con la marca corta sigue aprobado. Verificar: un caso de banco con la
      línea `· /kit-aprueba`, donde `ciclo.sh` da `aplica` y `aprueba.sh` no toca el fichero.
      - Hecho (2026-12-19): en verde también con los scripts de antes, que ya leían solo la fecha:
        fija que no se rompa, no un fallo.
- [x] 1.3 `ciclo.sh` da la orden de cada cambio que espera. Verificar: un caso de banco con uno
      aprobado y dos sin aprobar, rojo con el `ciclo.sh` de antes.
      - Hecho (2026-12-19): rojo con el `ciclo.sh` de antes y el `aprueba.sh` nuevo, él solo.
- [x] 1.4 `kit-ciclo.md` y `PIEZAS.md` dicen lo mismo que los scripts. Verificar: ningún
      `· /kit-aprueba` ni `owner con /kit-aprueba` fuera del archivo y de los bancos.
      - Medido (2026-12-21): los dos ficheros dicen ya el nombre entero, y quedan dos sitios con la
        forma corta: tres entradas de `openspec/ciclo.md`, la bitácora del kit, que no se reescribe;
        y el escenario «Aprobado con la marca corta», que la cita a propósito.
      - Decisión del owner (2026-12-21): la da por cumplida con esas dos excepciones.
- [x] 1.5 `verifica.sh`, `openspec validate --strict`, `claude plugin validate --strict` y
      `autocomprueba.sh` en verde.
      - Hecho (2026-12-19): verde en todo, y la firma, válida para el árbol stageado.
- [x] 1.6 `ciclo.sh` da también la orden de los activos sin aprobar que no son de la serie, por la
      decisión del owner del 2026-12-21. Verificar: el caso de 1.3, con uno sin `- PRD:` y otro con
      un PRD fuera de la carpeta, en verde con bash 5 y 3.2 y rojo con el `ciclo.sh` de antes; y
      1.5 otra vez.
      - Hecho (2026-12-21): 97 casos con los dos bash; con el `ciclo.sh` de antes, ese caso en rojo.
        1.5, en verde otra vez. En una copia de Valet salen las órdenes de los tres sin PRD.

- Presupuesto del revisor: 1 ronda
- Ronda 1 del revisor: AMBER · acuerdo 2900c883
- Decisión del owner (2026-12-21): una segunda ronda del revisor, por el arreglo de 1.6.
- Ronda 2 del revisor: AMBER · acuerdo 4802b8fa
- Arreglo tras la ronda 2 (2026-12-21): `ciclo.sh` daba la orden de un activo sin `proposal.md`,
  que `aprueba.sh` rechaza. Ahora usa la misma condición que la lista de `aprueba.sh`, y el caso de
  1.3 lleva uno a medio proponer: en verde con los dos bash, y rojo con el `ciclo.sh` de la ronda 2.
- Decisión del owner (2026-12-22): archivar sin otra ronda, declarando lo que no ha visto el revisor.
- Ronda 1 del juez: ACEPTADO · comportamiento: no
- Sin revisar al cerrar: 12 líneas · scripts/ciclo.sh, scripts/verifica-ciclo.sh
