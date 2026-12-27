// Prueba de la interfaz DARK RESET en Chromium con un puente nativo simulado.
// Uso: NODE_PATH=/usr/lib/node_modules node tests/ui_test.mjs
import http from 'http';
import fs from 'fs';
import path from 'path';
import { fileURLToPath } from 'url';
import { createRequire } from 'module';

const require = createRequire(import.meta.url);
const { chromium } = require('playwright');

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const ROOT = path.dirname(__dirname);
const WEB = path.join(ROOT, 'DarkReset3016', 'Web');

function readBridgeScript() {
  const source = fs.readFileSync(path.join(ROOT, 'DarkReset3016', 'App', 'BridgeScript.swift'), 'utf8');
  const match = source.match(/static let source = """\n([\s\S]*?)\n    """/);
  if (!match) throw new Error('No se encontró BridgeScript.source');
  return match[1];
}

const MOCK_NATIVE = `
(function () {
  var state;
  var pendingCalls = [];

  function baseState() {
    return {
      app: { name: 'DARK RESET', version: '1.0.0', build: '1', engine: '3016 + módulos 3106' },
      device: {
        model: 'iPhone16,2', iosVersion: '18.6', iosBuild: '22G120', arch: 'arm64', simulator: false,
        appVersion: '1.0.0', appBuild: '1',
        signing: { status: 'ok', message: 'Firma con entitlement válido (TEAM1234.com.darkreset.3016).', applicationIdentifier: 'TEAM1234.com.darkreset.3016', developmentBuild: false }
      },
      settings: { sounds: false, language: 'es', languages: ['es', 'en'] },
      sections: {
        functions: [
          { id: 'darkreset.function.head', title: 'Head', subtitle: '', symbol: '◇', section: 'functions', installed: true, available: true, enabled: true, version: '1.0.0', reason: null, checks: [], patchID: '11111111-1111-1111-1111-111111111111' },
          { id: 'darkreset.function.neck', title: 'Neck', subtitle: '', symbol: '◇', section: 'functions', installed: false, available: false, enabled: false, version: null, reason: 'Módulo no instalado (falta Documents/Modules/darkreset.function.neck/module.json).', checks: [], patchID: null },
          { id: 'darkreset.function.magic', title: 'Balas Mágicas', subtitle: '', symbol: '◇', section: 'functions', installed: true, available: true, enabled: false, version: '2.0.0', reason: null, checks: [], patchID: '22222222-2222-2222-2222-222222222222' },
          { id: 'darkreset.function.drag', title: 'Drag Neck', subtitle: '', symbol: '◇', section: 'functions', installed: false, available: false, enabled: false, version: null, reason: 'Módulo no instalado (falta Documents/Modules/darkreset.function.drag/module.json).', checks: [], patchID: null }
        ],
        skin: [
          { id: 'darkreset.skin.changer', title: 'Skin Changer', subtitle: 'Outfits y skins en vivo', symbol: '◈', section: 'skin', installed: true, available: true, enabled: false, version: '1.0.0', reason: null, checks: [], patchID: '33333333-3333-3333-3333-333333333333' }
        ],
        holograms: [
          { id: 'darkreset.hologram.1', title: 'Holograma 1', subtitle: 'Estado independiente', symbol: '◇', section: 'holograms', installed: true, available: true, enabled: false, version: '1.0.0', reason: null, checks: [], patchID: '44444444-4444-4444-4444-444444444444' },
          { id: 'darkreset.hologram.2', title: 'Holograma 2', subtitle: 'Estado independiente', symbol: '✧', section: 'holograms', installed: false, available: false, enabled: false, version: null, reason: 'Módulo no instalado (falta Documents/Modules/darkreset.hologram.2/module.json).', checks: [], patchID: null },
          { id: 'darkreset.hologram.3', title: 'Holograma 3', subtitle: 'Estado independiente', symbol: '◈', section: 'holograms', installed: true, available: true, enabled: true, version: '1.3.0', reason: null, checks: [], patchID: '55555555-5555-5555-5555-555555555555' }
        ]
      },
      patches: [
        {
          id: 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', name: 'Neon FX Pack', author: 'DARK RESET', version: '2026.11.27', schemaVersion: 3,
          state: 'applied', stateLabel: 'Activado', compatible: true, incompatibleReason: null,
          targets: [{ bundleID: 'darkreset.hologram.3', moduleName: 'Holograma 3', relativePath: 'assets/neon.json' }],
          updatedAt: '2026.11.27', isProtected: false, isAuthorCopy: true, backupFiles: 1, hasJournal: true, transactionStatus: 'applied', moduleID: 'darkreset.hologram.3'
        },
        {
          id: 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', name: 'Neon FX 2', author: 'DARK RESET', version: '2026.12.01', schemaVersion: 3,
          state: 'inactive', stateLabel: 'Desactivado', compatible: true, incompatibleReason: null,
          targets: [{ bundleID: 'darkreset.hologram.1', moduleName: 'Holograma 1', relativePath: 'assets/neon.json' }],
          updatedAt: '2026.12.01', isProtected: false, isAuthorCopy: false, backupFiles: 0, hasJournal: false, transactionStatus: null, moduleID: 'darkreset.hologram.1'
        },
        {
          id: 'cccccccc-cccc-cccc-cccc-cccccccccccc', name: 'Paquete ajeno', author: 'X', version: '2026.10.01', schemaVersion: 3,
          state: 'inactive', stateLabel: 'Desactivado', compatible: false,
          incompatibleReason: 'Destino no autorizado: com.other.app. DARK RESET solo aplica parches sobre sus propios módulos (no toca archivos de terceros).',
          targets: [{ bundleID: 'com.other.app', moduleName: 'com.other.app', relativePath: 'Library/Preferences/com.other.app.plist' }],
          updatedAt: '2026.10.01', isProtected: false, isAuthorCopy: false, backupFiles: 0, hasJournal: false, transactionStatus: null, moduleID: null
        },
        {
          id: 'dddddddd-dddd-dddd-dddd-dddddddddddd', name: 'Paquete protegido', author: '', version: 'esquema 3', schemaVersion: 3,
          state: 'locked', stateLabel: 'Bloqueado (contraseña)', compatible: false,
          incompatibleReason: 'El paquete está bloqueado con contraseña; desbloquéalo para poder analizarlo.',
          targets: [], updatedAt: '2026.12.20', isProtected: true, isAuthorCopy: false, backupFiles: 0, hasJournal: false, transactionStatus: null, moduleID: null
        }
      ],
      compatibility: [
        { name: 'Motor de parches (.3106)', range: 'Código de 3106 v3.2.12 · objetivo de compilación iOS 16.0+', status: 'untested', detail: 'Sin probar en dispositivo.' },
        { name: 'Módulo: Holograma 1', range: '≥ 16.0 · sin máximo', status: 'declared', detail: 'Rango declarado por el módulo.' }
      ]
    };
  }

  function findModule(id) {
    var sections = state.sections;
    for (var key in sections) {
      for (var i = 0; i < sections[key].length; i++) {
        if (sections[key][i].id === id) return sections[key][i];
      }
    }
    return null;
  }
  function findPatch(id) {
    for (var i = 0; i < state.patches.length; i++) if (state.patches[i].id === id) return state.patches[i];
    return null;
  }

  state = baseState();

  function handle(method, params) {
    if (window.__log) window.__log.push(method);
    switch (method) {
      case 'state.snapshot':
        return { ok: true, data: state };
      case 'settings.set':
        if (typeof params.sounds === 'boolean') state.settings.sounds = params.sounds;
        if (typeof params.language === 'string') state.settings.language = params.language;
        return { ok: true, data: state };
      case 'module.toggle': {
        var mod = findModule(params.id);
        if (!mod) return { ok: false, error: 'Módulo desconocido.' };
        if (!mod.available) return { ok: false, error: mod.title + ': módulo no disponible — ' + mod.reason };
        if (params.on && mod.id === 'darkreset.hologram.1') {
          mod.enabled = true;
          return { ok: true, data: { message: 'Parche "' + mod.title + '" aplicado. Copia de seguridad creada y verificación SHA-256 correcta (1 destino(s)).' } };
        }
        if (params.on && mod.id === 'darkreset.function.magic') {
          return { ok: false, error: 'Módulo "Balas Mágicas" no disponible: El paquete del módulo está protegido con contraseña.' };
        }
        mod.enabled = !!params.on;
        return { ok: true, data: { message: params.on ? 'Módulo aplicado y verificado.' : 'Versión original restaurada y verificada.' } };
      }
      case 'patch.apply': {
        var patch = findPatch(params.id);
        if (!patch) return { ok: false, error: 'Parche no válido.' };
        if (!patch.compatible) return { ok: false, error: patch.incompatibleReason };
        if (patch.state !== 'inactive') return { ok: false, error: 'El parche ya está aplicado.' };
        patch.state = 'applied'; patch.stateLabel = 'Activado'; patch.backupFiles = 1; patch.hasJournal = true; patch.transactionStatus = 'applied';
        return { ok: true, data: { message: 'Parche "' + patch.name + '" aplicado. Copia de seguridad creada y verificación SHA-256 correcta (1 destino(s)).' } };
      }
      case 'patch.restore': {
        var target = findPatch(params.id);
        if (!target) return { ok: false, error: 'Parche no válido.' };
        if (target.state !== 'applied' && target.state !== 'prepared') return { ok: false, error: 'Este parche no está aplicado; no hay nada que restaurar.' };
        if (!params.force && target.state === 'applied') {
          return { ok: false, error: 'Los destinos cambiaron desde que se aplicó el parche (x). Usa "Restaurar de todos modos" para volver igualmente a la versión original.' };
        }
        target.state = 'inactive'; target.stateLabel = 'Desactivado'; target.transactionStatus = 'restored';
        return { ok: true, data: { message: 'Versión original restaurada y verificada (1 destino(s)).' } };
      }
      case 'patch.verify': {
        var verifyPatch = findPatch(params.id);
        if (!verifyPatch) return { ok: false, error: 'Parche no válido.' };
        if (!verifyPatch.hasJournal) {
          return { ok: true, data: { ok: true, summary: 'Sin transacciones registradas para este parche.', state: 'none', transactionID: null, checkedAt: '2026-12-26T00:00:00Z', targets: [] } };
        }
        var applied = verifyPatch.state === 'applied';
        return { ok: true, data: {
          ok: true,
          summary: applied ? 'Integridad correcta: 1 destino(s) coinciden con el estado "parche aplicado".' : 'Integridad correcta: 1 destino(s) coinciden con el estado "versión original restaurada".',
          state: applied ? 'applied' : 'restored', transactionID: 'tx-1', checkedAt: '2026-12-26T00:00:00Z',
          targets: verifyPatch.targets.map(function (t) {
            return { bundleID: t.bundleID, moduleName: t.moduleName, relativePath: t.relativePath, expected: applied ? 'contenido aplicado' : 'versión original', expectedSHA256: 'aa', actualSHA256: 'aa', exists: true, ok: true, detail: applied ? 'Huella SHA-256 correcta (contenido aplicado).' : 'Huella SHA-256 correcta (versión original).' };
          })
        } };
      }
      case 'patch.import':
        return { ok: true, data: { message: 'Paquete importado: "Demo Patch" (1 regla(s)).' } };
      case 'patch.unlock':
        if (params.password === 'secreto') {
          var locked = findPatch(params.id);
          if (locked) { locked.state = 'inactive'; locked.stateLabel = 'Desactivado'; locked.compatible = true; locked.name = 'Paquete desbloqueado'; }
          return { ok: true, data: { message: 'Paquete desbloqueado. Ya puedes analizarlo y aplicarlo.' } };
        }
        return { ok: false, error: 'Contraseña incorrecta o paquete dañado.' };
      case 'diag.run':
        return { ok: true, data: { rows: [
          { name: 'Contenedor escribible', value: 'Sí (Documents)', ok: true },
          { name: 'Módulos autorizados', value: '4 de 8 disponibles', ok: true },
          { name: 'Firma de la app', value: 'Firma con entitlement válido', ok: true }
        ] } };
      default:
        return { ok: false, error: 'Acción no soportada: ' + method };
    }
  }

  window.webkit = {
    messageHandlers: {
      darkreset: {
        postMessage: function (payload) {
          pendingCalls.push(payload);
          var result;
          try { result = handle(payload.method, payload.params || {}); }
          catch (error) { result = { ok: false, error: String(error) }; }
          window.setTimeout(function () {
            window.__drResolve(payload.id, JSON.stringify(result));
          }, 0);
        }
      }
    }
  };
})();
`;

