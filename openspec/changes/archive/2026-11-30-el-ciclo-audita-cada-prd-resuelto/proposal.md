# El ciclo audita cada PRD resuelto, y para si hay algo alto

- PRD: openspec/prd/auditoria.md
- Trozo: C de seis (A; B; C; D; E; F). Va después de B, que trae el auditor.
- Aprobado por el owner: 2026-11-30

## Why

Los cuatro hallazgos de la auditoría de ValetLavanderia vivían entre cambios ya archivados: nadie
mira el repositorio entero cuando una serie de PRDs avanza sola. El momento natural es al resolver
un PRD, con su último cambio archivado y antes de proponer el siguiente: lo que se encuentre ahí
todavía se puede arreglar antes de construir encima.

## What Changes

- **Dos acciones nuevas en `ciclo.sh`:**
  - `audita <prd>…`: hay PRDs resueltos sin la línea `- Auditado:`. Una sola auditoría del
    repositorio los cubre a todos, también los resueltos antes de este cambio.
  - `espera-auditoría <prd>`: la auditoría dejó algún hallazgo alto y el owner todavía no la ha
    visto.

  Van después de terminar un cambio en curso y de revisar el árbol, y antes de proponer nada.
- **Las marcas, en el propio PRD**, como ya lo está `Depende de:`:
  - `- Auditado: AAAA-MM-DD · N hallazgos, A altos`, que escribe quien orquesta tras `/kit-audita`;
  - `- Auditoría vista por el owner: AAAA-MM-DD`, que escribe el owner.
- **`commands/kit-ciclo.md`**: qué se hace en cada acción nueva y su entrada en la bitácora.
- `docs/FLUJO.md`, donde describe el ciclo.

## Capabilities

### New Capabilities

### Modified Capabilities
- `ciclo-de-prds`: el ciclo audita cada PRD resuelto y espera al owner si hay hallazgos altos.

## Fuera de alcance

- El auditor en sí: es el trozo B.
- Arreglar lo que encuentre: el owner decide si abre un cambio.
- Auditar a mitad de un PRD, o tras cada cambio.
- Que el ciclo escriba la línea del owner.

## Criterios de aceptación

- [ ] Con un PRD resuelto sin `- Auditado:`, la primera línea de `ciclo.sh` es `audita <prd>`, antes
      que `propone` el siguiente. Fijado por un caso de banco.
- [ ] Con dos PRDs resueltos sin auditar, una sola acción `audita` los nombra a los dos. Fijado por
      un caso de banco.
- [ ] Con `- Auditado: … 0 altos`, el ciclo sigue con lo siguiente. Fijado por un caso de banco.
- [ ] Con `- Auditado: … 2 altos` y sin la línea del owner, la primera línea es `espera-auditoría
      <prd>` y no se propone ni se aplica nada; con la línea del owner, sigue. Fijado por casos de
      banco.
- [ ] Un cambio en curso se termina antes de auditar. Fijado por un caso de banco.
- [ ] `ciclo.sh` sigue sin escribir nada: el caso de banco de hoy sigue en verde.
- [ ] `commands/kit-ciclo.md` describe las dos acciones y su entrada en la bitácora.
- [ ] `bash scripts/verifica.sh` del kit en verde.

## Impact

- **Cambia**: `scripts/ciclo.sh`, `scripts/verifica-ciclo.sh` (casos nuevos), `commands/kit-ciclo.md`,
  `docs/FLUJO.md`.
- **Quien usa el kit**: en la primera vuelta tras instalar, `/kit-ciclo` pedirá una auditoría de los
  PRDs que ya tuviera resueltos.
- **Juez**: toca `scripts/`, pasa una ronda.
