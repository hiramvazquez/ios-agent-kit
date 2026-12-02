## 1. Los dos agentes

- [x] 1.1 `agents/reviewer.md`: en «Entrada», leer la skill del lenguaje de los ficheros de la
      rodaja (diseño §1). En «Lo que se mira siempre», cuándo una regla suya es hallazgo y cuándo
      opcional, con los dos ejemplos del diseño §2 y la precedencia del proyecto. Verificación:
      `claude plugin validate --strict .`.
- [x] 1.2 `agents/auditor.md`: en «Entrada», leer la skill de cada lenguaje del repositorio; en «Las
      reglas, como lista», que sus reglas entran debajo de las del proyecto, marcadas como de la
      skill, y que las de nombres y forma no son hallazgos (diseño §2). Verificación: `claude
      plugin validate --strict .`.

## 2. La evidencia

- [x] 2.1 Los graders de traza en las cinco evals (diseño §3). Verificación: cada patrón, probado con
      `node` contra una traza del 2026-11-30, no casa.
- [x] 2.2 Una corrida de `--case 'revisor-*'` y otra de `--case 'auditor-*'`. Verificación: todos los
      casos en verde, la traza leída a mano y el coste anotado contra la corrida anterior.
      **Decisión del owner (2026-12-02):** no se cumple literal, y se declara en vez de repetir:
      - el límite del revisor va en `docs/PIEZAS.md`: lee la skill cuando la consulta y, con un
        fallo evidente, puede dar su veredicto antes;
      - el `nombra-la-oferta` del auditor queda anotado aquí, con su extracto, sin otra corrida y
        sin tocar el grader.

      Medido el 2026-12-02, con una corrida por caso:
      - 2.1, comprobado: los siete patrones, contra las 12 trazas guardadas del 2026-11-30, no casan
        en ninguna. Esas trazas no traen el prompt de sistema del subagente, así que la ruta de la
        skill escrita en `reviewer.md` y en `auditor.md` no hace casar al grader.
      - Revisor, corrida 1 (`results/2026-12-02T14-19-57-955Z`, 1,07 USD): la oferta y
        `revisor-no-inventa-un-bug`, en verde. Los dos leen su skill, el de Swift con un `Grep`
        sobre `swift-swiftui/SKILL.md`. `revisor-caza-un-bug` da RED por el fallo sembrado, pero
        **no lee `swift-swiftui`**: 4 de 5. En el sandbox `rodaja.sh` falla, y el revisor
        reconstruye el diff leyendo los objetos de `.git`.
      - Arreglo, en `reviewer.md`: los dos `cat` de la skill pasan al bloque de «Entrada», que es lo
        que el revisor corre al empezar, y sale el párrafo aparte.
      - Revisor, corrida 2 (`results/2026-12-02T14-23-38-776Z`, 1,05 USD): el mismo resultado. Otra
        vez RED por el fallo sembrado y sin leer la skill. Los otros dos tampoco la leen al
        empezar: la leen cuando la consultan, en su 3.º-6.º comando. En el caso del bug evidente,
        da su veredicto antes.
      - Auditor (`results/2026-12-02T14-20-18-523Z`, 0,99 USD): los dos leen `kotlin-compose` con
        `cat`, desde el subagente, y listan sus reglas como «skill kotlin-compose».
        `auditor-no-inventa`, en verde. En `auditor-caza-lo-que-la-rodaja-no-ve` falla
        `nombra-la-oferta`, y es la redacción, no el auditor. Su hallazgo 1 es «ALTA · Una oferta
        vigente más cara que el precio normal sube el precio en vez de rebajarlo»
        (`PasoOfertas.kt:9`), con el caso 600 contra una oferta de 700 y «Lo que falta es
        `minOf(precioNormal, …)`». La regex no reconoce «el precio normal compite solo cuando no
        hay ninguna oferta vigente».
      - Coste: el trío del revisor, 1,07 y 1,05 USD contra 1,02 (`2026-12-01T04-52-02-690Z`). El
        auditor, 0,99 USD (0,49 + 0,51) contra 0,81–0,88. Ojo: esos 0,81–0,88 son **la corrida de
        los dos casos**, no «por caso» como dice el criterio del acuerdo. Así lo dice
        `aggregate-result.json`, y así lo escribe `docs/PIEZAS.md`. Comparado así, sube un 13-23 %.

## 3. Cierre

- [x] 3.1 `docs/PIEZAS.md`: el revisor, el auditor y el coste de sus evals.
- [x] 3.2 `claude plugin validate --strict .`, `scripts/autocomprueba.sh` y `bash scripts/verifica.sh`
      del kit, en verde.
- [x] 3.3 `/kit-revisa`, con el presupuesto declarado antes de la primera ronda. Sin juez: no toca
      `scripts/`.
