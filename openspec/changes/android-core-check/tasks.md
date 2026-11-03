# Tasks Checklist: Verificación funcional del núcleo en Android (`android-core-check`)

**ID del Change**: `android-core-check`
**Estado**: Propuesto

## Tareas (verificación en el A54; marcar solo lo probado por Carlos)

- [ ] `1.1` Cuentas: crear una nacional y una internacional, editar color e ícono, eliminar una de prueba.
- [ ] `1.2` Login real al portal ETECSA con una cuenta guardada; la sesión queda activa.
- [ ] `1.3` Sesión: temporizador contando, tiempo restante y costo acumulado correctos según la tarifa.
- [ ] `1.4` Desconexión manual funciona y deja la sesión cerrada en el portal.
- [ ] `1.5` Notificación persistente del servicio en primer plano visible, con Desconectar funcional.
- [ ] `1.6` Shortcuts dinámicos por cuenta: se crean y al tocarlos abren la app en la cuenta correcta.
- [ ] `1.7` Red: señal Wi-Fi/celular y prueba de velocidad responden.
- [ ] `1.8` Ajustes: cambio Sistema/Claro/Oscuro y edición de tarifas se aplican y persisten.
- [ ] `1.9` Registrar cada fallo como issue (qué pasó, dónde, cómo reproducirlo). No arreglar en este change.
