import CryptoKit
import Foundation

enum PatchManagerError: Error {
    case itemNotFound
    case locked(String)
    case incompatible(String)
    case notApplied
    case invalid(String)
    case applyFailed(String)
    case restoreFailed(String)
    case verifyFailed(String)
    case importFailed(String)
}

enum ModuleResolverError: Error {
    case unauthorized(String)
    case notInstalled(String)
}

/// Resuelve el "contenedor" de un destino de parche al directorio del módulo
/// propio. Es el equivalente en DARK RESET de `DevicePatchService` (3106),
/// pero limitado a `Documents/Modules/<id>`: nunca resuelve contenedores de
/// otras apps.
enum ModuleResolver {
    static func root(for bundleID: String) throws -> URL {
        guard ModuleCatalog.isAuthorized(bundleID) else {
            throw ModuleResolverError.unauthorized(bundleID)
        }
        let url = DarkResetPaths.moduleDirectoryURL(id: bundleID)
        var isDirectory: ObjCBool = false
        guard FileManager.default.fileExists(atPath: url.path, isDirectory: &isDirectory),
              isDirectory.boolValue else {
            throw ModuleResolverError.notInstalled(bundleID)
        }
        return url
    }
}

struct PatchTargetDTO: Codable {
    let bundleID: String
    let moduleName: String
    let relativePath: String
}

struct PatchItemDTO: Codable {
    let id: String
    let name: String
    let author: String
    let version: String
    let schemaVersion: Int
    let state: String
    let stateLabel: String
    let compatible: Bool
    let incompatibleReason: String?
    let targets: [PatchTargetDTO]
    let updatedAt: String
    let isProtected: Bool
    let isAuthorCopy: Bool
    let backupFiles: Int
    let hasJournal: Bool
    let transactionStatus: String?
    let moduleID: String?
}

struct PatchCompatibility {
    let compatible: Bool
    let reason: String?
}

/// Adaptación de `DevicePatchService` (3106) al ámbito permitido por DARK RESET.
/// El motor real (`PatchTransaction`, `PatchPackageCodec`, `PatchProjectLibrary`,
/// `BackupCenter`) es código de 3106 sin modificar.
final class PatchManagerService {
    static let shared = PatchManagerService()

    private init() {}

    // MARK: - Biblioteca

    /// Registra los paquetes `.3106` incluidos en los módulos instalados para
    /// que aparezcan en PATCH MANAGER (misma biblioteca y mismo estado que usa
    /// el interruptor del módulo).
    func syncModulePatches() {
        let evaluations = ModuleRegistry.evaluateAll()
        let existing = PatchProjectLibrary.load()
        let existingIDs = Set(existing.map(\.id))
        for (_, evaluation) in evaluations {
            guard evaluation.available,
                  let decoded = evaluation.decoded,
                  let summary = evaluation.summary,
                  let data = evaluation.patchData else { continue }
            guard !existingIDs.contains(summary.packageID) else { continue }
            do {
                try PatchProjectLibrary.installImportedPackage(
                    data: data,
                    decoded: decoded,
                    summary: summary,
                    existingURL: nil,
                    origin: nil
                )
            } catch {
                log("patch: no se pudo registrar el paquete del módulo \(evaluation.definition.id): \(ErrorMessage.message(for: error))")
            }
        }
    }

    func items() -> [PatchItemDTO] {
        let library = PatchProjectLibrary.load()
        return library.map { itemDTO(for: $0) }.sorted { lhs, rhs in
            if lhs.state == "applied" && rhs.state != "applied" { return true }
            if rhs.state == "applied" && lhs.state != "applied" { return false }
            return lhs.name.localizedCaseInsensitiveCompare(rhs.name) == .orderedAscending
        }
    }

