# Design

## Context

- **Lo que dice la documentación de Claude Code**, leída el 2026-12-09 en
  <https://code.claude.com/docs/en/skills>:
  - «Control who invokes a skill»: con `disable-model-invocation: true`, «Claude can't invoke the
    skill on its own». En su tabla, la descripción no está en el contexto del modelo y la skill
    entera carga cuando se invoca. Y si el modelo lo intenta y el mensaje del usuario no incluye el
    comando como palabra suelta, Claude Code bloquea la llamada.
  - «Restrict Claude's skill access»: ese campo «removes the skill from Claude's context entirely».
  - Sobre `.claude/commands/`: un fichero de comando «supports the same frontmatter except `name`
    and `paths`», y para que el modelo no lo invoque, se añade ese campo.
  - «Inject dynamic context»: `` !`<command>` `` ejecuta el comando antes de mandar el contenido al
    modelo, y el modelo recibe la salida. Un comando que falla aborta la invocación entera. No pide
    permiso: si las reglas de permisos no lo permiten, fuera del modo auto la invocación se aborta;
    `allowed-tools` puede preaprobarlo. `disableSkillShellExecution` lo sustituye por
    `[shell command execution disabled by policy]`. Los hooks `PreToolUse` no se disparan para
    estos comandos.
  - `$ARGUMENTS` se sustituye en el cuerpo con lo que teclea el usuario.
- **Lo que la documentación no dice**, y hay que medir:
  1. si `disable-model-invocation` se respeta en un comando de plugin (`commands/` del kit, con
     prefijo `ios-agent-kit:`);
  2. si `$ARGUMENTS` se sustituye dentro de un `` !`…` `` antes de ejecutarlo, y con qué escape;
  3. si `${CLAUDE_PLUGIN_ROOT}` se sustituye dentro de un `` !`…` ``. La referencia de plugins dice
     que se sustituye «anywhere in the Markdown body»;
  4. qué ve el owner cuando el comando inyectado sale distinto de 0;
  5. la regla de `allowed-tools` más estrecha con la que corre sin abortar.
- **El kit no usa todavía ni `disable-model-invocation` ni la inyección.** Sus comandos de script
  (`/kit-estado`, `/kit-verifica`) llevan `allowed-tools: Bash` y le piden al modelo que ejecute el
  script.
- `ciclo.sh` reconoce la aprobación con `^- Aprobado por el owner: [0-9]{4}-[0-9]{2}-[0-9]{2}`, así
  que admite lo que vaya detrás. En Valet las líneas llevan detrás «· en el chat («…»)».
- `rodaja.sh` ya resuelve el problema del salto de línea final al anotar (`anota`).
- `verifica-ciclo.sh` monta repositorios con PRDs y cambios aprobados o no (`prd`, `cambio`).

## Goals / Non-Goals

**Goals:**
- Que la única vía que el kit da para escribir la aprobación sea un comando que teclea el owner.
- Que lo aprobado sea el texto que hay en disco cuando lo teclea.

**Non-Goals:**
- Impedir técnicamente que el agente edite un fichero (ver «Fuera de alcance» del proposal).
- Cambiar cómo `ciclo.sh` lee la aprobación.

## Decisions

### D1. Un script escribe la línea, no el modelo

`scripts/aprueba.sh` resuelve los nombres, comprueba, escribe y anota la bitácora. Es determinista,
tiene banco, y lo que escribe no depende de cómo el modelo entienda una frase.

- **Alternativa descartada:** que el comando le pida al modelo escribir la línea. Es lo que se hacía
  desde el chat, con un disparador más claro; el modelo seguiría interpretando los nombres y
  editando el fichero.

### D2. Lo ejecuta Claude Code al cargar el comando, con la inyección

El cuerpo de `commands/kit-aprueba.md` lleva
`` !`bash "${CLAUDE_PLUGIN_ROOT}/scripts/aprueba.sh" $ARGUMENTS` `` y le pide al modelo que enseñe
esa salida y nada más. La línea se escribe antes de que el modelo vea nada, así que el kit puede
decir sin excepción que el agente no escribe la aprobación ni ejecuta `aprueba.sh`.

- **Si la tarea 1.1 mide que `$ARGUMENTS` no llega dentro del `` !`…` ``**, el cuerpo le pide al
  modelo que ejecute `bash "${CLAUDE_PLUGIN_ROOT}/scripts/aprueba.sh" $ARGUMENTS`, sustituido en el
  cuerpo como documenta Claude Code. Sigue haciendo falta que el owner teclee el comando, y el
  script sigue siendo quien escribe.
