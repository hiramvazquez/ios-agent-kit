#!/usr/bin/env python3
"""Caza lógica repetida: el mismo cuerpo de función escrito en dos sitios.

Ningún linter lo ve —cada copia es correcta por separado— y ninguna review lo caza, porque
el revisor mira UN diff y las copias nacen en semanas distintas.

Qué hace: extrae cada cuerpo de función, lo normaliza (fuera comentarios, espacios y el nombre
propio) y agrupa por huella. Dos cuerpos idénticos en ficheros distintos son un duplicado; en el
mismo fichero, no (sobrecargas legítimas). Lee dos lenguajes, y no los mezcla: una copia
Swift↔Kotlin no se puede extraer a una función común.
  - Swift (`.swift`): cada `func`/`var` computada con cuerpo.
  - Kotlin (`.kt`): cada `fun` con cuerpo entre llaves —con receptor o sin él, con la firma en
    una o en varias líneas, también la `= …` que abre la llave en la línea de su `)`— y cada
    getter `get() {`.

Y aparte: agrupa las extensiones del MISMO tipo declaradas en ficheros distintos, que es la forma
que toma el problema antes de que los cuerpos sean idénticos. En Swift, `extension X` de cualquier
tipo; en Kotlin, solo las funciones de extensión de un tipo declarado en las propias fuentes:
extender `String`, `Modifier` o `Flow` desde muchos ficheros es lo normal.

Uso:  python3 "${CLAUDE_PLUGIN_ROOT}/scripts/busca-duplicados.py" [rutas...]
      ... --tocados <fichero> ...  solo los grupos que toca el cambio en curso

Sobre `--tocados`: un proyecto vivo arrastra duplicados preexistentes que ya se miraron y
se decidieron. Listarlos enteros en CADA verificación convierte el aviso en papel pintado
y entierra el único que importa: el que ESTE cambio acaba de introducir. Con `--tocados` se
reporta un grupo solo si alguna de sus copias está en un fichero del diff, y los demás se
resumen en una línea.

Sale 1 si encuentra algo (de lo reportado); 0 si está limpio; 3 si no había ni un fichero que
mirar, que es «no pude mirar» y no «está limpio».

LÍMITES DECLARADOS:
  - Una `fun` que no abre llave en la línea de su `)` —una `= expresión`, o la `{` en la línea
    siguiente— no tiene cuerpo para el detector, y no se ve.
  - Una llamada `x.get() { … }`, con lambda, se lee como si fuera un getter.
  - Un paréntesis o una llave dentro de un string de la firma puede desviar el conteo.
  - Los scripts `.kts` de Gradle no se leen.
  - Ignora `.build/`, `build/`, `.gradle/`, `.kotlin/` y los `checkouts`: código generado o ajeno.
"""
import hashlib, os, re, sys
from collections import defaultdict
from pathlib import Path

argv = sys.argv[1:]
TOCADOS = None
if "--tocados" in argv:
    i = argv.index("--tocados")
    lista = Path(argv[i + 1]) if len(argv) > i + 1 else None
    argv = argv[:i] + argv[i + 2:]
    if lista and lista.exists():
        TOCADOS = {l.strip() for l in lista.read_text().splitlines() if l.strip()}

PEDIDAS = argv or ["App", "Sources", "Packages"]
RAICES = [Path(p) for p in PEDIDAS if Path(p).exists()]

def tocado(*rutas):
    """¿Alguna de estas rutas está en el diff? Sin `--tocados`, todo cuenta como tocado."""
    return True if TOCADOS is None else any(str(r) in TOCADOS for r in rutas)
# El suelo de líneas, y la medición que lo fija (la tabla completa, con nombres, está en la
# spec `deteccion-de-duplicados`): subirlo de 3 a 4 quitaba un falso positivo —dos dobles de
# test— y se llevaba dos duplicados REALES de tres líneas copiados entre un target y un
# plugin, justo la clase que este detector existe para cazar. Toda medición para moverlo
# tiene que decir QUÉ grupos cambian de lado, no cuántos.
MIN_LINEAS = 3

# El segundo suelo: sin él, un cuerpo de tres líneas cuya única sustancia normalizada es
# una llave, una asignación trivial y un `return` se reporta como duplicado, que es
# coincidencia de forma y no lógica repetida. El caso exacto que decide este número está
# montado en `verifica-duplicados.sh`.
MIN_CARACTERES = 60

LENGUAJES = {".swift": "Swift", ".kt": "Kotlin"}
# Código generado o ajeno: no se recorre. No es la deduplicación por identidad de abajo, que
# responde a otra pregunta («¿son dos ficheros o uno?»).
GENERADOS = {".build", "checkouts", "build", ".gradle", ".kotlin"}

def sin_ruido(txt):
    txt = re.sub(r"//[^\n]*", "", txt)
    txt = re.sub(r"/\*.*?\*/", "", txt, flags=re.S)
    return re.sub(r"\s+", " ", txt).strip()

