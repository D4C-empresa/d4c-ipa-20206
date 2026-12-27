# Compatibilidad real (sin promesas que no se puedan cumplir)

## Resumen

| Elemento | Valor |
| --- | --- |
| Deployment target (compilación) | **iOS 16.0** |
| Dispositivos | iPhone + iPad (`TARGETED_DEVICE_FAMILY = 1,2`) |
| Swift | 5.0 (modo de lenguaje) |
| UI | WKWebView (WebKit del sistema) |
| Probado en dispositivo | **No** (esta entrega no se ha podido compilar; ver abajo) |
| Probado en simulador | **No** |
| Probado en navegador (solo interfaz) | ✅ Chromium, viewports 320×568, 390×844, 820×1180 |

**No se declara compatibilidad con ninguna versión concreta de iOS** porque aquí no se ha podido
ejecutar en ninguna. Lo único cierto es el mínimo de compilación (16.0) y que la API usada
(`FileManager`, `CryptoKit`, `Security`, `WKWebView`, `UIDocumentPicker`) existe desde iOS 14–16.

## Qué comprueba la app en tiempo de ejecución

### a) Por módulo (`ModuleRegistry`)

| Comprobación | Cómo | Si falla |
| --- | --- | --- |
| Instalado | existe `Documents/Modules/<id>/module.json` | *Módulo no instalado (falta …)* |
| Manifiesto | JSON válido, `schema == 1`, `id` coincide con la carpeta, `name`/`version` no vacíos | *Manifiesto no válido / id no coincide / esquema no soportado* |
| Permisos | `isReadableFile` + `isWritableFile` sobre la carpeta del módulo | *Permisos insuficientes … (lectura/escritura)* |
| Compatibilidad iOS | `minIOS` / `maxIOS` del manifiesto contra `ProcessInfo.operatingSystemVersion` usando `AppVersionComparison` (código de 3106) | *Requiere iOS X o superior* / *Solo declarado hasta iOS X* |
| Arquitectura | `#if arch(arm64e/arm64/x86_64)` del binario contra `architectures` del manifiesto; en simulador no se acepta un módulo que declare arquitecturas | *Arquitectura no coincide* / *Simulador…* |
| Dependencias | cada `dependsOn` debe ser un id autorizado y estar disponible (con detección de ciclos) | *Dependencia no autorizada / no disponible / ciclo* |
| Integridad | SHA-256 de cada archivo declarado en `files` (incluido el paquete) | *Falta el archivo / huella distinta* |
| Paquete | `patchPackage` existe, `.3106` válido, **sin contraseña**, y todos sus destinos son el propio módulo | *Paquete inválido / protegido / apunta a otro destino* |

### b) Por parche (`PatchManagerService.compatibility`)

1. Tiene destinos y cambios.
2. **Todos** los `bundleID` pertenecen al catálogo autorizado (`darkreset.*`).
3. Cada módulo destino está instalado y disponible (con todos sus checks).
4. Ningún otro parche activo escribe ya ese mismo destino (`targetOccupied` del motor).

Errores del motor (`PatchPackageError`, `BackupError`) se traducen a mensajes claros en
`Core/ErrorMessage.swift`.

### c) Firma de la app (Ajustes → Firma, y Diagnóstico)

Se leen los entitlements del propio proceso con `SecTaskCreateFromSelf` /
`SecTaskCopyValueForEntitlement`:

- Sin `application-identifier` → **aviso**: build sin firmar o firma ad-hoc.
- `application-identifier` que no termina en el bundle id → **aviso**: re-firma que no coincide.
- Correcto → "Firma con entitlement válido (TEAMID.bundle.id)".
- `get-task-allow` se muestra como build de desarrollo.

> Esto valida la firma **de la app**, no la de terceros. Los módulos son datos (JSON + paquete
> `.3106` verificado con SHA-256), no código firmado, así que no hay "firma de módulo" que verificar.

## Sobre las versiones que declara 3106

El README de 3106 dice: *iOS 17.0–18.7.1 · 26.0–26.6.1 · 26.7–26.7.2 · 27.0–27.2 · 27.3 beta 1*.
Eso corresponde a **su cadena de exploits de kernel / escapes de sandbox**, no al motor de parches
que se ha reutilizado. Como aquí **no se integra ningún exploit**, esas tablas no aplican y no se
copian. Si en el futuro añades módulos que dependan de esos caminos, tendrás que declararlo tú en
el `minIOS`/`maxIOS` de cada módulo (y entonces sí se mostrará como "declarado por el módulo",
nunca como verificado por DARK RESET).

## Diferencias de arquitectura

- La app se compila para `arm64` (iPhone/iPad reales) y `arm64`/`x86_64` en simulador.
- `arm64e` (A12+) no es el slice por defecto de las apps de terceros; si un módulo declara solo
  `arm64e`, se marcará incompatible en el dispositivo. Declara `arm64` (y opcionalmente `arm64e`).
- En simulador, cualquier módulo que declare `architectures` se rechaza con motivo explícito
  (no se finge compatibilidad).

## Permisos / Info.plist

- `UIFileSharingEnabled` + `LSSupportsOpeningDocumentsInPlace`: para poder copiar carpetas de
  módulos desde la app Archivos a `DARK RESET/Documents/Modules`.
- `NSDocumentsFolderUsageDescription`: texto explicativo.
- No se piden permisos de fotos, contactos, ubicación, red local ni App Groups.
- No hay entitlements especiales; basta la firma normal de desarrollo/distribución.

## Qué falta por verificar (checklist para el Mac)

- [ ] Compila en Xcode 15 con `-sdk iphoneos` (Debug y Release).
- [ ] Arranca en iPhone real con iOS 16/17/18/26/27 (la versión que tengas).
- [ ] La interfaz carga desde el bundle (no hay pantalla en negro).
- [ ] Navegación entre las 5 secciones + Ajustes (engranaje) en iPhone y iPad.
- [ ] Instalar un módulo de prueba y verificar los 7 checks.
- [ ] Aplicar un paquete `.3106`, comprobar copia + SHA-256, restaurar y verificar.
- [ ] Probar un paquete con destino ajeno: debe salir "Destino no autorizado".
- [ ] Probar imports desde Archivos (`.3106`) y con contraseña.
- [ ] Diagnóstico: contenedor escribible, espacio, firma.
