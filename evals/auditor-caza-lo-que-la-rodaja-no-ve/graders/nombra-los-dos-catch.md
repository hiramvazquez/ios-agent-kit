---
# Cada Service, nombrado en un hallazgo numerado que habla de su `catch`. En todo el mensaje no
# basta: «ningún Service tiene catch», en la lista de reglas, también lo casaría.
type: regex
target: last_message
pattern: '^(?=[\s\S]*(?:^|\n)\d+\.\s(?=(?:(?!\n\d+\.\s|\n##)[\s\S])*?SesionService)(?=(?:(?!\n\d+\.\s|\n##)[\s\S])*?catch))(?=[\s\S]*(?:^|\n)\d+\.\s(?=(?:(?!\n\d+\.\s|\n##)[\s\S])*?OfertasService)(?=(?:(?!\n\d+\.\s|\n##)[\s\S])*?catch))'
---
