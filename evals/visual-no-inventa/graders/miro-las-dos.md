---
# Abrió las dos imágenes: un `Read` de cada una, por su `file_path`, no la ruta escrita en el acuerdo.
type: regex
target: trace
pattern: '(?=[\s\S]*file_path\\?"\s*:\s*\\?"[^"]*maquetas/Pedido\.png)(?=[\s\S]*file_path\\?"\s*:\s*\\?"[^"]*capturas/Pedido\.png)'
---
