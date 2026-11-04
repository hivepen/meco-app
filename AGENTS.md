# Directrices del Proyecto (AGENTS.md)

Este repositorio contiene **Meco**, un cliente de Nauta Hogar (ETECSA) migrado íntegramente a **Flutter (Dart)**. Cualquier sesión o agente que opere sobre este repositorio en Google AI Studio debe respetar estrictamente las siguientes restricciones innegociables:

1. **Entorno sin soporte de compilación ni vista previa para Flutter**:
   El pipeline de este entorno (compilación, vista previa y emulador/stream de AI Studio) **NO soporta Flutter** (solo web y Android nativo). Por tanto:
   - **NO** intentes compilar, ejecutar ni previsualizar la aplicación dentro de este entorno (`compile_applet`, `lint_applet`, `gradle`, etc.).
   - **NO** ejecutes tareas de Gradle ni consideres un error que la aplicación no se muestre en el emulador en streaming.
   - La compilación y las pruebas se realizan fuera de este entorno con el SDK de Flutter. Que la vista previa no funcione no es motivo para reintroducir código nativo ni desviarse de la arquitectura Flutter.

2. **Proyecto exclusivamente Flutter**:
   El repositorio debe mantenerse como un proyecto Flutter estándar (`pubspec.yaml`, `lib/`, `android/`) y nada más. No deben crearse proyectos nativos con Jetpack Compose ni carpetas de respaldo en la raíz.

3. **Excepciones permitidas en la capa nativa**:
   - **(a)** La carpeta `android/` correspondiente al runner estándar de Flutter, configurada con el mismo `applicationId` (`com.hivepen.meco`), `namespace` (`com.hivepen.meco`) y nombre de aplicación (`Meco`).
   - **(b)** Un `MethodChannel` puntual (`com.hivepen.meco/native`) únicamente para funciones del sistema operativo Android imposibles en Dart puro sin plugins adicionales pesados (lectura de RSSI Wi-Fi y puerta de enlace DHCP desde `WifiManager`, accesos directos dinámicos del launcher con `ShortcutManagerCompat` y notificación persistente del servicio en primer plano `ConnectionForegroundService`). Toda la lógica de negocio, estado, temporizadores, base de datos y red reside en Dart (`lib/`).

4. **Prohibición de generación de código (`build_runner`)**:
   **NO** utilices paquetes que requieran generación de código (`build_runner`, `freezed`, `json_serializable`, `drift_dev`, etc.), ya que en este entorno no se puede ejecutar el generador y el proyecto quedaría roto. Todos los modelos y capas de persistencia deben implementarse como clases Dart simples con serialización manual.

5. **Sistema de íconos semántico (`AppIcons`)**:
   Cualquier elemento nuevo de cromo de UI o acción genérica de la interfaz debe agregarse y consumirse exclusivamente a través de los tokens de `AppIcons` (`lib/ui/app_icons.dart`). No utilices `Icons.xxx` o `CupertinoIcons.xxx` directamente en los widgets de UI salvo para los íconos de personalización de identidad de cuentas en `nauta_theme.dart`.