    func itemDTO(for item: PatchLibraryItem) -> PatchItemDTO {
        let journal = PatchIntegrity.latestJournal(projectID: item.id)
        let activeReceipt: PatchTransactionReceipt?
        if let backupRoot = try? PatchProjectLibrary.backupRootURL() {
            activeReceipt = PatchTransaction.latestReceipt(projectID: item.id, backupRoot: backupRoot)
        } else {
            activeReceipt = nil
        }

        let state: String
        let stateLabel: String
        if item.project == nil {
            state = "locked"
            stateLabel = "Bloqueado (contraseña)"
        } else if activeReceipt == nil {
            state = "inactive"
            stateLabel = "Desactivado"
        } else if journal?.status == "prepared" {
            state = "prepared"
            stateLabel = "Aplicación interrumpida"
        } else {
            state = "applied"
            stateLabel = "Activado"
        }

        let targets: [PatchTargetDTO] = (item.project?.rules ?? []).map { rule in
            PatchTargetDTO(
                bundleID: rule.bundleID,
                moduleName: ModuleCatalog.definition(for: rule.bundleID)?.title ?? rule.bundleID,
                relativePath: rule.relativePath
            )
        }

        let compatibility: PatchCompatibility
        if let project = item.project {
            compatibility = self.compatibility(for: project)
        } else {
            compatibility = PatchCompatibility(compatible: false, reason: "El paquete está bloqueado con contraseña; desbloquéalo para poder analizarlo.")
        }

        let version: String
        if let project = item.project {
            version = Self.versionLabel(for: project.updatedAt)
        } else {
            version = "esquema \(item.summary.schemaVersion)"
        }

        let moduleID = item.project.flatMap { project -> String? in
            let bundles = project.allBundleIdentifiers
            return bundles.count == 1 ? bundles.first : nil
        }

        return PatchItemDTO(
            id: item.id.uuidString,
            name: item.project?.name ?? "Paquete protegido",
            author: item.project?.author ?? "",
            version: version,
            schemaVersion: item.summary.schemaVersion,
            state: state,
            stateLabel: stateLabel,
            compatible: compatibility.compatible,
            incompatibleReason: compatibility.reason,
            targets: targets,
            updatedAt: Self.versionLabel(for: item.project?.updatedAt ?? Date()),
            isProtected: item.summary.isPasswordProtected,
            isAuthorCopy: item.isAuthorCopy,
            backupFiles: journal?.records.filter { $0.originalExisted }.count ?? 0,
            hasJournal: journal != nil,
            transactionStatus: journal?.status,
            moduleID: moduleID
        )
    }

    private static func versionLabel(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone.current
        formatter.dateFormat = "yyyy.MM.dd"
        return formatter.string(from: date)
    }

    // MARK: - Compatibilidad

    func compatibility(for project: PatchProject) -> PatchCompatibility {
        let bundles = project.allBundleIdentifiers
        guard !bundles.isEmpty else {
            return PatchCompatibility(compatible: false, reason: "El parche no declara ningún módulo destino.")
        }
        guard !project.rules.isEmpty || !project.directories.isEmpty else {
            return PatchCompatibility(compatible: false, reason: "El parche no contiene cambios que aplicar.")
        }
        for bundleID in bundles {
            guard ModuleCatalog.isAuthorized(bundleID) else {
                return PatchCompatibility(
                    compatible: false,
                    reason: "Destino no autorizado: \(bundleID). DARK RESET solo aplica parches sobre sus propios módulos (no toca archivos de terceros)."
                )
            }
            let evaluation = ModuleRegistry.evaluate(id: bundleID)
            guard evaluation.available else {
                let title = ModuleCatalog.definition(for: bundleID)?.title ?? bundleID
                return PatchCompatibility(
                    compatible: false,
                    reason: "Módulo \"\(title)\" no disponible: \(evaluation.reason ?? "no instalado")"
                )
            }
        }

        if let backupRoot = try? PatchProjectLibrary.backupRootURL() {
            let occupied = PatchTransaction.appliedTargetKeys(
                backupRoot: backupRoot,
                excludingProjectID: project.id
            )
            for rule in project.rules {
                let key = rule.bundleID + "\0" + rule.relativePath
                if occupied.contains(key) {
                    return PatchCompatibility(
                        compatible: false,
                        reason: "Otro parche activo ya escribe \(rule.bundleID)/\(rule.relativePath). Restáuralo antes de aplicar este."
                    )
                }
            }
        }
        return PatchCompatibility(compatible: true, reason: nil)
    }

    // MARK: - Aplicar / restaurar

    @discardableResult
    func apply(projectID: UUID) throws -> String {
        guard let item = PatchProjectLibrary.load().first(where: { $0.id == projectID }) else {
            throw PatchManagerError.itemNotFound
        }
        guard let project = item.project else {
            throw PatchManagerError.locked("El paquete está bloqueado con contraseña; desbloquéalo antes de aplicarlo.")
        }
        return try apply(project: project)
    }

    @discardableResult
    func apply(project: PatchProject) throws -> String {
        let compatibility = compatibility(for: project)
        guard compatibility.compatible else {
            throw PatchManagerError.incompatible(compatibility.reason ?? "Parche no compatible.")
        }
        let backupRoot = try PatchProjectLibrary.backupRootURL()
        do {
            _ = try PatchTransaction.apply(
                project: project,
                backupRoot: backupRoot,
                containerResolver: { try ModuleResolver.root(for: $0) },
                backupCenter: BackupCenter.shared
            )
        } catch {
            throw PatchManagerError.applyFailed(ErrorMessage.message(for: error))
        }

        // Verificación de integridad inmediatamente después de aplicar.
        let verification = PatchIntegrity.verify(projectID: project.id)
        guard verification.ok else {
            throw PatchManagerError.verifyFailed(
                "El parche se aplicó, pero la verificación de integridad falló: \(verification.summary)"
            )
        }
        return "Parche \"\(project.name)\" aplicado. Copia de seguridad creada y verificación SHA-256 correcta (\(verification.targets.count) destino(s))."
    }

