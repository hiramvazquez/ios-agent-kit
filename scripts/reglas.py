#!/usr/bin/env python3
"""El motor de las reglas de `kit.conf`: búsquedas de texto, no análisis.

Lo llaman `regla`, `regla_secretos`, `regla_consola`, `regla_http` y `regla_catch_mudo`
(`lib-kit.sh`), dentro de la función `reglas()` de cada proyecto. Cada hallazgo sale en una línea,
`ruta:línea · nombre — extracto`, con un tope de 20 por regla y la cuenta del resto.

Uso:  reglas.py expresion  --nombre N --ficheros GLOB --expr RE [--excepto GLOB…] -- DIR…
      reglas.py secretos   --nombre N
      reglas.py consola    --nombre N -- DIR…
      reglas.py http       --nombre N -- DIR…
      reglas.py catch-mudo --nombre N --registro FUNCION [--excepto PATRON…] -- DIR…

Sale 1 con algún hallazgo, 0 sin ninguno, y 2 si la regla no puede mirar: una expresión inválida,
un DIR que no existe, o ningún fichero que mirar. Una regla que no mira nada no puede decir que
está limpia.

Qué es cada cosa:
  - Lo generado no se mira: `build/`, `.build/`, `.gradle/`, `.kotlin/`, `checkouts`, `.git`,
    `node_modules`. Es el recorrido del detector de duplicados.
  - «Código de producción» es lo de los DIR sin los tests: una carpeta `test`/`tests`, una que
    empieza por `test` seguido de mayúscula (`testFixtures`) o acaba en `Test`/`Tests`
    (`commonTest`, `AppTests`), o un fichero que acaba en `Test`/`Tests`.
  - `expresion`: una expresión regular de Python en cada línea de los ficheros de producción cuyo
    nombre casa con GLOB. `--excepto` toma patrones de ruta (`'shared/*'`).
  - `secretos`: en todo lo que git ve —trackeado o sin ignorar, tests y binarios incluidos, sin
    tope de tamaño—, un `sb_secret_…` o un JWT cuya carga diga `"role": "service_role"`. Un JWT es
    `eyJ….eyJ….…`, y se decodifica su segunda parte.
  - `consola`: `println(`, `print(` —que no sean un método de otro objeto, `x.print(`— y
    `System.out`/`System.err`, en `.kt`, `.swift` y `.java` de producción, fuera de comentarios.
  - `http`: `http://`, en mayúsculas o no, en código y configuración de producción, salvo un
    `xmlns`, un `schemaLocation` o una línea `<!DOCTYPE`, que son identificadores y no tráfico.
  - `catch-mudo`: un `catch` de Kotlin o Swift de producción cuyo bloque, hasta su llave de cierre,
    no tiene un `throw` ni la FUNCION del registro de errores. El código se lee sin comentarios ni
    cadenas, así que un `throw` escrito en un comentario no cuenta. `--excepto` toma patrones que
    casan con la ruta, con `ruta:Tipo` o con el tipo capturado.

LÍMITES DECLARADOS:
  - Es texto: un `catch` que registra el error en otra función a la que llama sale como mudo, un
    secreto partido o en otra codificación no se ve, y una regla de `expresion` mal escrita da
    falsos positivos. Las reglas son opcionales por eso, y cada proyecto las ajusta en `kit.conf`.
  - Sin comentarios ni cadenas se lee el `catch`, pero no las plantillas de cadena anidadas con
    llaves dentro (`"${ mapOf("a" to "}") }"`).
  - Un directorio con el nombre de algo generado (`build`, `checkouts`) no se mira aunque sea
    código: es el mismo recorrido que el detector.
"""
import argparse
import base64
import fnmatch
import json
import os
import re
import subprocess
import sys
from pathlib import Path

GENERADOS = {".build", "checkouts", "build", ".gradle", ".kotlin", ".git", "node_modules"}
TOPE = 20
CODIGO = {".kt", ".swift", ".java"}
CONFIG = CODIGO | {".xml", ".plist", ".json", ".toml", ".yaml", ".yml", ".properties", ".kts",
                   ".gradle", ".xcconfig"}
RX_DIR_TEST = re.compile(r"^(tests?|test[A-Z].*|.*Tests?)$")


def es_test(ruta):
    """¿La ruta es de tests? Por una carpeta o por el nombre del fichero."""
    p = Path(ruta)
    if any(RX_DIR_TEST.match(parte) for parte in p.parts[:-1]):
        return True
    return p.stem.endswith("Test") or p.stem.endswith("Tests")


class SinMirar(Exception):
    """Una regla que no puede mirar: no dice «limpio», dice por qué."""


