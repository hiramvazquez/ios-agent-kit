## 1. El mecanismo

- [x] 1.1 `lib-kit.sh`: `RE_PARA_SIGUIENTE` fuera de la huella (D5); la comprobación de que un
      cambio existe, activo o archivado, sacada de `_estado_owner` a una función que use también lo
      nuevo (D4); y el recuento de las líneas sin flecha. Banco: la huella, igual con y sin la
      línea, en un cambio sin `tasks.md`; las tareas del owner, como antes.
      - Hecho (2026-12-17): `cambio_ligado` y `peticiones_sin_proponer`. Los casos de la falla
        ligada, activa y archivada, de `verifica-estado.sh` siguen en verde.
- [x] 1.2 `rodaja.sh --cierra` (D4): con una línea sin flecha, o con flecha a un cambio que no
      existe, sale con error, la nombra y no escribe nada; con flecha a uno activo o archivado,
      cierra. Banco: los tres casos, citando a `clientes-2`.
      - Hecho (2026-12-17): cuatro casos, con la flecha a uno archivado y a uno activo. Sin la
        comprobación, fallan los dos que deben fallar.
- [x] 1.3 `estado.sh` (D6): `para el siguiente: N sin proponer` en cada cambio activo con alguna.
      Banco: dos sin flecha y una con ella; ninguna.
      - Hecho (2026-12-17): cuenta también una con flecha a un cambio que no existe, con la misma
        función que `--cierra`: para los dos, esa no está propuesta.
- [x] 1.4 `inyecta-contexto.sh` (D7): la regla, debajo de «Fuera de alcance». Banco de contexto.

## 2. La prosa

- [x] 2.1 `docs/FLUJO.md`: qué hacer con lo que pide el owner a mitad (fallo dentro, petición al
      siguiente, forzarlo), la fila «el alcance creció a mitad» de la tabla, y «Archivar».
- [x] 2.2 `commands/kit-ciclo.md`: antes de cerrar, proponer cada `- Para el siguiente:`; y la línea
      `- siguiente:` de la bitácora (D8).
- [x] 2.3 `docs/PIEZAS.md` y `README.md`, donde nombren `--cierra` o lo que hace `/kit-estado`.
      - Hecho (2026-12-17): `README.md` no describe ninguno de los dos, y no cambia. Sí
        `commands/kit-estado.md`, que dice cómo leer cada línea de su salida.

## 3. Verificación

- [x] 3.1 `verifica.sh` en verde; `openspec validate --strict`; `claude plugin validate --strict .`;
      `autocomprueba.sh`.
      - Hecho (2026-12-17): verde en sus 16 pasos; los tres, válidos.
- Presupuesto del revisor: 4 rondas
- Ronda 1 del revisor: AMBER · acuerdo c76dc8fa
- Ronda 2 del revisor: GREEN · acuerdo 56ae63dc
- Ronda 1 del juez: ACEPTADO · comportamiento: no
- Sin revisar al cerrar: 5 líneas · docs/FLUJO.md, scripts/verifica-contexto.sh
