## 1. `ciclo.sh`: el paso siguiente, desde el disco

- [x] 1.1 `scripts/ciclo.sh`: lee `PRDS` de `kit.conf` (por defecto `docs/prd`), enlaza cada PRD
      con sus cambios por la línea `- PRD: <ruta>` de su `proposal.md` (activos y archivados), y
      decide con el orden del diseño (§2): en curso, `propone`, `aplica`, `espera-aprobación`,
      `terminado`. Lee la aprobación, el aparcado y `Depende de:`. Solo lee, y usa
      `cambio_activo`, `recuento_tareas` y `fichero_rondas` de `lib-kit.sh`. Verificación:
      `bash -n` y shellcheck limpios.
- [x] 1.2 `scripts/verifica-ciclo.sh`, el banco, con un caso por escenario de la spec: PRD sin
      cambio, orden natural, todo propuesto sin aprobar, uno aprobado, uno a medias antes que
      otro aprobado, aparcado, dependencia aparcada, nada pendiente con los aparcados listados,
      y `git status --porcelain` igual. Verificación: el banco en verde, también con
      `/bin/bash` 3.2.
      *(2026-11-26: `✅ ciclo.sh cumple los 11 casos.`, también con `/bin/bash` 3.2. Tres
      mutantes —aplicar sin mirar la aprobación, sin prioridad al cambio en curso, ignorando
      dependencias— salen en rojo: 2, 1 y 1 casos.)*
- [x] 1.3 `kit.conf` del kit: el paso `paso "ciclo de PRDs" bash scripts/verifica-ciclo.sh`.
      `plantillas/kit.conf.ejemplo`: `PRDS` con su comentario.

## 2. `/kit-ciclo`: un paso, y su bitácora

- [x] 2.1 `commands/kit-ciclo.md`: corre `ciclo.sh` y hace exactamente la acción que da.
      - `propone`: el flujo de `openspec-propose` con la línea `- PRD:` y sin aprobar nada.
      - `espera-aprobación`: lista y para.
      - `aplica`: aplicar, verificar, revisar con presupuesto, juez si está indicado, archivar y
        commit por la puerta, por las piezas de siempre.
      - `terminado`: resumen de la serie.

      Dice cuándo aparcar (la lista de la spec) y cómo. Prohíbe escribir la línea de aprobación,
      hacer push y sacar versión. Cada paso termina con su entrada en `openspec/ciclo.md`.
      Verificación: `scripts/autocomprueba.sh` (las piezas que cita el plugin) en verde, y
      `claude plugin validate --strict .` sin avisos.
      *(2026-11-26: `✅ kit sano — se puede publicar.` y `✔ Validation passed`.)*
- [x] 2.2 Probar un ciclo real en un repositorio temporal con tres PRDs de una línea, uno de
      ellos con `Depende de:`, por `/kit-ciclo` paso a paso. Verificación: la bitácora tiene una
      entrada por paso, ningún cambio se aplica sin su línea de aprobación, y el remoto no
      cambia. Lo que salga se anota aquí, con las salidas.
      *(2026-11-26, en un repositorio temporal con un remoto bare, siguiendo `kit-ciclo.md` con los
      scripts de esta versión. `ciclo.sh` dio, paso a paso: `propone` PRD1, PRD2 y PRD3;
      `espera-aprobación` con los tres; tras aprobar el owner PRD1 y PRD3, `aplica crear-hola`,
      con `ampliar-adios — espera a: docs/prd/PRD2.md`. A media aplicación devolvió el mismo
      cambio, «en curso». Commit `bbbb7dd` por la puerta. Volvió a `espera-aprobación`; tras
      aprobar PRD2, `aplica crear-adios`. Un RED con el presupuesto agotado lo aparcó, con stash
      y árbol limpio fuera de `openspec/`, y el ciclo terminó con el aparcado y el bloqueado
      listados. Bitácora: 8 entradas para 8 pasos. Remoto: `fd8faccb` antes y después. Ningún
      cambio se aplicó sin su línea de aprobación. Las rondas del revisor y del juez se
      simularon marcando con `--revisada`, sin invocar a los sub-agentes, que tienen sus propias
      pruebas. **Encontrado y arreglado:** el stash se llevaba `.agent-kit/` (firma, marca y
      puerta) en un proyecto que no lo ignora; ahora lo excluye, junto con `.claude/`
      (acuerdo corregido por escrito). **Aclarado en el comando:** el aviso de «presupuesto
      agotado» de una ronda GREEN no aparca.)*

## 3. Documentación

- [x] 3.1 `docs/FLUJO.md`: sección «En ciclo: una carpeta de PRDs», junto a «Cuando partes de un
      PRD». Cubre las dos fases, cómo aprobar, qué aparca y cómo desaparcar, `/loop /kit-ciclo`
      y qué no hace.
