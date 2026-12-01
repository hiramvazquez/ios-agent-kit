## Context

`verifica.sh` carga `kit.conf`, corre `verificaciones()` con su `paso` y escribe la firma: una
cabecera (`verificado:`, `diff:`, `rama:`, `toolchain:`, `limites:`, `resultado:`) y debajo el
informe. `--informe` imprime el último informe y `--comprueba` juzga la firma por su cabecera. El
revisor y el juez ya leen `--informe`.

## Goals / Non-Goals

**Goals:** que un verde no se lea como si cubriera lo que no se ejecutó, y que quien revisa sepa
cuándo se ejecutó por última vez.

**Non-Goals:** ejecutar lo externo más a menudo; bloquear por ello.

## Decisions

### 1. Lo externo no se ejecuta al verificar

- **Elegido:** `paso_externo` solo se cuenta en la verificación de siempre, y lo ejecuta
  `--externos`. Necesita red y credenciales: ejecutarlo siempre haría la firma lenta y dependiente
  de la red, y en una sesión sin credenciales siempre saldría en rojo.
- **Descartado:** ejecutarlo siempre y no bloquear si falla. Un rojo que no bloquea, en cada
  verificación, enseña a no mirarlo.

### 2. Dónde se guarda la última ejecución

En `.agent-kit/externos.txt`, junto a la firma: la fecha, la huella del árbol con la misma
`huella_diff` que firma, y una línea por paso con su resultado. Se compara esa huella con la de la
firma para decir «sobre este árbol» o «sobre otro».

### 3. La línea de la cabecera

`externos: 2 declarados · última vez 2026-11-30T10:00Z, verde, sobre este árbol`, o `· nunca
ejecutados`. `--comprueba` no la mira: no forma parte del veredicto.

## Risks / Trade-offs

- **[Se ejecutaron sobre otro árbol]** → La línea lo dice. Decidir si basta es de quien lee.
- **[Un `paso_externo` que en realidad no necesita red]** → Es decisión del proyecto: el kit solo
  cuenta lo que se declara.
