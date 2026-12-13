---
description: Dónde está la documentación de los paquetes de los que depende este proyecto, y la de los proyectos cuya arquitectura sigue.
allowed-tools: Bash
---

```bash
bash "${CLAUDE_PLUGIN_ROOT}/scripts/doc-paquetes.sh"
```

Un SPM propio bien documentado es **invisible desde el proyecto que lo consume**. Se declara
por URL, así que sus fuentes acaban en `.build/checkouts/` o en
`DerivedData/…/SourcePackages/checkouts/`: rutas ignoradas por git, que no existen hasta que
alguien compila, y que todo el mundo trata como ruido de build.

El síntoma es fácil de reconocer: el `AGENTS.md` del proyecto remite a «el artículo `Lint` de
`Documentation.docc` de AppFoundation» y esa ruta **no existe** desde la raíz del repo. La
doc está escrita y nadie la lee — no por desobediencia, por geografía.

Esto imprime las rutas resueltas de hoy. **Léelas antes de usar los tipos de un paquete**,
sobre todo antes de escribir una capa nueva: las reglas de arquitectura que hacen fallar el
build (qué puede importar qué, qué no puede cruzar una frontera) están ahí, no en el
proyecto.

No las copies a ningún fichero del repo: cambian al subir la versión del paquete. Vuelve a
preguntar.

**Las referencias salen primero.** Son los proyectos cuya arquitectura sigue este, sean o no
dependencias suyas, y los declara `REFERENCIAS` en `kit.conf`. De cada una da su ruta y lo que trae:
`AGENTS.md`, artículos de DocC, ejemplos y `docs/`. Ábrelas antes de decidir sobre una pieza que ellas
también tienen: la decisión lleva su línea `Contraste:`, con las formas que da la regla `design` de
`openspec/config.yaml`. La que no está en esta máquina lo dice, con su URL si la declara: clonarla es
cosa tuya.

**En un proyecto Gradle sin paquetes Swift, de las dependencias no hay direcciones que dar.** Son
binarios en la caché de Gradle (`~/.gradle`), no fuentes, y no traen `AGENTS.md`. El comando lo
dice y no sugiere nada de SwiftPM. Si una dependencia propia tiene reglas para agentes, cítalas en
el `context` de `openspec/config.yaml`; a `REFERENCIAS` va solo si este proyecto sigue su
arquitectura. Si además tiene paquetes Swift —un `iosApp/` con SwiftPM—, recibe lo mismo que un
proyecto Swift.
