# La firma dice qué pasos no se ejecutaron

- PRD: openspec/prd/auditoria.md
- Trozo: E de seis (A; B; C; D; E; F).
- Aprobado por el owner: 2026-11-30

## Why

En ValetLavanderia, `/kit-verifica` firma en verde aunque nadie haya ejecutado los tests del
servidor —pgTAP contra Supabase, las reglas de acceso por negocio—, porque necesitan red y
credenciales y no caben en cada verificación. La firma no lo dice, así que un verde se lee como si
también cubriera eso, y ni el revisor ni el juez saben que falta.

## What Changes

- **`paso_externo "<nombre>" <comando>`**, junto a `paso` en `verificaciones()`. La verificación
  de siempre no lo ejecuta: lo cuenta como declarado.
- **`verifica.sh --externos`** ejecuta solo los pasos externos y guarda, en `.agent-kit/`, cuándo,
  con qué resultado cada uno y sobre qué árbol. No firma ni toca la firma de siempre.
- **La firma lo dice.** Su cabecera lleva una línea `externos:` que se lee sin abrir nada más:
  - cuántos hay declarados;
  - cuándo se ejecutaron por última vez, o que nunca;
  - si salieron en verde o en rojo;
  - si fue sobre este mismo árbol o sobre otro.

  El informe de `--informe` la repite, así que el revisor y el juez la leen donde ya leen la
  verificación. No bloquea.
- **`agents/reviewer.md` y `agents/aceptacion.md`**: si hay pasos externos sin ejecutar sobre este
  árbol, lo dicen en su salida.
- `plantillas/kit.conf.ejemplo` (un ejemplo comentado), `docs/PIEZAS.md` y `docs/FLUJO.md`.

## Capabilities

### New Capabilities

### Modified Capabilities
- `verificacion-firmada`: la firma dice qué pasos externos hay y cuándo se ejecutaron.

## Fuera de alcance

- Ejecutar los pasos externos en cada verificación.
- Que un paso externo sin ejecutar, o en rojo, bloquee la puerta de commit.
- Guardar credenciales: las pone el comando del proyecto, como hoy.

## Criterios de aceptación

- [ ] Un `kit.conf` sin `paso_externo` firma igual que hoy: los casos de banco de hoy siguen en
      verde, y la cabecera no lleva `externos:`.
- [ ] Con un `paso_externo`, la verificación de siempre no lo ejecuta —su comando deja un testigo
      que no aparece— y la cabecera dice `externos: 1 declarado · nunca ejecutado`. Fijado por un
      caso de banco.
- [ ] `verifica.sh --externos` lo ejecuta y no cambia la firma de siempre. Después, la cabecera de
      la siguiente verificación dice cuándo y en verde o en rojo, y «sobre este árbol». Fijado por
      un caso de banco.
- [ ] Tras cambiar el árbol, la cabecera dice «sobre otro árbol». Fijado por un caso de banco.
- [ ] Un paso externo en rojo no pone en rojo la verificación de siempre. Fijado por un caso de
      banco.
- [ ] `--informe` repite la línea; el revisor y el juez la nombran en su prompt.
- [ ] `bash scripts/verifica.sh` del kit en verde.

## Impact

- **Cambia**: `scripts/verifica.sh`, `scripts/verifica-salidas.sh` (casos nuevos), `agents/reviewer.md`,
  `agents/aceptacion.md`, `plantillas/kit.conf.ejemplo`, `docs/PIEZAS.md`, `docs/FLUJO.md`.
- **Quien usa el kit**: nada, hasta que declare un `paso_externo`.
- **Juez**: toca `scripts/`, pasa una ronda.
