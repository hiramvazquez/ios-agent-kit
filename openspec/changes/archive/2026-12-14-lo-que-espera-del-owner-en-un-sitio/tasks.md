# Tasks

## 1. La lectura, en `lib-kit.sh`

- [x] 1.1 `scripts/lib-kit.sh`: las expresiones de la tarea del owner y de su resultado (diseño D1
      y D2), y `tareas_del_owner <cambio>`, con `OWNER_N`, `OWNER_PENDIENTES` y `OWNER_SIN_MARCAR`
      (D5). Aplica la comparación por palabras y la regla del simulador (D3), y comprueba que
      exista el cambio de `falla → <cambio>`, activo o archivado. El comentario dice lo que no ve
      y apunta a `docs/FLUJO.md`. Verificación: `bash -n` y shellcheck en verde, y la 2.2.

      Medido (2026-12-14): los dos en verde. A mano, 20 tareas con casos límite —varios resultados,
      «bien» dentro de lo que se vio al fallar, flechas a nada, a `archive`, a un comodín y a un sufijo
      de otro cambio, sin número, sin salto final—: todas con el estado que toca, igual con
      `LC_ALL=C` y con `en_US.UTF-8`.

      Adaptaciones del diseño, sin mover el alcance:
      - D5 decía que imprime las líneas. Van en una cuarta variable, `OWNER_TAREAS`: con `$(…)` se
        perderían las otras tres, y los cambios que dependen de este necesitan las dos cosas.
      - D5 daba cuatro estados. Hay un quinto, `resultado-sin-marcar`: la spec pide la casilla
        marcada, y «sin resultado» sería falso. `falla` se llama `falla-sin-cambio`, que es su motivo.
      - D1: el número admite letras (`4b.1`; en ValetLavanderia hay 6 así de 528) y el texto puede
        empezar en la línea siguiente. Con la expresión de D1 esas tareas no se veían, sin aviso.

## 2. `/kit-estado`, y su banco

- [x] 2.1 `scripts/estado.sh`:
      - el bloque «Espera del owner» antes de la línea de la rama: las tareas sin contestar, con
        su cambio, número, dispositivo y motivo, y las líneas abiertas de
        `openspec/pendientes-del-owner.md`;
      - el aviso de las líneas abiertas con otro formato;
      - una sola línea cuando no hay nada;
      - «espera al owner — …» al principio de la línea del juez de cada cambio con pendientes,
        seguido de lo de hoy.

      Su cabecera: qué lee, y que ya tiene banco. Verificación: la 2.2.
- [x] 2.2 `scripts/verifica-estado.sh`, nuevo, con `lib-banco.sh`. Lleva los casos que nombra la
      propuesta en «Cómo se prueba en el kit», cada uno con el fallo de ValetLavanderia del que
      nace en su comentario. Verificación:
      - en verde con bash 5 y con `/bin/bash` 3.2;
      - contra `HEAD:scripts/estado.sh` fallan todos menos `juez_no_espera_contestada` y
        `juez_no_espera_falla_ligada`, que fijan que no se bloquea de más. Anotar aquí las cifras.

      Medido (2026-12-14): `✅ estado.sh cumple los 9 casos.` Contra `scripts/` de HEAD, 7 de 9 en
      rojo, y los dos en verde son esos dos. Once mutaciones en copias: diez rompen algún caso; la otra
      toca `OWNER_PENDIENTES`, que aquí no lee nadie, y se comprobó a mano (14 de 19).

      Con los dos bash, tras los arreglos de la ronda 1 (decisión del owner, 2026-12-14: instalar bash 5):
      `✅ estado.sh cumple los 9 casos.` con 5.3.20 y con 3.2.57 (`PATH=/bin:$PATH /bin/bash …`, porque el
      banco llama a `bash`). Las 20 tareas límite de la 1.1, iguales en los dos.

      Visto al medir, anterior a este cambio y fuera de su alcance: con bash 5, `verifica.sh` firma en
      verde aunque `reglas()` tenga una errata, y el banco de `reglas.sh` lo dice (43 de 44; en HEAD,
      igual). `paso` corre el comando en `if out=$(…)`, y desde ahí bash 5 no dispara el `trap ERR` de
      `reglas_del_proyecto`; 3.2 sí. Por eso la firma de este cambio se hace con 3.2.
- [x] 2.3 `kit.conf` del kit: `paso "estado" bash scripts/verifica-estado.sh`, junto a los demás
      bancos. Verificación: `bash scripts/verifica.sh` lo corre y sale en verde.

## 3. La norma y los comandos

- [x] 3.1 `docs/FLUJO.md`: la sección «Lo que espera del owner» (D7), con los formatos de la tarea,
      del resultado y del fichero, quién escribe cada cosa, cuándo cuenta una prueba como
      contestada y sus límites. Verificación: `grep -n 'Owner, en' docs/FLUJO.md` da la sección.
- [x] 3.2 `commands/kit-acepta.md`: en «Cuándo se invoca», no se lanza mientras la línea del juez
      de `/kit-estado` diga «espera al owner», y se le dice al owner qué falta, con enlace a la
      sección de 3.1. `commands/kit-estado.md`: qué es el primer bloque y la línea del juez.
      Verificación: `grep -n 'espera al owner'` en los dos, y ninguno repite los formatos.
