# Change Proposal: Spike — ¿cómo listar los dispositivos conectados al Hogar? (`connected-devices-spike`)

**ID del Change**: `connected-devices-spike`
**Fase**: 3 — Presencia en escritorio
**Estado**: Propuesto (spike, no implementación)
**Depende de**: nada. Puede hacerse en paralelo a otros changes.

## 1. Resumen

"Listar los dispositivos conectados" es parte de la visión de Meco, pero su
viabilidad es desconocida: depende de cómo el router de Nauta Hogar expone
esa información. Este change es solo investigación, para decidir con datos
si hay implementación posible o se aparca.

## 2. Alcance

- Investigar cómo expone el router de Nauta Hogar los dispositivos
  conectados: ¿interfaz web de administración? ¿requiere credenciales de
  admin distintas de la cuenta Nauta? ¿UPnP? ¿otra vía?
- Probar lectura manual (navegador / curl) contra el router del propio
  Carlos, sin escribir código de la app.
- Entregable: `spike.md` en este mismo directorio con hallazgos, vía
  viable o no viable, y qué credenciales/permisos harían falta.

## 3. Fuera de alcance

- Cualquier código de la app. Si el spike sale viable, la implementación
  es un change nuevo con su propio proposal.
- Probar contra routers de terceros o cuentas de otros usuarios.

## 4. Cierre

Lo cierra la revisión del `spike.md` por Carlos y su decisión go / no-go.
Si es no-go, el motivo queda escrito y el tema se aparca sin reabrirse
por olvido.
