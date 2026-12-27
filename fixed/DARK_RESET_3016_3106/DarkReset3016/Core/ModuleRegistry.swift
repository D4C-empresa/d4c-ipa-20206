import CryptoKit
import Foundation

/// Definición de un hueco de módulo de la interfaz DARK RESET.
///
/// Los ids son identificadores tipo bundle (`darkreset.*`) para poder reutilizar
/// sin cambios la validación de destinos del motor de parches de 3106
/// (`PatchPathValidator.canonicalBundleIdentifier`).
struct ModuleDefinition: Codable, Equatable {
    let id: String
    let title: String
    let subtitle: String
    let symbol: String
    let section: String   // "functions" | "skin" | "holograms"
}

enum ModuleCatalog {
    static let all: [ModuleDefinition] = [
        ModuleDefinition(id: "darkreset.function.head", title: "Head", subtitle: "Módulo de función", symbol: "◇", section: "functions"),
        ModuleDefinition(id: "darkreset.function.neck", title: "Neck", subtitle: "Módulo de función", symbol: "◇", section: "functions"),
        ModuleDefinition(id: "darkreset.function.magic", title: "Balas Mágicas", subtitle: "Módulo de función", symbol: "◇", section: "functions"),
        ModuleDefinition(id: "darkreset.function.drag", title: "Drag Neck", subtitle: "Módulo de función", symbol: "◇", section: "functions"),
        ModuleDefinition(id: "darkreset.skin.changer", title: "Skin Changer", subtitle: "Outfits y skins en vivo", symbol: "◈", section: "skin"),
        ModuleDefinition(id: "darkreset.hologram.1", title: "Holograma 1", subtitle: "Estado independiente", symbol: "◇", section: "holograms"),
        ModuleDefinition(id: "darkreset.hologram.2", title: "Holograma 2", subtitle: "Estado independiente", symbol: "✧", section: "holograms"),
        ModuleDefinition(id: "darkreset.hologram.3", title: "Holograma 3", subtitle: "Estado independiente", symbol: "◈", section: "holograms")
    ]

    static func definition(for id: String) -> ModuleDefinition? {
        all.first { $0.id == id }
    }

    static func definitions(in section: String) -> [ModuleDefinition] {
        all.filter { $0.section == section }
    }

    /// Único destino permitido para parches: uno de los módulos del catálogo.
    static func isAuthorized(_ bundleID: String) -> Bool {
        definition(for: bundleID) != nil
    }
}

/// `module.json` que debe acompañar a cada módulo instalado en
/// `Documents/Modules/<id>/`.
struct ModuleManifest: Codable {
    var schema: Int
    var id: String
    var name: String
    var version: String
    var minIOS: String?
    var maxIOS: String?
    var architectures: [String]?
    var dependsOn: [String]?
    /// Huellas SHA-256 (hex) de los archivos del módulo, relativas a su carpeta.
    var files: [String: String]?
    /// Paquete `.3106` incluido en el módulo; se aplica al activarlo.
    var patchPackage: String?
}

struct ModuleCheckDTO: Codable {
    let name: String
    let ok: Bool
    let detail: String
}

struct ModuleStatusDTO: Codable {
    let id: String
    let title: String
    let subtitle: String
    let symbol: String
    let section: String
    let installed: Bool
    let available: Bool
    let enabled: Bool
    let version: String?
    let reason: String?
    let checks: [ModuleCheckDTO]
    let patchID: String?
}

struct ModuleEvaluation {
    let definition: ModuleDefinition
    let installed: Bool
    let available: Bool
    let reason: String?
    let checks: [ModuleCheckDTO]
    let manifest: ModuleManifest?
    let decoded: DecodedPatchPackage?
    let patchData: Data?
    let summary: PatchPackageSummary?
}

enum ModuleRegistry {
    static let manifestFilename = "module.json"

    static func evaluateAll() -> [String: ModuleEvaluation] {
        var result: [String: ModuleEvaluation] = [:]
        for definition in ModuleCatalog.all {
            result[definition.id] = evaluate(id: definition.id)
        }
        return result
    }

    static func evaluate(id: String) -> ModuleEvaluation {
        var visited = Set<String>()
        return evaluate(id: id, visited: &visited)
    }

