import Foundation

/// JavaScript que se inyecta al inicio del documento: expone
/// `window.__drCall(method, params)` (Promise → `window.webkit.messageHandlers.darkreset`)
/// y `window.__drResolve(callbackID, payloadJSON)` para que Swift devuelva la respuesta.
enum BridgeScript {
    static let source = """
    (function () {
      if (window.__darkResetBridgeInstalled) { return; }
      window.__darkResetBridgeInstalled = true;
      var pending = {};
      var sequence = 1;
      window.__drCall = function (method, params) {
        return new Promise(function (resolve, reject) {
          var id = sequence++;
          pending[id] = { resolve: resolve, reject: reject };
          try {
            window.webkit.messageHandlers.darkreset.postMessage({
              id: id,
              method: method,
              params: params || {}
            });
          } catch (error) {
            delete pending[id];
            reject(error);
          }
        });
      };
      window.__drResolve = function (id, payloadString) {
        var entry = pending[id];
        if (!entry) { return; }
        delete pending[id];
        var payload;
        try { payload = JSON.parse(payloadString); } catch (error) { payload = { ok: false, error: 'Respuesta no valida' }; }
        if (payload && payload.ok) {
          entry.resolve(payload.data);
        } else {
          entry.reject(new Error(payload && payload.error ? payload.error : 'Error'));
        }
      };
    })();
    """
}
