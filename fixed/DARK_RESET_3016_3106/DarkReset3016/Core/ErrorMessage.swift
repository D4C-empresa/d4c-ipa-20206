import Foundation

/// Traducción a mensajes claros (español) de los errores del motor 3106.
/// Los paquetes `.3106` guardan claves de localización propias de 3106 que
/// esta app no incluye, así que se mapean aquí.
enum ErrorMessage {
    static func message(for error: Error) -> String {
        if let patchError = error as? PatchPackageError {
            return patch(patchError)
        }
        if let backupError = error as? BackupError {
            return backup(backupError)
        }
        if let managerError = error as? PatchManagerError {
            return manager(managerError)
        }
        if let pickerError = error as? DocumentPickerError {
            switch pickerError {
            case .cancelled: return "Importación cancelada."
            case .noPresenter: return "No se pudo abrir el selector de archivos."
            }
        }
        if let resolverError = error as? ModuleResolverError {
            return resolver(resolverError)
        }
        return error.localizedDescription
    }

    static func manager(_ error: PatchManagerError) -> String {
        switch error {
        case .itemNotFound:
            return "El parche ya no está en la biblioteca."
        case .locked(let detail):
            return detail
        case .incompatible(let detail):
            return detail
        case .notApplied:
            return "Este parche no está aplicado; no hay nada que restaurar."
        case .invalid(let detail):
            return detail
        case .applyFailed(let detail):
            return detail
        case .restoreFailed(let detail):
            return detail
        case .verifyFailed(let detail):
            return detail
        case .importFailed(let detail):
            return detail
        }
    }

    static func patch(_ error: PatchPackageError) -> String {
        switch error {
        case .unsupportedFormat:
            return "El archivo no es un paquete .3106/.3105 válido."
        case .unsupportedVersion:
            return "Versión de paquete no soportada."
        case .invalidPasswordOrCorruptedPackage:
            return "Contraseña incorrecta o paquete dañado."
        case .invalidBundleIdentifier:
            return "Identificador de módulo no válido."
        case .unsafeTargetPath:
            return "Ruta de destino no segura (fuera del módulo)."
        case .sizeLimitExceeded:
            return "El paquete supera el tamaño máximo permitido."
        case .duplicateTarget:
            return "El parche escribe el mismo destino dos veces."
        case .invalidProject:
            return "Proyecto de parche inválido."
        case .keychainFailed:
            return "No se pudo guardar o leer la clave del paquete en el llavero."
        case .targetAppUnavailable(let bundleID):
            return "Destino no disponible: \(bundleID)."
        case .symbolicLinkUnsupported:
            return "Enlaces simbólicos no soportados en los destinos."
        case .targetOccupied(let path):
            return "Otro parche activo ya escribe \(path)."
        case .projectAlreadyApplied:
            return "El parche ya está aplicado."
        case .restoreTargetsChanged(let paths):
            return "Los destinos cambiaron desde que se aplicó el parche: \(paths.joined(separator: ", "))."
        case .activePatchCannotBeDeleted:
            return "No se puede borrar un parche activo; restáuralo primero."
        case .privatePatchRequiresPassword:
            return "Los parches privados requieren contraseña."
        case .privateOperationFailed:
            return "Operación no permitida sobre un parche privado."
        case .applyFailed:
            return "No se pudo aplicar el parche. Se revirtió lo escrito."
        case .restoreFailed:
            return "No se pudo restaurar la versión original."
        case .resetFailed:
            return "No se pudo restablecer el estado del parche."
        case .invalidImportLink:
            return "Enlace de importación no válido."
        case .remoteImportFailed:
            return "La importación remota no está disponible en esta app."
        }
    }

    static func backup(_ error: BackupError) -> String {
        switch error {
        case .targetMissing(let path):
            return "No existe el archivo a respaldar: \(path)."
        case .targetNotRegularFile(let path):
            return "El destino no es un archivo normal: \(path)."
        case .targetIsSymbolicLink(let path):
            return "Enlace simbólico no soportado: \(path)."
        case .backupFailed(let detail):
            return "No se pudo crear la copia de seguridad: \(detail)."
        case .backupVerificationFailed(let detail):
            return "La copia de seguridad no pasó la verificación: \(detail)."
        case .restoreFailed(let detail):
            return "No se pudo restaurar la copia: \(detail)."
        case .writeFailed(let detail):
            return "No se pudo escribir el archivo: \(detail)."
        case .readBackMismatch(let path):
            return "Lo escrito no coincide con lo verificado: \(path)."
        case .originalIsProtected(let path):
            return "La copia original está protegida y no se puede borrar: \(path)."
        case .recordMissing(let id):
            return "No se encontró el registro de copia: \(id)."
        case .journalFailed(let detail):
            return "No se pudo registrar la copia: \(detail)."
        }
    }

    static func resolver(_ error: ModuleResolverError) -> String {
        switch error {
        case .unauthorized(let bundleID):
            return "Destino no autorizado: \(bundleID). Solo se pueden parchear módulos propios de DARK RESET."
        case .notInstalled(let bundleID):
            return "El módulo \(bundleID) no está instalado en Documents/Modules."
        }
    }
}