    private static func evaluate(id: String, visited: inout Set<String>) -> ModuleEvaluation {
        guard let definition = ModuleCatalog.definition(for: id) else {
            let check = ModuleCheckDTO(
                name: "Autorización",
                ok: false,
                detail: "\(id) no es un módulo autorizado de DARK RESET."
            )
            return ModuleEvaluation(
                definition: ModuleDefinition(id: id, title: id, subtitle: "", symbol: "◇", section: ""),
                installed: false,
                available: false,
                reason: check.detail,
                checks: [check],
                manifest: nil,
                decoded: nil,
                patchData: nil,
                summary: nil
            )
        }

        if visited.contains(id) {
            let check = ModuleCheckDTO(name: "Dependencias", ok: false, detail: "Ciclo de dependencias detectado en \(id).")
            return ModuleEvaluation(
                definition: definition,
                installed: false,
                available: false,
                reason: check.detail,
                checks: [check],
                manifest: nil,
                decoded: nil,
                patchData: nil,
                summary: nil
            )
        }
        visited.insert(id)
        defer { visited.remove(id) }

        var checks: [ModuleCheckDTO] = []
        let directory = DarkResetPaths.moduleDirectoryURL(id: id)
        let manifestURL = directory.appendingPathComponent(manifestFilename)
        let fm = FileManager.default

        // 1. Instalado
        guard fm.fileExists(atPath: manifestURL.path) else {
            let detail = "Módulo no instalado (falta Documents/Modules/\(id)/\(manifestFilename))."
            checks.append(ModuleCheckDTO(name: "Instalado", ok: false, detail: detail))
            return ModuleEvaluation(
                definition: definition,
                installed: false,
                available: false,
                reason: detail,
                checks: checks,
                manifest: nil,
                decoded: nil,
                patchData: nil,
                summary: nil
            )
        }
        checks.append(ModuleCheckDTO(name: "Instalado", ok: true, detail: "Carpeta del módulo encontrada."))

        // 2. Manifiesto
        guard let manifestData = try? Data(contentsOf: manifestURL),
              let manifest = try? JSONDecoder().decode(ModuleManifest.self, from: manifestData) else {
            let detail = "El manifiesto module.json no es válido."
            checks.append(ModuleCheckDTO(name: "Manifiesto", ok: false, detail: detail))
            return ModuleEvaluation(
                definition: definition,
                installed: true,
                available: false,
                reason: detail,
                checks: checks,
                manifest: nil,
                decoded: nil,
                patchData: nil,
                summary: nil
            )
        }

        func fail(_ name: String, _ detail: String) -> ModuleEvaluation {
            checks.append(ModuleCheckDTO(name: name, ok: false, detail: detail))
            return ModuleEvaluation(
                definition: definition,
                installed: true,
                available: false,
                reason: detail,
                checks: checks,
                manifest: manifest,
                decoded: nil,
                patchData: nil,
                summary: nil
            )
        }

        guard manifest.schema == 1 else {
            return fail("Manifiesto", "Esquema de módulo no soportado (schema \(manifest.schema)).")
        }
        guard manifest.id == id else {
            return fail("Manifiesto", "El id del manifiesto (\(manifest.id)) no coincide con la carpeta (\(id)).")
        }
        guard !manifest.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              !manifest.version.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return fail("Manifiesto", "El manifiesto debe incluir nombre y versión.")
        }
        checks.append(ModuleCheckDTO(name: "Manifiesto", ok: true, detail: "\(manifest.name) · v\(manifest.version)"))

        // 2.5 Permisos sobre la carpeta del módulo (lectura + escritura para aplicar parches)
        let canRead = fm.isReadableFile(atPath: directory.path)
        let canWrite = fm.isWritableFile(atPath: directory.path)
        guard canRead, canWrite else {
            return fail(
                "Permisos",
                "Permisos insuficientes sobre la carpeta del módulo (lectura: \(canRead ? "sí" : "no"), escritura: \(canWrite ? "sí" : "no"))."
            )
        }
        checks.append(ModuleCheckDTO(name: "Permisos", ok: true, detail: "Carpeta del módulo legible y escribible."))

        // 3. Compatibilidad de iOS declarada por el módulo
        let device = DeviceInfoProvider.current()
        if let minIOS = manifest.minIOS, AppVersionComparison.isNewer(minIOS, than: device.iosVersion) {
            return fail("Compatibilidad iOS", "Requiere iOS \(minIOS) o superior (dispositivo: iOS \(device.iosVersion)).")
        }
        if let maxIOS = manifest.maxIOS, AppVersionComparison.isNewer(device.iosVersion, than: maxIOS) {
            return fail("Compatibilidad iOS", "Solo declarado hasta iOS \(maxIOS) (dispositivo: iOS \(device.iosVersion)).")
        }
        let minText = manifest.minIOS.map { "iOS ≥ \($0)" } ?? "sin mínimo"
        let maxText = manifest.maxIOS.map { "hasta iOS \($0)" } ?? "sin máximo"
        checks.append(ModuleCheckDTO(
            name: "Compatibilidad iOS",
            ok: true,
            detail: "Declarada por el módulo: \(minText) · \(maxText) · dispositivo iOS \(device.iosVersion)"
        ))

