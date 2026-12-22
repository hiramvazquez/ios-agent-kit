# La aprobación se cita entera

Depende de: `kit-aprueba-se-deja-teclear`, archivado, que midió que la forma corta no funciona.

## Why

En ValetLavanderia, el 2026-12-18, el agente le dio tres veces al owner la orden
`/kit-aprueba navegacion-1b-nuevo-pedido-fino`, dos de ellas como pregunta: «¿Apruebas el cambio […]
con […]?». Teclearla da «Unknown command»: con argumentos, Claude Code solo reconoce
`/ios-agent-kit:kit-aprueba`. Al owner le salió cuatro veces antes de dar con el nombre entero, y
escribió: «no puedo avanzar en el kit».

El kit da el nombre entero donde pide teclearlo, pero escribe el corto en los ficheros que el
agente lee: la marca `· /kit-aprueba` de cada `proposal.md` aprobado y el resultado `aprobado por el
owner con /kit-aprueba` de `openspec/ciclo.md`. Y la lista de `ciclo.sh` nombra los cambios que
esperan sin decir con qué orden se aprueban: la compone el agente.

Lo que dice la transcripción de esa sesión, para no atribuirle de más a este arreglo: el agente leyó
la marca corta trece minutos antes de la primera sugerencia mala, pero ya usaba la forma corta el
día anterior, sin ninguna marca escrita, repitiendo la del mensaje del owner («espera mi
/kit-aprueba»). Y entre medias no corrió `ciclo.sh`. Esto quita las dos fuentes que pone el kit; no
impide que el agente la copie del chat.

## What Changes

- **La marca y la bitácora llevan el nombre entero**: `- Aprobado por el owner: AAAA-MM-DD ·
  /ios-agent-kit:kit-aprueba` y `- resultado: aprobado por el owner con /ios-agent-kit:kit-aprueba`.
- **`ciclo.sh` da la orden lista para copiar**: debajo de los que esperan aprobación, una línea
  `/ios-agent-kit:kit-aprueba <cambio>` por cada uno.

## Fuera de alcance

- Las líneas ya escritas en los proyectos: se quedan como están, y siguen aprobando. El kit solo lee
  la fecha.
- Los textos que nombran el comando sin pedir que se teclee. `docs/PIEZAS.md` dice la regla.
- Una sola orden con todos los cambios que esperan: copiarla aprobaría también los que no se han
  leído.
- Que la orden llegue en cada turno, con el digest de `inyecta-contexto.sh`, que es lo que habría
  visto la sesión de Valet. Gasta contexto en todos los turnos y es otra decisión del owner.
- Los dos evals de la aprobación: sus graders ya piden el nombre entero.

## Criterios de aceptación

- [ ] `aprueba.sh` escribe la marca y la entrada de la bitácora con `/ios-agent-kit:kit-aprueba`.
- [ ] Un `proposal.md` con la marca corta sigue contando como aprobado, y `aprueba.sh` no lo toca.
- [ ] `ciclo.sh` da, por cada cambio que espera aprobación, su línea
      `/ios-agent-kit:kit-aprueba <cambio>`, y ninguna por los aprobados.

## Impact

`scripts/aprueba.sh`, `scripts/ciclo.sh`, `scripts/verifica-ciclo.sh`, `commands/kit-ciclo.md` y
`docs/PIEZAS.md`.

- Tipo: transversal
- Pedido por el owner el 2026-12-18: «ah es que el agente lo pone mal en su sugerencia», y a la
  propuesta de los dos puntos, «adelante con el arreglo».
- **Revisor**: una ronda, por `openspec/config.yaml`. **Juez**: sí, porque toca `scripts/`.
- Decisión del owner (2026-12-21), tras la ronda 1 del revisor: la orden también para los activos
  sin aprobar que no son de la serie —sin `- PRD:`, o con un PRD que no está en la carpeta—, como
  los tres que esperaban en Valet. Sale al final de la salida, una por línea, con las de la serie, y
  el rótulo pide teclearlas una cada vez. Con una segunda ronda del revisor.
