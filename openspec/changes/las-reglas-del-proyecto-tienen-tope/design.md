# Design

## Context

- **Lo que carga Claude Code**, según https://code.claude.com/docs/en/memory, leída el 2026-12-09:
  - al arrancar, los `CLAUDE.md` del directorio y de los de encima. Lee `AGENTS.md` si no hay
    `CLAUDE.md`, o si un `CLAUDE.md` lo importa;
  - los `@ruta` se expanden hasta cuatro saltos, y no dentro de bloques de código ni entre
    comillas invertidas;
  - la guía pide menos de 200 líneas por fichero, y dice que importar no abarata;
  - a `MEMORY.md` le aplica un tope de 200 líneas o 25 KB, lo primero que llegue.
- **Lo que lee un `Read`**, según https://code.claude.com/docs/en/tools-reference, «Read tool
  behavior»: como mucho 25 000 tokens por llamada, salvo que se cambie con una variable de entorno.
  Por encima, el fichero entero da la primera página con un aviso de vista parcial.
- **Medido el 2026-12-09.** El `Read` de Claude Code, sobre un fichero con la doc repetida, dice
  cuántos tokens tiene. Dos copias de `docs/ARQUITECTURA.md` son 55 705 tokens, y cuatro de
  `AGENTS.md`, 57 655: unos 27 850 y 14 400 cada una. Son 2,34 y 2,26 bytes por token, contando el
  número de línea que añade el `Read`.
- **Las reglas en prosa de ValetLavanderia**, leídas a mano el 2026-12-09 en las seis secciones de
  reglas de su `AGENTS.md`. Contar normas es juicio, y otro lector partiría alguna de otra forma.
  Los casos de hoy salen de `grep` sobre el código de producción, sin tests ni `build/`.

  | Sección | Normas | `kit.conf` | compilador, test o detector | texto, sin comprobar | juicio |
  |---|---|---|---|---|---|
  | Capas | 14 | 6 | 3 | 2 | 3 |
  | Cómo testear cada capa | 8 | 0 | 1 | 1 | 6 |
  | Qué NO hacer | 12 | 4 | 1 | 2 | 5 |
  | Datos | 7 | 0 | 0 | 0 | 7 |
  | Seguridad | 10 | 4 | 3 | 1 | 2 |
  | Con qué se construye | 2 | 1 | 0 | 1 | 0 |
  | **Total** | **53** | **15** | **8** | **7** | **23** |

  - **Las 15 de `kit.conf`**: 11 con una `regla` y 4 con un `paso` (`verificaDependencias`) o una
    variable (`JAVA_HOME`).
  - **Las 7 de texto, sin comprobar**, cada una con 0 casos hoy:
    - `!!`;
    - un `Text("…")` con el texto escrito;
    - una propiedad `Mutable…` no privada en un ViewModel (hay 46, todas privadas);
    - una clase `*Store` o `*Service` dentro de `features/`;
    - un nombre de test con espacios. Va en los tests, así que sería un `paso`, como los del PIN
      que ya tiene;
    - `usesCleartextTraffic="true"` o `NSAllowsArbitraryLoads`;
    - una versión escrita en un `build.gradle.kts`.
  - **Una más, en «Estado de hoy»**: una pantalla no escribe `.dp` ni `Color(0x…)`. Hay 0 en
    `features/` y `shared/`, y 7 en `platform/foundation`, que no es pantalla.
  - **Un ejemplo de juicio**: «Nada se borra: se desactiva». Buscar `delete(` da 5 casos legítimos
    en el almacén de claves de Android, que borra ficheros y no filas del negocio. El texto cuenta
    por el nombre, y la regla habla de lo que significa.
- `verifica.sh` ya avisa sin bloquear de la lógica repetida. `estado.sh` no tiene banco, y lo
  declara su cabecera. El auditor ya hace una lista de reglas, con «se cumple», «hallazgo» o «no
  comprobable leyendo».

## Goals / Non-Goals

**Goals:**
- Que crecer por encima de lo que Claude Code recomienda se vea al verificar, no a los diez días.
- Que cada regla escrita diga quién la comprueba, y que una regla de texto sin comprobar llegue al
  owner ya escrita y probada.