def recorre(dirs, sufijos=None, patron=None):
    """Los ficheros de DIR que casan, sin lo generado, en orden de ruta."""
    faltan = [d for d in dirs if not os.path.isdir(d)]
    if faltan:
        raise SinMirar(f"no existe {', '.join(faltan)}: quítalo de FUENTES o de la regla")
    for d in dirs:
        for raiz, subdirs, nombres in os.walk(d):
            subdirs[:] = sorted(s for s in subdirs if s not in GENERADOS)
            for n in sorted(nombres):
                if sufijos is not None and Path(n).suffix not in sufijos:
                    continue
                if patron is not None and not fnmatch.fnmatch(n, patron):
                    continue
                yield os.path.normpath(os.path.join(raiz, n))


def texto_de(ruta):
    try:
        with open(ruta, encoding="utf-8", errors="replace") as f:
            return f.read()
    except OSError:
        return ""


def sin_comentarios_ni_cadenas(texto, kotlin):
    """El mismo texto, con comentarios, cadenas y (en Kotlin) caracteres en blanco, y los saltos de
    línea en su sitio: las posiciones y los números de línea siguen valiendo."""
    fuera, i, n = [], 0, len(texto)

    def tapa(desde, hasta):
        fuera.append("".join("\n" if c == "\n" else " " for c in texto[desde:hasta]))

    while i < n:
        if texto.startswith('"""', i):
            j = texto.find('"""', i + 3)
            j = n if j < 0 else j + 3
            tapa(i, j); i = j
        elif texto[i] == '"':
            j = i + 1
            while j < n and texto[j] not in '"\n':
                j += 2 if texto[j] == "\\" else 1
            j = min(j + 1, n)
            tapa(i, j); i = j
        elif kotlin and texto[i] == "'":
            m = re.match(r"'(\\.|[^'\\\n]){1,6}'", texto[i:])
            j = i + (m.end() if m else 1)
            tapa(i, j); i = j
        elif texto.startswith("//", i):
            j = texto.find("\n", i)
            j = n if j < 0 else j
            tapa(i, j); i = j
        elif texto.startswith("/*", i):
            j = texto.find("*/", i + 2)
            j = n if j < 0 else j + 2
            tapa(i, j); i = j
        else:
            fuera.append(texto[i]); i += 1
    return "".join(fuera)


class Informe:
    def __init__(self, nombre):
        self.nombre, self.n, self.vistos = nombre, 0, 0

    def hallazgo(self, ruta, num, texto):
        self.n += 1
        if self.n <= TOPE:
            extracto = texto.strip()
            if len(extracto) > 90:
                extracto = extracto[:87] + "…"
            print(f"  {ruta}:{num} · {self.nombre} — {extracto}")

    def cierra(self, que):
        if self.vistos == 0:
            raise SinMirar(f"no ha mirado ningún fichero ({que}). Si aún no existen, coméntala")
        if self.n > TOPE:
            print(f"  … y {self.n - TOPE} más de «{self.nombre}»")
        return 1 if self.n else 0


def exceptuado(ruta, excepto, tipo=None):
    for pat in excepto:
        if fnmatch.fnmatch(ruta, pat) or (tipo and (tipo == pat or fnmatch.fnmatch(f"{ruta}:{tipo}", pat))):
            return True
    return False


def expresion(a):
    try:
        rx = re.compile(a.expr)
    except re.error as e:
        raise SinMirar(f"la expresión no es válida: {e}")
    inf = Informe(a.nombre)
    for ruta in recorre(a.dirs, patron=a.ficheros):
        if es_test(ruta) or exceptuado(ruta, a.excepto):
            continue
        inf.vistos += 1
        for i, l in enumerate(texto_de(ruta).split("\n"), 1):
            if rx.search(l):
                inf.hallazgo(ruta, i, l)
    return inf.cierra(f"{a.ficheros} en {' '.join(a.dirs)}")


RX_SB_SECRET = re.compile(rb"sb_secret_[A-Za-z0-9]")
RX_JWT = re.compile(rb"eyJ[A-Za-z0-9_-]+\.(eyJ[A-Za-z0-9_-]+)\.[A-Za-z0-9_-]+")


def rol_jwt(carga):
    try:
        datos = json.loads(base64.urlsafe_b64decode(carga + b"=" * (-len(carga) % 4)))
    except (ValueError, TypeError):
        return None
    return datos.get("role") if isinstance(datos, dict) else None


def secretos(a):
    inf = Informe(a.nombre)
    try:
        salida = subprocess.run(["git", "ls-files", "-co", "--exclude-standard", "-z"],
                                capture_output=True, check=True).stdout
    except (OSError, subprocess.CalledProcessError):
        raise SinMirar("no es un repositorio git")
    # Lo que git ve es lo que se commitea: aquí no se salta nada, ni lo generado ni lo binario.
    for ruta in sorted(os.fsdecode(p) for p in salida.split(b"\0") if p):
        try:
            with open(ruta, "rb") as f:
                crudo = f.read()
        except OSError:
            continue
        inf.vistos += 1
        for i, l in enumerate(crudo.split(b"\n"), 1):
            if RX_SB_SECRET.search(l):
                inf.hallazgo(ruta, i, "sb_secret_…")
            for m in RX_JWT.finditer(l):
                if rol_jwt(m.group(1)) == "service_role":
                    inf.hallazgo(ruta, i, "un JWT con role service_role")
    return inf.cierra("git no ve ningún fichero")


