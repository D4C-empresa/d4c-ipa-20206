# Informe de integración 3016 + 3106

## 1. Inventario de lo recibido

### 3016 — `DARK_RESET_compacto_iPhone_iPad_Hologramas 2.html` (798 113 bytes, 389 líneas)

Es **una maqueta HTML estática**, no un proyecto nativo. Lo que contiene de verdad:

- CSS DARK RESET (tema oscuro, azul neón `#35d7f5`, tarjetas redondeadas, tipografía del sistema)
  con ajustes para iPhone/iPad.
- Secciones: **Inicio**, **Funciones** (Head, Neck, Balas Mágicas, Drag Neck), **Skin**,
  **Hologramas** (Holograma 1/2/3) y **Ajustes** (superpuesto, con botón de engranaje).
- JavaScript mínimo:
  - `toggle(btn)` → solo cambia el texto del botón (`Activar` ↔ `Desactivar`).
  - `toggleHologram(btn)` → **hacía lo contrario de lo que pides**: desactivaba los otros dos
    hologramas (texto visible: *“Solo un holograma puede estar activo a la vez”*).
  - `setLanguage()`, `openSettings()`, `closeSettings()` → solo visual.
  - `runDiagnostic()` → un `alert()` que dice *“Diagnóstico visual completado. Para un diagnóstico
    real se necesita integración nativa de iOS”*.
- Tabla "Versiones verificadas" (iOS 17 / 18 / 26 / 27) escrita a mano, sin comprobación real.
- Dos imágenes base64 (el mismo logo dos veces).

**No hay**: código nativo, módulos, motor de parches, persistencia, comprobaciones de dispositivo,
ni nada que aplique cambios.

### 3106 — `3106-3106.zip` (`ThreeOneOSSix` 3.2.12, build 40, GPL-3.0)

App iOS real (SwiftUI, deployment 16.0, Swift 5.0), con 116 helpers, ~55 vistas, 4 idiomas
y 8 librerías de `exploit/` + `kexploit/`. Entre sus funciones: gestión de paquetes de parche
`.3106`, copias de seguridad con SHA-256, limpieza de caché, navegador de contenedores, migración
de apps, fondos, tema de teclado, diagnóstico de sandbox, etc.

## 2. Comparación

| Aspecto | 3016 (HTML) | 3106 (iOS) | Resultado |
| --- | --- | --- | --- |
| Interfaz | DARK RESET (HTML/CSS) | SwiftUI propia + 4 idiomas | Se conserva **3016** íntegra como capa visual |
| Lógica | Ninguna | Real, nativa | Se integra la de **3106** que se puede reutilizar |
| Parches | No | Sí: `.3106`, transacciones, journal, backups, Keychain | **Reutilizado** y acotado a módulos propios |
| Copias / integridad | No | `BackupCenter` + SHA-256 + `SQLiteSidecarPolicy` | **Reutilizado** |
| Versionado | No | `AppVersionComparison` | **Reutilizado** para compatibilidad de módulos |
| Acceso a otras apps | No | `ContainerStore` / `SandboxAccess` + exploits de kernel | **Descartado** (requisito 4) |
| Compatibilidad real | Tabla fija | `SupportPolicy` de exploits | No se copia su tabla (era de exploits); se miden datos reales |

## 3. Arquitectura de la integración

```
┌────────────────────────────────────────────────────────────────┐
│  Capa de interfaz (3016)                                       │
│  Web/index.html + styles.css + app.js  →  WKWebView            │
│  * No tiene lógica de negocio: solo render + window.__drCall()  │
└───────────────────────────┬────────────────────────────────────┘
                            │ WKScriptMessageHandler "darkreset"
┌───────────────────────────▼────────────────────────────────────┐
│  App/DarkResetBridge.swift (despacho + serialización JSON)      │
│  Core/StateBuilder.swift   (estado completo para la interfaz)   │
├────────────────────────────────────────────────────────────────┤
│  Core/ModuleRegistry.swift    cert. módulos autorizados         │
│  Core/PatchManagerService.swift  lista / compatibilidad /       │
│                                  aplicar / restaurar / importar  │
│  Core/PatchIntegrity.swift       verificación SHA-256 + journal  │
│  Core/DeviceInfo.swift           dispositivo + firma             │
│  Core/DiagnosticsService.swift   diagnóstico real                │
├────────────────────────────────────────────────────────────────┤
│  Reused3106/  (9 archivos de 3106, SIN MODIFICAR, GPL-3.0)       │
│  PatchProjectModels · PatchPackageCodec · PatchTransaction ·     │
│  PatchProjectLibrary · PatchWorkspaceService · PatchKeyStore ·   │
│  BackupCenter · SQLiteSidecarPolicy · AppVersionComparison       │
└────────────────────────────────────────────────────────────────┘
```

