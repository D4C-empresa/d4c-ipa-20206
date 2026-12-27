# Módulos autorizados de DARK RESET

DARK RESET no trae implementaciones de Head / Neck / Balas Mágicas / Drag Neck / Skin Changer /
Hologramas: **ni 3016 (maqueta HTML) ni 3106 las contienen**. Lo que sí trae es el motor real y un
formato de módulo verificado. Esta guía explica cómo añadir uno.

## 1. Estructura

Cada módulo vive en `Documents/Modules/<id>/` (visible desde la app **Archivos** →
*En mi iPhone* → **DARK RESET** → **Modules**):

```
Documents/Modules/darkreset.hologram.1/
├── module.json          manifiesto (obligatorio)
├── patch.3106           paquete de parche (obligatorio)
└── ...                  otros archivos (opcionales, declarados con su SHA-256)
```

Ids permitidos (los huecos de la interfaz):

| Sección | id |
| --- | --- |
| Funciones | `darkreset.function.head` |
| | `darkreset.function.neck` |
| | `darkreset.function.magic` |
| | `darkreset.function.drag` |
| Skin Changer | `darkreset.skin.changer` |
| Hologramas | `darkreset.hologram.1` |
| | `darkreset.hologram.2` |
| | `darkreset.hologram.3` |

## 2. `module.json`

| Campo | Tipo | Obligatorio | Notas |
| --- | --- | --- | --- |
| `schema` | int | sí | Debe ser `1` |
| `id` | string | sí | Debe coincidir con el nombre de la carpeta |
| `name` | string | sí | Texto informativo |
| `version` | string | sí | Texto libre (por ejemplo `1.0.0`) |
| `minIOS` | string | no | Solo si lo has **verificado**: p. ej. `"17.0"` |
| `maxIOS` | string | no | Solo si lo has verificado |
| `architectures` | [string] | no | `["arm64"]`, `["arm64","arm64e"]`… Si se declara, se exige coincidencia |
| `dependsOn` | [string] | no | Otros ids autorizados, deben estar disponibles |
| `files` | {ruta: sha256} | sí | Huellas de todos los archivos del módulo (incluido el paquete) |
| `patchPackage` | string | sí | Nombre del `.3106` que se aplica al activar |

Ejemplo:

```json
{
  "schema": 1,
  "id": "darkreset.hologram.1",
  "name": "Holograma 1",
  "version": "1.0.0",
  "minIOS": "16.0",
  "architectures": ["arm64"],
  "dependsOn": [],
  "files": {
    "patch.3106": "9f2c…(64 hex)…a1"
  },
  "patchPackage": "patch.3106"
}
```

### Calcular las huellas

```bash
shasum -a 256 Documents/Modules/darkreset.hologram.1/patch.3106
```

(en Windows: `certutil -hashfile patch.3106 SHA256`; en Python: `hashlib.sha256(...).hexdigest()`).

## 3. El paquete `.3106`

- Formato del proyecto 3106 (ver `docs/PATCH_GUIDE_3106.md`).
- **Sin contraseña** (los módulos requieren paquete abierto).
- **Solo puede apuntar al propio módulo**:
  - Para `darkreset.hologram.1`, las reglas deben usar `bundleID = "darkreset.hologram.1"`.
  - Si apunta a otro id (o a una app de terceros), el módulo se marca *no disponible* con el motivo.
- Esto es lo que garantiza que los tres hologramas sean independientes: cada paquete solo puede
  escribir dentro de su propia carpeta de módulo.

### Crear el paquete

Con la app **3106** (la del ZIP original): pestaña **Patch** → **+** → *New Patch* → en el espacio
de trabajo crea la carpeta del id (`Application/darkreset.hologram.1/...`) y coloca los archivos
finales en su ruta relativa → *Synchronize Workspace* → exporta/comparte el `.3106`.
Guía de 3106 copiada en `docs/PATCH_GUIDE_3106.md`.

## 4. Empaquetar el módulo (script incluido)

```bash
python3 tools/make_module.py \
  --module darkreset.hologram.1 \
  --name "Holograma 1" \
  --version 1.0.0 \
  --min-ios 16.0 \
  --patch ./mi_parche.3106 \
  --out ./salida \
  --zip
```

Genera:

```
salida/Modules/darkreset.hologram.1/{module.json, patch.3106}
salida/Modules.zip
```

Copia la carpeta `Modules` en `Archivos → En mi iPhone → DARK RESET → Documents`.

> Con iPhone: puedes copiarla desde iCloud Drive/Files, o con el cable desde Finder →
> *Archivos* de la app. En iPad funciona igual desde la app Archivos.

## 5. Qué pasa al activar

1. Se ejecutan los 7 checks (`installed`, `manifest`, `permisos`, `iOS`, `arquitectura`,
   `dependencias`, `integridad`, `paquete`).
2. Si todo pasa, se aplica el paquete con el motor de 3106:
   - copia del archivo original en el journal de la transacción,
   - copia versionada adicional de `BackupCenter`,
   - escritura atómica y verificación SHA-256,
   - si algo falla, **rollback** automático.
3. El estado "Activado" **no es un booleano guardado**: se deriva de que exista una transacción
   aplicada para ese proyecto.
4. Al desactivar se restaura la versión original y se vuelve a verificar.

Si el módulo no está instalado o no pasa un check, la interfaz muestra **No disponible** con el
motivo y el botón queda bloqueado. Nunca se pinta "Activado" sin una transacción real.

## 6. Por qué no hay módulos de serie

Los módulos de juego (Head, Neck, Balas Mágicas, Drag Neck, Skin Changer, Hologramas) **no estaban
en ninguno de los dos proyectos entregados**: el archivo de 3016 es una maqueta HTML y 3106 es un
gestor de contenedores. Añadirlos de cero sería inventar funciones y, además, tocar archivos de
juegos/apps de terceros, justo lo que el requisito 4 prohíbe. Por eso el proyecto entrega el
**motor + formato** y los huecos honestos.
