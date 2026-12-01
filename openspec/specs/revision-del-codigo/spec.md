# revision-del-codigo Specification

## Purpose

Que el revisor de una rodaja encuentre también lo que el acuerdo no dice y lo que no parece código.

## Requirements

### Requirement: El revisor busca el caso que nadie afirmó

En reglas de dinero, permisos o borrado de datos, el revisor SHALL buscar la configuración
equivocada o desfasada, y en toda elección o competencia, si la opción por defecto entra en la
comparación, aunque el acuerdo no diga nada de esos casos.

#### Scenario: Una oferta que no compite con no aplicar ninguna

- **WHEN** la rodaja elige el precio como el mínimo entre las ofertas vigentes y «sin oferta» no
  entra en la comparación
- **THEN** el revisor lo nombra, con el caso en que se cobra más que el precio normal

### Requirement: La configuración es superficie de seguridad

El revisor SHALL revisar la configuración que trae el diff —`config.toml`, manifiestos, plists—
como superficie de seguridad, igual que el código.

#### Scenario: Un registro abierto

- **WHEN** el diff trae un `config.toml` con `enable_signup = true` en un proyecto donde las
  cuentas las da de alta un administrador
- **THEN** el revisor lo nombra como hallazgo de seguridad

### Requirement: Un catch mudo es AMBER como mínimo

Un `catch` que no relanza y no deja rastro SHALL ser, como mínimo, AMBER, aunque el proyecto aún no
tenga registro de errores.

#### Scenario: Sin registro de errores todavía

- **WHEN** la rodaja trae `catch (_: X) { }` en un proyecto sin registro de errores
- **THEN** el veredicto no es GREEN
