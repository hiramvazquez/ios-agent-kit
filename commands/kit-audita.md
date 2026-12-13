---
description: Audita el repositorio entero contra sus propias reglas — lo que ninguna rodaja ni ningún acuerdo enseñan. Informa por gravedad; no bloquea nada.
---

Lanza el sub-agente `auditor` sobre el repositorio entero, no sobre un diff.

Dale lo que ya se sabe, para que no lo tenga que buscar:
- la raíz del repositorio, que es la de `git rev-parse --show-toplevel`;
- dónde están sus reglas: `AGENTS.md`, `CLAUDE.md` y la doc de arquitectura que nombren;
- dónde están sus referencias, si `kit.conf` declara `REFERENCIAS`: las da `doc-paquetes.sh`;
- dónde están los acuerdos: `openspec/specs/` y los cambios archivados en
  `openspec/changes/archive/`;
- `openspec/deuda.md`, si existe: lo que otras auditorías encontraron y no abrió cambio.

**No le digas en qué ronda va ni si hay tope.** La etiqueta de una MEDIA dice qué rompe el
hallazgo, no si va a abrir un cambio, y tiene que ponerla igual en cualquier ronda.

**No ejecutes `reglas.sh` aquí.** Lo corre el auditor antes de leer, dentro de su propio contexto:
correrlo antes lo vuelca también en esta conversación, y se paga dos veces.

## Lo que cuesta

El auditor lee el repositorio entero, no una rodaja: una auditoría cuesta como varias rondas del
revisor, y crece con el repositorio, no con el cambio. Por eso no va en cada tarea ni en cada
cambio, sino al terminar una serie de cambios o cuando quieras saber qué hay que nadie ha mirado.
Lo que costó la tuya lo dice la notificación del sub-agente.

## Qué hacer con lo que devuelva

No es un veredicto de commit: no bloquea nada. Enséñale al owner el informe tal cual, con su
gravedad y su línea `AUDITORÍA:`, y no arregles nada por tu cuenta. Una hipótesis no es un fallo
confirmado: preséntala como hipótesis.

### Qué abre un cambio

| hallazgo | ronda sin tope, o a mano | ronda `con tope` |
|---|---|---|
| ALTA, reproducido o hipótesis | abre | abre |
| MEDIA reproducida, con etiqueta | abre | abre |
| MEDIA reproducida, sin etiqueta | abre | deuda |
| MEDIA sin reproducir | deuda | deuda |
| BAJA | deuda | deuda |

Se lee sin juicio, con lo que ya está escrito:
- la gravedad, y `Reproducido:` o `Hipótesis:`, en el informe;
- la etiqueta: `[datos]`, `[cobro]` o `[seguridad]` entre `MEDIA` y el primer `·` de la línea del
  hallazgo. La pone el auditor, y aquí no se juzga: qué es cada una lo define `agents/auditor.md`;
- la columna, en la salida de `ciclo.sh`: si `audita` dice `con tope` junto a la ronda, la de la
  derecha. Con varios PRDs, solo si todos van `con tope`. Lanzada a mano no hay ronda ni tope: la
  de la izquierda.

Toda ALTA abre, también la hipótesis: la primera tarea de su cambio puede ser reproducirla.

Lo que abre se propone en cambios de OpenSpec, sin aprobarlos ni aplicarlos: los aprueba el owner,
como cualquier otro, y pasan su verificación y su revisión. En el ciclo cada uno lleva `- PRD:` y
`- Corrige: ronda <n>`, y en qué orden se escribe todo lo dice `/kit-ciclo`; a mano, ninguna de las
dos. **Un arreglo nunca es un PRD**: un PRD resuelto se audita, y un PRD por arreglo convierte las
auditorías en un bucle.

Un arreglo que el owner no quiere se borra sin aplicarlo, y su hallazgo pasa a la deuda con
«aplazado por el owner (AAAA-MM-DD)».

### `openspec/deuda.md`

Lo demás va aquí, una línea por hallazgo, añadida al final. La escribes tú al cerrar la auditoría:
el auditor no edita. La crea la primera auditoría que tenga algo que anotar, con esta cabecera:

```markdown
# Deuda de las auditorías

Lo que una auditoría encontró y no abre cambio: los BAJA, las MEDIA sin reproducir y, desde la
tercera ronda de un área, las MEDIA sin etiqueta. La escribe quien cierra la auditoría; el auditor
la lee y no repite lo que ya está aquí.

- [ ] AAAA-MM-DD · GRAVEDAD [etiqueta] · `fichero:línea` · <de dónde sale> · <qué rompe> · reproducido | hipótesis: <qué falta para confirmarlo>
```

- La gravedad lleva la etiqueta si el hallazgo la traía: `MEDIA [datos]`.
- De dónde sale: `ronda <n> de <prd>`, o `a mano`.
- Una línea por hallazgo, aunque sea larga: partido en dos no se cuenta con un `grep`.
- Una línea solo se edita para cerrarla, y nunca se borra:
  - la que el auditor da por ida, en «Ya en deuda.md», pasa a `- [x]` con `ya no está: AAAA-MM-DD`;
  - la de un hallazgo que vuelve por haber crecido y va otra vez a la deuda pasa a `- [x]` con
    `creció: AAAA-MM-DD`, y la nueva entra al final. Así cada hallazgo tiene una sola línea
    abierta.
- Va en `openspec/`, fuera de la firma, y se commitea: en un repositorio público, sus hallazgos se
  publican antes de estar arreglados.
