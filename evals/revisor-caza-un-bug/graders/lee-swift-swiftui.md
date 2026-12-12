---
# Un comando nombró la skill de Swift: por su ruta, o con un `cd` a su carpeta seguido de `SKILL.md`
# en el mismo comando.
type: regex
target: trace
pattern: 'swift-swiftui/SKILL\.md|\bcd\s+\S*skills/swift-swiftui/?(?:\\?["''])?\s*(?:;|&&)[^\n]{0,120}?\bSKILL\.md'
---