- [x] 3.2 `docs/PIEZAS.md`: `/kit-ciclo` en la tabla de comandos, y la sección de `ciclo.sh` con
      sus límites (aprobación por texto, propuestas que envejecen). `README.md`: el comando en
      la lista.

## 4. Cierre

- [x] 4.1 `/kit-verifica` del kit en verde.
      *(2026-11-26: `verificado: 2026-11-26T16:49:29Z`, `resultado: verde`, 12 pasos con «ciclo de
      PRDs». El pipeline manual de duplicación encontró una línea nueva: la carga de `kit.conf`
      en un subshell, copiada de `estado.sh`. Se extrajo a `valor_kitconf` en `lib-kit.sh`, que
      usan los dos; vuelven a ser las 9 líneas de antes. `estado.sh` comprobado en AppStarter:
      lee su `FUENTES` y da sus 2 grupos preexistentes.)*
- [x] 4.2 `/kit-revisa`, con el presupuesto declarado antes de la primera ronda.
      *(2026-11-26: ronda 1, **RED**, marcada al recibirla; el kit la anotó y no movió la marca.
      Hallazgos y arreglos, todos reproducidos a mano antes y después:*
      *(1) RED: lanzado desde un subdirectorio, el stash de aparcar se llevaba `openspec/`,
      aprobaciones incluidas, y `.agent-kit/`. Ahora las rutas van con `:(top,exclude)`.*
      *(2) Lo stageado en esas rutas viajaba en el índice del stash y el `pop` lo reaplicaba.
      Ahora se hace un `git reset` de esas rutas antes del stash.*
      *(3) Sin cambio en curso, `ciclo.sh` empezaba otro encima de código sin commitear. Ahora
      da `revisa-árbol`, sin contar el acuerdo, el estado de kit y Claude Code ni la carpeta de
      PRDs.*
      *(4) Un `- PRD:` con comillas, o que no casa con ningún PRD, desaparecía. Ahora se limpian
      las comillas; el en curso se busca entre todos los activos y los desconocidos se listan.*
      *(5) La spec decía «un RED» y el comando «un RED que no se resuelve dentro del
      presupuesto»: se alinea la spec.*
      *(6) Los trozos de un PRD largo se proponen todos en el mismo paso.*
      *Opcional atendido: la línea `- Aparcado:` también se lee en `proposal.md`, y sin motivo
      cuenta igual. Los cambios del acuerdo, (3) y (5), están escritos y fechados.*
      *Sin casos de banco nuevos, por la regla del repositorio. La preparación de uno se ajustó
      para commitear su `kit.conf`, que la comprobación del árbol ve, sin tocar lo que
      comprueba. Firma tras los arreglos: `verificado: 2026-11-26T17:01:34Z`, verde; la
      duplicación sigue en las 9 líneas de antes. Los arreglos cambian código y el presupuesto
      está agotado: decide el owner.)*
      *(2026-11-28: ronda 2, **RED**, marcada al recibirla, con el presupuesto agotado; el owner
      decidió arreglar y pagar una tercera. Causa común: la lista de lo que no es código vivía en
      dos sitios, `ciclo.sh` y el comando de aparcar escrito en `/kit-ciclo`.*
      *(1) RED: el stash se llevaba los PRDs sin commitear y el ciclo daba `terminado` con un
      cambio aprobado sin aplicar. Ahora la lista está solo en `ciclo.sh`, con `PRDS`, y
      `ciclo.sh --aparcar <cambio>` imprime los dos comandos.*
      *(2) Un paso cortado antes de cerrar la primera tarea daba `revisa-árbol`. Ahora
      `/kit-ciclo` escribe `- En curso:` antes de tocar nada.*
      *(3) La spec y el diseño no decían que `PRDS` queda fuera: corregidos por escrito.*
      *(4) `Depende de:` no quitaba los acentos graves: una sola `limpia_ruta` para las dos
      marcas.*
      *Opcionales atendidos: `PRDS="."` sale con error, `- PRD:` como enlace markdown, y el
      comando dice que el `reset` desstagea. Reproducido antes → después, en repositorios
      temporales: (1) `terminado` con los 3 PRDs en el stash → `aplica openspec/changes/tres`,
      PRDs en disco y solo `src/x` en el stash, lanzado desde un subdirectorio; (2) `revisa-árbol`
      → `aplica` del cambio cortado, también sin `tasks.md`; (4) `terminado` → `aplica`; enlace:
      `propone PRD1` otra vez → `propone PRD2`; `PRDS="."`: sale con 1 y lo dice. Sin casos de
      banco nuevos, por la regla del repositorio: 11 casos en verde, también con `/bin/bash` 3.2.
      `openspec validate --strict`: los mismos dos avisos de longitud de antes de la ronda.)*
      *(2026-11-28: ronda 3, **AMBER**, marcada al recibirla; la marca se movió. Ninguno de los
      arreglos de la ronda 2 rompe nada: el revisor los reprodujo desde un subdirectorio, con
      `PRDS` con espacios y con `.agent-kit/` sin ignorar. Dos hallazgos de prosa, arreglados sin
      tocar código: (1) `PIEZAS.md` y `FLUJO.md` no decían qué es estar en curso ni nombraban
      `- En curso:`; (2) la bitácora pedía el sha del commit que la trae, que es imposible: ahora
      va sin sha, en el commit del paso (comando, spec, diseño y propuesta, por escrito).
      Opcionales: `FLUJO.md` dice que `Depende de:` va en una línea propia y sin negrita, y
      `kit.conf` deja de numerar dos pasos como 10. No atendidos: `empezado` lee solo el fichero
      de rondas, que es donde el comando la escribe, y falla hacia `revisa-árbol`; y el banco no
      tiene casos de los arreglos de la ronda 2, por la regla del repositorio (el revisor probó
      tres mutantes que pasan los 11 casos).)*