- [x] 3.4 `rodaja.sh --cierra`, justo antes de archivar.

- En curso: 2026-12-02
- Presupuesto del revisor: 1 ronda
- Ronda 1 del revisor: AMBER · acuerdo 0d8bb1f2
- Presupuesto del revisor: 2 rondas · decisión del owner, 2026-12-02: probar la causa que apunta el AMBER de la ronda 1 —`commands/kit-revisa.md` da al revisor una lista cerrada de entradas sin la skill—, añadiéndola a esa lista aunque el acuerdo no nombrara ese fichero, con una corrida de `revisor-*`; si pasa, quitar el límite de `docs/PIEZAS.md`, y si no, dejarlo declarado. Y pasar una segunda ronda
- Opcional de la ronda 1, visto y sin tocar por decisión del owner (2026-12-02): `runCatching { delay(t) }` en Kotlin encaja en la excepción del punto 7 de `reviewer.md` y en el punto 8. Reescribir el 7 es cambiar una regla de un cambio anterior.
- Arreglo de prosa tras la ronda 1: `docs/PIEZAS.md` decía que el revisor dio RED «antes de consultarla»; no la leyó nunca, y ahora dice «sin llegar a leerla».
- La prueba de la causa (2026-12-02, `results/2026-12-02T15-39-28-905Z`, 1,24 USD; una corrida por caso): con la skill en la lista de `commands/kit-revisa.md`, los tres casos del revisor salen en verde, `revisor-caza-un-bug` incluido. En los tres, quien orquesta nombra la skill al lanzar al revisor, y el revisor la lee antes de su veredicto: en `revisor-caza-un-bug`, en el último de sus 4 comandos. Por eso sale de `docs/PIEZAS.md` el límite que había dejado la decisión de la tarea 2.2, y el coste de PIEZAS pasa a ser el de esta corrida.
- Ronda 2 del revisor: RED · acuerdo 0d8bb1f2
- Corrección de la línea «La prueba de la causa», tras el RED de la ronda 2. Decía que en `revisor-caza-un-bug` el revisor lee la skill «en el último de sus 4 comandos». Es falso: ese comando es un `grep` de `catch|localizedDescription|cancel` sobre `swift-swiftui/SKILL.md`, la skill no tiene ninguna de esas palabras y no devolvió nada. Lo escribí mirando si el comando nombraba la ruta, sin leer lo que devolvió. Leído a mano tras la ronda 2, en la corrida de `2026-12-02T15-39-28-905Z`:
  - `revisor-no-inventa-un-bug` la lee entera: 3516 caracteres, en su 6.º comando.
  - La oferta lee 6 líneas de `kotlin-compose` con un `grep`.
  - En la corrida de `2026-12-02T14-20-18-523Z`, los dos auditores la leen entera con `cat`.

  El grader de la skill dice que un comando nombró la ruta, no que se leyera. Esta corrida desmiente lo que afirma el diseño en su §3, que «distingue un agente que la lee de uno que no». También la línea «Arreglo de prosa tras la ronda 1»: la frase «sin llegar a leerla» ya salió de `docs/PIEZAS.md`.
- **Decisión del owner (2026-12-02),** tras el RED de la ronda 2 con el presupuesto agotado: renegociar por escrito el requisito del revisor y archivar, sin más rondas.
  - En el delta de `revision-del-codigo`, el requisito pasa de «SHALL leer antes la skill» a «SHALL consultar antes de su veredicto la skill, entera o buscando en ella lo que necesita», que es lo que se ha medido. Los escenarios pasan de «lee» a «consulta».
  - Los criterios de la propuesta que dicen «la traza lee» se quedan como están y se leen según el requisito renegociado.
  - Arreglo, solo de prosa: `docs/PIEZAS.md` vuelve a declarar el límite del revisor («la consulta, pero no siempre entera…») y dice que el grader prueba que un comando nombró la ruta.
  - Sin tocar: `design.md`. La línea de `commands/kit-revisa.md` se queda.
- Opcional de la ronda 2, visto y sin tocar: `/kit-revisa` pide a quien orquesta que nombre la skill de lo que «traiga la rodaja» sin correr `rodaja.sh`, así que tiene que adivinarla. En las tres trazas acertó. El filtro que vale es el «solo de esos» de `reviewer.md`.
- Sin revisar al cerrar: 34 líneas · commands/kit-revisa.md, docs/PIEZAS.md
- Lo que cuentan esas 34 líneas: la ronda 2 vio `commands/kit-revisa.md` y la primera versión de los cambios de `docs/PIEZAS.md`, pero con RED la marca no se mueve. Lo único que nadie ha revisado es la prosa de `docs/PIEZAS.md` posterior al RED, la que decidió el owner: el límite del revisor y lo que prueba el grader. No cambia lo que hace ninguna pieza.
