# Change Proposal: Subir AGP a 9.0.1 y KGP a 2.3.20 (`toolchain-agp9`)

**ID del Change**: `toolchain-agp9`
**Fase**: 0 — Base sólida
**Estado**: Implementado
**Depende de**: que el toolchain local esté subido a GitHub (push pendiente;
es una acción simple, no un change, y no se mezcla con este bump).

## 1. Resumen

Flutter advierte que el soporte para AGP 8.11.1 y Kotlin 2.2.20 se retirará
pronto y pide AGP >= 9.0.1 y KGP >= 2.3.20. Este change hace ese bump y nada
más, antes de que se convierta en un bloqueador.

## 2. Alcance

- `android/settings.gradle.kts`: `com.android.application` 8.11.1 -> 9.0.1,
  `org.jetbrains.kotlin.android` 2.2.20 -> 2.3.20.
- Gradle se queda en 9.3.1 (AGP 9.0.1 lo admite).
- Verificación: `flutter run` en Android y en macOS, ambos en verde, sin
  flags de salto de validación.

## 3. Fuera de alcance

- Cambios de `compileSdk` (36), `targetSdk` (35) y `minSdk` (26).
- Cambios de UI, lógica o dependencias de Dart.
- El aviso de NDK (sigue siendo warning; se trata aparte si se vuelve error).

## 4. Notas

- Si AGP 9.0.1 rompe algo (namespaces, BuildConfig, sintaxis del DSL),
  reportarlo antes de inventar workarounds. No usar
  `--android-skip-build-dependency-validation` como solución.
