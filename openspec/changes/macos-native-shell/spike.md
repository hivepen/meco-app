# Spike Document: macOS Native Shell (`macos-native-shell`)

**ID del Change**: `macos-native-shell`  
**Fase**: Spike de investigación y prototipo  
**Estado**: Prototipado y listo para revisión de Carlos  

---

## 1. Migración a `material_ui` / `cupertino_ui`

### 1.1 Estado del Entorno
- **Flutter SDK**: `3.47.7` (channel stable, revision `abaf9c5237`).
- **Dart SDK**: `3.13.5`.
- **Cumplimiento**: El proyecto cumple con la especificación de Flutter 3.44+.

### 1.2 Ejecución de la Migración
Se ejecutó la regla de migración local sin commit:
```bash
dart fix --apply --code=migrate_design_widgets
```

- **Paquetes agregados a `pubspec.yaml`**:
  - `material_ui: ^1.10.0`
  - `cupertino_ui: ^1.1.6`
- **Archivos actualizados**:
  - `lib/main.dart`
  - `lib/ui/accounts_screen.dart`
  - `lib/ui/add_edit_account_screen.dart`
  - `lib/ui/app_icons.dart`
  - `lib/ui/home_screen.dart`
  - `lib/ui/nauta_theme.dart`
  - `lib/ui/network_screen.dart`
  - `lib/ui/settings_screen.dart`

### 1.3 Deprecaciones y Puentes de Compatibilidad
- `.withOpacity(...)` fue actualizado a `.withValues(alpha: ...)`.
- `DropdownButtonFormField.value` fue actualizado a `initialValue`.
- `Radio` en `SettingsScreen` fue migrado a `RadioGroup<int>` para evitar advertencias de `groupValue` / `onChanged`.
- **Puentes de compatibilidad**: No se requirieron puentes adicionales. `material_ui` y `cupertino_ui` reexportan directamente los tokens y widgets del sistema de diseño de Flutter sin romper firmas ni comportamientos existentes.

### 1.4 Resultado de Verificación de Builds
- **macOS Build (`flutter build macos --debug`)**: **EXITOSO / GREEN** (`✓ Built build/macos/Build/Products/Debug/meco.app`).
- **Android Build (`env -u ANDROID_PREFS_ROOT flutter build apk --debug`)**: **EXITOSO / GREEN** (`✓ Built build/app/outputs/flutter-apk/app-debug.apk`).
- **Análisis Estático (`flutter analyze`)**: **0 ERRORES / 0 WARNINGS**.

---

## 2. Ajustes con `settings_ui` v4

### 2.1 Paquete Evaluado
- `settings_ui`: `v4.0.2`.

### 2.2 Esquema Unificado de Registro de Ajustes (`SettingSpec<T>`)
Para soportar el crecimiento futuro de preferencias sin duplicar código de UI ni de persistencia, se define el siguiente modelo:

```dart
enum SettingTileType {
  switchToggle,
  singleChoice,
  dialogNumeric,
  action,
}

class SettingSpec<T> {
  final String id;
  final String sectionId;
  final String titleKey;
  final String? subtitleKey;
  final SettingTileType tileType;
  final String persistenceKey;
  final T defaultValue;
  final IconData iconToken; // Token de AppIcons
  final List<T>? options; // Para tipos de elección única
  final String Function(T value)? valueFormatter;

  const SettingSpec({
    required this.id,
    required this.sectionId,
    required this.titleKey,
    this.subtitleKey,
    required this.tileType,
    required this.persistenceKey,
    required this.defaultValue,
    required this.iconToken,
    this.options,
    this.valueFormatter,
  });
}
```

### 2.3 Registro de Ajustes Actuales
1. **Tema de la aplicación**:
   - `id`: `'appearance_theme_mode'`
   - `sectionId`: `'appearance'`
   - `tileType`: `SettingTileType.singleChoice`
   - `persistenceKey`: `'theme_mode'`
   - `defaultValue`: `0` (0 = Sistema, 1 = Claro, 2 = Oscuro)
   - `iconToken`: `AppIcons.settings`

2. **Tarifa Internacional**:
   - `id`: `'rates_international'`
   - `sectionId`: `'tariffs'`
   - `tileType`: `SettingTileType.dialogNumeric`
   - `persistenceKey`: `'rate_international'`
   - `defaultValue`: `12.5`
   - `iconToken`: `AppIcons.edit`

3. **Tarifa Nacional**:
   - `id`: `'rates_national'`
   - `sectionId`: `'tariffs'`
   - `tileType`: `SettingTileType.dialogNumeric`
   - `persistenceKey`: `'rate_national'`
   - `defaultValue`: `2.5`
   - `iconToken`: `AppIcons.edit`

4. **Modo Desarrollador**:
   - `id`: `'advanced_dev_mode'`
   - `sectionId`: `'advanced'`
   - `tileType`: `SettingTileType.switchToggle`
   - `persistenceKey`: `'dev_mode'`
   - `defaultValue`: `false`
   - `iconToken`: `AppIcons.info`

### 2.4 Estructura de UI en Escritorio y Móvil
- **Móvil / Pantallas estrechas**: `SettingsList` responsivo con secciones unificadas.
- **Escritorio**: `SettingsSplitView` que divide el panel en dos columnas (Secciones a la izquierda, Configuración detallada a la derecha).

---

## 3. Shell macOS (Prototipo y Comparativa)