- [x] 3.3 `commands/kit-ciclo.md`, solo «La bitácora»: un pendiente del owner no va en la `nota:`,
      va en su tarea o en el fichero, y la nota lo nombra (D8). Verificación: `git diff` de ese
      fichero solo toca esa sección.
- [x] 3.4 `docs/PIEZAS.md`, en `estado.sh` y en la tabla de comandos, y `README.md`, en lo que queda
      en el proyecto (`openspec/pendientes-del-owner.md`). Verificación: los dos lo nombran, y
      `PIEZAS.md` ya no dice que `estado.sh` no tenga banco.

## 4. Cierre

- [x] 4.1 `bash scripts/verifica.sh` del kit en verde, con «estado» entre sus pasos.
      Verificación: anotar aquí la última línea.

      Medido (2026-12-14): `✅ estado` entre los pasos, y `✅ verde · toolchain: Swift 6.4 · Xcode 27.0 ·
      firmado contra el árbol verificado — no dice nada de otros toolchains.`
- [x] 4.2 `claude plugin validate --strict .` y `bash scripts/autocomprueba.sh` en verde.
      Verificación: anotar aquí sus últimas líneas.

      Medido (2026-12-14): `✔ Validation passed` y `✅ kit sano — se puede publicar.`

## Workflow follow-up

- `/kit-revisa`, con el presupuesto declarado antes de la primera ronda.
- `/kit-acepta`, una ronda: el cambio toca `scripts/`.
- Cerrar con `rodaja.sh --cierra`, archivar sincronizando las specs y commitear por la puerta.
- Sacar versión y empujar, solo si el owner lo pide.

- Presupuesto del revisor: 1 ronda
- Ronda 1 del revisor: AMBER · acuerdo 99cc5fd0

  Qué se hizo con cada hallazgo (2026-12-14). El owner decidió arreglar los tres de código y pagar otra
  ronda:
  1. Una falla que apuntaba a su propio cambio contaba como contestada. Arreglado, y la spec dice ahora
     «otro cambio que exista», por decisión del owner escrita en la propuesta.
  2. `bien … · falla: …` contaba como contestada. Arreglado: un resultado con alguna falla es una falla.
  3. `iOS Simulator` y `Android Emulator` pasaban por un teléfono. Arreglado: se busca `simula` y `emula`.
  4. En `/loop`, `/kit-ciclo` no para cuando a un cambio solo le quedan tareas del owner. No se toca: es
     de `el-estado-del-ciclo-se-comprueba`, el siguiente, y la 3.3 limita este a «La bitácora».
  5. La decisión 3 de la propuesta parte de que `openspec archive` frena una tarea `[ ]`, y con el CLI
     2.2.0 solo avisa: reproducido. La decisión —no añadir nada— sigue igual, y el límite está ahora en
     `docs/FLUJO.md`.
  6. El ejemplo de la flecha usaba un nombre corto: `docs/FLUJO.md` pide ahora el de la carpeta, entero.

  Los tres son cuatro líneas de `lib-kit.sh`: los casos del revisor salen bien con los dos bash, y el
  banco sigue en 9 de 9. Las opcionales, en texto, menos dos: `Bien` con mayúscula cuenta como
  sin resultado, y «tareas N/N hechas» cuenta casillas, también la de una prueba sin contestar.

- Presupuesto del revisor: 2 rondas · decisión del owner, 2026-12-14: arreglar los tres hallazgos de código de la ronda 1 y que el revisor mire esos arreglos
- Ronda 2 del revisor: AMBER · acuerdo 94ce1521

  Qué se hizo con cada hallazgo de la ronda 2 (2026-12-14). Los tres de la ronda 1, cerrados. Con las dos
  rondas gastadas, solo texto:
  1. `docs/FLUJO.md` pedía el nombre de la carpeta, y la de un archivado lleva la fecha: ahora dice «sin
     la fecha si está archivado», que es lo que el código lee.
  2. Una falla que no empieza un trozo («bien, pero falla la lista») cuenta como bien: `docs/FLUJO.md`
     dice cómo se escribe, y lo declara. La frase de la spec que añadió la ronda 1, «un resultado con
     alguna falla», decía más que el código: ahora dice «algún trozo que empiece por `falla`».
  3. «bien · fallaba, ya no» espera sin deber, y «simulando mala red» también. Van del lado seguro y se
     arreglan reescribiendo la línea: declarado el primero, y el código no se toca.
- Ronda 1 del juez: ACEPTADO · comportamiento: no

  Notas suyas, que no cambian el veredicto y quedan para el owner:
  - con el bash 5 del PATH, `verifica.sh` de este repositorio sale en rojo por lo anotado en la 2.2;
  - la spec dice que un cambio con una tarea sin contestar no cuenta como completo, y una marcada sin
    resultado sigue sumando en «tareas N/N hechas»: el recuento de casillas no lo toca este cambio;
  - la decisión 3 parte de que `openspec archive` frena una tarea `[ ]`, y no es así (hallazgo 5).
- Sin revisar al cerrar: 22 líneas · docs/FLUJO.md