**Non-Goals:**
- Decidir qué se recorta, o recortarlo.
- Medir lo que entra en el contexto en tokens.

## Decisions

### D1. Se mide por fichero, en líneas y en bytes

- **Qué ficheros**: los de la raíz que carga Claude Code, más `AGENTS.md`, más lo que importan
  con `@`. `AGENTS.md` va siempre: los proyectos del kit lo importan, y otras herramientas lo
  leen. Los imports se siguen como Claude Code: hasta cuatro saltos, relativos al fichero que
  importa, y saltando bloques de código y comillas invertidas.
- **Solo lo que git sigue** (`git ls-files`): lo demás no es del proyecto. Es el caso de los
  `AGENTS.md` de paquetes que AppStarter importa desde `.build/checkouts`.
- **Por fichero y no la suma**, porque la guía da su número por fichero.
- **Líneas y bytes**, con `wc`. Líneas, porque es la unidad de la guía. Bytes, porque las líneas se
  alargan: en ValetLavanderia, de 57 a 84 bytes. Y porque Claude Code ya usa bytes para
  `MEMORY.md`.

*Alternativas descartadas:*
- **Contar tokens.** No hay tokenizador local, y la API pide red y una clave.
- **Contar palabras.** Ninguna guía da un número en palabras.
- **Medir también `.claude/rules/` y `CLAUDE.local.md`.** El primero no lo usa ningún proyecto del
  kit, y el segundo no está en git. Queda declarado.

### D2. Los topes: 200 líneas o 25 KB por fichero, y 50 KB para la doc

- **200 líneas**: el número de la guía de Claude Code.
- **25 KB (25 600 bytes)**: el otro tope que Claude Code aplica a un fichero que carga en cada
  sesión, `MEMORY.md`.
- **50 KB (51 200 bytes) para la doc de `ARQUITECTURA`**. No se carga en cada sesión, se lee a
  demanda, así que su límite es el del `Read`: 25 000 tokens. A los 2,3 bytes por token medidos,
  50 KB son unos 22 000 tokens: un `Read` sin paginar, con un 12 % de margen. En inglés, con más
  bytes por token, el margen es mayor. El tope de 2000 líneas del `Read` no muerde antes.

Con estos números, ValetLavanderia pasa con los dos ficheros, y su `AGENTS.md` pasaba ya el primer
día (202 líneas). AppStarter pasa por las líneas de su `AGENTS.md` (284), no por los bytes.

*Alternativa descartada:* 25 000 tokens a 4 bytes por token, unos 100 KB. Es la cifra habitual del
inglés. En las docs medidas, 65 KB ya dan una lectura parcial.

### D3. Un aviso en el informe y una línea en `/kit-estado`; nada bloquea

- **Dónde se calcula**: una función de `lib-kit.sh` que mide y deja una línea por fichero que pasa.
  La usan `verifica.sh` y `estado.sh`, y nadie más calcula.
- **En `verifica.sh`**: después de la lógica repetida, un bloque `⚠️` con esas líneas. Dice que es
  del proyecto, no de este cambio, y que no bloquea. No toca `FALLOS`, la firma ni la puerta.
  Corre en cada verificación, sin coste: en ValetLavanderia, los 42 commits que tocaron
  `AGENTS.md` pasaron cada uno por una.
- **En `estado.sh`**: una línea bajo «Verificación», con los ficheros que pasan y su medida, o
  «dentro del tope». Su banco es el de la función, por `verifica.sh`.
- **Los topes viven en la función**, con su fuente en el comentario. `kit.conf` no los cambia.

*Alternativas descartadas:*
- **Un paso que no firma.** El tamaño de una doc no es un fallo del código. En rojo, obligaría a
  recortar en medio de un cambio que no va de eso, o a esconder el paso.
- **Topes en `kit.conf`.** Un tope que el proyecto puede subir se sube. En ValetLavanderia, las
  rondas del revisor pasaron del primer presupuesto escrito en entre 12 y 14 cambios.