        // 4. Arquitectura
        if let architectures = manifest.architectures, !architectures.isEmpty {
            if device.simulator {
                return fail("Arquitectura", "Simulador (\(device.arch)): los módulos solo se aceptan con arquitectura de dispositivo declarada (\(architectures.joined(separator: ", "))).")
            }
            guard architectures.contains(device.arch) else {
                return fail("Arquitectura", "Arquitectura no coincide: módulo \(architectures.joined(separator: ", ")) vs dispositivo \(device.arch).")
            }
            checks.append(ModuleCheckDTO(name: "Arquitectura", ok: true, detail: "Compatible con \(device.arch)."))
        } else {
            checks.append(ModuleCheckDTO(name: "Arquitectura", ok: true, detail: "El módulo no declara restricción de arquitectura (dispositivo: \(device.arch))."))
        }

        // 5. Dependencias
        let dependencies = manifest.dependsOn ?? []
        for dependency in dependencies {
            guard ModuleCatalog.isAuthorized(dependency) else {
                return fail("Dependencias", "Dependencia no autorizada: \(dependency).")
            }
            let dependencyEvaluation = evaluate(id: dependency, visited: &visited)
            if !dependencyEvaluation.available {
                return fail("Dependencias", "Dependencia no disponible: \(dependency) (\(dependencyEvaluation.reason ?? "no disponible")).")
            }
        }
        checks.append(ModuleCheckDTO(
            name: "Dependencias",
            ok: true,
            detail: dependencies.isEmpty ? "Sin dependencias." : "Disponibles: \(dependencies.joined(separator: ", "))."
        ))

        // 6. Integridad de archivos declarados
        let declaredFiles = manifest.files ?? [:]
        if let patchPackage = manifest.patchPackage, declaredFiles[patchPackage] == nil {
            return fail("Integridad", "El paquete \(patchPackage) debe tener su huella SHA-256 en \"files\".")
        }
        for (relative, expected) in declaredFiles.sorted(by: { $0.key < $1.key }) {
            guard !relative.hasPrefix("/"), !relative.contains(".."), !relative.contains("\\") else {
                return fail("Integridad", "Ruta no válida en el manifiesto: \(relative).")
            }
            let url = directory.appendingPathComponent(relative)
            guard let data = try? Data(contentsOf: url) else {
                return fail("Integridad", "Falta el archivo declarado: \(relative).")
            }
            let actual = sha256Hex(data)
            guard actual == expected.lowercased() else {
                return fail("Integridad", "Huella SHA-256 distinta en \(relative).")
            }
        }
        checks.append(ModuleCheckDTO(
            name: "Integridad",
            ok: true,
            detail: declaredFiles.isEmpty ? "El módulo no declara archivos con huella." : "\(declaredFiles.count) archivo(s) verificados por SHA-256."
        ))

        // 7. Paquete de parche ejecutable
        guard let patchPackage = manifest.patchPackage, !patchPackage.isEmpty else {
            return fail("Paquete de parche", "El módulo no define un paquete .3106 aplicable (patchPackage); activarlo no tendría efecto real.")
        }
        let packageURL = directory.appendingPathComponent(patchPackage)
        guard let patchData = try? Data(contentsOf: packageURL) else {
            return fail("Paquete de parche", "No se encuentra el paquete \(patchPackage).")
        }

        let summary: PatchPackageSummary
        do {
            summary = try PatchPackageCodec.inspect(patchData)
        } catch {
            return fail("Paquete de parche", "Paquete .3106 inválido o corrupto.")
        }
        guard !summary.isPasswordProtected else {
            return fail("Paquete de parche", "El paquete del módulo está protegido con contraseña; los módulos requieren paquete abierto.")
        }

        let decoded: DecodedPatchPackage
        do {
            decoded = try PatchPackageCodec.decode(patchData, password: nil)
        } catch {
            return fail("Paquete de parche", "No se pudo abrir el paquete del módulo.")
        }
        let targets = decoded.project.allBundleIdentifiers
        guard !targets.isEmpty, targets.allSatisfy({ $0 == id }) else {
            return fail(
                "Paquete de parche",
                "El paquete del módulo solo puede apuntar a su propio módulo (\(id)). Destinos: \(targets.joined(separator: ", "))."
            )
        }
        checks.append(ModuleCheckDTO(
            name: "Paquete de parche",
            ok: true,
            detail: "Paquete .3106 válido para \(id) (\(decoded.project.rules.count) regla(s))."
        ))

        return ModuleEvaluation(
            definition: definition,
            installed: true,
            available: true,
            reason: nil,
            checks: checks,
            manifest: manifest,
            decoded: decoded,
            patchData: patchData,
            summary: summary
        )
    }

    static func sha256Hex(_ data: Data) -> String {
        SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
    }
}
