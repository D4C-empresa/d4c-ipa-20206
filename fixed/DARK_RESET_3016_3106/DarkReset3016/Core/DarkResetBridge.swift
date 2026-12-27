import Combine
import Foundation
import WebKit

/// Puente entre la interfaz web DARK RESET (3016) y la lógica nativa
/// (módulos + motor de parches de 3106). Aquí solo hay despacho y
/// serialización; toda la lógica vive en `Core/`.
final class DarkResetBridge: ObservableObject {
    weak var webView: WKWebView?

    private struct Outcome {
        let ok: Bool
        let data: Any
    }

    private let workQueue = DispatchQueue(label: "com.darkreset.3016.bridge", qos: .userInitiated)
    private let picker = DocumentPickerService()

    // MARK: - Entrada desde JS

    func handle(method: String, params: [String: Any], callbackID: Int) {
        if method == "patch.import" {
            DispatchQueue.main.async { [weak self] in
                self?.startImport(callbackID: callbackID)
            }
            return
        }
        workQueue.async { [weak self] in
            guard let self else { return }
            let outcome = self.process(method: method, params: params)
            self.resolve(callbackID: callbackID, ok: outcome.ok, data: outcome.data)
        }
    }

    private func process(method: String, params: [String: Any]) -> Outcome {
        switch method {
        case "state.snapshot":
            return Outcome(ok: true, data: Self.jsonObject(SnapshotBuilder.build()))

        case "settings.set":
            if let sounds = params["sounds"] as? Bool {
                SettingsStore.shared.soundsEnabled = sounds
            }
            if let language = params["language"] as? String {
                SettingsStore.shared.language = language
            }
            return Outcome(ok: true, data: Self.jsonObject(SnapshotBuilder.build()))

        case "module.toggle":
            guard let id = params["id"] as? String, let on = params["on"] as? Bool else {
                return Outcome(ok: false, data: "Petición no válida.")
            }
            return toggleModule(id: id, on: on)

        case "patch.apply":
            guard let projectID = Self.uuid(params["id"]) else {
                return Outcome(ok: false, data: "Parche no válido.")
            }
            do {
                let message = try PatchManagerService.shared.apply(projectID: projectID)
                return Outcome(ok: true, data: ["message": message])
            } catch {
                return Outcome(ok: false, data: ErrorMessage.message(for: error))
            }

        case "patch.restore":
            guard let projectID = Self.uuid(params["id"]) else {
                return Outcome(ok: false, data: "Parche no válido.")
            }
            let force = params["force"] as? Bool ?? false
            do {
                let message = try PatchManagerService.shared.restore(projectID: projectID, force: force)
                return Outcome(ok: true, data: ["message": message])
            } catch {
                return Outcome(ok: false, data: ErrorMessage.message(for: error))
            }

        case "patch.verify":
            guard let projectID = Self.uuid(params["id"]) else {
                return Outcome(ok: false, data: "Parche no válido.")
            }
            return Outcome(ok: true, data: Self.jsonObject(PatchIntegrity.verify(projectID: projectID)))

        case "patch.unlock":
            guard let projectID = Self.uuid(params["id"]),
                  let password = params["password"] as? String else {
                return Outcome(ok: false, data: "Falta la contraseña.")
            }
            do {
                let message = try PatchManagerService.shared.unlock(projectID: projectID, password: password)
                return Outcome(ok: true, data: ["message": message])
            } catch {
                return Outcome(ok: false, data: ErrorMessage.message(for: error))
            }

        case "diag.run":
            return Outcome(ok: true, data: ["rows": Self.jsonObject(DiagnosticsService.run())])

        default:
            return Outcome(ok: false, data: "Acción no soportada: \(method)")
        }
    }

    private func toggleModule(id: String, on: Bool) -> Outcome {
        let evaluation = ModuleRegistry.evaluate(id: id)
        let title = ModuleCatalog.definition(for: id)?.title ?? id
        guard evaluation.available, let decoded = evaluation.decoded else {
            return Outcome(
                ok: false,
                data: "\(title): módulo no disponible — \(evaluation.reason ?? "no instalado")."
            )
        }
        let project = decoded.project
        do {
            let message: String
            if on {
                message = try PatchManagerService.shared.apply(project: project)
            } else {
                message = try PatchManagerService.shared.restore(projectID: project.id, force: true)
            }
            return Outcome(ok: true, data: ["message": message])
        } catch {
            return Outcome(ok: false, data: ErrorMessage.message(for: error))
        }
    }

    // MARK: - Importación

    private func startImport(callbackID: Int) {
        picker.pick { [weak self] result in
            guard let self else { return }
            switch result {
            case .success(let url):
                self.workQueue.async {
                    do {
                        let message = try PatchManagerService.shared.importPackage(from: url)
                        self.resolve(callbackID: callbackID, ok: true, data: ["message": message])
                    } catch {
                        self.resolve(callbackID: callbackID, ok: false, data: ErrorMessage.message(for: error))
                    }
                }
            case .failure(let error):
                if case DocumentPickerError.cancelled = error {
                    self.resolve(callbackID: callbackID, ok: true, data: ["message": "Importación cancelada."])
                } else {
                    self.resolve(callbackID: callbackID, ok: false, data: ErrorMessage.message(for: error))
                }
            }
        }
    }

    // MARK: - Respuesta a JS

    private func resolve(callbackID: Int, ok: Bool, data: Any) {
        let payload: [String: Any]
        if ok {
            payload = ["ok": true, "data": data]
        } else {
            payload = ["ok": false, "error": (data as? String) ?? "Error"]
        }
        guard JSONSerialization.isValidJSONObject(payload),
              let jsonData = try? JSONSerialization.data(withJSONObject: payload),
              let json = String(data: jsonData, encoding: .utf8) else {
            return
        }
        let script = "window.__drResolve(\(callbackID), \(Self.jsStringLiteral(json)));"
        DispatchQueue.main.async { [weak self] in
            self?.webView?.evaluateJavaScript(script, completionHandler: nil)
        }
    }

    /// Convierte un valor `Encodable` en un objeto JSON compatible con
    /// `JSONSerialization` (que es lo que entiende `evaluateJavaScript`).
    static func jsonObject<T: Encodable>(_ value: T) -> Any {
        let encoder = JSONEncoder()
        guard let data = try? encoder.encode(value),
              let object = try? JSONSerialization.jsonObject(with: data) else {
            return NSNull()
        }
        return object
    }

    private static func jsStringLiteral(_ value: String) -> String {
        if let data = try? JSONSerialization.data(withJSONObject: [value]),
           let wrapped = String(data: data, encoding: .utf8),
           wrapped.count >= 2 {
            return String(wrapped.dropFirst().dropLast())
        }
        return "\"\""
    }

    private static func uuid(_ value: Any?) -> UUID? {
        if let string = value as? String {
            return UUID(uuidString: string)
        }
        return nil
    }
}