function serve() {
  const types = { '.html': 'text/html', '.css': 'text/css', '.js': 'application/javascript', '.png': 'image/png' };
  return new Promise((resolve) => {
    const server = http.createServer((req, res) => {
      const urlPath = decodeURIComponent(req.url.split('?')[0]);
      const name = urlPath === '/' ? '/index.html' : urlPath;
      if (name === '/favicon.ico') {
        res.writeHead(204);
        res.end();
        return;
      }
      const file = path.join(WEB, name);
      if (!file.startsWith(WEB) || !fs.existsSync(file)) {
        console.log('  [server 404]', name);
        res.writeHead(404);
        res.end('not found');
        return;
      }
      res.writeHead(200, { 'Content-Type': types[path.extname(file)] || 'application/octet-stream' });
      fs.createReadStream(file).pipe(res);
    });
    server.listen(0, '127.0.0.1', () => resolve(server));
  });
}

const failures = [];
function check(condition, message) {
  if (condition) {
    console.log('  ok  -', message);
  } else {
    console.log('  FAIL -', message);
    failures.push(message);
  }
}

async function run() {
  const server = await serve();
  const port = server.address().port;
  const executablePath = process.env.CHROMIUM_BIN || (fs.existsSync('/usr/local/bin/chromium') ? '/usr/local/bin/chromium' : undefined);
  const browser = await chromium.launch({ executablePath, args: ['--no-sandbox'] });
  const page = await browser.newPage({ viewport: { width: 390, height: 844 } });

  const consoleErrors = [];
  page.on('pageerror', (e) => consoleErrors.push('pageerror: ' + e.message));
  page.on('console', (msg) => { if (msg.type() === 'error') consoleErrors.push('console: ' + msg.text()); });

  await page.addInitScript(MOCK_NATIVE);
  await page.addInitScript(readBridgeScript());
  await page.addInitScript(() => { window.__log = []; });

  // Diálogo de confirmación (restaurar de todos modos)
  let dialogMessages = [];
  page.on('dialog', async (dialog) => {
    dialogMessages.push(dialog.message());
    await dialog.accept();
  });

  await page.goto(`http://127.0.0.1:${port}/index.html`);
  await page.waitForSelector('#functionsList .function-row', { state: 'attached' });

  console.log('\n[1] Inicio y navegación');
  check((await page.textContent('#pageTitleText')).trim() === 'Inicio', 'título inicial Inicio');
  check(await page.locator('#home .menu-card').count() === 4, 'Inicio tiene 4 tarjetas (Funciones, Skin, Hologramas, Patch Manager)');
  check((await page.textContent('#homeVersion')).includes('v1.0.0'), 'versión de la app en el hero');

  await page.click('.tab[data-view="functions"]');
  await page.waitForSelector('#functions.active');
  check((await page.textContent('#pageTitleText')).trim() === 'Funciones', 'tab Funciones cambia título');
  check(await page.locator('#functionsList .function-row').count() === 4, '4 filas de funciones');

  console.log('\n[2] Funciones: módulos disponibles / no disponibles');
  const fnRow = (id) => page.locator('#functionsList .function-row:has([data-module-id="' + id + '"])');
  const headRow = fnRow('darkreset.function.head');
  check((await headRow.locator('button').textContent()).trim() === 'Desactivar', 'Head arranca activado (muestra Desactivar)');
  const neckRow = fnRow('darkreset.function.neck');
  check(await neckRow.locator('button').isDisabled(), 'Neck no disponible: botón bloqueado');
  check((await neckRow.locator('button').textContent()).trim() === 'No disponible', 'Neck muestra "No disponible"');
  check((await neckRow.locator('.module-state').textContent()).includes('Módulo no instalado'), 'Neck indica la razón real');

  await headRow.locator('button').click();
  await page.waitForTimeout(120);
  check((await fnRow('darkreset.function.head').locator('button').textContent()).trim() === 'Activar', 'Head se desactiva al pulsar');
  check((await page.textContent('#toast')).includes('restaurada'), 'toast muestra el resultado del módulo');

  // Error real de módulo disponible pero paquete protegido
  const magicRow = fnRow('darkreset.function.magic');
  await magicRow.locator('button').click();
  await page.waitForTimeout(120);
  check((await page.textContent('#toast')).includes('protegido con contraseña'), 'error de módulo se muestra en el toast');

  console.log('\n[3] Hologramas independientes');
  await page.click('.tab[data-view="holograms"]');
  await page.waitForSelector('#holograms.active');
  check(await page.locator('#hologramsList .hologram-row').count() === 3, '3 espacios de holograma');
  const holoRow = (id) => page.locator('#hologramsList .hologram-row:has([data-module-id="' + id + '"])');
  const holo1 = holoRow('darkreset.hologram.1');
  const holo2 = holoRow('darkreset.hologram.2');
  const holo3 = holoRow('darkreset.hologram.3');
  check(await holo2.locator('button').isDisabled(), 'Holograma 2 no disponible: botón bloqueado');
  check((await holo3.locator('button').textContent()).trim() === 'Desactivar', 'Holograma 3 arranca activado');
  await holo1.locator('button').click();
  await page.waitForTimeout(150);
  check((await holoRow('darkreset.hologram.1').locator('button').textContent()).trim() === 'Desactivar', 'Holograma 1 se activa');
  check((await holoRow('darkreset.hologram.3').locator('button').textContent()).trim() === 'Desactivar', 'Holograma 3 sigue activado (independiente)');
  check(await holoRow('darkreset.hologram.2').locator('button').isDisabled(), 'Holograma 2 sigue bloqueado');

  console.log('\n[4] Skin Changer');
  await page.click('.tab[data-view="skin"]');
  await page.waitForSelector('#skin.active');
  const skinRow = page.locator('#skinList .function-row:has([data-module-id="darkreset.skin.changer"])');
  check((await skinRow.locator('button').textContent()).trim() === 'Activar', 'Skin Changer disponible y Desactivado');
  await skinRow.locator('button').click();
  await page.waitForTimeout(120);
  check((await skinRow.locator('button').textContent()).trim() === 'Desactivar', 'Skin Changer se activa');

  console.log('\n[5] Patch Manager');
  await page.click('.tab[data-view="patches"]');
  await page.waitForSelector('#patches.active');
  check(await page.locator('#patchList .patch-card').count() === 4, '4 parches en la lista');
  check((await page.locator('#patchList .patch-card', { hasText: 'Neon FX Pack' }).locator('.chip').textContent()).trim() === 'Activado', 'estado Activado en chip');
  check((await page.locator('#patchList .patch-card', { hasText: 'Paquete ajeno' }).locator('.chip').textContent()).trim() === 'Incompatible', 'chip Incompatible para destino no autorizado');

  // Seleccionar parche inactivo y aplicarlo
  await page.locator('#patchList .patch-card', { hasText: 'Neon FX 2' }).locator('.patch-select').click();
  await page.waitForTimeout(60);
  check((await page.textContent('#patchDetail h3')).includes('Neon FX 2'), 'detalle del parche seleccionado');
  check((await page.textContent('#patchDetail')).includes('Compatible: solo afecta a módulos autorizados'), 'mensaje de compatibilidad');
  await page.locator('#patchDetail [data-action="apply-patch"]').click();
  await page.waitForTimeout(250);
  check((await page.locator('#patchList .patch-card', { hasText: 'Neon FX 2' }).locator('.chip').textContent()).trim() === 'Activado', 'aplicar cambia el estado a Activado');
  check((await page.textContent('#toast')).includes('aplicado'), 'toast de aplicar');
  check((await page.textContent('#patchDetail')).includes('Verificación de integridad'), 'se muestra la verificación tras aplicar');
  check((await page.textContent('#patchDetail .verify-result')).includes('Integridad correcta'), 'resultado de verificación correcto');

  // Restaurar (primera vez pide confirmación por destinos cambiados)
  await page.locator('#patchDetail [data-action="restore-patch"]').click();
  await page.waitForTimeout(300);
  check(dialogMessages.length === 1, 'restaurar con destinos cambiados pide confirmación');
  check(/Restaurar de todos modos/i.test(dialogMessages[0] || ''), 'el diálogo explica que hay que restaurar de todos modos');
  check((await page.locator('#patchList .patch-card', { hasText: 'Neon FX 2' }).locator('.chip').textContent()).trim() === 'Desactivado', 'restaurar cambia el estado a Desactivado');
  check((await page.textContent('#patchDetail .verify-result')).includes('versión original restaurada'), 'verificación tras restaurar');

  // Parche incompatible: aplicar deshabilitado y razón visible
  await page.locator('#patchList .patch-card', { hasText: 'Paquete ajeno' }).locator('.patch-select').click();
  await page.waitForTimeout(60);
  check(await page.locator('#patchDetail [data-action="apply-patch"]').isDisabled(), 'aplicar bloqueado para parche incompatible');
  check((await page.textContent('#patchDetail .patch-warning')).includes('Destino no autorizado: com.other.app'), 'razón de incompatibilidad visible');

  // Parche bloqueado: desbloquear con contraseña
  await page.locator('#patchList .patch-card', { hasText: 'Paquete protegido' }).locator('.patch-select').click();
  await page.waitForTimeout(60);
  check(await page.locator('#patchDetail [data-action="unlock-patch"]').count() === 1, 'botón Desbloquear para paquete bloqueado');
  await page.locator('#patchDetail [data-action="unlock-patch"]').click();
  await page.waitForSelector('#passwordModal:not([hidden])');
  await page.fill('#passwordInput', 'mal');
  await page.click('#passwordModal .modal-actions .activate:not(.ghost)');
  await page.waitForTimeout(150);
  check((await page.textContent('#toast')).includes('Contraseña incorrecta'), 'contraseña incorrecta muestra error');
  await page.locator('#patchList .patch-card', { hasText: 'Paquete protegido' }).locator('.patch-select').click();
  await page.locator('#patchDetail [data-action="unlock-patch"]').click();
  await page.waitForSelector('#passwordModal:not([hidden])');
  await page.fill('#passwordInput', 'secreto');
  await page.click('#passwordModal .modal-actions .activate:not(.ghost)');
  await page.waitForTimeout(250);
  check((await page.textContent('#toast')).includes('desbloqueado'), 'contraseña correcta desbloquea el paquete');
  check(await page.locator('#patchList .patch-card', { hasText: 'Paquete desbloqueado' }).count() === 1, 'la lista se refresca tras desbloquear');

  // Importar
  await page.click('#importBtn');
  await page.waitForTimeout(150);
  check((await page.textContent('#toast')).includes('Paquete importado'), 'botón Importar .3106 llama al puente');

  console.log('\n[6] Ajustes');
  await page.click('#gearBtn');
  await page.waitForSelector('#settings.active');
  check((await page.textContent('#settings .settings-head h2')).trim() === 'Ajustes', 'engranaje abre Ajustes');
  check(await page.locator('#languageCard .language-option').count() === 2, 'solo los idiomas implementados (es, en)');
  check((await page.textContent('#deviceCard')).includes('iPhone16,2'), 'datos reales del dispositivo en Ajustes');
  check((await page.textContent('#compatCard')).includes('No probado en dispositivo'), 'compatibilidad sin probar se indica como tal');

  await page.locator('#languageCard [data-language="en"]').click();
  await page.waitForTimeout(150);
  check((await page.textContent('#pageTitleText')).trim() === 'Settings', 'cambio a inglés traduce el título');
  check((await page.textContent('.tab[data-view="home"]')).trim() === 'Home', 'cambio a inglés traduce las pestañas');

  const soundsBefore = await page.isChecked('#soundsToggle');
  await page.locator('#settings .switch i').click();
  await page.waitForTimeout(120);
  check(await page.isChecked('#soundsToggle') !== soundsBefore, 'interruptor de sonido cambia y persiste');
  const log = await page.evaluate(() => window.__log);
  check(log.filter((m) => m === 'settings.set').length >= 2, 'settings.set se invoca para idioma y sonido');

  // Diagnóstico
  await page.click('.diagnostic-row');
  await page.waitForTimeout(150);
  check(await page.locator('#diagResult .diag-row').count() === 3, 'diagnóstico muestra filas reales');

  await page.locator('.done-btn').click();
  await page.waitForTimeout(80);
  check(await page.locator('#patches.active').count() === 1, 'Listo vuelve a la sección anterior');

  console.log('\n[7] Sin desbordamiento horizontal (iPhone / iPad)');
  for (const vp of [{ width: 390, height: 844 }, { width: 820, height: 1180 }, { width: 320, height: 568 }]) {
    await page.setViewportSize(vp);
    for (const view of ['home', 'functions', 'skin', 'holograms', 'patches']) {
      await page.evaluate((v) => window.show(v), view);
      await page.waitForTimeout(30);
      const metrics = await page.evaluate(() => {
        const nav = document.querySelector('.bottom').getBoundingClientRect();
        return {
          overflow: document.documentElement.scrollWidth - window.innerWidth,
          navLeft: nav.left,
          navRight: nav.right
        };
      });
      check(metrics.overflow <= 1, `sin scroll horizontal en ${view} @${vp.width}px`);
      check(metrics.navLeft >= -1 && metrics.navRight <= vp.width + 1, `barra inferior dentro de pantalla en ${view} @${vp.width}px`);
    }
  }
  await page.setViewportSize({ width: 390, height: 844 });

  console.log('\n[8] Sin errores de JS');
  check(consoleErrors.length === 0, 'sin errores de consola: ' + (consoleErrors.join(' | ') || 'ninguno'));

  await browser.close();
  server.close();

  if (failures.length) {
    console.log('\nUI_TEST_FAIL (' + failures.length + ')');
    process.exit(1);
  }
  console.log('\nUI_TEST_OK');
}

run().catch((error) => {
  console.error('UI_TEST_ERROR', error);
  process.exit(1);
});
