# Tasks Checklist: Sistema de íconos semántico (`app-icons`)

**ID del Change**: `app-icons`
**Estado**: Completado

## Tareas

- [x] `1.1` Inventariar los `Icons.xxx` actuales en `lib/main.dart` y `lib/ui/` y separar cromo de UI (navegación + acciones genéricas) de íconos de personalización de cuentas.
- [x] `1.2` Añadir `cupertino_icons` a `pubspec.yaml` (no está entre las dependencias actuales).
- [x] `1.3` Crear `lib/ui/app_icons.dart`: tokens semánticos con switch por `defaultTargetPlatform` (Material por defecto, Cupertino en iOS/macOS) y fallback a Material.
- [x] `1.4` Migrar los usos de navegación y UI genérica a los tokens. No tocar los íconos de cuentas.
- [x] `1.5` Escribir la regla en `AGENTS.md`: cromo de UI nuevo solo vía `AppIcons`.
- [x] `1.6` Verificación visual de Carlos en A54 y macOS.
