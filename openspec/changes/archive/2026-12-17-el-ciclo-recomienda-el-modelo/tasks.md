## 1. La recomendación

- [x] 1.1 `docs/FLUJO.md`: la columna «modelo» en la tabla «Cuántas rondas merece esto» (D1), y
      `- Toca:` explicada debajo (D2).
- [x] 1.2 `lib-kit.sh`: la lectura de la tabla, por columna, para las rondas y el modelo (D1); y
      `- Toca:` (D2). Banco: el presupuesto de cada tipo, como antes.
- [x] 1.3 `ciclo.sh`, en `aplica` (D3). Banco en `verifica-ciclo.sh`: dominio, transversal, dominio
      con `- Toca: seguridad`, sin tipo, y la tabla cambiada; cada caso cita `cuarta-1`.
      - Hecho (2026-12-17): siete casos, con las dos en `- Toca:` y un tipo fuera de la tabla. La
        lectura del tipo, que quedaba escrita dos veces, es ahora `tipo_del_cambio`.
      - Lo cazó el revisor, ronda 1: dos casos más, el cambio en curso y una acción que no es
        `aplica`; nueve en total.
- [x] 1.4 `commands/kit-ciclo.md`: enseñar la recomendación, la línea `- modelo:` de la bitácora
      (D4) y lo de `/loop` (D6).

## 2. El `Explore` en Haiku

- [x] 2.1 `plantillas/Explore.md.ejemplo` (D5): `name: Explore`, `model: haiku`, herramientas de
      lectura, y un texto propio.
      - Hecho (2026-12-17): `Read`, `Grep` y `Glob`, sin `Bash`, que también escribe; la cabecera
        lo dice: no busca en el historial de git.
- [x] 2.2 `commands/kit-init.md`: proponerlo con el sí del owner, sin pisar uno que exista.

## 3. Documentación y verificación

- [x] 3.1 `docs/PIEZAS.md`: la recomendación y la plantilla, con lo medido en `proposal.md`.
- [x] 3.2 `verifica.sh` en verde; `openspec validate --strict`; `claude plugin validate --strict .`;
      `autocomprueba.sh`.
      - Hecho (2026-12-17): verde en sus 15 pasos; los tres, válidos.
- Presupuesto del revisor: 4 rondas
- Ronda 1 del revisor: AMBER · acuerdo 2e1ad43a
- Ronda 1 del juez: ACEPTADO · comportamiento: no
- Sin revisar al cerrar: 40 líneas · commands/kit-ciclo.md, commands/kit-init.md, plantillas/openspec-config.yaml.ejemplo, scripts/verifica-ciclo.sh
