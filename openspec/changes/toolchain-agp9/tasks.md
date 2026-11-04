# Tasks Checklist: Subir AGP a 9.0.1 y KGP a 2.3.20 (`toolchain-agp9`)

**ID del Change**: `toolchain-agp9`
**Estado**: Completado

## Tareas

- [x] `1.1` En `android/settings.gradle.kts`: subir `com.android.application` a 9.0.1 y `org.jetbrains.kotlin.android` a 2.3.20.
- [x] `1.2` `flutter run` en Android (A54): build en verde, app arranca.
- [x] `1.3` `flutter run` en macOS: build en verde, app arranca.
- [x] `1.4` Si algo rompe, reportar el error exacto antes de aplicar workarounds; no usar flags de salto de validación.
- [x] `1.5` Con la aprobación de Carlos: commit y push de este bump.
