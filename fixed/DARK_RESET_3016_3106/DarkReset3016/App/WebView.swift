import Foundation
import SwiftUI
import UIKit
import WebKit

/// Contenedor nativo de la interfaz DARK RESET (archivos de `Web/` copiados
/// al bundle). La interfaz no tiene lógica de negocio: todo pasa por
/// `DarkResetBridge`.
struct DarkResetWebView: UIViewRepresentable {
    let bridge: DarkResetBridge

    func makeCoordinator() -> Coordinator {
        Coordinator(bridge: bridge)
    }

    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.allowsInlineMediaPlayback = true

        let controller = WKUserContentController()
        controller.add(context.coordinator, name: "darkreset")
        controller.addUserScript(WKUserScript(
            source: BridgeScript.source,
            injectionTime: .atDocumentStart,
            forMainFrameOnly: true
        ))
        configuration.userContentController = controller

        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.navigationDelegate = context.coordinator
        webView.uiDelegate = context.coordinator
        webView.isOpaque = false
        webView.backgroundColor = UIColor(red: 5.0 / 255.0, green: 8.0 / 255.0, blue: 13.0 / 255.0, alpha: 1)
        webView.scrollView.backgroundColor = .clear
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        webView.scrollView.bounces = false
        webView.allowsBackForwardNavigationGestures = false

        context.coordinator.webView = webView
        bridge.webView = webView

        if let indexURL = Bundle.main.url(forResource: "index", withExtension: "html") {
            webView.loadFileURL(indexURL, allowingReadAccessTo: indexURL.deletingLastPathComponent())
        } else {
            webView.loadHTMLString(
                "<html><body style=\"background:#05080d;color:#f7f9fc;font-family:-apple-system;padding:24px\">No se encontró index.html en el bundle.</body></html>",
                baseURL: nil
            )
        }
        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}

    final class Coordinator: NSObject, WKScriptMessageHandler, WKUIDelegate, WKNavigationDelegate {
        let bridge: DarkResetBridge
        weak var webView: WKWebView?

        init(bridge: DarkResetBridge) {
            self.bridge = bridge
        }

        // MARK: - JS → Swift

        func userContentController(
            _ userContentController: WKUserContentController,
            didReceive message: WKScriptMessage
        ) {
            guard message.name == "darkreset",
                  let body = message.body as? [String: Any],
                  let callbackID = body["id"] as? Int,
                  let method = body["method"] as? String else {
                return
            }
            let params = body["params"] as? [String: Any] ?? [:]
            bridge.handle(method: method, params: params, callbackID: callbackID)
        }

        // MARK: - Diálogos JS

        func webView(
            _ webView: WKWebView,
            runJavaScriptAlertPanelWithMessage message: String,
            initiatedByFrame frame: WKFrameInfo,
            completionHandler: @escaping () -> Void
        ) {
            let alert = UIAlertController(title: "DARK RESET", message: message, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in completionHandler() })
            Self.present(alert, from: webView) { completionHandler() }
        }

        func webView(
            _ webView: WKWebView,
            runJavaScriptConfirmPanelWithMessage message: String,
            initiatedByFrame frame: WKFrameInfo,
            completionHandler: @escaping (Bool) -> Void
        ) {
            let alert = UIAlertController(title: "DARK RESET", message: message, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "Cancelar", style: .cancel) { _ in completionHandler(false) })
            alert.addAction(UIAlertAction(title: "Aceptar", style: .default) { _ in completionHandler(true) })
            Self.present(alert, from: webView) { completionHandler(false) }
        }

        func webView(
            _ webView: WKWebView,
            runJavaScriptPromptWithPrompt prompt: String,
            defaultText: String?,
            initiatedByFrame frame: WKFrameInfo,
            completionHandler: @escaping (String?) -> Void
        ) {
            let alert = UIAlertController(title: "DARK RESET", message: prompt, preferredStyle: .alert)
            alert.addTextField { field in
                field.text = defaultText
                field.isSecureTextEntry = true
            }
            alert.addAction(UIAlertAction(title: "Cancelar", style: .cancel) { _ in completionHandler(nil) })
            alert.addAction(UIAlertAction(title: "Aceptar", style: .default) { _ in
                completionHandler(alert.textFields?.first?.text)
            })
            Self.present(alert, from: webView) { completionHandler(nil) }
        }

        // MARK: - Navegación

        func webView(
            _ webView: WKWebView,
            decidePolicyFor navigationAction: WKNavigationAction,
            decisionHandler: @escaping (WKNavigationActionPolicy) -> Void
        ) {
            if let url = navigationAction.request.url, url.isFileURL {
                decisionHandler(.allow)
            } else {
                decisionHandler(.cancel)
            }
        }

        // MARK: - Presentación

        private static func present(
            _ controller: UIViewController,
            from webView: WKWebView,
            onDismissFallback: @escaping () -> Void
        ) {
            guard let presenter = presenter(for: webView) else {
                onDismissFallback()
                return
            }
            presenter.present(controller, animated: true)
        }

        private static func presenter(for view: UIView) -> UIViewController? {
            var responder: UIResponder? = view
            while let current = responder {
                if let controller = current as? UIViewController {
                    return controller
                }
                responder = current.next
            }
            let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
            let window = scenes.flatMap { $0.windows }.first(where: { $0.isKeyWindow })
                ?? scenes.first?.windows.first
            return window?.rootViewController
        }
    }
}
