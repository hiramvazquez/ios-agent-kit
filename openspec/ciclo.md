# Bitácora del ciclo de PRDs

## 2026-11-28 13:27 · propone · openspec/prd/kmp-gradle.md → 4 cambios
- resultado: propuesto, en cuatro trozos en el mismo paso, en el orden acordado en el PRD:
  `el-detector-de-duplicados-lee-kotlin` (A) · `el-kit-arranca-en-un-repo-gradle` (B+D+E) ·
  `kit-doc-calla-en-un-repo-gradle` (C) · `skill-kotlin-compose-y-el-kit-dice-kmp` (F + lo que queda de G)
- nota: el owner aprobará solo A para empezar; los nombres ordenan los trozos como el PRD si aprueba varios a la vez

## 2026-11-28 15:00 · aplica · openspec/prd/kmp-gradle.md → el-detector-de-duplicados-lee-kotlin
- resultado: archivado
- rondas: revisor 3 (AMBER, AMBER, GREEN; presupuesto 1 → 2 → 3, por decisión del owner) · juez 1 (ACUERDO-ROTO: la spec contradecía al diseño; el owner decidió que manda el diseño y se corrigió la spec, sin tocar el código)
- nota: el owner aprobó también la `fun interface` y aceptó que `x.get() { … }` se lea como getter; C y F los aprobará con A archivado, y B cuando exista el esqueleto de su app KMP; este repositorio mostrará «no he mirado nada» en cada verificación, como cambio aparte

## 2026-11-28 18:13 · aplica · openspec/prd/kmp-gradle.md → kit-doc-calla-en-un-repo-gradle
- resultado: archivado
- rondas: revisor 3 (AMBER, GREEN, GREEN; presupuesto 1 → 2 → 3, por decisión del owner: el límite estaba escrito al revés y se arregló en el código, y después el owner pidió también el `project.yml` de XcodeGen) · juez 1 (DEVUELTO: el banco no fijaba el `settings.gradle.kts` del criterio 1; arreglado solo en el banco y archivado sin segunda ronda, por decisión del owner)
- nota: el siguiente aprobado es F (`skill-kotlin-compose-y-el-kit-dice-kmp`); B espera al esqueleto de la app KMP; quedan sin hacer tres opcionales de la ronda 3 del revisor, anotados en la tarea 3.2 del archivado

## 2026-11-28 18:39 · aplica · openspec/prd/kmp-gradle.md → skill-kotlin-compose-y-el-kit-dice-kmp
- resultado: archivado
- rondas: revisor 1 (AMBER: tres enlaces a la sección vecina y tres reglas más tajantes que su guía; arreglado en `SKILL.md`, que es prosa) · juez 0 (no toca `scripts/`)
- nota: la versión no sube en F, por decisión del owner: la sube B, que es ahora el último de la serie y espera al esqueleto de la app KMP (su tarea 4.0); el README dice lo que en Gradle aún falta hasta B

## 2026-11-28 20:13 · aplica · openspec/prd/kmp-gradle.md → el-kit-arranca-en-un-repo-gradle
- resultado: archivado
- rondas: revisor 2 (AMBER, AMBER; presupuesto 1 → 2, por decisión del owner: el falso aviso de JDK con `/usr/bin/java` se arregló en el código, y el `includeBuild` de Groovy en la prosa de `/kit-init`) · juez 1 (ACEPTADO)
- nota: con este, el PRD `openspec/prd/kmp-gradle.md` queda resuelto; `plugin.json` va en 2.6.0, sin publicar: el push lo decide el owner; la prueba real de `/kit-init` dejó ValetLavanderia con lo escrito stageado y sin commitear

## 2026-11-30 08:25 · propone · openspec/prd/auditoria.md → 6 cambios
- resultado: propuesto, en seis trozos en el mismo paso, en el orden en que se aplican, que es el de su nombre: `comprobaciones-mecanicas-en-kit-conf` (A) · `el-auditor-mira-el-repositorio-entero` (B) · `el-ciclo-audita-cada-prd-resuelto` (C) · `el-revisor-busca-lo-que-nadie-afirmo` (D) · `la-firma-dice-lo-que-no-se-ejecuto` (E) · `las-reglas-escritas-de-dinero-errores-y-duenos` (F)
- nota: tres decisiones esperan al owner, en «Por decidir al aprobar» del PRD: la sección «Del kit» de `kotlin-compose`, que modifica una spec; que los pasos externos solo los corra `--externos`; y las marcas de auditoría en el propio PRD. La versión 2.8.0 y su tag, en un commit aparte con los seis archivados

## 2026-11-30 12:05 · aplica · openspec/prd/auditoria.md → comprobaciones-mecanicas-en-kit-conf
- resultado: archivado
- rondas: revisor 4 (AMBER ×4; presupuesto 1 → 4, por decisión del owner tras cada una: verdes que mentían en el `catch`, los secretos y una regla que no miraba nada; la plantilla que las activaba; y cómo saber que `reglas()` llegó a cargarse) · juez 1 (ACEPTADO)
- nota: `--cierra` declaró 29 líneas de los arreglos de la ronda 4, sin quinta ronda por decisión del owner; sobre ValetLavanderia, las cuatro reglas de capa dan 0 y la del `catch` mudo encuentra 10, entre ellos los dos de `SesionService.kt`; el siguiente del PRD es B, el auditor, sin aprobar todavía

