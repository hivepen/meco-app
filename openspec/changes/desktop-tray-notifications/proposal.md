# Change Proposal: Bandeja del sistema, avisos de caída y auto-reconexión (`desktop-tray-notifications`)

**ID del Change**: `desktop-tray-notifications`
**Fase**: 3 — Presencia en escritorio
**Estado**: Completado
**Depende de**: `adaptive-shell` (gestión de ventana).

## 1. Resumen

Esta es la parte de la visión que convierte a Meco en herramienta avanzada
y no en otra pantalla: en escritorio, Meco vive en la bandeja del sistema /
barra de menús, avisa cuando la conexión se cae y reintenta reconectar
sola. En móvil, ese papel lo sigue haciendo el servicio en primer plano
de Android; este change no lo toca.

## 2. Alcance

- Ícono en bandeja del sistema (macOS/Windows/Linux) con menú mínimo:
  Conectar, Desconectar, Abrir ventana, Salir. Paquetes a evaluar/añadir:
  `tray_manager` (o equivalente vigente al implementar).
- Notificación local cuando se detecta la caída de la conexión
  (`flutter_local_notifications` o equivalente vigente).
- Auto-reconexión con reintentos y backoff, reutilizando la lógica de
  conexión existente (`NautaViewModel` / cliente de red). Sin duplicar el
  cliente: el mismo código, otro disparador.
- Todo guardado por plataforma: en móvil este change no cambia nada.

## 3. Fuera de alcance

- Lista de dispositivos conectados (change `connected-devices-spike`).
- Cambios en el servicio en primer plano de Android.
- Intervalos y políticas de reintento definitivos: se proponen valores
  iniciales y se afinan con la prueba de Carlos.

## 4. Verificación

Carlos en macOS: cierra la ventana (la app queda en bandeja), corta la
conexión y comprueba aviso + intento de reconexión; el menú de la bandeja
conecta, desconecta y sale correctamente.