### 3.1 Gestión de Ventana y Semáforos
- **`window_manager`**: Configurado con `titleBarStyle: TitleBarStyle.hidden`.
- **Integración de Semáforos**: macOS mantiene los botones nativos de cierre/minimizar/zoom en la esquina superior izquierda sobre el lienzo de la ventana.
- **Header de Sidebar**: El área superior de la barra lateral se protege con un `SizedBox(height: 48.0)` en macOS para evitar solapamientos con los semáforos, y se envuelve en `DragToMoveArea` para permitir arrastrar la ventana desde el encabezado de la barra lateral.

### 3.2 Comparativa de Opciones de Sidebar

| Criterio | Opción A: `macos_ui` (Estilo Clásico HIG) | Opción B: Cristal con `liquid_glass_widgets` (Estilo Moderno) |
| :--- | :--- | :--- |
| **Estética** | Clásica de utilidades de macOS (grises del sistema HIG). | Cristal esmerilado translúcido con desenfoque de fondo y bordes pulidos. |
| **Coherencia con Meco** | Muy estándar, similar a Preferencias del Sistema antiguas. | Alineado con la identidad visual de Meco ("Smart Home minimalista y moderno"). |
| **Componentes de Sistema** | Integra `MacosWindow`, `Sidebar` y `MacosTheme` directamente. | Requiere envoltorio translúcido `BackdropFilter` / `LiquidGlass` sobre la barra de navegación. |
| **Rendimiento GPU** | Ultraligero, sin filtros de composición pesados. | Ligero impacto por `BackdropFilter` (despreciable en GPUs modernas de Mac). |

### 3.3 Decisión Recomendada
**Recomendación: Opción B (Panel de Cristal Moderno)**.  
*Razones*:
1. Meco compite por diseño y experiencia de usuario moderna frente a utilidades tradicionales.
2. El acabado en cristal translúcido en la sidebar complementa la estética moderna de macOS (visionOS / macOS Sonoma / Sequoia).
3. Preserva Material 3 100% intacto en Android, Windows y Linux sin alterar el comportamiento en otras plataformas.

---

## 4. Capa Adaptativa Fina y Modelo de Destinos

### 4.1 Modelo Centralizado de Destinos (`MecoNavDestination`)
Se define UNA lista canónica de destinos para erradicar la duplicación de literales en la barra inferior, el riel lateral, el drawer y la barra de menús de macOS:

```dart
enum NavDestinationId { home, accounts, network, settings }

class MecoNavDestination {
  final NavDestinationId id;
  final String labelKey;
  final IconData iconToken;
  final String macosSfSymbol;
  final int shortcutDigit;

  const MecoNavDestination({
    required this.id,
    required this.labelKey,
    required this.iconToken,
    required this.macosSfSymbol,
    required this.shortcutDigit,
  });

  static const List<MecoNavDestination> destinations = [
    MecoNavDestination(
      id: NavDestinationId.home,
      labelKey: 'Inicio',
      iconToken: AppIcons.home,
      macosSfSymbol: 'house.fill',
      shortcutDigit: 1,
    ),
    MecoNavDestination(
      id: NavDestinationId.accounts,
      labelKey: 'Cuentas',
      iconToken: AppIcons.accounts,
      macosSfSymbol: 'person.2.fill',
      shortcutDigit: 2,
    ),
    MecoNavDestination(
      id: NavDestinationId.network,
      labelKey: 'Red',
      iconToken: AppIcons.network,
      macosSfSymbol: 'wifi',
      shortcutDigit: 3,
    ),
    MecoNavDestination(
      id: NavDestinationId.settings,
      labelKey: 'Ajustes',
      iconToken: AppIcons.settings,
      macosSfSymbol: 'gearshape.fill',
      shortcutDigit: 4,
    ),
  ];
}
```

### 4.2 Punto Único de Llamada para Componentes Adaptativos
- **`MecoDialog`**: `showMecoDialog(context, title, content, actions)` -> Renderiza `MacosAlertDialog` en macOS y `AlertDialog` M3 en Android/Windows/Linux.
- **`MecoButton`**: `MecoButton(onPressed, child, style)` -> Renderiza `PushButton` en macOS y `FilledButton` / `OutlinedButton` en Android/Windows/Linux.
- **`MecoSheet`**: `showMecoSheet(context, builder)` -> Renderiza `MacosSheet` en macOS y `showModalBottomSheet` en Android/Windows/Linux.

---

## 5. Plan Ordenado de Tareas de Implementación (con Go / No-Go)

1. `[GO]` **Fase 1: Modelo de Destinos y Capa Adaptativa Fina**  
   Crear `lib/ui/adaptive/meco_nav_destination.dart`, `meco_dialog.dart`, `meco_button.dart` y `meco_sheet.dart`. Refactorizar `main.dart` para consumir `MecoNavDestination.destinations`.

2. `[GO]` **Fase 2: Registro de Ajustes y Pantalla de Ajustes Responsiva**  
   Implementar `SettingSpec` y refactorizar `SettingsScreen` con `settings_ui` v4 (`SettingsList` en móvil, `SettingsSplitView` en escritorio).

3. `[GO]` **Fase 3: Shell macOS Nativo de Cristal**  
   Configurar `window_manager` con `titleBarStyle: TitleBarStyle.hidden` y barra lateral en panel de cristal (`BackdropFilter`) con `DragToMoveArea` para arrastre de ventana.

4. `[GO]` **Fase 4: Optimización de Barra de Menús y Atajos de Teclado**  
   Refactorizar `PlatformMenuBar` y `CallbackShortcuts` para generarse automáticamente desde `MecoNavDestination`.

5. `[GO]` **Fase 5: Verificación de Regresión Multiplataforma**  
   Verificar builds en macOS y Android (sin alterar el comportamiento en Android/Windows/Linux).

---
*Reporte preparado para revisión y aprobación de Carlos antes de iniciar la implementación.*
