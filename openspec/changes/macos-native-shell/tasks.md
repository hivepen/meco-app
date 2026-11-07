# Tasks Checklist: macOS Native Shell (`macos-native-shell`)

**ID del Change**: `macos-native-shell`  
**Estado**: En progreso (Fase 2 completada)

## Tareas de Implementación

- [x] **Fase 1: Modelo de Destinos y Capa Adaptativa Fina**
  - [x] Crear `lib/ui/adaptive/meco_nav_destination.dart` con el enum `NavDestinationId` y la lista `MecoNavDestination.destinations`.
  - [x] Crear `lib/ui/adaptive/meco_dialog.dart` (`showMecoDialog`).
  - [x] Crear `lib/ui/adaptive/meco_button.dart` (`MecoButton`).
  - [x] Crear `lib/ui/adaptive/meco_sheet.dart` (`showMecoSheet`).
  - [x] Refactorizar `lib/main.dart` para consumir `MecoNavDestination.destinations` en el riel lateral, `NavigationBar` y drawer.

- [x] **Fase 2: Registro de Ajustes y Pantalla de Ajustes Responsiva**
  - [x] Implementar `SettingSpec` y refactorizar `SettingsScreen` con `settings_ui` v4 (`SettingsList` en móvil, `SettingsSplitView` en escritorio).

- [ ] **Fase 3: Shell macOS Nativo de Cristal**
  - [ ] Configurar `window_manager` con `titleBarStyle: TitleBarStyle.hidden` y barra lateral en panel de cristal (`BackdropFilter`) con `DragToMoveArea` para arrastre de ventana.

- [ ] **Fase 4: Optimización de Barra de Menús y Atajos de Teclado**
  - [ ] Refactorizar `PlatformMenuBar` y `CallbackShortcuts` para generarse automáticamente desde `MecoNavDestination`.

- [ ] **Fase 5: Verificación de Regresión Multiplataforma**
  - [ ] Verificar builds en macOS y Android (sin alterar el comportamiento en Android/Windows/Linux).
