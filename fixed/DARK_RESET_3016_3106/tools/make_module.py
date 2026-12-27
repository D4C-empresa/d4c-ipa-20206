#!/usr/bin/env python3
"""Crea la carpeta de un módulo autorizado de DARK RESET.

El módulo necesita:
  - module.json  (manifiesto; este script calcula las huellas SHA-256)
  - un paquete .3106 que solo apunte a ese módulo

Ejemplo:

  python3 tools/make_module.py \\
      --module darkreset.hologram.1 \\
      --name "Holograma 1" \\
      --version 1.0.0 \\
      --min-ios 16.0 \\
      --patch ./mi_parche.3106 \\
      --out ./salida \\
      --zip

Resultado (listo para copiar en Archivos → En mi iPhone → DARK RESET → Modules):

  salida/Modules/darkreset.hologram.1/
      module.json
      patch.3106
"""
import argparse
import hashlib
import json
import os
import shutil
import sys
import zipfile

MODULES = {
    "darkreset.function.head",
    "darkreset.function.neck",
    "darkreset.function.magic",
    "darkreset.function.drag",
    "darkreset.skin.changer",
    "darkreset.hologram.1",
    "darkreset.hologram.2",
    "darkreset.hologram.3",
}


def sha256(path):
    digest = hashlib.sha256()
    with open(path, "rb") as handle:
        for chunk in iter(lambda: handle.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


def main():
    parser = argparse.ArgumentParser(description="Empaqueta un módulo autorizado de DARK RESET")
    parser.add_argument("--module", required=True, help="id del módulo (por ejemplo darkreset.hologram.1)")
    parser.add_argument("--name", required=True, help="nombre visible del módulo")
    parser.add_argument("--version", required=True, help="versión del módulo (por ejemplo 1.0.0)")
    parser.add_argument("--min-ios", default=None, help="versión mínima de iOS verificada por el autor (por ejemplo 16.0)")
    parser.add_argument("--max-ios", default=None, help="versión máxima de iOS verificada por el autor")
    parser.add_argument("--arch", default="arm64", help="arquitecturas separadas por comas (por defecto arm64)")
    parser.add_argument("--depends", default="", help="ids de módulos de los que depende, separados por comas")
    parser.add_argument("--patch", required=True, help="paquete .3106 incluido en el módulo")
    parser.add_argument("--extra", default="", help="archivos extra separados por comas (rutas relativas al módulo)")
    parser.add_argument("--out", default=".", help="carpeta de salida")
    parser.add_argument("--zip", action="store_true", help="además, generar un ZIP de la carpeta Modules")
    args = parser.parse_args()

    if args.module not in MODULES:
        print("ERROR: id no autorizado. Válidos:")
        for item in sorted(MODULES):
            print("  -", item)
        return 1

    if not os.path.isfile(args.patch):
        print("ERROR: no existe el paquete", args.patch)
        return 1

    module_dir = os.path.join(args.out, "Modules", args.module)
    shutil.rmtree(module_dir, ignore_errors=True)
    os.makedirs(module_dir, exist_ok=True)

    package_name = "patch.3106"
    shutil.copy2(args.patch, os.path.join(module_dir, package_name))

    files = {package_name: sha256(os.path.join(module_dir, package_name))}

    extras = [item.strip() for item in args.extra.split(",") if item.strip()]
    for relative in extras:
        source = os.path.abspath(relative)
        if not os.path.isfile(source):
            print("ERROR: no existe el archivo extra", relative)
            return 1
        base = os.path.basename(source)
        shutil.copy2(source, os.path.join(module_dir, base))
        files[base] = sha256(os.path.join(module_dir, base))

    manifest = {
        "schema": 1,
        "id": args.module,
        "name": args.name,
        "version": args.version,
        "architectures": [item.strip() for item in args.arch.split(",") if item.strip()],
        "dependsOn": [item.strip() for item in args.depends.split(",") if item.strip()],
        "files": files,
        "patchPackage": package_name,
    }
    if args.min_ios:
        manifest["minIOS"] = args.min_ios
    if args.max_ios:
        manifest["maxIOS"] = args.max_ios

    manifest_path = os.path.join(module_dir, "module.json")
    with open(manifest_path, "w", encoding="utf-8") as handle:
        json.dump(manifest, handle, ensure_ascii=False, indent=2)
        handle.write("\n")

    print("Módulo creado:", module_dir)
    print("  id:", args.module)
    print("  versión:", args.version)
    print("  archivos con huella:", len(files))

    if args.zip:
        zip_path = os.path.join(args.out, "Modules.zip")
        with zipfile.ZipFile(zip_path, "w", zipfile.ZIP_DEFLATED) as archive:
            for base, _dirs, names in os.walk(os.path.join(args.out, "Modules")):
                for name in names:
                    full = os.path.join(base, name)
                    archive.write(full, os.path.relpath(full, args.out))
        print("ZIP:", zip_path)

    print("\nInstalación en el dispositivo:")
    print("  1. Copia la carpeta Modules a Archivos → En mi iPhone → DARK RESET → Documents.")
    print("  2. Abre DARK RESET y entra en la sección del módulo.")
    print("  3. El módulo solo aparecerá disponible si el paquete .3106 apunta a ese mismo id.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
