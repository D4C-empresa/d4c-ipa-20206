import CryptoKit
import Foundation

/// Lectura de solo lectura del diario de transacciones de `PatchTransaction`
/// (3106, esquema 2) y verificación SHA-256 de los destinos de un parche.
///
/// `PatchTransaction.Journal` es privado dentro de 3106; aquí se declara un
/// espejo con los mismos nombres de campo para poder leer `journal.plist` sin
/// modificar el motor. `PropertyListDecoder` ignora las claves que no se piden.
struct PatchJournalSnapshot: Codable {
    struct Record: Codable {
        let ruleID: UUID
        let bundleID: String
        let relativePath: String
        let originalExisted: Bool
        let originalDigest: Data?
        let replacementDigest: Data
    }

    let schemaVersion: Int
    let transactionID: UUID
    let projectID: UUID
    let createdAt: Date
    let status: String
    let records: [Record]
}

struct PatchIntegrityTargetDTO: Codable {
    let bundleID: String
    let moduleName: String
    let relativePath: String
    let expected: String
    let expectedSHA256: String?
    let actualSHA256: String?
    let exists: Bool
    let ok: Bool
    let detail: String
}

struct PatchIntegrityDTO: Codable {
    let ok: Bool
    let summary: String
    let state: String
    let transactionID: String?
    let checkedAt: String
    let targets: [PatchIntegrityTargetDTO]
}

enum PatchIntegrity {
    static let journalFilename = "journal.plist"

    /// Diario más reciente del parche (aplicado, restaurado, revertido o preparado).
    static func latestJournal(projectID: UUID) -> PatchJournalSnapshot? {
        guard let backupRoot = try? PatchProjectLibrary.backupRootURL() else { return nil }
        let projectDirectory = backupRoot.appendingPathComponent(projectID.uuidString, isDirectory: true)
        guard let directories = try? FileManager.default.contentsOfDirectory(
            at: projectDirectory,
            includingPropertiesForKeys: nil,
            options: [.skipsHiddenFiles]
        ) else { return nil }

        var latest: PatchJournalSnapshot?
        for directory in directories {
            let url = directory.appendingPathComponent(journalFilename)
            guard let data = try? Data(contentsOf: url),
                  let journal = try? PropertyListDecoder().decode(PatchJournalSnapshot.self, from: data) else {
                continue
            }
            if let current = latest {
                if journal.createdAt > current.createdAt { latest = journal }
            } else {
                latest = journal
            }
        }
        return latest
    }

    /// Comprueba el estado real de los archivos frente al diario:
    /// - `applied`: cada destino debe tener el SHA-256 del contenido aplicado.
    /// - `restored` / `rolledBack`: cada destino debe volver al original (o no existir).
    /// - `prepared`: transacción interrumpida; se acepta original o aplicado.
    static func verify(projectID: UUID) -> PatchIntegrityDTO {
        let now = ISO8601DateFormatter().string(from: Date())
        guard let journal = latestJournal(projectID: projectID) else {
            return PatchIntegrityDTO(
                ok: true,
                summary: "Sin transacciones registradas para este parche.",
                state: "none",
                transactionID: nil,
                checkedAt: now,
                targets: []
            )
        }

        var targets: [PatchIntegrityTargetDTO] = []
        var allOK = true
        let state = journal.status

        for record in journal.records {
            let moduleName = ModuleCatalog.definition(for: record.bundleID)?.title ?? record.bundleID
            let fileURL = DarkResetPaths.moduleDirectoryURL(id: record.bundleID)
                .appendingPathComponent(record.relativePath)

            let exists = FileManager.default.fileExists(atPath: fileURL.path)
            let actualDigest = exists ? (try? sha256(fileURL)) : nil

            let expectedDigest: Data?
            let expectedLabel: String

            switch state {
            case "applied":
                expectedDigest = record.replacementDigest
                expectedLabel = "contenido aplicado"
            case "restored", "rolledBack":
                if record.originalExisted {
                    expectedDigest = record.originalDigest
                    expectedLabel = "versión original"
                } else {
                    expectedDigest = nil
                    expectedLabel = "ausente (no existía)"
                }
            case "prepared":
                expectedDigest = nil
                expectedLabel = "original o aplicado (transacción interrumpida)"
            default:
                expectedDigest = nil
                expectedLabel = "desconocido"
            }

            var ok: Bool
            var detail: String

            if state == "prepared" {
                let matchesOriginal = record.originalExisted
                    ? (actualDigest != nil && actualDigest == record.originalDigest)
                    : !exists
                let matchesApplied = exists && actualDigest == record.replacementDigest
                ok = matchesOriginal || matchesApplied
                detail = ok
                    ? "Coincide con \(matchesApplied ? "el contenido aplicado" : "la versión original")."
                    : "El archivo no coincide ni con el original ni con el aplicado."
            } else if let expectedDigest {
                ok = exists && actualDigest == expectedDigest
                if !exists {
                    detail = "Falta el archivo; se esperaba \(expectedLabel)."
                } else if ok {
                    detail = "Huella SHA-256 correcta (\(expectedLabel))."
                } else {
                    detail = "La huella SHA-256 no coincide con \(expectedLabel)."
                }
            } else {
                ok = !exists
                detail = ok
                    ? "El archivo no existe, como se esperaba (\(expectedLabel))."
                    : "El archivo existe pero se esperaba \(expectedLabel)."
            }

            if !ok { allOK = false }

            targets.append(PatchIntegrityTargetDTO(
                bundleID: record.bundleID,
                moduleName: moduleName,
                relativePath: record.relativePath,
                expected: expectedLabel,
                expectedSHA256: expectedDigest.map { hex($0) },
                actualSHA256: actualDigest.map { hex($0) },
                exists: exists,
                ok: ok,
                detail: detail
            ))
        }

        let stateLabel: String
        switch state {
        case "applied": stateLabel = "parche aplicado"
        case "restored": stateLabel = "versión original restaurada"
        case "rolledBack": stateLabel = "aplicación revertida"
        case "prepared": stateLabel = "transacción interrumpida"
        default: stateLabel = state
        }

        let summary: String
        if targets.isEmpty {
            summary = "La transacción no tiene destinos registrados."
        } else if allOK {
            summary = "Integridad correcta: \(targets.count) destino(s) coinciden con el estado \"\(stateLabel)\"."
        } else {
            let bad = targets.filter { !$0.ok }.count
            summary = "Integridad con problemas: \(bad) de \(targets.count) destino(s) no coinciden con el estado \"\(stateLabel)\"."
        }

        return PatchIntegrityDTO(
            ok: allOK,
            summary: summary,
            state: state,
            transactionID: journal.transactionID.uuidString,
            checkedAt: now,
            targets: targets
        )
    }

    static func sha256(_ url: URL) throws -> Data {
        let handle = try FileHandle(forReadingFrom: url)
        defer { try? handle.close() }
        var hasher = SHA256()
        while let chunk = try handle.read(upToCount: 1_024 * 1_024), !chunk.isEmpty {
            hasher.update(data: chunk)
        }
        return Data(hasher.finalize())
    }

    static func hex(_ data: Data) -> String {
        data.map { String(format: "%02x", $0) }.joined()
    }
}