    @discardableResult
    func restore(projectID: UUID, force: Bool = false) throws -> String {
        let backupRoot = try PatchProjectLibrary.backupRootURL()
        guard let receipt = PatchTransaction.latestReceipt(projectID: projectID, backupRoot: backupRoot) else {
            throw PatchManagerError.notApplied
        }
        let resolver: (String) throws -> URL = { try ModuleResolver.root(for: $0) }

        do {
            let inspection = try PatchTransaction.inspectRestore(receipt: receipt, containerResolver: resolver)
            if !inspection.changedTargets.isEmpty, !force {
                let paths = inspection.changedTargets.map(\.displayPath).joined(separator: ", ")
                throw PatchManagerError.restoreFailed(
                    "Los destinos cambiaron desde que se aplicó el parche (\(paths)). Usa \"Restaurar de todos modos\" para volver igualmente a la versión original."
                )
            }
            try PatchTransaction.restore(
                receipt: receipt,
                allowChangedTargets: force,
                containerResolver: resolver
            )
        } catch let error as PatchManagerError {
            throw error
        } catch {
            throw PatchManagerError.restoreFailed(ErrorMessage.message(for: error))
        }

        let verification = PatchIntegrity.verify(projectID: projectID)
        guard verification.ok else {
            throw PatchManagerError.verifyFailed(
                "Se restauró la copia, pero la verificación de integridad falló: \(verification.summary)"
            )
        }
        return "Versión original restaurada y verificada (\(verification.targets.count) destino(s))."
    }

    // MARK: - Integridad

    func verify(projectID: UUID) -> PatchIntegrityDTO {
        PatchIntegrity.verify(projectID: projectID)
    }

    // MARK: - Importar / desbloquear

    @discardableResult
    func importPackage(from url: URL) throws -> String {
        let data: Data
        do {
            data = try PatchProjectLibrary.readPackage(at: url)
        } catch {
            throw PatchManagerError.importFailed(ErrorMessage.message(for: error))
        }

        let summary: PatchPackageSummary
        do {
            summary = try PatchPackageCodec.inspect(data)
        } catch {
            throw PatchManagerError.importFailed(ErrorMessage.message(for: error))
        }

        let existingURL = PatchProjectLibrary.load().first(where: { $0.id == summary.packageID })?.packageURL

        if summary.isPasswordProtected {
            do {
                let shortID = String(summary.packageID.uuidString.prefix(8))
                _ = try PatchProjectLibrary.save(
                    data: data,
                    projectName: "Paquete \(shortID)",
                    existingURL: existingURL
                )
            } catch {
                throw PatchManagerError.importFailed(ErrorMessage.message(for: error))
            }
            return "Paquete protegido importado. Pulsa \"Desbloquear\" e introduce la contraseña para analizarlo y aplicarlo."
        }

        let decoded: DecodedPatchPackage
        do {
            decoded = try PatchPackageCodec.decode(data, password: nil)
        } catch {
            throw PatchManagerError.importFailed(ErrorMessage.message(for: error))
        }

        do {
            try PatchProjectLibrary.installImportedPackage(
                data: data,
                decoded: decoded,
                summary: summary,
                existingURL: existingURL,
                origin: nil
            )
        } catch {
            throw PatchManagerError.importFailed(ErrorMessage.message(for: error))
        }

        let compatibility = compatibility(for: decoded.project)
        if !compatibility.compatible {
            return "Paquete importado: \"\(decoded.project.name)\". Aviso: no es compatible — \(compatibility.reason ?? "sin detalle")."
        }
        return "Paquete importado: \"\(decoded.project.name)\" (\(decoded.project.rules.count) regla(s))."
    }

    @discardableResult
    func unlock(projectID: UUID, password: String) throws -> String {
        guard let item = PatchProjectLibrary.load().first(where: { $0.id == projectID }) else {
            throw PatchManagerError.itemNotFound
        }
        do {
            let data = try PatchProjectLibrary.readPackage(at: item.packageURL)
            let summary = try PatchPackageCodec.inspect(data)
            let decoded = try PatchPackageCodec.decode(data, password: password)
            try PatchKeyStore.store(decoded.contentKey, for: summary)
        } catch {
            throw PatchManagerError.importFailed(ErrorMessage.message(for: error))
        }
        return "Paquete desbloqueado. Ya puedes analizarlo y aplicarlo."
    }

    // MARK: - Estado

    func isApplied(projectID: UUID) -> Bool {
        guard let backupRoot = try? PatchProjectLibrary.backupRootURL() else { return false }
        return PatchTransaction.latestReceipt(projectID: projectID, backupRoot: backupRoot) != nil
    }
}
