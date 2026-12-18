---
description: Lanza el juez de aceptación sobre el cambio activo — ¿lo entregado es lo acordado?
---

Lanza el sub-agente `aceptacion` contra el cambio OpenSpec activo.

Su trabajo es una sola pregunta: **¿lo entregado es lo acordado?** Criterio por criterio,
con evidencia (`fichero:línea`), y uno de tres veredictos: ACEPTADO, DEVUELTO o
ACUERDO-ROTO.

No es el reviewer y no lo sustituye: un cambio puede estar impecable —arquitectura, tests,
lint— y no ser lo que se pidió. Eso solo se ve comparando el resultado con el acuerdo, al
final, con la cabeza fresca.

## Cuándo se invoca

**No es un paso obligatorio**; el obligatorio antes de archivar es `/kit-revisa`. Se invoca
**cuando nadie vaya a leer el acuerdo contra lo entregado**:

- cambios grandes o que tocan varias capas —más de cinco ficheros fuera de `openspec/`—,
- alcance que se movió al implementar —el acuerdo cambió después de la primera ronda del
  revisor—,
- o cuando quien orquesta no es quien acordó.

`/kit-estado` mide los dos primeros por cada cambio activo y dice «juez indicado» con su motivo;
el tercero no se puede medir y lo sabes tú. Y lo manda `/kit-compara` en un cambio cuyo acuerdo
lleva una `- Diferencia aceptada:`: si se aceptó antes de la primera ronda del revisor, la medida
no la ve. Cuesta una ronda entera, así que la decisión de
pagarla sigue siendo tuya, y conviene tomarla al empezar, con el presupuesto de rondas de
`${CLAUDE_PLUGIN_ROOT}/docs/FLUJO.md` delante.

**No lo lances mientras la línea del juez de ese cambio, en `/kit-estado`, diga «espera al owner».**
Dile al owner qué tareas faltan, con su dispositivo, y espera: la ronda entera solo serviría para
leer que falta una prueba suya. Qué cuenta como contestada está en
`${CLAUDE_PLUGIN_ROOT}/docs/FLUJO.md`, «Lo que espera del owner».

Pásale el cambio: `openspec list` para ver cuál está activo, y su carpeta en
`openspec/changes/<nombre>/`.

## Qué hacer con el veredicto, antes de tocar nada

Igual que con el revisor: busca **la causa** antes de reaccionar, **prefiere restar** a añadir, y
recuerda que un hallazgo no justifica por sí solo un fichero nuevo. Con el juez hay además una
trampa propia: es fácil «cumplir» un criterio reescribiéndolo. Si el criterio está mal escrito,
se corrige **por escrito y diciéndolo** —eso es renegociar—; lo que no vale es ajustarlo en
silencio para que encaje con lo entregado.

## Anota la ronda, en una línea

Cuando hayas terminado con lo que dijo, di qué pasó con el comportamiento y el kit escribe la
línea al final de `tasks.md` —o del `proposal.md`, si el cambio no lleva lista de tareas—:

```bash
bash "${CLAUDE_PLUGIN_ROOT}/scripts/rodaja.sh" --juzgada openspec/changes/<nombre> sí|no|pedido
```

```markdown
- Ronda 2 del juez: DEVUELTO · comportamiento: sí · informe 3fa9c1d2
```

**El comportamiento es lo que hicieron tus arreglos**, no lo que pidió el juez: **sí** si alguno
cambió lo que hace el código que se entrega; **no** si solo tocaste pruebas o prosa; **pedido** si
te pidió cambiar el código y no lo cambiaste, que es un desacuerdo abierto y se escribe «se pidió y
no se hizo». Es el único dato que necesita su tope: él empieza en blanco en cada invocación y cuenta
las rondas desde ahí.

**El veredicto no lo dices tú.** Lo guarda un hook en `.agent-kit/aceptacion.txt` al terminar el
juez, en el repositorio donde se abrió la sesión, y `--juzgada` lo lee de ahí. Si falta, o si ya lo
usó otra ronda, no escribe nada. No escribas la línea a mano, y el juez tampoco: editar el acuerdo
que juzga es justo lo que su prompt le prohíbe. Si el juez paró en su tope, sin `VERDICT:`, no hay
línea que escribir: lo que dijo va al owner, que decide.

## Antes de archivar

Si arreglar lo que el juez señaló **cambió lo que hace el código que se entrega**, ese arreglo no
lo ha visto ningún revisor: el juez pregunta si es lo acordado, no si rompe algo. Pásalo por
`/kit-revisa` antes de archivar. Corregir pruebas o prosa no obliga. Nada lo comprueba: lo sabe
quien arregló.

Qué hacer si se agota el presupuesto de rondas con un DEVUELTO que no es del producto está en
`${CLAUDE_PLUGIN_ROOT}/docs/FLUJO.md`, paso 7.