def bloque(src, i):
    """El final del bloque que abre la llave en `i`: el índice de la `}` que lo cierra."""
    prof, j = 0, i
    while j < len(src):
        if src[j] == "{": prof += 1
        elif src[j] == "}":
            prof -= 1
            if prof == 0: break
        j += 1
    return j

def cuerpo_de(src, i):
    """(normalizado, nº de líneas) del bloque que abre en `i`, o None si no pasa los suelos."""
    cuerpo = src[i + 1:bloque(src, i)]
    n = cuerpo.count("\n")
    if n < MIN_LINEAS: return None
    norm = sin_ruido(cuerpo)
    if len(norm) < MIN_CARACTERES: return None
    return norm, n

def cuerpos_swift(src):
    """(nombre, huella, línea, nº de líneas, es_actual) por cada func/var con cuerpo."""
    for m in re.finditer(r"\b(?:func|var)\s+(\w+)[^\n{]*\{", src):
        i = src.index("{", m.end() - 1)
        c = cuerpo_de(src, i)
        if not c: continue
        norm, n = c
        yield m.group(1), hashlib.sha1(norm.encode()).hexdigest()[:10], src[:m.start()].count("\n") + 1, n, False

def receptor_y_nombre(cabeza):
    """De `Tipo<T>.nombre` o `nombre`: (tipo base del receptor o None, nombre). Un `.` dentro de
    `<…>` o entre comillas invertidas no separa."""
    prof, corte, bt = 0, -1, False
    for k, ch in enumerate(cabeza):
        if ch == "`": bt = not bt
        elif bt: continue
        elif ch == "<": prof += 1
        elif ch == ">": prof -= 1
        elif ch == "." and prof == 0: corte = k
    nombre = cabeza[corte + 1:].strip()
    if corte < 0: return None, nombre
    base = re.match(r"\s*(\w+)", cabeza[:corte])
    return (base.group(1) if base else None), nombre

def abre_parentesis(src, j):
    """El `(` de la firma que empieza en `j`, sin contar lo que vaya entre comillas invertidas —un
    nombre de test lleva espacios, comas y paréntesis—; -1 si antes aparece algo que no es de una
    firma: `{`, `}`, `=`, `;` o un salto de línea."""
    bt = False
    for k in range(j, len(src)):
        ch = src[k]
        if ch == "\n": return -1
        if ch == "`": bt = not bt
        elif bt: continue
        elif ch == "(": return k
        elif ch in "{}=;": return -1
    return -1

def funciones_kotlin(src):
    """(nombre, receptor, inicio, llave del cuerpo o -1, es_actual, su `(`) por cada `fun` con firma."""
    for m in re.finditer(r"\bfun\s+", src):
        j = m.end()
        # `fun interface Foo { … }` no es una función: su `(` sería el del método de dentro.
        if re.match(r"interface\b", src[j:]): continue
        if j < len(src) and src[j] == "<":           # genéricos: `fun <T> …`
            prof = 0
            while j < len(src):
                if src[j] == "<": prof += 1
                elif src[j] == ">":
                    prof -= 1
                    if prof == 0: j += 1; break
                j += 1
        p = abre_parentesis(src, j)
        if p < 0: continue                             # el `(` no es de esta firma
        tipo, nombre = receptor_y_nombre(src[j:p])
        if not re.fullmatch(r"\w+|`[^`\n]+`", nombre): continue
        prof, k = 0, p                                  # la firma puede ocupar varias líneas
        while k < len(src):
            if src[k] == "(": prof += 1
            elif src[k] == ")":
                prof -= 1
                if prof == 0: break
            k += 1
        if k >= len(src): continue
        fin_linea = src.find("\n", k)
        resto = src[k + 1:fin_linea if fin_linea >= 0 else len(src)]
        llave = resto.find("{")
        inicio_linea = src.rfind("\n", 0, m.start()) + 1
        es_actual = bool(re.search(r"\bactual\b", src[inicio_linea:m.start()]))
        yield nombre.strip("`"), tipo, m.start(), (k + 1 + llave) if llave >= 0 else -1, es_actual, p

def cuerpos_kotlin(src):
    firmas = set()                                      # el `(` de cada `fun` ya leída
    for nombre, _, inicio, llave, es_actual, p in funciones_kotlin(src):
        firmas.add(p)
        if llave < 0: continue
        c = cuerpo_de(src, llave)
        if not c: continue
        norm, n = c
        yield nombre, hashlib.sha1(("kt:" + norm).encode()).hexdigest()[:10], src[:inicio].count("\n") + 1, n, es_actual
    for m in re.finditer(r"\bget\(\)\s*\{", src):
        # Un `get()` cuyo `(` es el de una `fun` ya leída es esa función, no un getter: se mira la
        # posición, no el texto de alrededor, que puede ser un comentario.
        if m.start() + 3 in firmas: continue
        c = cuerpo_de(src, m.end() - 1)
        if not c: continue
        norm, n = c
        yield "get", hashlib.sha1(("kt:" + norm).encode()).hexdigest()[:10], src[:m.start()].count("\n") + 1, n, False

