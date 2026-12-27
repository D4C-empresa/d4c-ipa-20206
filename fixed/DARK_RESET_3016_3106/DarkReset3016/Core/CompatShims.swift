import Foundation
import os

/// Logger de la app. El proyecto 3106 usa un logger propio con buffer en
/// memoria (`AppLog`) que arrastra UIKit y una vista de logs completa; aquí se
/// sustituye por `os.Logger` para no copiar esa capa de UI.
func log(_ message: String) {
    Logger(subsystem: "com.darkreset.3016", category: "engine")
        .log("\(message, privacy: .public)")
}

/// Shim de compatibilidad para los archivos reutilizados de 3106.
///
/// El motor de parches de 3106 pide "grants" de acceso a contenedores ajenos
/// (`SandboxAccess` / `ContainerStore`) porque estaba pensado para modificar
/// apps de terceros mediante escapes de sandbox.
///
/// DARK RESET no integra ese camino (requisito 4: no modificar archivos de
/// terceros ni introducir exploits): los parches solo se resuelven contra los
/// módulos propios dentro del contenedor de la app. Estas dos funciones se
/// neutralizan a propósito: no conceden ningún acceso adicional.
enum SandboxAccess {
    static func release(_ handle: Int64) {}
}

enum ContainerStore {
    static func grantContainerAccess(_ containerPath: String) -> Int64 { -1 }
}
