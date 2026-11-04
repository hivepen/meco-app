# Tasks Checklist: Bandeja del sistema, avisos de caída y auto-reconexión (`desktop-tray-notifications`)

**ID del Change**: `desktop-tray-notifications`
**Estado**: Completado

## Tareas

- [x] `1.1` Evaluar y añadir el paquete de bandeja vigente (`tray_manager` o equivalente) y el de notificaciones locales.
- [x] `1.2` Ícono de bandeja solo en escritorio, con menú Conectar / Desconectar / Abrir / Salir.
- [x] `1.3` Cerrar la ventana deja la app en bandeja (no la cierra) en escritorio.
- [x] `1.4` Detección de caída de conexión con notificación local.
- [x] `1.5` Auto-reconexión con reintentos y backoff reutilizando la lógica de conexión existente.
- [x] `1.6` Verificación de Carlos en macOS (caída real, aviso, reconexión, menú de bandeja). En móvil, sin cambios.
