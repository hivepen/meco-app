# Change Proposal: Shell adaptativo multiplataforma (`adaptive-shell`)

**ID del Change**: `adaptive-shell`
**Fase**: 2 — Shell adaptativo
**Estado**: Completado
**Depende de**: `app-icons` (la navegación adaptativa usa sus tokens).

## 1. Resumen

Meco hoy es una UI de teléfono estirada en una ventana: en escritorio el
contenido se desparrama y la navegación de teléfono no aprovecha el ancho.
Este change introduce un shell que se adapta al ancho disponible y al
factor de forma, sobre el `NautaTheme` actual, sin duplicar pantallas: la
misma app, con navegación y layout distintos según el espacio.

## 2. Alcance

- Breakpoints por ancho: compacto (teléfono, layout actual) y expandido
  (escritorio). En expandido, el contenido va en columna centrada con ancho
  máximo (punto de partida: ~720, a afinar en verificación).
- Navegación: en expandido, rail lateral (o sidebar) en vez de la navegación
  inferior; en compacto, la navegación actual sin cambios.
- Ventana de escritorio con `window_manager` (paquete a añadir): tamaño
  mínimo razonable y tamaño inicial de escritorio (puntos de partida:
  mínimo 400x600, inicial 1100x750, a afinar).
- Barra de menús nativa en macOS con `PlatformMenuBar` (sin paquetes).
- Atajos de teclado para navegación y refresco (Cmd en macOS, Ctrl en
  Windows/Linux).
- Scrollbars visibles en escritorio y estados hover donde corresponda.

## 3. Fuera de alcance

- Paquetes con look nativo completo (`macos_ui`, `fluent_ui`): eso es
  pulido por SO (change `os-polish`), no shell.
- Bandeja del sistema / barra de menús persistente (change
  `desktop-tray-notifications`).
- Web (aparcada).
- Rediseño de pantallas: el contenido de cada pantalla no cambia, solo su
  contenedor y su navegación.

## 4. Verificación

Carlos redimensiona la ventana en macOS (angosto -> ancho) y comprueba que
el layout cambia sin romperse; en el A54 la UI compacta queda idéntica a
antes.