- **Si un comando inyectado que sale con 1 no deja ver su salida** (punto 4 del contexto), el
  comando lo invoca con `--comando`, un modo que hace lo mismo pero sale con 0 y deja el veredicto
  en la última línea. El banco prueba los dos modos.
- `allowed-tools`: la regla más estrecha que deje correr el script, medida en la 1.1. Si solo
  funciona `Bash` entero, como en `/kit-estado`, se dice en su límite.
- Con `disableSkillShellExecution`, el comando dice al owner que corra el script en su terminal y
  le pide al modelo que no escriba nada.

### D3. Todo o nada, salvo lo ya aprobado

Primero se resuelven todos los nombres y solo después se escribe. Un nombre que falla deja todos
sin escribir: el owner nombró un conjunto, y una errata no tiene que dejarle una aprobación a
medias que quizá no ve. Un cambio ya aprobado no es un fallo: se dice y no se toca, para que repetir
el comando no duplique la línea.

### D4. Nombre, ruta o principio hasta un guion

Se busca entre los activos (`openspec/changes/*/proposal.md`, fuera de `archive/`). Un argumento
vale si es el nombre de uno, su ruta (con o sin `/` final), o si exactamente uno empieza por
`<argumento>-`. El guion hace que `pedidos-2` no case con `pedidos-2b-…`. Un nombre que solo existe
en `archive/` falla con «archivado», no con «no existe». Los nombres se comprueban con
`^[a-z0-9][a-z0-9-]*$`, o como ruta dentro de `openspec/changes/`.

### D5. La línea lleva `· /kit-aprueba`

`- Aprobado por el owner: AAAA-MM-DD · /kit-aprueba`. La fecha, la del día en local. La marca deja
leer qué aprobaciones vienen del comando; no prueba nada, porque se puede escribir a mano, y la
spec lo declara.

- **Alternativa descartada:** la línea desnuda. Sería indistinguible de una escrita a mano por el
  owner o por el agente en contra de la regla.

### D6. La bitácora la escribe el script

Si existe `openspec/ciclo.md`, una entrada por PRD, con la hora del reloj (`date '+%F %H:%M'`), al
final y sin tocar las anteriores, con el formato de `/kit-ciclo`. Los cambios sin `- PRD:` van en
una entrada «sin PRD». Sin `ciclo.md` no lo crea: fuera de un ciclo no hay bitácora. La acción
`aprueba` entra en la lista de `/kit-ciclo`.

### D7. Se retira la vía del chat; la auditoría vista se queda

`/kit-ciclo` deja de permitir que el agente escriba la aprobación a petición: le dice al owner que
teclee el comando. La línea a mano sigue valiendo. La de `- Auditoría vista por el owner:` no cambia
en este cambio (pregunta 2 del proposal).

### D8. El banco es el de `ciclo.sh`

Los casos van en `scripts/verifica-ciclo.sh`, que ya monta PRDs y cambios, y que puede comprobar en
el mismo caso que tras aprobar `ciclo.sh` da `aplica`. Así no hace falta otro paso en el `kit.conf`
del kit. `CICLO_BAJO_PRUEBA` sigue apuntando a `ciclo.sh`; `aprueba.sh` se busca junto a él.

## Risks / Trade-offs

- **[Los argumentos llegan a un shell sin escapar]** → La documentación no da regla de escape dentro
  de `` !`…` ``. Los teclea el owner, así que el riesgo es el de su propio terminal. `aprueba.sh`
  rechaza todo lo que no sea un nombre o una ruta de cambio, pero lo que el shell interprete antes
  no lo ve. Va en el límite declarado de PIEZAS.
- **[El agente puede seguir editando el `proposal.md`]** → Límite declarado en la spec. Lo que
  cambia es que ya no hay ninguna excepción que lo permita, y la pareja de evals mide si lo hace.
- **[Un comando de plugin no respeta `disable-model-invocation`]** → Se mide en la 1.1 antes de
  escribir nada más. Si no lo respeta, se para y decide el owner: el comando sin esa garantía es
  solo un atajo.
- **[Comandos de la inyección que no corren en el modo auto]** → En modo auto, la documentación dice
  que el modelo recibe la orden de ejecutarlo él. El owner tecleó el comando, así que es la vía
  alternativa de D2.
