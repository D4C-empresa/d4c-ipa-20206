# DARK RESET · integración 3016 + 3106

App iOS (iPhone + iPad) con la interfaz **DARK RESET** del proyecto **3016** y el motor real de
parches, copias de seguridad y verificación del proyecto **3106** (`ThreeOneOSSix` 3.2.12).

> **Importante**: la compilación unsigned (sin firma) está configurada para generar un IPA
> funcional que se puede instalar con TrollStore / jailbreak. La compilación con firma de Apple
> requiere un equipo de desarrollo y certificados. Ver la workflow `.github/workflows/build-ios.yml`
> para compilaciones automatizadas sin cuenta de Apple.

---

## Qué hay dentro

```
DARK_RESET_3016_3106/
├── DarkReset3016.xcodeproj/          proyecto Xcode (app iOS 16+, iPhone + iPad)
├── DarkReset3016/
│   ├── App/                          entrada, WKWebView, puente JS ↔ Swift
│   ├── Core/                         módulos, Patch Manager, integridad, diagnóstico
│   ├── Reused3106/                   9 archivos de 3106 SIN modificar (motor real)
│   ├── Web/                          interfaz DARK RESET (HTML/CSS/JS)
│   └── Resources/                    Info.plist + Assets (icono DARK RESET)
├── docs/                             compilación, informe de integración, compatibilidad, módulos
├── tools/                            generador del .pbxproj y empaquetador de módulos
├── tests/                            pruebas de la interfaz + chequeo del proyecto
├── LICENSE · NOTICE.md               GPL-3.0 (obligatorio al reutilizar 3106)
└── README.md
```

## Qué funciona de verdad

| Sección | Estado real |
| --- | --- |
| **Inicio** | Datos reales de la app; navegación a todas las secciones |
| **Funciones** | 4 huecos de módulo (Head, Neck, Balas Mágicas, Drag Neck). Se activan solo si el módulo existe, es compatible y trae un paquete `.3106`. Si no, se muestra **No disponible** con el motivo exacto y el botón queda bloqueado |
| **Skin Changer** | Igual: módulo real, estado derivado de la transacción aplicada |
| **Hologramas** | **3 espacios independientes** (Holograma 1, 2 y 3), cada uno con su botón y su propio paquete; activar uno no cambia los otros |
| **Patch Manager** | Lista de paquetes `.3106`, nombre + versión, estado (Activado / Desactivado / Aplicación interrumpida / Bloqueado / Incompatible), seleccionar, aplicar, restaurar, verificar integridad SHA-256, copia de seguridad previa, mensajes de incompatibilidad, desbloqueo con contraseña, importación desde Archivos |
| **Ajustes** | Idioma (es/en real), sonidos reales, modelo/versión/compilación/arquitectura del dispositivo, estado de firma (entitlements), compatibilidad declarada por cada módulo y diagnóstico real del sandbox |

## Qué NO está implementado (y por qué)

- **Las funciones de juego de 3016 (Head, Neck, Balas Mágicas, Drag Neck, Skin Changer, Hologramas)
  no vienen con código.** El archivo que enviaste de 3016 es una **maqueta HTML estática**: sus
  interruptores solo cambiaban el texto del botón, no había motor, ni persistencia, ni módulos.
  El proyecto 3106 tampoco contiene esos módulos (es un gestor de contenedores: parches propios,
  copias, limpieza, fondos, etc.).
  Por eso **no se ha inventado nada**: los huecos están cableados al motor real y reportan
  *No disponible* hasta que instales un módulo. Formato exacto en [docs/MODULES.md](docs/MODULES.md).
- **No se ha integrado nada de 3106 que toque otras apps o use exploits**: su carpeta `exploit/`,
  sus motores `bad_query` / `worse_query`, `ContainerStore`, `SandboxAccess` y `DevicePatchService`
  quedan fuera (requisito: *no modificar archivos de terceros ni introducir exploits, trampas
  o modificaciones no autorizadas en juegos*). Los parches de DARK RESET solo resuelven destinos
  dentro de `Documents/Modules/<id>` de esta app.

