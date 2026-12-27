#!/usr/bin/env python3
"""Comprobación estática best-effort de los archivos Swift del proyecto.

No sustituye a `swift build`/Xcode (no hay compilador de Swift aquí). Verifica:
- delimitadores equilibrados fuera de cadenas y comentarios,
- que no queden marcas TODO/FIXME,
- que no haya caracteres CJK colados en el código,
- que los imports usados existan en el SDK de iOS.

Salida: SWIFT_STATIC_OK o SWIFT_STATIC_FAIL.
"""
import glob
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ALLOWED_IMPORTS = {
    "Foundation", "CryptoKit", "CommonCrypto", "Security", "Darwin", "os",
    "SwiftUI", "UIKit", "WebKit", "UniformTypeIdentifiers", "CoreFoundation",
    "Combine",
}


def strip_swift(text):
    out = []
    i = 0
    n = len(text)
    in_string = False
    in_multiline = False
    in_line_comment = False
    block_depth = 0
    while i < n:
        if in_line_comment:
            if text[i] == "\n":
                in_line_comment = False
                out.append("\n")
            i += 1
            continue
        if block_depth:
            if text.startswith("/*", i):
                block_depth += 1
                i += 2
                continue
            if text.startswith("*/", i):
                block_depth -= 1
                i += 2
                continue
            i += 1
            continue
        if in_multiline:
            if text.startswith('"""', i):
                in_multiline = False
                i += 3
                continue
            i += 1
            continue
        if in_string:
            if text[i] == "\\":
                i += 2
                continue
            if text[i] == '"':
                in_string = False
            i += 1
            continue
        if text.startswith("//", i):
            in_line_comment = True
            i += 2
            continue
        if text.startswith("/*", i):
            block_depth = 1
            i += 2
            continue
        if text.startswith('"""', i):
            in_multiline = True
            i += 3
            continue
        if text[i] == '"':
            in_string = True
            i += 1
            continue
        out.append(text[i])
        i += 1
    return "".join(out)


def main():
    errors = []
    files = sorted(glob.glob(os.path.join(ROOT, "DarkReset3016", "**", "*.swift"), recursive=True))
    if not files:
        print("SWIFT_STATIC_FAIL: no se encontraron archivos Swift")
        return 1

    for path in files:
        name = os.path.relpath(path, ROOT)
        source = open(path, encoding="utf-8").read()
        cleaned = strip_swift(source)

        for opening, closing in (("{", "}"), ("(", ")"), ("[", "]")):
            depth = 0
            for ch in cleaned:
                if ch == opening:
                    depth += 1
                elif ch == closing:
                    depth -= 1
                    if depth < 0:
                        errors.append("%s: cierre %s sin apertura" % (name, closing))
                        break
            if depth != 0:
                errors.append("%s: desbalance %s/%s (%d)" % (name, opening, closing, depth))

        for marker in ("TODO", "FIXME", "XXX"):
            if marker in source:
                errors.append("%s: contiene %s" % (name, marker))

        if re.search(r"[\u4e00-\u9fff]", source):
            errors.append("%s: caracteres CJK en el código" % name)

        for match in re.finditer(r"^\s*import\s+(\w+)", source, flags=re.M):
            module = match.group(1)
            if module not in ALLOWED_IMPORTS:
                errors.append("%s: import no esperado '%s'" % (name, module))

    if errors:
        print("SWIFT_STATIC_FAIL")
        for error in errors:
            print(" -", error)
        return 1
    print("SWIFT_STATIC_OK: %d archivos revisados" % len(files))
    return 0


if __name__ == "__main__":
    sys.exit(main())
