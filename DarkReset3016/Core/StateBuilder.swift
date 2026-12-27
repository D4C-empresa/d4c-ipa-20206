import Foundation

struct AppInfoDTO: Codable {
    let name: String
    let version: String
    let build: String
    let engine: String
}

struct SettingsDTO: Codable {
    let sounds: Bool
    let language: String
    let languages: [String]
}

struct CompatibilityRowDTO: Codable {
    let name: String
    let range: String
    let status: String    // "untested" | "declared" | "unavailable"
    let detail: String
}

struct SnapshotDTO: Codable {
    let app: AppInfoDTO
    let device: DeviceInfo
    let settings: SettingsDTO
    let sections: [String: [ModuleStatusDTO]]
    let patches: [PatchItemDTO]
    let compatibility: [CompatibilityRowDTO]
}

enum SnapshotBuilder {
    static func build() -> SnapshotDTO {
        DarkResetPaths.ensureDirectories()
        let service = PatchManagerService.shared
        service.syncModulePatches()

        let device = DeviceInfoProvider.current()
        let evaluations = ModuleRegistry.evaluateAll()

        func status(for definition: ModuleDefinition) -> ModuleStatusDTO {
            let evaluation = evaluations[definition.id]
            let enabled: Bool
            if let projectID = evaluation?.decoded?.project.id {
                enabled = service.isApplied(projectID: projectID)
            } else {
                enabled = false
            }
            return ModuleStatusDTO(
                id: definition.id,
                title: definition.title,
                subtitle: definition.subtitle,
                symbol: definition.symbol,
                section: definition.section,
                installed: evaluation?.installed ?? false,
                available: evaluation?.available ?? false,
                enabled: enabled,
                version: evaluation?.manifest?.version,
                reason: evaluation?.reason,
                checks: evaluation?.checks ?? [],
                patchID: evaluation?.decoded?.project.id.uuidString
            )
        }

        var sections: [String: [ModuleStatusDTO]] = [:]
        for section in ["functions", "skin", "holograms"] {
            sections[section] = ModuleCatalog.definitions(in: section).map { status(for: $0) }
        }

        let appInfo = Bundle.main.infoDictionary
        let appVersion = appInfo?["CFBundleShortVersionString"] as? String ?? "?"
        let appBuild = appInfo?["CFBundleVersion"] as? String ?? "?"

        var compatibilityRows: [CompatibilityRowDTO] = [
            CompatibilityRowDTO(
                name: "Motor de parches (.3106)",
                range: "Código de 3106 v3.2.12 · objetivo de compilación iOS 16.0+",
                status: "untested",
                detail: "Reutilizado de 3106 sin cambios. En esta entrega no se ha probado en un dispositivo físico."
            ),
            CompatibilityRowDTO(
                name: "Copias y verificación SHA-256",
                range: "Código de 3106 v3.2.12 · objetivo de compilación iOS 16.0+",
                status: "untested",
                detail: "BackupCenter / PatchTransaction de 3106. Sin prueba en dispositivo en esta entrega."
            ),
            CompatibilityRowDTO(
                name: "Interfaz DARK RESET (WebKit)",
                range: "WKWebView · objetivo de compilación iOS 16.0+",
                status: "untested",
                detail: "Interfaz 3016 servida localmente. Sin prueba en dispositivo en esta entrega."
            )
        ]

        for definition in ModuleCatalog.all {
            guard let evaluation = evaluations[definition.id], evaluation.installed else { continue }
            let minText = evaluation.manifest?.minIOS.map { "≥ \($0)" } ?? "sin mínimo"
            let maxText = evaluation.manifest?.maxIOS.map { "≤ \($0)" } ?? "sin máximo"
            compatibilityRows.append(CompatibilityRowDTO(
                name: "Módulo: \(definition.title)",
                range: "\(minText) · \(maxText)",
                status: evaluation.available ? "declared" : "unavailable",
                detail: evaluation.available
                    ? "Rango declarado por el propio módulo; no verificado por DARK RESET."
                    : (evaluation.reason ?? "No disponible.")
            ))
        }

        return SnapshotDTO(
            app: AppInfoDTO(
                name: "DARK RESET",
                version: appVersion,
                build: appBuild,
                engine: "3016 + módulos 3106"
            ),
            device: device,
            settings: SettingsDTO(
                sounds: SettingsStore.shared.soundsEnabled,
                language: SettingsStore.shared.language,
                languages: SettingsStore.languagesForPicker
            ),
            sections: sections,
            patches: service.items(),
            compatibility: compatibilityRows
        )
    }
}

extension SettingsStore {
    /// Idiomas realmente implementados en la interfaz (es / en).
    static var languagesForPicker: [String] { supportedLanguages }
}
