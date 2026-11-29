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