La interfaz (web) y la lógica (Swift) están separadas por completo: el JS no conoce el formato del
paquete `.3106` ni el sandbox; solo pide acciones (`state.snapshot`, `module.toggle`, `patch.apply`,
`patch.restore`, `patch.verify`, `patch.import`, `patch.unlock`, `settings.set`, `diag.run`) y
pinta lo que devuelve Swift.

## 4. Archivos reutilizados de 3106 (sin cambios)

Todos están en `DarkReset3016/Reused3106/` y son **byte a byte idénticos** a los de 3106
(verificado con `cmp`). Licencia GPL-3.0 (ver `LICENSE` / `NOTICE.md`).

| Archivo | Líneas | Qué aporta | Uso en DARK RESET |
| --- | ---: | --- | --- |
| `PatchProjectModels.swift` | 345 | `PatchProject`, `PatchRule`, `PatchPackageError`, `PatchPathValidator`, límites | Modelo de parche y validación de rutas/ids |
| `PatchPackageCodec.swift` | 499 | Formato `.3106`: envelope binario, AES-GCM, PBKDF2, comprobación de huellas | Leer/validar/importar paquetes |
| `PatchTransaction.swift` | 1021 | Aplicar/restaurar con diario, copias `.original`, rollback, verificación | Núcleo de aplicar y restaurar |
| `PatchProjectLibrary.swift` | 411 | Biblioteca en Application Support, instalación de importados, espacios | Lista de parches y almacenamiento |
| `PatchWorkspaceService.swift` | 404 | Espacio de trabajo editable en `Documents/Patches` | Materialización de paquetes importados |
| `PatchKeyStore.swift` | 72 | Claves de paquetes con contraseña en el llavero | Desbloquear paquetes protegidos |
| `BackupCenter.swift` | 913 | Copias versionadas, originales, journal, SHA-256, `VerifiedFileWriter` | Copia antes de escribir + verificación |
| `SQLiteSidecarPolicy.swift` | 28 | Neutralizar `-wal`/`-shm` al restaurar SQLite | Dependencia de `BackupCenter` |
| `AppVersionComparison.swift` | 36 | Comparación numérica de versiones | `minIOS` / `maxIOS` de cada módulo |
| **Total** | **3 729** | | |

### Cómo se reutilizan sin tocar 3106

- `PatchTransaction.apply/restore` reciben un `containerResolver: (String) throws -> URL`.
  3106 le pasaba `DevicePatchService` (contenedores de apps ajenas). DARK RESET le pasa
  `ModuleResolver` (nuevo), que **solo** resuelve ids de `ModuleCatalog` a
  `Documents/Modules/<id>` y lanza error para cualquier otro.
- `PatchTransaction` necesitaba 3 símbolos que viven en archivos de 3106 no incluidos
  (`log`, `SandboxAccess.release`, `ContainerStore.grantContainerAccess`). Se cubren en
  `Core/CompatShims.swift`: `log` escribe con `os.Logger`, y las dos funciones de acceso a
  contenedores ajenos **no hacen nada** (devuelven `-1` / no conceden acceso). Así no hace falta
  modificar el archivo original ni se activa el camino de escape de sandbox.
- `BackupCenter` se usa tal cual vía el parámetro `backupCenter: BackupCenter.shared` que ya tenía
  `PatchTransaction.apply`.
- `PatchIntegrity.swift` (nuevo) lee el `journal.plist` con una estructura espejo
  (`PatchJournalSnapshot`, mismos nombres de campo) porque `PatchTransaction.Journal` es privado.
  `PropertyListDecoder` ignora las claves que no se piden, así que no hay que tocar el motor.