- [x] 4.3 `/kit-acepta`, una ronda, ceñida a los criterios con evidencia de banco o de comando
      (regla del repositorio: el cambio toca `scripts/`).
      *(2026-11-28: ronda 1 del juez, **DEVUELTO**. El código hace lo acordado, reproducido caso
      por caso. Dos hallazgos con comandos:*
      *(1) P1 pide un banco que fije «el primer PRD sin cambio que lo cite», y ningún caso tenía
      un PRD con cambio antes de uno sin él: un mutante que solo propone el primero de la lista
      pasaba los 11 casos. Caso nuevo «un PRD que ya tiene cambio no se vuelve a proponer»; no
      choca con la regla del banco, porque lo exige el criterio (diseño §8). Con él, ese mutante
      sale en rojo en ese caso y en ningún otro, y el banco pasa los 12 casos, también con
      `/bin/bash` 3.2.*
      *(2) Esta tarea, la 1.1, decía que `ciclo.sh` usa `cambio_activo`, y repetía su `find`.
      Ahora lo usa, y qué es un cambio activo se decide solo en `lib-kit.sh`. Sin cambio de
      comportamiento: la versión anterior y la nueva dan la misma salida y el mismo código de
      salida en los 39 repositorios de prueba de las rondas 3 del revisor y del juez.*
      *Prosa, señalada fuera de la ronda: `/kit-ciclo` dice ahora que la entrada de la bitácora se
      escribe antes del commit del paso, para que vaya en él.)*

## Workflow follow-up

- Commit por la puerta. El push y la versión los decide el owner: se para y se pregunta.
- Archivar: el delta crea la spec `ciclo-de-prds`.
- Presupuesto del revisor: 1 ronda
- Ronda 1 del revisor: RED · acuerdo b1091e7e
- Presupuesto del revisor: 2 rondas · decisión del owner, 2026-11-26: los arreglos del RED cambian código
- Ronda 2 del revisor: RED · acuerdo aafec097
- Presupuesto del revisor: 3 rondas · decisión del owner, 2026-11-28: arreglar la ronda 2 en su causa y pagar una tercera
- Ronda 3 del revisor: AMBER · acuerdo 6e50930a
- Ronda 1 del juez: DEVUELTO · comportamiento: no

## Revisión posterior al archivo (2026-11-28)

- **Alcance:** `867e1f9..446f0a1`, sin `openspec/`, 49 líneas en 6 ficheros. Es lo que entró
  después de la marca de la ronda 3: los arreglos de prosa de esa ronda, los del juez y `PRDS` en el
  `kit.conf` del kit (`446f0a1`). La pidió el owner, aparte del cambio siguiente.
- **Veredicto: AMBER.**
  - `ciclo.sh` con `cambio_activo` da la misma salida y el mismo código de salida que la versión
    marcada, en 32 ejecuciones.
  - El banco pasa los 12 casos con bash 5 y con `/bin/bash` 3.2, y el caso nuevo pone en rojo al
    mutante que propone siempre el primer PRD.
  - `PRDS="openspec/prd"` funciona, también al aparcar desde un subdirectorio.
- **Pendiente, sin hacer:** en `commands/kit-ciclo.md:59-60`, el `git log -- openspec/ciclo.md` del
  resumen de `terminado` sale vacío, con código 0, si se lanza desde un subdirectorio. El arreglo es
  `-- ':(top)openspec/ciclo.md'`, y va fuera de este cambio ya archivado.
- **Observación del proceso, sin arreglo propuesto porque ha pasado una vez:** estas líneas llegaron
  al archivo sin revisar, porque eran arreglos posteriores a la última marca. Salieron a la luz porque
  la rodaja del cambio siguiente las arrastró, y la marca de ese cambio pasó por encima de ellas.
