# Meco — Contexto del proyecto

## Qué es Meco

Cliente de Nauta Hogar (ETECSA) para gestionar sesiones de internet: cuentas
guardadas, conexión/desconexión al portal cautivo de ETECSA, temporizador de
sesión, costo acumulado según tarifa, diagnóstico de red y prueba de velocidad.

Meco nació en Google AI Studio como MVP para Android (era la única plataforma
que ese entorno soportaba) y se migró a Flutter precisamente para ser
multiplataforma. Su competencia directa es NautaPro (más funciones, poca
atención a la estética y la UX): Meco compite por pulido y UX, no por cantidad
de funciones.

## Visión

Herramienta avanzada para Nauta Hogar y WIFI_ETECSA, usable desde cualquier
dispositivo, pensada sobre todo para desarrolladores en escritorio: que avise
si la conexión se cae, mida la velocidad, auto-reconecte y liste los
dispositivos conectados.

## Plataformas objetivo

- Android, iOS, macOS, Windows, Linux.
- Web APARCADA hasta nuevo aviso (decisión 2026-11-03): no tiene sentido
desplegarla en web salvo como PWA offline. El scraping del portal desde el
navegador choca previsiblemente con CORS.

## Stack (cerrado para esta migración; no re-decidir sin el OK de Carlos)

- Flutter con estado `ChangeNotifier` (`NautaViewModel`), sin Riverpod ni
  codegen (la migración se hizo en AI Studio, donde no se podía generar código).
- `http` + `html` para el scraping del portal ETECSA (cookies en memoria,
  manejo manual de redirecciones), `sqflite` para cuentas, `shared_preferences`
  para preferencias, `url_launcher`.
- UI: `MaterialApp` con tema propio (`lib/ui/nauta_theme.dart`, claro/oscuro/
sistema), navegación por estado (enum de pantallas en `lib/main.dart`),
  pantallas en `lib/ui/`: inicio, cuentas, red, ajustes y formulario de cuenta.
- `applicationId` definitivo: `com.hivepen.meco`.
- Sin rastro nativo salvo lo imprescindible: `MainActivity.kt` y
  `ConnectionForegroundService.kt` en Android (MethodChannel
  `com.hivepen.meco/native`, acción de shortcuts `com.hivepen.meco.CONNECT`).

## Fuente de verdad

Ya NO existe una app nativa de referencia: los workspaces de AI Studio
(nautakt/meco) se eliminaron y el código nativo se purgó en la migración. La
referencia es el propio código Flutter más la verificación de Carlos en
dispositivo. No inventar funciones que no existan en el código ni en las
capturas de la app nativa original.

## Toolchain (estado 2026-11-03)

- Local (Mac): wrapper Gradle 9.3.1, AGP 8.11.1, Kotlin 2.2.20,
  compileSdk 36, targetSdk 35, minSdk 26, Java 21 (JBR de Android Studio).
- GitHub (carlosepcc/meco-app): todavía wrapper 8.7, AGP 8.5.2, Kotlin
  2.0.20, compileSdk 35. Pendiente (acción simple, NO un change): subir el
  toolchain local con un push, con la aprobación de Carlos para el commit.
- Avisos pendientes: Flutter pide AGP >= 9.0.1 y KGP >= 2.3.20 (ver change
  `toolchain-agp9`); aviso de NDK (proyecto 27.0.12077973, el plugin `jni`
  pide 28.2.13676358) es solo warning por ahora.

## Reglas de trabajo (heredadas de la migración de Carlito)

- Changes pequeños, uno a la vez, con proposal.md y tasks.md. Nada de
  mega-changes. Un change es un delta de implementación o de spec: las
  acciones operativas (un push, un commit) NO llevan change.
- El reporte del agente NUNCA cierra un change: solo la prueba de Carlos en
  dispositivo real lo cierra.
- No compilar ni previsualizar en AI Studio (su pipeline no soporta Flutter);
  la validación se hace fuera, con el SDK de Flutter.
- No tocar versiones de Gradle/AGP/Kotlin/Flutter/Dart/JDK sin causa y sin
  reportarlo antes. Prohibido el uso rutinario de
  `--android-skip-build-dependency-validation` para ocultar problemas reales.
- Builds de Android lanzados desde el subshell del agente de Android Studio:
  ese entorno inyecta ANDROID_PREFS_ROOT y ANDROID_USER_HOME a la vez y AGP
  9 lo rechaza como fatal (AndroidLocationsException); prefijar con
  `env -u ANDROID_PREFS_ROOT`. Desde la terminal no hace falta: esas
  variables no vienen del shell (verificado en .zshrc/.zprofile/LaunchAgents).
- Commits solo con la aprobación explícita de Carlos.
- Los prompts para el agente son autónomos (sesión en blanco) y dicen fuera
  del bloque si van en el mismo chat o en uno nuevo, y en qué ventana.

## Deuda registrada

- El release firma con la debug keystore (plantilla de AI Studio): Meco
  necesita su keystore propio antes de distribuir (ver `desktop-distribution`).
- Residuo `.env` de 1 byte en la raíz (AI Studio): verificar que sigue vacío
  y eliminarlo (ver `repo-toolchain-sync`).