## 5. Módulos de 3106 que NO se reutilizan (y por qué)

| Módulo / archivos de 3106 | Motivo |
| --- | --- |
| `exploit/`, `kexploit/`, `SupportPolicy.swift` (cadena de kernel y políticas de exploit) | Requisito 4: **no introducir exploits**. Además son específicos de versiones y de dispositivo. |
| `ContainerStore.swift`, `SandboxAccess.swift`, `DevicePatchService.swift` | Sirven para abrir contenedores de **otras apps** vía escape de sandbox → requisito 4: no tocar archivos de terceros. Sustituidos por `ModuleResolver` + `PatchManagerService`. |
| `AdLock*`, `Cleaner*`, `Migration*`, `Wallpaper*`, `KeypadTheme*`, `LaunchArtwork*`, `NotificationSound*`, `Gestalt*`, `SystemSettings*`, `StoreIconFallback*`, `WiFiShare*`, `PackageRepository*`, `AppUpdateChecker`, `AppSaveBackupService`, `FullBackupService` | O escriben fuera del contenedor propio, o son funciones que no pertenecen a DARK RESET (su UI no existe en 3016) y arrastran dependencias de los módulos anteriores. |
| `views/*` (≈55 vistas SwiftUI), `Localization.swift`, `*.lproj` (1579 claves × 4) | La interfaz es la de 3016; traer la de 3106 sería duplicar UI y traducciones que no se usan. |
| `App.swift`, `AppState`, `ScanCoordinator`, `FileManagerService`, `Pasteboard`/`TempSpace`, etc. | Dependen de la app completa de 3106 y no son necesarios para parches/módulos. |

Ninguna función anunciada en DARK RESET depende de los módulos descartados.

## 6. Archivos nuevos

| Archivo | Líneas | Rol |
| --- | ---: | --- |
| `App/DarkResetApp.swift` | 15 | `@main`, crea carpetas de trabajo |
| `App/ContentView.swift` | 15 | Contenedor a pantalla completa |
| `App/WebView.swift` | 164 | `WKWebView`, puente, diálogos JS (alert/confirm/prompt), bloqueo de navegación externa |
| `App/BridgeScript.swift` | 43 | JS inyectado: `window.__drCall` / `window.__drResolve` |
| `Core/CompatShims.swift` | 28 | `log` + `SandboxAccess`/`ContainerStore` neutralizados |
| `Core/DarkResetPaths.swift` | 40 | Rutas del sandbox (`Documents/Modules`) |
| `Core/DeviceInfo.swift` | 132 | Modelo, iOS, build, arquitectura, simulación, firma (entitlements) |
| `Core/ModuleRegistry.swift` | 349 | Catálogo de 8 módulos autorizados, manifiesto y 7 comprobaciones |
| `Core/PatchManagerService.swift` | 408 | Sustituye a `DevicePatchService`: lista, compatibilidad, aplicar, restaurar, importar, desbloquear |
| `Core/PatchIntegrity.swift` | 215 | Lectura del diario + verificación SHA-256 por destino |
| `Core/StateBuilder.swift` | 132 | Empaqueta el estado (DTOs Codable) para la interfaz |
| `Core/DarkResetBridge.swift` | 197 | Despacho de métodos JS y respuestas JSON |
| `Core/DocumentPickerService.swift` | 59 | Selector de archivos para `.3106`/`.3105` |
| `Core/DiagnosticsService.swift` | 97 | Diagnóstico real (contenedor, módulos, biblioteca, copias, espacio, firma) |
| `Core/ErrorMessage.swift` | 136 | Mensajes en español de `PatchPackageError`, `BackupError`, etc. |
| `Core/SettingsStore.swift` | 36 | Preferencias persistentes (idioma, sonidos) |
| `Web/index.html` · `styles.css` · `app.js` · `logo.png` | 178 + 226 + 892 | Interfaz DARK RESET ampliada |
| `tests/*`, `tools/*` | — | Pruebas y utilidades |

## 7. Cómo queda cada requisito

