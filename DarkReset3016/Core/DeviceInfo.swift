import CoreFoundation
import Darwin
import Foundation
import Security

/// Datos reales del dispositivo y de la firma de la app. Nada de esto se
/// simula: si un dato no se puede leer, se devuelve `nil` y la interfaz lo
/// muestra como desconocido.
struct DeviceInfo: Codable {
    let model: String
    let iosVersion: String
    let iosBuild: String
    let arch: String
    let simulator: Bool
    let appVersion: String
    let appBuild: String
    let signing: SigningInfo

    struct SigningInfo: Codable {
        let status: String          // "ok" | "warning" | "unknown"
        let message: String
        let applicationIdentifier: String?
        let developmentBuild: Bool
    }
}

enum DeviceInfoProvider {
    static func current() -> DeviceInfo {
        let version = ProcessInfo.processInfo.operatingSystemVersion
        let iosVersion = "\(version.majorVersion).\(version.minorVersion).\(version.patchVersion)"
        let info = Bundle.main.infoDictionary
        let appVersion = info?["CFBundleShortVersionString"] as? String ?? "?"
        let appBuild = info?["CFBundleVersion"] as? String ?? "?"
        return DeviceInfo(
            model: machineName(),
            iosVersion: iosVersion,
            iosBuild: osBuild(),
            arch: architecture,
            simulator: isSimulator,
            appVersion: appVersion,
            appBuild: appBuild,
            signing: signingInfo()
        )
    }

    static var architecture: String {
        #if arch(arm64e)
        return "arm64e"
        #elseif arch(arm64)
        return "arm64"
        #elseif arch(x86_64)
        return "x86_64"
        #else
        return "desconocida"
        #endif
    }

    static var isSimulator: Bool {
        #if targetEnvironment(simulator)
        return true
        #else
        return false
        #endif
    }

    static func osVersionTuple() -> (major: Int, minor: Int, patch: Int) {
        let version = ProcessInfo.processInfo.operatingSystemVersion
        return (version.majorVersion, version.minorVersion, version.patchVersion)
    }

    static func machineName() -> String {
        var systemInfo = utsname()
        uname(&systemInfo)
        return Mirror(reflecting: systemInfo.machine).children.reduce(into: "") { result, element in
            guard let value = element.value as? Int8, value != 0 else { return }
            result.append(Character(UnicodeScalar(UInt8(value))))
        }
    }

    static func osBuild() -> String {
        var size: size_t = 0
        guard sysctlbyname("kern.osversion", nil, &size, nil, 0) == 0, size > 0 else {
            return "desconocido"
        }
        var buffer = [CChar](repeating: 0, count: size)
        guard sysctlbyname("kern.osversion", &buffer, &size, nil, 0) == 0 else {
            return "desconocido"
        }
        return String(cString: buffer)
    }

    /// Comprobación de firma disponible sin herramientas externas:
    /// lee los entitlements del propio proceso. Sirve para detectar builds sin
    /// firmar o firmas que no corresponden al bundle id (re-firmas ad-hoc).
    static func signingInfo() -> DeviceInfo.SigningInfo {
        let task = SecTaskCreateFromSelf(nil)
        func entitlement(_ key: String) -> Any? {
            guard let task else { return nil }
            return SecTaskCopyValueForEntitlement(task, key as CFString, nil)
        }

        let applicationIdentifier = entitlement("application-identifier") as? String
        let developmentBuild = entitlement("get-task-allow") as? Bool ?? false
        let bundleID = Bundle.main.bundleIdentifier

        guard let applicationIdentifier else {
            return DeviceInfo.SigningInfo(
                status: "warning",
                message: "Sin entitlement application-identifier: build sin firmar o firma ad-hoc. En dispositivo hay que firmar la app.",
                applicationIdentifier: nil,
                developmentBuild: developmentBuild
            )
        }

        // application-identifier = "<TEAM ID>.<bundle id>"
        if let bundleID,
           !applicationIdentifier.hasSuffix("." + bundleID) {
            return DeviceInfo.SigningInfo(
                status: "warning",
                message: "La firma no coincide con el bundle id de la app (\(applicationIdentifier) vs \(bundleID)).",
                applicationIdentifier: applicationIdentifier,
                developmentBuild: developmentBuild
            )
        }

        return DeviceInfo.SigningInfo(
            status: "ok",
            message: "Firma con entitlement válido (\(applicationIdentifier)).",
            applicationIdentifier: applicationIdentifier,
            developmentBuild: developmentBuild
        )
    }
}
