# Change Proposal: Verificación funcional del núcleo en Android (`android-core-check`)

**ID del Change**: `android-core-check`
**Fase**: 0 — Base sólida
**Estado**: Propuesto
**Depende de**: `repo-toolchain-sync` (el build debe ser reproducible).

## 1. Resumen

La migración de Meco a Flutter se hizo sin compilar: el agente reportó
"nada sin portar" sin haber ejecutado jamás el código. La app ya arranca en
el A54 (2026-11-03), pero arrancar no es funcionar. Este change es una
verificación manual del núcleo en Android antes de construir adaptación
multiplataforma encima de lógica sin verificar.

## 2. Alcance (checklist de verificación, no de implementación)

- Crear/editar/eliminar cuentas (nacional e internacional), con color e
  ícono personalizados.
- Login real contra el portal ETECSA y sesión activa: temporizador contando,
  tiempo restante y costo acumulado según tarifa (12.5 CUP/h internacional,
  2.5 CUP/h nacional, editables).
- Desconexión manual y desconexión automática programada (si está configurada).
- Notificación persistente del servicio en primer plano con Desconectar, y
  que el timer/costo sigan correctos tras salir y volver a la app.
- Shortcuts dinámicos por cuenta (crear y usar).
- Pantalla Red: señal Wi-Fi y celular, prueba de velocidad.
- Ajustes: modo oscuro (Sistema/Claro/Oscuro) y edición de tarifas.

## 3. Fuera de alcance

- Corregir lo que falle: cada fallo se registra como issue y su arreglo va
  en su propio change. Este change no escribe código de la app.
- Verificación en otras plataformas (cada plataforma tiene su pase en su
  change).

## 4. Cierre

Lo cierra la prueba de Carlos en el A54 con el checklist marcado, no el
reporte de ningún agente.