## 2026-11-30 17:14 · aplica · openspec/prd/auditoria.md → el-auditor-mira-el-repositorio-entero
- resultado: archivado
- rondas: revisor 2 (RED, AMBER; presupuesto 1 → 2 por decisión del owner: los graders de la eval de caza pasaban con un auditor roto, y el prompt decía de `reglas.sh` más de lo que hace; en la 2, que un grader de regex sobre texto libre aún se puede engañar con otra redacción, declarado en los límites de `docs/PIEZAS.md` por decisión del owner) · juez 0 (el acuerdo no lo pide: no toca `scripts/`, aunque `/kit-estado` lo marcaba por sus 17 ficheros)
- nota: tres corridas de las dos evals del auditor, todas con 1.00, a unos 0,85 USD cada una; `--cierra` declaró 4 líneas, las del límite de PIEZAS; el siguiente del PRD es C, que lanza al auditor desde el ciclo, sin aprobar todavía

## 2026-11-30 22:29 · aplica · openspec/prd/auditoria.md → el-ciclo-audita-cada-prd-resuelto
- resultado: archivado
- rondas: revisor 1 (AMBER: un corte entre la marca y la bitácora perdía los ALTA, arreglado en prosa con la bitácora antes que la marca; y la spec principal se contradecía, resuelto con dos MODIFIED en el delta por decisión del owner) · juez 1 (DEVUELTO: el camino de error de `audita` no dejaba entrada en la bitácora, arreglado en prosa; archivado sin segunda ronda por decisión del owner)
- nota: `ciclo.sh` da `audita` y `espera-auditoría` entre `revisa-árbol` y `propone`; banco 21 de 21, también con bash 3.2; `--cierra` declaró 39 líneas de prosa y pruebas; tras instalar 2.8.0, la primera vuelta de `/kit-ciclo` en este repo pedirá auditar `kmp-gradle.md`; quedan D, E y F, sin aprobar

## 2026-11-30 23:00 · aplica · openspec/prd/auditoria.md → el-revisor-busca-lo-que-nadie-afirmo
- resultado: archivado
- rondas: revisor 2 (AMBER, GREEN; presupuesto 1 → 2 por decisión del owner: el acuerdo de juguete de la eval delataba el caso, los graders aprobaban la oferta como opcional y el punto 7 obligaba a AMBER en un `try?` imposible; arreglados los tres, con una corrida A/B) · juez 0 (el acuerdo no lo pide: no toca `scripts/`)
- nota: la A/B dice que el revisor de antes también caza la oferta: la eval fija que se caza, no que la cace el punto 5, declarado en `docs/PIEZAS.md`; evals del revisor 1.00 con el prompt nuevo; unos 2,4 USD en evals; `--cierra` declaró 5 líneas; quedan E y F, sin aprobar

## 2026-12-01 09:54 · aplica · openspec/prd/auditoria.md → la-firma-dice-lo-que-no-se-ejecuto
- resultado: archivado
- rondas: revisor 4 (RED, AMBER, RED, AMBER; presupuesto 1 → 4 por decisiones del owner: un `MODO` de `kit.conf` hacía firmar en verde a `--externos`; el árbol que cambia durante los externos; un `corre_paso` del proyecto, cuyo arreglo fabricó una regresión que se restó volviendo a la estructura de HEAD con los nombres internos prefijados; `EXTERNOS_TXT` sin prefijo, declarado) · juez 1 (ACEPTADO)
- nota: `paso_externo` + `verifica.sh --externos`; sin `paso_externo`, la firma sale igual que en HEAD (15 `kit.conf` comparados por el revisor); banco 131 de 131, también con bash 3.2; `--cierra` declaró 14 líneas de comentario y doc; queda F, sin aprobar

## 2026-12-01 10:05 · aplica · openspec/prd/auditoria.md → las-reglas-escritas-de-dinero-errores-y-duenos
- resultado: archivado
- rondas: revisor 1 (AMBER, de prosa: el README seguía diciendo que toda regla de `kotlin-compose` lleva su enlace; arreglado sin otra ronda, con las citas fechadas en el commit `0c4aac0` de ValetLavanderia) · juez 0 (el acuerdo no lo pide: no toca `scripts/`)
- nota: errata del delta `preparacion-del-proyecto` completada por decisión del owner; `--cierra` declaró 22 líneas de prosa; con F archivado, los seis trozos de `openspec/prd/auditoria.md` están resueltos y lo que queda es la release 2.8.0

## 2026-12-16 09:57 · aprueba · sin PRD → openspec/changes/un-hook-guarda-la-aprobacion
- resultado: aprobado por el owner con /kit-aprueba

## 2026-12-17 10:22 · aprueba · sin PRD → openspec/changes/lo-que-se-pide-a-mitad-va-al-siguiente, openspec/changes/el-ciclo-recomienda-el-modelo
- resultado: aprobado por el owner con /kit-aprueba

## 2026-12-17 22:16 · aprueba · sin PRD → openspec/changes/los-informes-los-guarda-un-hook
- resultado: aprobado por el owner con /kit-aprueba