| Requisito | Estado |
| --- | --- |
| **1. Interfaz DARK RESET** (tema oscuro + azul neón, compacta, iPhone/iPad, secciones, engranaje, navegación) | ✅ Conservada del HTML de 3016 (mismos colores, radios, tipografía y tarjetas) y adaptada: barra inferior con 5 secciones, sección **Patch Manager**, engranaje visible en todas las secciones, `env(safe-area-inset-*)`, media queries iPhone/iPad |
| **2. Hologramas** (3 espacios, botón propio, independientes, no simular estado) | ✅ Tres módulos distintos (`darkreset.hologram.1/2/3`) con recepción de estado independiente; **cada paquete de módulo solo puede apuntar a su propio id**, así que no pueden interferirse. Si falta el módulo: *“No disponible · Módulo no instalado (…)”,* botón bloqueado |
| **3. Integración de módulos 3106** | ✅ 9 archivos reutilizados sin modificar; sin funciones inventadas; sin duplicar módulos; dependencias resueltas con `CompatShims`; UI/lógica separadas; este informe documenta qué se reutilizó y qué no |
| **4. Patch Manager** | ✅ Lista, nombre + versión, estado, seleccionar, aplicar, restaurar, copia previa, verificación tras aplicar/restaurar, mensajes de incompatibilidad, cambiar entre configuraciones sin perder originales, sin tocar terceros ni usar exploits |
| **5. Compatibilidad** | ✅ Por módulo: `minIOS`/`maxIOS` declarados, arquitectura del dispositivo, permisos de la carpeta, dependencias, integridad SHA-256 y paquete válido. Firma de la app en Ajustes/Diagnóstico. Nada se declara "probado" sin serlo |
| **6. Entrega** | ✅ Proyecto Xcode completo + ZIP + instrucciones. ⚠️ **No compilado** aquí (entorno sin Xcode/macOS): ver `docs/TEST_PLAN.md` |

## 8. Decisiones y desviaciones que conviene saber

- **La barra de estado falsa (“1:37 ☾ / ▰ 86”) se eliminó**: la app muestra la barra real de iOS;
  repetir una hora y batería inventadas era simular datos.
- **Selector de idioma: de 5 opciones a 2 reales** (Español, English). Las otras 3 del HTML no
  hacían nada; ahora solo se ofrecen idiomas implementados. Los mensajes técnicos del motor
  (motivos de incompatibilidad, diagnóstico) están en español en ambos idiomas.
- **Texto “Solo un holograma puede estar activo a la vez” eliminado**: pediste controles
  independientes y el `toggleHologram()` original era mutuamente excluyente.
- **“Versiones verificadas” (iOS 17/18/26/27) del HTML** se sustituyó por la lista real de
  compatibilidad: filas marcadas como **No probado en dispositivo** y lo que declare cada módulo.
- **“Versión” de cada parche**: el formato `.3106` de 3106 no tiene campo de versión
  (`PatchProject` guarda `name`, `author`, `createdAt`, `updatedAt`). Para no inventar un número se
  muestra la fecha de actualización en formato `aaaa.mm.dd` y, si el paquete está bloqueado, el
  esquema. (Se documenta aquí para que no parezca un dato inventado.)
- **Botón “Iconos de respaldo desde la tienda”** (del HTML) se eliminó: no hay tienda ni ese
  servicio en este ámbito.
- **Un parche puede afectar a varios módulos autorizados** a la vez (si todos están instalados y
  disponibles); lo que no puede es salir de `darkreset.*`. Los paquetes que vienen dentro de un
  módulo sí están restringidos a su propio id para garantizar la independencia de los hologramas.

## 9. Limitaciones conocidas

- No se ha podido **compilar ni ejecutar** en iOS desde este entorno (sin Xcode/macOS/dispositivo).
  Las pruebas realizadas están en `docs/TEST_PLAN.md`.
- No se incluye ningún módulo (ni paquete `.3106`) de ejemplo porque ninguno de los dos proyectos
  traía implementaciones de Head/Neck/Balas/Drag/Skin/Hologramas. Se documenta el formato para que
  puedas añadirlos (`docs/MODULES.md`).
- El idioma inglés cubre la interfaz; los textos que genera el motor nativo van en español.
- Los parches privados con contraseña se pueden importar y desbloquear, pero no se ha integrado el
  editor de espacios de trabajo de 3106 (no está en los requisitos).
