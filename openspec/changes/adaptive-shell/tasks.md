# Tasks Checklist: Shell adaptativo multiplataforma (`adaptive-shell`)

**ID del Change**: `adaptive-shell`
**Estado**: Propuesto

## Tareas

- [ ] `1.1` Añadir `window_manager` a `pubspec.yaml` y configurar tamaño mínimo e inicial de ventana en escritorio.
- [ ] `1.2` Crear el shell adaptativo (breakpoint compacto/expandido): en expandido, contenido centrado con ancho máximo; en compacto, layout actual.
- [ ] `1.3` Navegación adaptativa: rail lateral en expandido con los tokens de `app-icons`, navegación actual en compacto.
- [ ] `1.4` Barra de menús nativa en macOS con `PlatformMenuBar` (menús mínimos funcionales).
- [ ] `1.5` Atajos de teclado para navegación y refresco (Cmd/Ctrl según plataforma).
- [ ] `1.6` Scrollbars visibles en escritorio y estados hover en elementos interactivos.
- [ ] `1.7` Verificación de Carlos: redimensionar en macOS sin roturas; UI compacta idéntica en el A54.
