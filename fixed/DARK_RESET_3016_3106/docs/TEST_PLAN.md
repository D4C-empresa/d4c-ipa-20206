# Pruebas: qué se ejecutó y qué falta

## Entorno de esta entrega

- Sistema: Linux (sin macOS, sin Xcode, sin SDK de iOS, sin dispositivo).
- Sí disponible: Python 3, Node 18+, Playwright + Chromium (para probar solo la interfaz web).

Consecuencia directa: **la app iOS no se ha podido compilar ni ejecutar aquí**. Lo que sí se ha
podido verificar está abajo, con el comando exacto para repetirlo.

## 1. Proyecto Xcode — ejecutado ✅

```bash
python3 tests/check_pbxproj.py
# PBXPROJ_OK: 81 objetos definidos, 25 swift en Sources
```

Comprueba:

- llaves/paréntesis/comillas equilibrados en el `.pbxproj`,
- que todos los ids referenciados existen,
- que cada archivo listado existe en disco,
- que los 25 `.swift` del proyecto están en la fase **Sources** sin duplicados,
- que `INFOPLIST_FILE` apunta al `Info.plist` real.

## 2. Estática de Swift — ejecutado ✅ (limitado)

```bash
python3 tests/check_swift_static.py
# SWIFT_STATIC_OK: 25 archivos revisados
```

Comprueba delimitadores equilibrados (ignorando cadenas y comentarios), ausencia de TODO/FIXME,
ausencia de caracteres CJK sueltos y que los `import` estén en la lista de frameworks del SDK iOS.

**No es un compilador.** No detecta errores de tipos, API mal usada ni firmas de delegado
incorrectas. Eso solo lo dice Xcode.

## 3. Interfaz real en navegador — ejecutado ✅

```bash
NODE_PATH=/usr/lib/node_modules node tests/ui_test.mjs
# UI_TEST_OK (81 comprobaciones)
```

La prueba sirve la carpeta `DarkReset3016/Web`, inyecta el **mismo** script de puente que inyecta
la app (`App/BridgeScript.swift`, extraído del propio Swift) y simula el lado nativo. Es decir:
se prueba la interfaz real + el contrato del puente, no una maqueta aparte.

Cubre:

1. **Navegación**: título, 4 tarjetas de Inicio, 5 pestañas, engranaje → Ajustes, "Listo" vuelve.
2. **Funciones**: 4 filas; módulo activo muestra "Desactivar"; módulo ausente muestra
   "No disponible" + motivo real + botón bloqueado; el error nativo (paquete protegido) llega al toast.
3. **Hologramas**: 3 filas, activar Holograma 1 no cambia Holograma 3 (independencia),
   Holograma 2 bloqueado por no instalado.
4. **Skin Changer**: alta/baja real.
5. **Patch Manager**: 4 tarjetas con chips (Activado / Incompatible / Bloqueado), seleccionar,
   detalle con versión/estado/destinos, aplicar → estado Activado + verificación visible,
   restaurar → pide confirmación por destinos cambiados → estado Desactivado + verificación,
   parche incompatible con aplicar bloqueado y razón visible, desbloqueo con contraseña
   (fallo y acierto), importar `.3106`.
6. **Ajustes**: idioma es→en (título y pestañas traducidos), interruptor de sonido que persiste,
   datos reales de dispositivo, compatibilidad marcada como "No probado en dispositivo",
   diagnóstico con filas reales.
7. **Responsive**: sin scroll horizontal en las 5 secciones a 320×568, 390×844 y 820×1180,
   y barra inferior siempre dentro de pantalla.
8. **Sin errores de JavaScript** en consola.

## 4. Reutilización de 3106 — verificado ✅

```bash
for f in PatchProjectModels PatchPackageCodec PatchProjectLibrary PatchWorkspaceService \
         PatchTransaction PatchKeyStore BackupCenter SQLiteSidecarPolicy AppVersionComparison; do
  cmp work/3106/3106-3106/ThreeOneOSSix/helpers/$f.swift \
      DarkReset3016/Reused3106/$f.swift && echo "IDÉNTICO $f"
done
```

Los 9 archivos del motor son **byte a byte** los de 3106 3.2.12.

## 5. Todo junto

```bash
bash tests/run_all.sh
# PBXPROJ_OK … SWIFT_STATIC_OK … UI_TEST_OK … TODO_OK
```

## 6. Lo que NO se ha probado (pendiente en tu Mac)

| Elemento | Cómo verificarlo |
| --- | --- |
| Compilación Swift real (tipos, APIs, delegados) | `xcodebuild … build` o ⌘B en Xcode |
| Arranque de la app y WKWebView cargando desde el bundle | ⌘R en simulador y en iPhone |
| Zonas seguras / notch / Dynamic Island | abrir en iPhone real, revisar que la cabecera no queda debajo de la isla |
| Diálogos JS (`alert`/`confirm`/`prompt`) dentro de WKWebView | restaurar un parche con destinos cambiados y aceptar el confirm |
| Selector de archivos (`.3106`) | Patch Manager → Importar .3106 |
| Transacciones reales del motor (aplicar/restaurar/verify) | con un módulo instalado y su paquete |
| Firma / entitlements | Ajustes → Firma y → Diagnóstico |
| iPad (Split View, rotación) | ejecutar en iPad, rotar, probar las 5 secciones |

## 7. Prueba manual recomendada (en el Mac, con un módulo de prueba)

1. Compila y ejecuta en el iPhone.
2. Con el iPhone conectado: Finder → dispositivo → Archivos → DARK RESET → copia
   `Modules/darkreset.hologram.1/` (generado con `tools/make_module.py`).
3. Abre DARK RESET → **Hologramas**: el Holograma 1 debe pasar de *No disponible* a *Desactivado ·
   módulo listo* con botón **Activar**.
4. Pulsa **Activar**. Debe aparecer el toast con "copia de seguridad creada y verificación SHA-256
   correcta" y el botón pasar a **Desactivar**.
5. Ve a **Patch Manager**: el paquete del módulo debe aparecer como **Activado**.
6. Pulsa **Verificar integridad**: todos los destinos en verde.
7. Pulsa **Restaurar versión original**: vuelve a **Desactivado** y la verificación muestra
   "versión original".
8. Vuelve a **Hologramas** y comprueba que el botón volvió a **Activar**.
9. Prueba un paquete que apunte a `com.otra.app`: debe quedar **Incompatible** y no dejar aplicar.

## 8. Riesgos conocidos si algo falla al compilar

| Punto | Qué mirar |
| --- | --- |
| `SecTaskCreateFromSelf` en `DeviceInfo.swift` | Debe ser SDK de iOS (Security). Si el SDK lo ocultara, se sustituye por leer `embedded.mobileprovision`. |
| Firmas de `WKUIDelegate` | Son las estándar (`runJavaScriptAlertPanel…`, `…ConfirmPanel…`, `…PromptWithPrompt…`). |
| `PatchPackageError` y claves de localización | 3106 usa `String(localized:)` con claves que esta app no trae; el mensaje cae al texto de la clave, pero la app **no** muestra esos textos: usa `Core/ErrorMessage.swift`. |
| Swift 6 / strict concurrency | El proyecto está en Swift 5.0; si activas Swift 6, `PatchManagerService` y el puente pedirán `@MainActor`/`Sendable`. |
