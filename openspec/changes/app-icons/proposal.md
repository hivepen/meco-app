# Change Proposal: Sistema de íconos semántico (`app-icons`)

**ID del Change**: `app-icons`
**Fase**: 1 — Íconos
**Estado**: Completado
**Depende de**: nada (puede hacerse en paralelo a la Fase 0). **Bloquea a**:
`adaptive-shell` (la navegación adaptativa consume estos tokens).

## 1. Resumen

Hoy cada pantalla usa `Icons.xxx` de Material directamente. Eso impide
adaptar el dibujo de los íconos por plataforma sin cazar usos por todo el
código. Este change introduce una referencia semántica única: los widgets
piden un ícono por lo que significa (`AppIcons.home`), y un mapeo por
plataforma decide cómo se dibuja.

Es el mismo patrón que Carlito ya usa (sistema AppIcon/CarlitoIcons, Fase 19).

## 2. Alcance

- Nuevo archivo `lib/ui/app_icons.dart` con tokens semánticos para la
  navegación (inicio, cuentas, red, ajustes) y las acciones genéricas de UI
  que ya existen (añadir, editar, eliminar, refrescar, buscar, atrás, cerrar,
  desconectar, etc.). Solo los que ya se usan; no un catálogo completo.
- Mapeo por plataforma con `defaultTargetPlatform`: Material por defecto,
  Cupertino (`cupertino_icons`, paquete a añadir) en iOS y macOS, Material
  como fallback en Windows y Linux al inicio (ahí el Material no canta).
- Fallback obligatorio: si una plataforma no tiene mapeo para un token, se
  usa el de Material. Nunca un ícono ausente.
- Migrar los usos actuales de navegación y UI genérica a los tokens.
- Regla en `AGENTS.md`: ningún ícono nuevo de cromo de UI fuera de este
  archivo.

## 3. Fuera de alcance

- Los íconos de personalización de cuentas (globo, estrella, etc.): son
  identidad del usuario y deben ser idénticos en todas las plataformas.
  Quedan fuera del mapeo.
- SF Symbols reales (fuera de alcance: `cupertino_icons` aproxima el estilo
iOS; los símbolos SF nativos requerirían otro mecanismo).
- Cambiar la metáfora por plataforma: casa para Inicio y engranaje para
  Ajustes en todos lados; el mapeo cambia el estilo de dibujo, no el
  significado.

## 4. Verificación

Revisión visual de Carlos en Android (A54) y macOS: navegación y acciones
idénticas en significado, con el dibujo propio de cada plataforma, y ningún
ícono faltante.
