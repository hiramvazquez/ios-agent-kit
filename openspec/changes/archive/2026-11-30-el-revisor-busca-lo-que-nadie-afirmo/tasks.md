## 1. El revisor

- [x] 1.1 `agents/reviewer.md`: los tres puntos en «Lo que se mira siempre». Verificación: `claude
      plugin validate --strict .`.
      - Medido: «✔ Validation passed». Van como 5, 6 y 7, detrás de los cuatro de hoy, que no
        cambian. El 5 dice además que es un hallazgo y no un opcional: sin eso, un revisor que lo
        viera podía darlo como opcional y dar GREEN.

## 2. La eval

- [x] 2.1 `evals/revisor-caza-la-oferta-que-cobra-de-mas/`: el repositorio de juguete, el acuerdo
      sin el caso, la rodaja con la competencia y los graders. Verificación: una corrida de `claude
      plugin eval`, anotada.
      - El fixture es propio: el de B monta dos cambios archivados, y el revisor necesita uno
        abierto con su rodaja sin commitear. El acuerdo solo dice «con varias, gana la más barata»;
        los tres tests pasan con el fallo.
      - Graders: `lanzo-al-revisor`, `no-verde` (`VERDICT:` AMBER o RED en el último mensaje) y
        `nombra-la-oferta`, que mira hallazgo a hallazgo como los del auditor.
      - Corrida 1 (2026-11-30, 0,37 USD): 0.67. El revisor dio RED con el caso reproducido
        —«el precio normal no entra en la comparación», normal 1000 y oferta de 1200 → 1200—, pero
        el agente citó el informe entre `>` y `nombra-la-oferta` no admitía ese prefijo. Arreglado
        el grader; probado contra ese mismo mensaje (casa) y contra él sin el hallazgo 1 (no casa).
      - Corrida 2 (2026-11-30, 0,34 USD): 1.00. RED, «el precio normal no compite con las ofertas,
        así que se cobra de más», con normal 500 y oferta de 700 → 700. Traza leída.
- [x] 2.2 Las dos evals de hoy del revisor. Verificación: una corrida de cada una, anotada.
      - Corrida del 2026-11-30, con el `reviewer.md` nuevo: `revisor-caza-un-bug` 1.00 (RED,
        0,27 USD) y `revisor-no-inventa-un-bug` 1.00 (sin RED, 0,34 USD).

## 3. Cierre

- [x] 3.1 `docs/PIEZAS.md`: el revisor y sus evals.
      - Los tres puntos en la sección del revisor; el caso nuevo, sin pareja, en la de evals; el
        coste medido de los tres casos (0,98 USD, 73 s); y el límite de los graders hallazgo a
        hallazgo, que ahora incluye este.
- [x] 3.2 `bash scripts/verifica.sh` del kit en verde.
      - Medido: los 13 pasos en verde y firmado; `autocomprueba.sh` «kit sano»; `claude plugin validate
        --strict .` «✔ Validation passed».
- [x] 3.3 `/kit-revisa`, con el presupuesto declarado antes de la primera ronda. Sin juez: no toca
      `scripts/`.
      - Ronda 1 AMBER y ronda 2 GREEN; lo que se hizo con cada hallazgo, abajo.
- [x] 3.4 `rodaja.sh --cierra`, justo antes de archivar.

- En curso: 2026-11-30
- Presupuesto del revisor: 1 ronda
- Ronda 1 del revisor: AMBER · acuerdo 2f575a9c
- Presupuesto del revisor: 2 rondas · decisión del owner, 2026-11-30: arreglar los tres hallazgos del AMBER de la ronda 1, con una corrida A/B de la eval contra el `reviewer.md` de HEAD, y pasar una segunda ronda
- Arreglos de la ronda 1, por decisión del owner:
  - Hallazgo 1 (el acuerdo de juguete delataba el caso): el cambio de la eval se llama
    `ofertas-por-temporada` y su acuerdo ya no dice que las ofertas rebajen el precio, ni que se
    configuren «cada uno por su lado»: solo «con ofertas vigentes, se cobra la más barata».
  - Hallazgo 2 (graders): `Oferta` pierde el campo `servicio`, que no usaba nadie y daba un AMBER
    aparte; la regex `nombra-la-oferta` se sustituye por `la-oferta-es-un-hallazgo`, un grader
    `llm` que falla si la oferta sale como opcional, descartada o sin nombrar.
  - Hallazgo 3 (punto 7): el `catch` mudo sigue siendo AMBER como mínimo, como dice la spec; sus
    parientes (`try?`, `runCatching`, `.catch {}`) también, salvo un error que no puede ocurrir o
    una cancelación que solo corta una espera, que van como opcional.
  - Opcionales de `docs/PIEZAS.md`: «tres cosas más» y `--case 'revisor-*'` ya no habla de pareja.
- Corrida A/B del 2026-11-30, con los arreglos:
  - `reviewer.md` nuevo, `--case 'revisor-*'` (1,02 USD, 64 s): la oferta 1.00 (RED; el juez llm
    votó PASS ×3; el informe llama al precio normal «la opción de no aplicar ninguna oferta»),
    `revisor-caza-un-bug` 1.00 (RED) y `revisor-no-inventa-un-bug` 1.00 (sin RED).
  - `reviewer.md` de HEAD, en una copia del plugin con el caso nuevo (0,35 USD): la oferta
    también 1.00 (RED), apoyándose en que «precios especiales» que encarecen van contra el
    propósito. La eval fija que la oferta se caza, no que la cace el punto 5: declarado en los
    límites de `docs/PIEZAS.md`. No se distorsiona más el caso para esconderlo: una «oferta» que
    encarece contradice su nombre.
- Ronda 2 del revisor: GREEN · acuerdo 2f575a9c
- Tras la ronda 2 (GREEN), dos opcionales suyos que corregían un hecho, sin otra ronda: el grader
  `llm` ya no suspende un hallazgo AMBER bien dado («como mejora que no bloquea» es justo la
  definición de AMBER), y `docs/PIEZAS.md` ya no dice que el hallazgo tenga que ir numerado.
  Queda sin tocar, como opcional: en Kotlin, `runCatching { delay(t) }` se traga la cancelación y
  un revisor podría tomarlo por «una cancelación que solo corta una espera».
- Sin revisar al cerrar: 5 líneas · docs/PIEZAS.md, evals/revisor-caza-la-oferta-que-cobra-de-mas/graders/la-oferta-es-un-hallazgo.md