- **El auditor.** Medir es mecánico y gratis. Una auditoría cuesta unos 0,50 USD y corre una vez por
  PRD.
- **El hook de cada turno.** Lo que entra en cada turno lo fija `docs/PIEZAS.md`, y un aviso que
  se repite en cada turno deja de leerse.

### D4. El auditor dice quién comprueba cada regla, y propone la que falta

Cada línea de «## Reglas del proyecto» gana un campo, «la comprueba». Puede ser:
- `kit.conf «<nombre>»`;
- un test, por su nombre;
- el compilador;
- `nadie (juicio)`;
- `nadie (texto)`, con la línea `regla` propuesta.

**Comprobable por texto** quiere decir dos cosas:
- incumplirla deja siempre un texto fijo en una línea de un fichero de producción: un nombre, un
  import o un literal;
- y ese texto dice lo mismo que la regla. «Nada se borra» falla en la segunda: `delete(` también
  borra ficheros.

Una regla que vive en los tests no puede ser una `regla`, porque las reglas no miran los tests. Se
propone como `paso`.

**Antes de proponerla, el auditor la prueba**:
`python3 -I "${CLAUDE_PLUGIN_ROOT}/scripts/reglas.py" expresion --nombre … --ficheros … --expr …
-- <FUENTES>`. Es de solo lectura y no toca `kit.conf`. Dice cuántos casos da hoy. Con 0, se puede
activar ya. Con más, va con sus casos, que el owner mira.

Las propuestas van en esa lista, no en «Hallazgos». Una regla que nadie comprueba no es un fallo
del código, y no suma en `AUDITORÍA:`.

*Alternativas descartadas:*
- **Un script que detecte las reglas comprobables.** Decidir si una frase se puede buscar como
  texto es juicio: es el predicado de «Nada se borra».
- **Solo `/kit-init`.** Corre una vez, y las reglas crecen después: 42 commits en ValetLavanderia.

### D5. `/kit-init` declara la doc y cita la frase de cada regla

- **`ARQUITECTURA`**: si `AGENTS.md` o `CLAUDE.md` nombran una doc de arquitectura, la propone
  con esa ruta, como ValetLavanderia, cuyo `CLAUDE.md` nombra `docs/ARQUITECTURA.md`.
- **Al proponer `reglas()`**, en el paso 2, cita junto a cada regla la frase que comprueba. Así el
  owner puede dejar esa frase en una línea que remita a `kit.conf`: la norma, en un sitio. No edita
  `AGENTS.md`: es del proyecto.
- **La recomendación del inventario** va en `docs/PIEZAS.md`, junto a los topes: lo que existe hoy
  lo dice el código, y no tiene por qué cargarse en cada sesión. Es una recomendación, no una
  comprobación.

## Risks / Trade-offs

- **[El revisor lee el informe y puede dar el aviso como hallazgo]** → El aviso dice que es del
  proyecto y no del cambio. No se toca `reviewer.md`. Si aparece en una ronda, se anota y decide el
  owner.
- **[Un aviso que se repite deja de leerse]** → Una línea por fichero, como la lógica repetida que
  nadie toca. `/kit-estado` lo dice cuando se pregunta.
- **[2,3 bytes por token sale de dos ficheros en español]** → Queda escrito con su fecha. Si otra
  doc da una lectura parcial por debajo de 50 KB, el número se revisa con esa medida.
- **[Medir `AGENTS.md` aunque `CLAUDE.md` no lo importe]** → En ese proyecto, Claude Code no lo
  carga por defecto, y el aviso sobra. Queda declarado en la cabecera de la función.
- **[La clasificación de 53 normas es de un lector]** → Las cifras dan el orden de magnitud. Las
  siete de texto se comprobaron con `grep`, y las demás pueden moverse de columna.
- **[Una regla propuesta con 0 casos hoy puede tener falsos positivos mañana]** → Es lo que ya
  declara `reglas.py`, y por eso las reglas las activa el owner.

## Migration Plan

Nada que migrar. Un proyecto ve el aviso desde su siguiente verificación, sin que cambie su firma.
`ARQUITECTURA` es opcional: sin ella, solo se mide lo que se carga en cada sesión.