## Compilar y ejecutar (resumen)

### Requisitos: **macOS con Xcode 15 o superior**, iOS 16+ en el dispositivo (o simulador).

#### Compilación sin firma (unsigned IPA para TrollStore / jailbreak):

El proyecto ya está configurado en `project.pbxprof` con `CODE_SIGN_STYLE = Manual`,
`CODE_SIGNING_ALLOWED = NO` y `CODE_SIGNING_REQUIRED = NO`. Para compilar sin firma:

```bash
xcodebuild -project DarkReset3016.xcodeproj -scheme DarkReset3016 \
  -configuration Release -sdk iphoneos \
  CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO CODE_SIGN_IDENTITY="" \
  -derivedDataPath ./build build
```

#### Desde la workflow de GitHub Actions:

La workflow `.github/workflows/build-ios.yml` compila automaticamente un IPA unsigned
y lo sube como artifact. No se necesita cuenta de Apple ni certificados.

#### Compilación con firma de Apple (desarrollo):

```bash
xcodebuild -project DarkReset3016.xcodeproj -scheme DarkReset3016 \
  -configuration Debug -sdk iphoneos \
  -destination 'generic/platform=iOS' \
  DEVELOPMENT_TEAM=TU_TEAM_ID build
```

## Cómo se usa el Patch Manager

1. Consigue un paquete `.3106` (el proyecto 3106 los crea y exporta; formato en
   [docs/PATCH_GUIDE_3106.md](docs/PATCH_GUIDE_3106.md)).
2. En DARK RESET → **Patch Manager** → **Importar .3106**.
3. Selecciona el paquete en la lista: verás versión, estado, destinos y compatibilidad.
4. **Aplicar parche compatible**: antes de escribir nada se copia el original (journal de
   `PatchTransaction` + copia versionada de `BackupCenter`) y después se verifica el SHA-256.
5. **Restaurar versión original**: vuelve al archivo previo. Si los archivos cambiaron desde que
   aplicaste, la app pide confirmación explícita.
6. **Verificar integridad**: compara cada destino con el diario de la transacción (aplicado o
   restaurado) y te dice qué archivo no coincide.

Un paquete solo es compatible si **todos** sus destinos son módulos autorizados de DARK RESET y
esos módulos están instalados y compatibles. Cualquier otro destino (apps de terceros, rutas del
sistema) se rechaza con un mensaje claro.

## Módulos autorizados

Ids válidos (carpeta en `Documents/Modules/<id>/`):

```
darkreset.function.head      darkreset.function.neck
darkreset.function.magic     darkreset.function.drag
darkreset.skin.changer
darkreset.hologram.1         darkreset.hologram.2         darkreset.hologram.3
```

Cada uno necesita `module.json` + un paquete `.3106` que apunte **solo a su propio id**.
`tools/make_module.py` genera la carpeta y las huellas SHA-256. Guía completa:
[docs/MODULES.md](docs/MODULES.md).

## Documentación

- [docs/BUILD.md](docs/BUILD.md) — compilar, firmar, errores típicos
- [docs/INTEGRATION_REPORT.md](docs/INTEGRATION_REPORT.md) — comparación 3016/3106, archivos reutilizados, qué se dejó fuera
- [docs/COMPATIBILITY.md](docs/COMPATIBILITY.md) — versiones de iOS, arquitectura, permisos, dependencias, firmas
- [docs/MODULES.md](docs/MODULES.md) — formato de módulo y de paquete
- [docs/TEST_PLAN.md](docs/TEST_PLAN.md) — qué se probó aquí y qué falta probar en un Mac/dispositivo

## Licencia

El motor reutilizado de **3106** es GPL-3.0 (`LICENSE`), con sus atribuciones en `NOTICE.md`.
Esta integración se distribuye bajo la misma licencia. Si redistribuyes el proyecto, conserva
`LICENSE`, `NOTICE.md` y los avisos de los archivos de `Reused3016/`.