# Change Proposal: Pulido por sistema operativo (`os-polish`)

**ID del Change**: `os-polish`
**Fase**: 4 — Pulido por SO
**Estado**: Propuesto
**Depende de**: `adaptive-shell` (el shell ya debe existir).

## 1. Resumen

Con el shell adaptativo hecho, queda el pulido fino donde el Material
canta en cada sistema: tipografía, densidad, controles y diálogos con el
sabor de cada plataforma. Son tres pases independientes y pequeños, uno
por SO, que se pueden hacer y verificar por separado.

## 2. Alcance

- **macOS**: tipografía y espaciados con sabor AppKit, diálogos y menús
  completos, detalles de ventana. Evaluar `macos_ui` solo para piezas
  puntuales donde el Material cante demasiado; no una segunda app.
- **Windows**: densidad y controles con sabor Fluent, atajos con Ctrl,
  detalles de ventana. Evaluar `fluent_ui` solo puntualmente.
- **Linux**: mismo pase genérico (diálogos, densidad, atajos), sin
  depender de un entorno de escritorio concreto.
- En los tres: nada de funciones nuevas, nada de rediseños; solo pulido
  sobre lo que ya existe.

## 3. Fuera de alcance

- Funciones nuevas y cambios de flujo.
- Web (aparcada).
- Reescribir pantallas con otro design system.

## 4. Notas de verificación

Hoy Carlos solo tiene Mac y A54 para verificar. Los pases de Windows y
Linux se pueden escribir, pero su verificación queda pendiente de una
máquina o VM con ese SO; no se dan por cerrados sin esa prueba.