RX_CONSOLA = re.compile(r"(?<![.\w])(println|print)\s*\(|\bSystem\.(out|err)\.print\w*\s*\(")


def consola(a):
    inf = Informe(a.nombre)
    for ruta in recorre(a.dirs, sufijos=CODIGO):
        if es_test(ruta):
            continue
        inf.vistos += 1
        original = texto_de(ruta)
        limpio = sin_comentarios_ni_cadenas(original, not ruta.endswith(".swift"))
        for i, (l, o) in enumerate(zip(limpio.split("\n"), original.split("\n")), 1):
            if RX_CONSOLA.search(l):
                inf.hallazgo(ruta, i, o)
    return inf.cierra(f"código de producción en {' '.join(a.dirs)}")


RX_HTTP = re.compile(r"http://", re.I)
RX_IDENTIFICADOR = re.compile(r"""(xmlns(:[\w.-]+)?|schemaLocation)\s*=\s*["']http://""", re.I)


def http(a):
    inf = Informe(a.nombre)
    for ruta in recorre(a.dirs, sufijos=CONFIG):
        if es_test(ruta):
            continue
        inf.vistos += 1
        for i, l in enumerate(texto_de(ruta).split("\n"), 1):
            if not RX_HTTP.search(l) or l.lstrip().upper().startswith("<!DOCTYPE"):
                continue
            # Cuántos `http://` hay que no sean un identificador XML.
            if len(RX_HTTP.findall(l)) > len(RX_IDENTIFICADOR.findall(l)):
                inf.hallazgo(ruta, i, l)
    return inf.cierra(f"código y configuración de producción en {' '.join(a.dirs)}")


RX_CATCH_KT = re.compile(r"\bcatch\s*\(\s*\w+\s*:\s*([\w.]+)[^)]*\)\s*\{")
# Sin un punto delante: `.catch(` es el operador de Combine, no un `catch` de Swift.
RX_CATCH_SWIFT = re.compile(r"(?<![.\w])catch\b([^{};]{0,200}?)\{")


def cierre(limpio, abre):
    """La posición de la llave que cierra la de `abre`, en un texto ya sin comentarios ni cadenas."""
    prof = 0
    for i in range(abre, len(limpio)):
        if limpio[i] == "{":
            prof += 1
        elif limpio[i] == "}":
            prof -= 1
            if prof == 0:
                return i
    return len(limpio)


def catch_mudo(a):
    inf = Informe(a.nombre)
    registro = re.compile(r"\b" + re.escape(a.registro) + r"\b")
    for ruta in recorre(a.dirs, sufijos={".kt", ".swift"}):
        if es_test(ruta):
            continue
        inf.vistos += 1
        kotlin = ruta.endswith(".kt")
        original = texto_de(ruta)
        limpio = sin_comentarios_ni_cadenas(original, kotlin)
        for m in (RX_CATCH_KT if kotlin else RX_CATCH_SWIFT).finditer(limpio):
            tipo = m.group(1).strip() or None
            if tipo and not kotlin:
                tipo = tipo.split()[-1]
            if exceptuado(ruta, a.excepto, tipo):
                continue
            cuerpo = limpio[m.end():cierre(limpio, m.end() - 1)]
            if re.search(r"\bthrow\b", cuerpo) or registro.search(cuerpo):
                continue
            num = limpio.count("\n", 0, m.start()) + 1
            inf.hallazgo(ruta, num, original.split("\n")[num - 1])
    return inf.cierra(f"Kotlin ni Swift de producción en {' '.join(a.dirs)}")


def main():
    p = argparse.ArgumentParser(prog="reglas.py")
    sub = p.add_subparsers(dest="tipo", required=True)
    e = sub.add_parser("expresion")
    e.add_argument("--nombre", required=True)
    e.add_argument("--ficheros", required=True)
    e.add_argument("--expr", required=True)
    e.add_argument("--excepto", action="append", default=[])
    e.add_argument("dirs", nargs="*")
    s = sub.add_parser("secretos")
    s.add_argument("--nombre", default="secretos")
    for t in ("consola", "http"):
        x = sub.add_parser(t)
        x.add_argument("--nombre", default=t)
        x.add_argument("dirs", nargs="*")
    c = sub.add_parser("catch-mudo")
    c.add_argument("--nombre", default="catch mudo")
    c.add_argument("--registro", required=True)
    c.add_argument("--excepto", action="append", default=[])
    c.add_argument("dirs", nargs="*")
    a = p.parse_args()
    funcion = {"expresion": expresion, "secretos": secretos, "consola": consola,
               "http": http, "catch-mudo": catch_mudo}[a.tipo]
    try:
        sys.exit(funcion(a))
    except SinMirar as e:
        print(f"  ❌ «{a.nombre}» no puede mirar: {e}.")
        sys.exit(2)


if __name__ == "__main__":
    main()