def extensiones_swift(src):
    for m in re.finditer(r"^\s*(?:public\s+|internal\s+)?extension\s+(\w+)", src, re.M):
        yield m.group(1)

# Un fichero real se cuenta UNA vez, aunque se llegue a él por dos rutas: un symlink no es
# una copia deliberada. Enlazar fuentes es el apaño estándar cuando un build tool plugin de
# SwiftPM no puede depender de un target de librería. Se deduplica por identidad del fichero
# —`resolve()`— y no por una lista de directorios a ignorar, que habría que mantener.
_vistos = {}
for _r in RAICES:
    _en_raiz = []
    for _dir, _subdirs, _nombres in os.walk(_r):
        _subdirs[:] = [d for d in _subdirs if d not in GENERADOS]
        _en_raiz += [Path(_dir) / n for n in _nombres if Path(n).suffix in LENGUAJES]
    for _f in sorted(_en_raiz):
        _real = _f.resolve()
        if _real in _vistos:
            continue
        _vistos[_real] = _f
ficheros = sorted(_vistos.values())
por_lenguaje = defaultdict(int)
for f in ficheros: por_lenguaje[LENGUAJES[f.suffix]] += 1

if not ficheros:
    print(f"⚠️  no he mirado nada: en {' '.join(PEDIDAS)} no hay ficheros .swift ni .kt.")
    sys.exit(3)

fuentes = {f: f.read_text(errors="replace") for f in ficheros}
# Los tipos que declara el propio proyecto en Kotlin: solo sus extensiones cuentan.
TIPOS_PROPIOS = {m.group(1) for f, src in fuentes.items() if f.suffix == ".kt"
                 for m in re.finditer(r"\b(?:class|interface|object|typealias)\s+(\w+)", src)}

por_huella, por_tipo = defaultdict(list), defaultdict(set)
for f, src in fuentes.items():
    if f.suffix == ".swift":
        for nombre, h, linea, n, act in cuerpos_swift(src):
            por_huella[h].append((f, nombre, linea, n, act))
        for tipo in extensiones_swift(src):
            por_tipo[("Swift", tipo)].add(str(f))
    else:
        for nombre, h, linea, n, act in cuerpos_kotlin(src):
            por_huella[h].append((f, nombre, linea, n, act))
        for _, tipo, _, _, _, _ in funciones_kotlin(src):
            if tipo in TIPOS_PROPIOS:
                por_tipo[("Kotlin", tipo)].add(str(f))

fallos = 0
todos = {h: v for h, v in por_huella.items() if len({x[0] for x in v}) > 1}
dups = {h: v for h, v in todos.items() if tocado(*{x[0] for x in v})}
ocultos = len(todos) - len(dups)
if dups:
    fallos += len(dups)
    print(f"❌ {len(dups)} cuerpo(s) repetido(s) en ficheros distintos:\n")
    for h, apar in sorted(dups.items(), key=lambda kv: -kv[1][0][3]):
        print(f"  huella {h} — {apar[0][3]} líneas, {len(apar)} copias:")
        for f, nombre, linea, _, _ in apar:
            print(f"     {f}:{linea}  {nombre}()")
        if all(x[4] for x in apar):
            print("     todas son `actual`: ¿`commonMain`, o un source set intermedio?")
        print()

esparcidas = {t: fs for t, fs in por_tipo.items() if len(fs) > 2 and tocado(*fs)}
if esparcidas:
    print(f"⚠️  tipos extendidos desde 3+ ficheros (mírales antes de que converjan):\n")
    for (lang, t), fs in sorted(esparcidas.items(), key=lambda kv: -len(kv[1])):
        print(f"  {'extension' if lang == 'Swift' else 'extensiones de'} {t} — {len(fs)} ficheros")
        for f in sorted(fs): print(f"     {f}")
        print()

if not fallos and not esparcidas:
    # El número es lo MIRADO, no lo tocado: pegado a «que toque este cambio» se leía como si
    # el cambio tocara todos esos ficheros.
    desglose = " · ".join(f"{por_lenguaje[l]} {l}" for l in ("Swift", "Kotlin") if por_lenguaje[l])
    if TOCADOS is not None:
        print(f"✅ sin lógica repetida que toque este cambio ({len(ficheros)} ficheros mirados: {desglose}).")
    else:
        print(f"✅ sin lógica repetida en {len(ficheros)} ficheros ({desglose}).")

if ocultos:
    # Ni se ocultan a escondidas ni se repiten enteros: se cuentan, y hay un comando para
    # verlos. Un duplicado preexistente es deuda conocida, no un hallazgo de este cambio.
    print(f"\n({ocultos} grupo(s) repetido(s) preexistente(s), sin relación con este cambio."
          f" Lístalos con /kit-duplicados.)")
sys.exit(1 if fallos else 0)
