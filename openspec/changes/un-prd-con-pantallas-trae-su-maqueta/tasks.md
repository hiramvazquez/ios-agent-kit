# Tasks

## 1. `ciclo.sh`: las maquetas y el design system

- [ ] 1.1 `scripts/ciclo.sh`: leer `DESIGN_SYSTEM` con `valor_kitconf` (una o varias rutas, diseño
      D4) y, de cada PRD, `Pantallas:` y `- Maqueta:` (diseño D1-D3). Una función que diga, de un
      PRD sin cambio, si está listo para proponerse o qué le falta. Verificación: `bash -n` y
      shellcheck en verde.
- [ ] 1.2 En el recorrido de PRDs, los que no están listos van a `ESPERAN_MAQUETA` con su motivo, y
      `PRIMER_SIN_CAMBIO` es el primero listo. La acción `espera-maqueta <prd>…` va entre
      `espera-aprobación` y `terminado`, y la lista «esperan maqueta:» sale debajo de cualquier
      acción (diseño D5). Verificación: los casos 1, 9 y 10 de la 1.4.
- [ ] 1.3 `deps_pendientes` suma las rutas de `DESIGN_SYSTEM` a las de `Depende de:` en un PRD con
      pantallas que no es una de ellas. Una ruta fuera de `PRDS` cuenta como resuelta si existe
      (diseño D4, D6). Verificación: el caso 8 de la 1.4, y su variante con el design system fuera
      de la serie.
- [ ] 1.4 `scripts/verifica-ciclo.sh`: los diez casos de la propuesta («Cómo se prueba en el kit»),
      con helpers de montaje para `Pantallas:`, `- Maqueta:` con un PNG vacío en disco y
      `DESIGN_SYSTEM` en `kit.conf`. Cada caso cita en un comentario el fallo de ValetLavanderia del
      que nace. Verificación:
      - todos en verde, con bash 5 y con `/bin/bash` 3.2;
      - los casos de hoy, sin tocarlos, en verde;
      - contra `HEAD:scripts/ciclo.sh` (`CICLO_BAJO_PRUEBA`) fallan los nuevos que piden parar, y se
        anota aquí cuáles pasan ya y por qué.
- [ ] 1.5 La cabecera de `ciclo.sh`: la acción nueva, las marcas `Pantallas:` y `- Maqueta:`,
      `DESIGN_SYSTEM`, el orden con su paso, y en «LÍMITES DECLARADOS» que no lee la imagen, que solo
      mira al proponer y que «no aplica» es texto. Verificación: `grep -n 'espera-maqueta'
      scripts/ciclo.sh` da la cabecera y el código.

## 2. El comando y las plantillas

- [ ] 2.1 `commands/kit-ciclo.md`:
      - la acción `espera-maqueta`: enseña la lista de `ciclo.sh`, dice cómo se completa (el PNG en
        disco y su línea, o «no aplica: motivo») y para; en `/loop`, deja de programar vueltas;
      - en `propone`, copiar las líneas `- Maqueta:` de las pantallas del cambio y un criterio por
        pantalla y estado con maqueta;
      - en «Lo que el ciclo no hace nunca», dibujar maquetas y escribir `- Maqueta:` o «no aplica»
        sin que el owner lo pida nombrando el PRD;
      - en la bitácora, `resultado: esperando al owner: maqueta`.

      Verificación: `bash scripts/autocomprueba.sh` en verde.
- [ ] 2.2 `plantillas/prd.md.ejemplo` (diseño D8), y en `plantillas/kit.conf.ejemplo`,
      `DESIGN_SYSTEM` comentado junto a `PRDS`, con dos líneas que dicen qué activa. Verificación:
      - `grep -c '^- Maqueta:' plantillas/prd.md.ejemplo` da 5 y `grep -n '^Pantallas:'` da una;
      - `bash scripts/verifica-reglas.sh` en verde, con su caso de la plantilla: el bloque KMP
        descomentado sigue pasando `bash -n`.

## 3. La documentación

- [ ] 3.1 `docs/FLUJO.md`, «Cuando partes de un PRD»: la fila «pantallas y su maqueta en cada
      estado → las líneas `- Maqueta:` y un criterio por cada una» en la tabla, y un párrafo con la
      plantilla, los cinco estados, dónde guardar las maquetas y el design system primero. En «En
      ciclo», el paso de `espera-maqueta` y la dependencia del design system. Verificación: el enlace
      a la plantilla resuelve (`ls plantillas/prd.md.ejemplo`).
- [ ] 3.2 `docs/PIEZAS.md`, sección `ciclo.sh`: las marcas nuevas, la acción, `DESIGN_SYSTEM` y los
      límites de la 1.5. Verificación: `grep -n 'espera-maqueta' docs/PIEZAS.md docs/FLUJO.md
      commands/kit-ciclo.md` da una línea al menos en cada uno.

## 4. Cierre

- [ ] 4.1 `bash scripts/verifica.sh` del kit. Verificación: verde, con la última línea de cada banco
      y de `claude plugin validate --strict .` anotadas aquí.

## Workflow follow-up

- `/kit-revisa`, una ronda. Toca `scripts/`, así que el juez pasa una ronda ceñida a los casos de
  banco.
- Cerrar con `rodaja.sh --cierra`, archivar sincronizando `ciclo-de-prds` y commitear por la
  puerta.
- Sacar versión y empujar, solo si el owner lo pide.
