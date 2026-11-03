# Change Proposal: Distribución por plataforma (`desktop-distribution`)

**ID del Change**: `desktop-distribution`
**Fase**: 5 — Distribución
**Estado**: Propuesto
**Depende de**: `adaptive-shell` y `desktop-tray-notifications` (la app a
distribuir debe ser la adaptada, no la de teléfono estirada).

## 1. Resumen

Última fase: convertir Meco en instalables por plataforma y resolver la
firma, que hoy es el punto más débil (el release firma con la debug
keystore de la plantilla de AI Studio).

## 2. Alcance

- Instaladores: dmg (macOS), MSIX (Windows), deb/AppImage (Linux).
- Firma: keystore propio de Meco para el release de Android (sustituye la
  debug keystore; NUNCA generar una clave nueva sin guardar la anterior:
  la continuidad de actualización depende de ella, igual que en Carlito),
  y firma/notarización según lo que exija cada plataforma de escritorio.
- Versionado: decidir el bump de versión en ese momento (hoy 1.0.0+1).
- Verificación: instalar cada artefacto en su SO y comprobar que arranca
  y conecta.

## 3. Fuera de alcance

- Publicación en tiendas (Play Store, App Store): fase posterior aparte.
- Web (aparcada) y su eventual PWA offline.
- Canales de distribución (Telegram, etc.): se deciden cuando haya
  artefactos, no en este change.

## 4. Notas

- La guarda de firma de Carlito aplica aquí también: jamás firmar un APK
  de distribución con clave dummy/debug cuando ya existe una clave real en
  juego. El keystore nuevo se respalda en privado antes de usarse.
