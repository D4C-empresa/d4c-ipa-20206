import Foundation

/// Rutas de trabajo de DARK RESET. Todo lo que el motor de parches puede tocar
/// vive dentro del contenedor de esta app:
///
///   Documents/Modules/<bundle-id-del-modulo>/     módulos autorizados
///   Documents/Patches/                            espacios de trabajo (3106)
///
/// Los paquetes `.3106` importados y sus copias de seguridad los gestiona
/// `PatchProjectLibrary` / `BackupCenter` (código reutilizado de 3106) en
/// Application Support.
enum DarkResetPaths {
    static let modulesFolderName = "Modules"

    static var documentsURL: URL {
        if let url = try? FileManager.default.url(
            for: .documentDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        ) {
            return url
        }
        return FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first
            ?? URL(fileURLWithPath: NSTemporaryDirectory(), isDirectory: true)
    }

    static var modulesRootURL: URL {
        documentsURL.appendingPathComponent(modulesFolderName, isDirectory: true)
    }

    static func moduleDirectoryURL(id: String) -> URL {
        modulesRootURL.appendingPathComponent(id, isDirectory: true)
    }

    static func ensureDirectories() {
        let fm = FileManager.default
        try? fm.createDirectory(at: modulesRootURL, withIntermediateDirectories: true)
    }
}
