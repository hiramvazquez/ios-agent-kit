# Tareas

- [x] 1.1 `kit-aprueba.md` tolera el código de salida del script, y un caso de banco lo exige.
      Verificar: un plugin de prueba con la misma línea, cargado sin argumentos, enseña la salida.
      - Hecho (2026-12-17, Claude Code 2.1.352): sin `|| true`, «Shell command failed» y código 1; con
        él, la salida y 0. Con `uno dos` detrás, el script recibe los dos. El comando del kit no se
        cargó desde el agente: lanzarlo es del owner.
- [x] 1.2 `aprueba.sh` da cada pendiente con su comando entero y dice lo de Tab; el motivo del hook
      da el nombre entero. Verificar: `verifica-ciclo.sh` en verde con bash 5 y 3.2.
      - Hecho (2026-12-17): 95 casos con los dos.
- [x] 1.3 El nombre entero en `kit-ciclo.md`, `FLUJO.md`, `PIEZAS.md` y los dos graders.
      Verificar: ningún texto que el owner vaya a teclear da la forma corta con un cambio detrás.
- [x] 1.4 `verifica.sh`, `openspec validate --strict`, `claude plugin validate --strict` y
      `autocomprueba.sh` en verde.

- Presupuesto del revisor: 1 ronda
- Ronda 1 del revisor: AMBER · acuerdo 610babea
- Ronda 1 del juez: ACUERDO-ROTO · comportamiento: no
- Sin revisar al cerrar: 12 líneas · docs/PIEZAS.md, scripts/verifica-ciclo.sh
