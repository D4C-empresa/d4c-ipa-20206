import Foundation

struct DiagnosticRowDTO: Codable {
    let name: String
    let value: String
    let ok: Bool
}

/// Diagnóstico real del sandbox de la app y del motor de parches.
/// Sustituye al `alert()` de la maqueta 3016 por comprobaciones de verdad.
enum DiagnosticsService {
    static func run() -> [DiagnosticRowDTO] {
        DarkResetPaths.ensureDirectories()
        var rows: [DiagnosticRowDTO] = []
        let fm = FileManager.default

        // 1. Contenedor escribible
        let probe = DarkResetPaths.documentsURL.appendingPathComponent(".dr-probe-\(UUID().uuidString)")
        let writable: Bool
        do {
            try Data("ok".utf8).write(to: probe, options: .atomic)
            try fm.removeItem(at: probe)
            writable = true
        } catch {
            writable = false
        }
        rows.append(DiagnosticRowDTO(
            name: "Contenedor escribible",
            value: writable ? "Sí (Documents)" : "No: la app no puede escribir en su contenedor",
            ok: writable
        ))

        // 2. Carpeta de módulos
        let modulesDir = DarkResetPaths.modulesRootURL
        var moduleCount = 0
        if let entries = try? fm.contentsOfDirectory(at: modulesDir, includingPropertiesForKeys: [.isDirectoryKey]) {
            moduleCount = entries.filter { (try? $0.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) == true }.count
        }
        rows.append(DiagnosticRowDTO(
            name: "Carpeta de módulos",
            value: "Documents/Modules · \(moduleCount) carpeta(s)",
            ok: true
        ))

        // 3. Módulos autorizados disponibles
        let evaluations = ModuleRegistry.evaluateAll()
        let availableCount = evaluations.values.filter { $0.available }.count
        rows.append(DiagnosticRowDTO(
            name: "Módulos autorizados",
            value: "\(availableCount) de \(evaluations.count) disponibles",
            ok: availableCount > 0
        ))

        // 4. Biblioteca de parches
        let items = PatchProjectLibrary.load()
        let appliedCount = items.filter { item in
            PatchTransaction.latestReceipt(
                projectID: item.id,
                backupRoot: (try? PatchProjectLibrary.backupRootURL()) ?? URL(fileURLWithPath: NSTemporaryDirectory())
            ) != nil
        }.count
        rows.append(DiagnosticRowDTO(
            name: "Biblioteca de parches",
            value: "\(items.count) paquete(s) · \(appliedCount) activo(s)",
            ok: true
        ))

        // 5. Copias de seguridad (BackupCenter de 3106)
        let backupRecords = BackupCenter.shared.records(feature: .patch)
        let backupBytes = BackupCenter.shared.storageUsage()
        rows.append(DiagnosticRowDTO(
            name: "Copias de seguridad",
            value: "\(backupRecords.count) registro(s) · \(ByteCountFormatter.string(fromByteCount: backupBytes, countStyle: .file))",
            ok: true
        ))

        // 6. Espacio libre
        if let attributes = try? fm.attributesOfFileSystem(forPath: NSHomeDirectory()),
           let free = attributes[.systemFreeSize] as? NSNumber {
            rows.append(DiagnosticRowDTO(
                name: "Espacio libre",
                value: ByteCountFormatter.string(fromByteCount: free.int64Value, countStyle: .file),
                ok: free.int64Value > 50 * 1024 * 1024
            ))
        }

        // 7. Firma
        let signing = DeviceInfoProvider.signingInfo()
        rows.append(DiagnosticRowDTO(
            name: "Firma de la app",
            value: signing.message,
            ok: signing.status == "ok"
        ))

        return rows
    }
}
