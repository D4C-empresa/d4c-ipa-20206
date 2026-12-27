import Foundation
import UIKit
import UniformTypeIdentifiers

enum DocumentPickerError: Error {
    case cancelled
    case noPresenter
}

/// Selector nativo para importar paquetes `.3106` / `.3105` desde Archivos.
final class DocumentPickerService: NSObject, UIDocumentPickerDelegate {
    private var completion: ((Result<URL, DocumentPickerError>) -> Void)?

    func pick(completion: @escaping (Result<URL, DocumentPickerError>) -> Void) {
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            guard let presenter = Self.topViewController() else {
                completion(.failure(.noPresenter))
                return
            }
            var types: [UTType] = []
            if let type = UTType(filenameExtension: "3106") { types.append(type) }
            if let type = UTType(filenameExtension: "3105"), !types.contains(type) { types.append(type) }
            if types.isEmpty { types = [.data] }

            let picker = UIDocumentPickerViewController(forOpeningContentTypes: types, asCopy: true)
            picker.delegate = self
            picker.allowsMultipleSelection = false
            self.completion = completion
            presenter.present(picker, animated: true)
        }
    }

    func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
        guard let url = urls.first else {
            completion?(.failure(.cancelled))
            completion = nil
            return
        }
        completion?(.success(url))
        completion = nil
    }

    func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
        completion?(.failure(.cancelled))
        completion = nil
    }

    private static func topViewController() -> UIViewController? {
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        let window = scenes.flatMap { $0.windows }.first(where: { $0.isKeyWindow })
            ?? scenes.first?.windows.first
        var controller = window?.rootViewController
        while let presented = controller?.presentedViewController {
            controller = presented
        }
        return controller
    }
}
