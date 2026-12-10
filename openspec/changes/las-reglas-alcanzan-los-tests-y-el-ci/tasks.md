# Tasks

## 1. El banco primero

- [ ] 1.1 `scripts/verifica-reglas.sh`, grupo «las reglas que miran los tests», con los cuatro casos
      de la propuesta. Cada uno cita en su comentario el fallo de ValetLavanderia del que nace. Y en
      «la plantilla», la aserción del `paso` de la correspondencia y la del `JAVA_HOME` con
      `CI=true`. Verificación: contra el código de hoy, los casos nuevos salen en rojo y los de antes
      siguen en verde.

## 2. `regla_tests`

- [ ] 2.1 `scripts/reglas.py`: `--tests` en `expresion` (diseño D1). La cabecera dice qué reconoce
      como test y qué no, con el ejemplo de `maestro/`. `scripts/lib-kit.sh`: `regla_tests`, en la
      lista de su comentario. Verificación: `python3 -I -m py_compile scripts/reglas.py`;
      `bash scripts/verifica-reglas.sh` en verde, con los casos de la 1.1.
- [ ] 2.2 La medida en ValetLavanderia, sobre una copia temporal y sin tocar el original:
      - `regla_tests` con la expresión de H2 sobre `'*ViewModelTest.kt'`;
      - `regla_tests` con la expresión del PIN de su `paso` sobre `supabase/tests`.

      Verificación: la primera da 21 líneas en 5 ficheros; la segunda, lo mismo que el `paso`. Las
      salidas y el tiempo, anotados aquí.

## 3. Las plantillas

- [ ] 3.1 `plantillas/kit.conf.ejemplo`:
      - en el bloque de reglas, `regla_tests` con el ejemplo de H2 y el `paso` de la correspondencia,
        comentados, con su comentario (D2);
      - en el bloque KMP, `JAVA_HOME` con `CI=true` (D5).

      Verificación: `bash scripts/verifica-reglas.sh` en verde, con su caso de «la plantilla».
      Descomentado sobre la copia de ValetLavanderia, el `paso` da los 18 ViewModels de la auditoría;
      anotado aquí.
- [ ] 3.2 `plantillas/konsist/`: `build.gradle.kts` del módulo JVM, con `outputs.upToDateWhen { false }`,
      y los tres tests de ejemplo (D4). La cabecera de cada uno dice la versión de Konsist y la fecha
      en que se compiló. Verificación: sobre la copia de ValetLavanderia, montado a mano como lo haría
      `/kit-init` y con red para la primera descarga, `./gradlew :konsist:test` falla con los casos
      de H2, H5 y H8. Quitando la causa de
      cada uno en la copia, pasa. La versión, el tiempo de la primera ejecución con descarga y el de
      la segunda, anotados aquí.
- [ ] 3.3 `plantillas/ci-kit-verifica.yml.ejemplo` (D5), con el job `kit-verifica` y su cabecera:
      qué corre, qué no, la versión del kit, el repositorio público y que bloquear depende de
      proteger la rama, con la remisión a la lista de `docs/PIEZAS.md` (D6). Verificación:
      - `actionlint` sobre la plantilla, si está instalado; si no, anotado aquí;
      - `grep -n 'kit-verifica:'` da el job;
      - `grep -nE 'paths(-ignore)?:'` no da nada;
      - copiada a un repositorio de prueba en GitHub que dé el owner —crearlo y empujar a él es
        decisión suya—, el job sale en verde con el árbol limpio y en rojo con una regla rota. Las
        dos ejecuciones, enlazadas aquí.

## 4. `/kit-init` y la prosa

- [ ] 4.1 `commands/kit-init.md`, en el paso de las reglas: proponer Konsist en un repositorio Gradle,
      y montarlo solo con el sí del owner (D4). En un paso nuevo, antes de «Al terminar» (D5, D6):
      - proponer el CI con la versión del kit instalada, y escribirlo solo con el sí del owner;
      - leer con `gh`, solo con lecturas, la visibilidad del repositorio y si la rama exige
        `kit-verifica`; sin `gh`, o si es privado y no está protegida, preguntar el plan al owner;
      - describir el camino que toca, o los dos si no se sabe. Con protección: proteger `main` y
        exigir `kit-verifica` sin excepción para administradores, y que lo hace el owner. Sin
        protección: el CI avisa y no impide; bloquea la puerta local, que se salta con `--no-verify`
        y no existe en una máquina sin `/kit-verifica`; y dónde está la lista de qué activar si el
        plan cambia;
      - no proteger la rama ni escribir nada en GitHub.

      Verificación:
      - `grep -n -i 'konsist\|ci-kit-verifica' commands/kit-init.md`;
      - `grep -n -- '--no-verify' commands/kit-init.md` da el camino sin protección;
      - `grep -nE 'gh api .*-X|--method' commands/kit-init.md` no da nada;
      - `claude plugin validate --strict .` en verde.
- [ ] 4.2 `docs/PIEZAS.md`:
      - en `reglas.sh`, `regla_tests` y su límite;
      - en «La puerta de commit», los dos caminos. Con protección de rama, el CI es el sitio que no se
        salta. Sin ella, el CI solo avisa y la puerta local es la defensa, con sus límites. Y que el
        kit no protege la rama;
      - en esa misma sección, la lista de qué activar al pasar a un plan con protección, con los
        cinco puntos de D6;
      - en `/kit-init`, Konsist, el CI y cómo averigua el camino.

      `README.md`, en «Qué resuelve»: la fila del CI, que bloquea solo con la rama protegida.
      Verificación: `grep -n regla_tests docs/PIEZAS.md`; `grep -n 'ci-kit-verifica' docs/PIEZAS.md
      README.md`; en «La puerta de commit» aparecen los dos caminos y la lista, con `kit-verifica` y
      «Do not allow bypassing the above settings».
- [ ] 4.3 La lectura del estado de la rama, repetida al aplicar con las órdenes que escriba la 4.1,
      solo con GET, sobre un repositorio que dé el owner. Verificación: dan la visibilidad y
      `protected`, y la configuración del repositorio en GitHub no cambia. Las salidas, anotadas
      aquí.

## 5. Cierre

- [ ] 5.1 `claude plugin validate --strict .`, `bash scripts/autocomprueba.sh` y
      `bash scripts/verifica.sh` del kit, en verde, con su última línea anotada aquí.
- [ ] 5.2 `/kit-revisa`, con el presupuesto declarado antes de la primera ronda.
- [ ] 5.3 `/kit-acepta`, una ronda, ceñida a los casos de banco y a la salida de los comandos: el
      cambio toca `scripts/`.
- [ ] 5.4 `rodaja.sh --cierra`, justo antes de archivar.

## Workflow follow-up

- Archivar sincronizando las specs y commitear por la puerta.
- Sacar versión y empujar, solo si el owner lo pide.
- En ValetLavanderia, después de archivar y nunca desde este cambio: proponer allí, con
  `openspec-propose`, su CI desde la plantilla. Es el camino B, porque el owner confirmó Free: el CI
  solo avisa. Ese cambio cita la lista de `docs/PIEZAS.md` para cuando pase a Pro.
