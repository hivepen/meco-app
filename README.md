# Meco (Flutter)

Meco es un cliente para el portal cautivo Nauta Hogar / ETECSA implementado en Flutter (Dart).

## Características

- Gestión de múltiples cuentas Nauta (`@nauta.com.cu` y `@nauta.co.cu`) con avatar e ícono personalizables almacenadas en SQLite (`sqflite`).
- Conexión, desconexión y consulta de tiempo restante contra `secure.etecsa.net:8443` con manejo de sesión, cookies en memoria y parseo HTML (`http` + `html`).
- Temporizador en tiempo real, cálculo de costo estimado por tarifa (Internacional / Nacional) y programación de auto-desconexión.
- Diagnóstico de estado de red (Internacional, Nacional, Portal Cautivo, Sin ADSL, Sin Red), intensidad de señal, acceso rápido a la IP del router y test de velocidad.
- Notificación persistente en segundo plano y accesos directos dinámicos en Android.

## Estructura del Proyecto

- `lib/main.dart`: Punto de entrada, tema Material 3, navegación principal, cajón lateral (Drawer) y barra inferior.
- `lib/models/`: Modelos de dominio en Dart puro (`NautaAccount`, `ConnectionStatus`).
- `lib/data/`: Capa de red y persistencia (`NautaClient`, `SessionManager`, `AppDatabase`, `AccountRepository`, `NetworkMonitor`).
- `lib/state/`: Gestión de estado con `ChangeNotifier` (`NautaViewModel`, `UiState`).
- `lib/ui/`: Pantallas equivalentes a la implementación original (`HomeScreen`, `AccountsScreen`, `AddEditAccountScreen`, `NetworkScreen`, `SettingsScreen`, `NautaTheme`).
- `android/`: Runner de Android para Flutter (`com.aistudio.nauta.xwzcox`).

## Compilación (con Flutter SDK)

```bash
flutter pub get
flutter run
```
