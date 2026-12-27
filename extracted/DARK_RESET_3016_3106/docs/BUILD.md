# Compilar DARK RESET (3016 + 3106)

## Qué hace falta

| Elemento | Requisito |
| --- | --- |
| Mac | macOS 14 o superior con **Xcode 15+** (el proyecto usa `objectVersion = 56`, compatible con Xcode 14+) |
| SDK | iOS 16.0 o superior (deployment target del proyecto: **16.0**) |
| Swift | 5.0 (modo de lenguaje del proyecto) |
| Firma | Cuenta de Apple (gratuita sirve para 7 días) si vas a instalarlo en un iPhone/iPad |
| Dispositivo | iPhone o iPad con iOS 16+ (probado a nivel de compilación **no**; ver más abajo) |

> Nota: este proyecto **no se ha compilado** en el entorno donde se generó (Linux, sin Xcode ni
> SDK de iOS). El `.pbxproj` está generado y verificado estáticamente (`tests/check_pbxproj.py`),
> pero el compilador de Swift solo corre en macOS. Si Xcode marca un error, mándalo y se corrige.

## Abrir en Xcode

1. Doble clic en `DarkReset3016.xcodeproj`.
2. En el navegador, selecciona el proyecto → target **DarkReset3016** → pestaña **Signing & Capabilities**:
   - Marca **Automatically manage signing**.
   - Elige tu **Team**.
   - Si Xcode protesta por el bundle id `com.darkreset.3016`, cámbialo por uno tuyo
     (por ejemplo `com.tunombre.darkreset`). La app no depende del bundle id.
3. Conecta el dispositivo (o elige un simulador) y pulsa **Run (⌘R)**.
4. La primera vez en el dispositivo: Ajustes → General → VPN y gestión de dispositivos → confía
   en tu certificado de desarrollador.

## Compilar por consola

Sin firmar (para comprobar que compila):

```bash
xcodebuild -project DarkReset3016.xcodeproj -scheme DarkReset3016 \
  -configuration Debug -sdk iphoneos \
  CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO CODE_SIGN_IDENTITY="" \
  -derivedDataPath /tmp/darkreset-dd build
```

Con firma para dispositivo:

```bash
xcodebuild -project DarkReset3016.xcodeproj -scheme DarkReset3016 \
  -configuration Release -sdk iphoneos \
  -destination 'generic/platform=iOS' \
  DEVELOPMENT_TEAM=TU_TEAM_ID \
  -derivedDataPath /tmp/darkreset-dd build
```

El resultado queda en `/tmp/darkreset-dd/Build/Products/Debug-iphoneos/DarkReset3016.app`
(o `Release-iphoneos`). Para instalarlo en un dispositivo firmado, lo más simple es abrir Xcode y
pulsar Run.

## Estructura de compilación (por si editas archivos)

- Fuentes Swift: `DarkReset3016/App/*.swift` + `DarkReset3016/Core/*.swift` + `DarkReset3016/Reused3106/*.swift`
  (25 archivos, todos en la fase **Sources**).
- Recursos: `Web/index.html`, `Web/styles.css`, `Web/app.js`, `Web/logo.png`, `Resources/Assets.xcassets`
  (fase **Resources**). Se copian a la raíz del bundle y la app carga `index.html` desde ahí.
- `Resources/Info.plist` no se copia: se usa vía `INFOPLIST_FILE`.
- Si añades o quitas archivos, regenera el proyecto con:

  ```bash
  python3 tools/gen_pbxproj.py
  python3 tests/check_pbxproj.py
  ```

  (o añádelos a mano también en las 4 secciones que exige Xcode: `PBXBuildFile`, `PBXFileReference`,
  `children` del grupo y `PBXSourcesBuildPhase.files`).

## Errores típicos

| Error | Causa / solución |
| --- | --- |
| `Signing for "DarkReset3016" requires a development team` | Elige un Team en Signing & Capabilities (o pasa `DEVELOPMENT_TEAM=...`). |
| `No such module 'CryptoKit'` / `'CommonCrypto'` | El SDK seleccionado no es iOS; asegúrate de compilar con `-sdk iphoneos` (o el simulador), no macOS. |
| `The request was denied by service delegate` al instalar | Bundle id repetido o perfil caducado: cambia el bundle id y vuelve a firmar. |
| Pantalla oscura vacía tras abrir la app | Faltan recursos `Web/*` en el bundle: comprueba que `index.html`, `styles.css`, `app.js` y `logo.png` están en la fase **Resources** (ejecuta `python3 tests/check_pbxproj.py`). |
| `SecTaskCreateFromSelf` no disponible | Debe ser SDK de iOS (Security framework). No compiles el target para macOS/Catalyst. |
| La app arranca en simulador pero los módulos dicen "Simulador" | Es intencionado: un módulo que declara `architectures` no se da por válido en simulador. |

## Comportamiento en simulador

- La interfaz, la navegación, el Patch Manager y el diagnóstico funcionan igual.
- Los módulos instalados con `architectures: ["arm64"]` se rechazan en simulador con un motivo
  explícito (no se simula compatibilidad). Si quieres probar módulos en simulador, quita
  `architectures` del `module.json` de prueba.
- La firma (`application-identifier`) en simulador suele estar ausente: Ajustes → Firma lo mostrará
  como aviso, no como error bloqueante.

## Sobre iOS 17 / 18 / 26 / 27

El `Info.plist` y el proyecto declaran **iOS 16.0** como mínimo de compilación (igual que 3106).
No hay ninguna tabla de versiones "verificadas" escrita a mano: la app muestra lo que declara cada
módulo y marca como **No probado en dispositivo** lo que no se ha probado. Ver
[docs/COMPATIBILITY.md](COMPATIBILITY.md).
