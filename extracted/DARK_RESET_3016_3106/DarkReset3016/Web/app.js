/* DARK RESET · interfaz (3016) sobre lógica nativa (módulos 3106) */
(function () {
  'use strict';

  var I18N = {
    es: {
      'title.home': 'Inicio',
      'title.functions': 'Funciones',
      'title.skin': 'Skin Changer',
      'title.holograms': 'Hologramas',
      'title.patches': 'Patch Manager',
      'title.settings': 'Ajustes',
      'nav.home': 'Inicio',
      'nav.functions': 'Funciones',
      'nav.skin': 'Skin',
      'nav.holograms': 'Holo',
      'nav.patches': 'Patches',
      'home.sub': 'Panel iOS · DARK RESET',
      'menu.functions': 'Funciones',
      'menu.functionsSub': 'Head · Neck · Balas Mágicas · Drag Neck',
      'menu.skinSub': 'Outfits y skins en vivo',
      'menu.holograms': 'Hologramas',
      'menu.hologramsSub': 'Activa o desactiva tus hologramas',
      'menu.patches': 'Patch Manager',
      'menu.patchesSub': 'Módulos autorizados · paquetes .3106',
      'functions.note': 'Cada función solo se puede activar si su módulo está instalado y es compatible en este dispositivo.',
      'skin.sub': 'Outfits y skins en vivo',
      'skin.note': 'El estado mostrado sale del paquete del módulo y de la transacción aplicada, no de un interruptor simulado.',
      'holograms.title': 'Hologramas',
      'holograms.sub': 'Tres espacios independientes: cada uno tiene su propio botón y su propio estado.',
      'holograms.note': 'Si un módulo no está disponible en el dispositivo se indica aquí y el botón queda bloqueado; nunca se muestra como activado.',
      'module.active': 'Activado',
      'module.inactive': 'Desactivado · módulo listo',
      'module.unavailable': 'No disponible',
      'button.activate': 'Activar',
      'button.deactivate': 'Desactivar',
      'button.unavailable': 'No disponible',
      'patches.sub': 'Módulos autorizados · paquetes .3106',
      'patches.import': 'Importar .3106',
      'patches.note': 'Los parches solo se aplican sobre módulos propios de DARK RESET, con copia de seguridad previa y verificación SHA-256. Nunca se tocan archivos de otras apps.',
      'patches.empty': 'No hay paquetes .3106 en la biblioteca. Usa «Importar .3106»; los paquetes que incluyen los módulos se registran automáticamente.',
      'patch.select': 'Seleccionar',
      'patch.selected': 'Seleccionado',
      'patch.state.applied': 'Activado',
      'patch.state.inactive': 'Desactivado',
      'patch.state.prepared': 'Aplicación interrumpida',
      'patch.state.locked': 'Bloqueado',
      'patch.state.incompatible': 'Incompatible',
      'patch.field.version': 'Versión',
      'patch.field.author': 'Autor',
      'patch.field.state': 'Estado',
      'patch.field.schema': 'Esquema del paquete',
      'patch.field.backups': 'Copias de seguridad',
      'patch.field.updated': 'Actualizado',
      'patch.field.targets': 'Destinos',
      'patch.compat.ok': 'Compatible: solo afecta a módulos autorizados de DARK RESET.',
      'patch.compat.bad': 'No compatible',
      'patch.action.apply': 'Aplicar parche compatible',
      'patch.action.restore': 'Restaurar versión original',
      'patch.action.verify': 'Verificar integridad',
      'patch.action.unlock': 'Desbloquear',
      'patch.confirmForce': 'Los destinos cambiaron después de aplicar el parche. ¿Restaurar de todos modos la versión original?',
      'patch.verify.title': 'Verificación de integridad',
      'patch.tx.state': 'Transacción',
      'patch.noTargets': 'Sin destinos declarados.',
      'settings.done': 'Listo',
      'settings.title': 'Ajustes',
      'settings.language': 'Idioma',
      'settings.sounds': 'Sonidos de interfaz',
      'settings.soundsLabel': 'Sonidos de interfaz',
      'settings.soundsNote': 'Reproduce tonos cortos al interactuar. Se guarda en las preferencias de la app.',
      'settings.device': 'Dispositivo',
      'device.model': 'Modelo',
      'device.ios': 'Versión de iOS',
      'device.build': 'Compilación de iOS',
      'device.arch': 'Arquitectura',
      'device.signing': 'Firma',
      'device.engine': 'Motor',
      'device.app': 'App',
      'device.simulator': 'Simulador',
      'settings.compat': 'Compatibilidad declarada',
      'compat.status.untested': 'No probado en dispositivo',
      'compat.status.declared': 'Declarado por el módulo',
      'compat.status.unavailable': 'No disponible',
      'settings.compatNote': 'Solo se muestra lo que declara cada módulo o lo que se ha comprobado en esta app. Si algo no se ha probado en dispositivo, se indica como tal.',
      'settings.diag': 'Diagnóstico',
      'settings.diagButton': 'Diagnóstico Sandbox',
      'settings.diagNote': 'Comprobaciones reales del contenedor de la app, la biblioteca de parches y la firma.',
      'diag.done': 'Diagnóstico completado.',
      'modal.unlockTitle': 'Desbloquear paquete',
      'modal.unlockText': 'Este paquete .3106 está protegido con contraseña. Introduce la contraseña para poder analizarlo y aplicarlo.',
      'modal.cancel': 'Cancelar',
      'modal.unlock': 'Desbloquear',
      'lang.es': 'Español',
      'lang.en': 'English',
      'msg.done': 'Hecho.',
      'msg.noBridge': 'Esta interfaz necesita la app DARK RESET para funcionar.',
      'settings.version': 'Versión {0} (build {1})',
      'settings.versionShort': 'Versión {0}'
    },
    en: {
      'title.home': 'Home',
      'title.functions': 'Functions',
      'title.skin': 'Skin Changer',
      'title.holograms': 'Holograms',
      'title.patches': 'Patch Manager',
      'title.settings': 'Settings',
      'nav.home': 'Home',
      'nav.functions': 'Functions',
      'nav.skin': 'Skin',
      'nav.holograms': 'Holo',
      'nav.patches': 'Patches',
      'home.sub': 'iOS panel · DARK RESET',
      'menu.functions': 'Functions',
      'menu.functionsSub': 'Head · Neck · Magic Bullets · Drag Neck',
      'menu.skinSub': 'Live outfits and skins',
      'menu.holograms': 'Holograms',
      'menu.hologramsSub': 'Turn your holograms on or off',
      'menu.patches': 'Patch Manager',
      'menu.patchesSub': 'Authorized modules · .3106 packages',
      'functions.note': 'A function can only be enabled when its module is installed and compatible on this device.',
      'skin.sub': 'Live outfits and skins',
      'skin.note': 'The state shown comes from the module package and the applied transaction, not from a simulated switch.',
      'holograms.title': 'Holograms',
      'holograms.sub': 'Three independent slots: each one has its own button and its own state.',
      'holograms.note': 'If a module is not available on the device it is stated here and the button stays locked; it is never shown as active.',
      'module.active': 'Active',
      'module.inactive': 'Inactive · module ready',
      'module.unavailable': 'Unavailable',
      'button.activate': 'Enable',
      'button.deactivate': 'Disable',
      'button.unavailable': 'Unavailable',
      'patches.sub': 'Authorized modules · .3106 packages',
      'patches.import': 'Import .3106',
      'patches.note': 'Patches only apply to DARK RESET\'s own modules, with a backup taken first and SHA-256 verification. Files from other apps are never touched.',
      'patches.empty': 'No .3106 packages in the library. Use “Import .3106”; packages bundled inside modules are registered automatically.',
      'patch.select': 'Select',
      'patch.selected': 'Selected',
      'patch.state.applied': 'Active',
      'patch.state.inactive': 'Inactive',
      'patch.state.prepared': 'Interrupted apply',
      'patch.state.locked': 'Locked',
      'patch.state.incompatible': 'Incompatible',
      'patch.field.version': 'Version',
      'patch.field.author': 'Author',
      'patch.field.state': 'State',
      'patch.field.schema': 'Package schema',
      'patch.field.backups': 'Backups',
      'patch.field.updated': 'Updated',
      'patch.field.targets': 'Targets',
      'patch.compat.ok': 'Compatible: only affects authorized DARK RESET modules.',
      'patch.compat.bad': 'Incompatible',
      'patch.action.apply': 'Apply compatible patch',
      'patch.action.restore': 'Restore original version',
      'patch.action.verify': 'Verify integrity',
      'patch.action.unlock': 'Unlock',
      'patch.confirmForce': 'Targets changed after the patch was applied. Restore the original version anyway?',
      'patch.verify.title': 'Integrity verification',
      'patch.tx.state': 'Transaction',
      'patch.noTargets': 'No targets declared.',
      'settings.done': 'Done',
      'settings.title': 'Settings',
      'settings.language': 'Language',
      'settings.sounds': 'Interface sounds',
      'settings.soundsLabel': 'Interface sounds',
      'settings.soundsNote': 'Plays short tones when you interact. Saved in the app preferences.',
      'settings.device': 'Device',
      'device.model': 'Model',
      'device.ios': 'iOS version',
      'device.build': 'iOS build',
      'device.arch': 'Architecture',
      'device.signing': 'Signing',
      'device.engine': 'Engine',
      'device.app': 'App',
      'device.simulator': 'Simulator',
      'settings.compat': 'Declared compatibility',
      'compat.status.untested': 'Not tested on device',
      'compat.status.declared': 'Declared by module',
      'compat.status.unavailable': 'Unavailable',
      'settings.compatNote': 'Only what each module declares or what this app has checked is shown. Anything not tested on a device is marked as such.',
      'settings.diag': 'Diagnostics',
      'settings.diagButton': 'Sandbox diagnostics',
      'settings.diagNote': 'Real checks of the app container, the patch library and the code signature.',
      'diag.done': 'Diagnostics completed.',
      'modal.unlockTitle': 'Unlock package',
      'modal.unlockText': 'This .3106 package is password protected. Enter the password to inspect and apply it.',
      'modal.cancel': 'Cancel',
      'modal.unlock': 'Unlock',
      'lang.es': 'Español',
      'lang.en': 'English',
      'msg.done': 'Done.',
      'msg.noBridge': 'This interface needs the DARK RESET app to work.',
      'settings.version': 'Version {0} (build {1})',
      'settings.versionShort': 'Version {0}'
    }
  };

  var ICON_FUNCTION = '<svg viewBox="0 0 24 24"><circle cx="12" cy="12" r="7.5"/><path d="M12 2v5M12 17v5M2 12h5M17 12h5"/></svg>';

  var state = null;
  var busy = false;
  var currentView = 'home';
  var previousView = 'home';
  var selectedPatchId = null;
  var verifyResult = null;
  var diagRows = null;
  var unlockTargetId = null;
  var audioContext = null;
  var toastTimer = null;

  // ---------- utilidades ----------

  function t(key) {
    var lang = (state && state.settings && state.settings.language) || 'es';
    var table = I18N[lang] || I18N.es;
    if (table[key]) return table[key];
    if (I18N.es[key]) return I18N.es[key];
    return key;
  }

  function esc(value) {
    return String(value == null ? '' : value)
      .replace(/&/g, '&amp;')
      .replace(/</g, '&lt;')
      .replace(/>/g, '&gt;')
      .replace(/"/g, '&quot;')
      .replace(/'/g, '&#39;');
  }

  function format(template, values) {
    return template.replace(/\{(\d+)\}/g, function (match, index) {
      return values[index] != null ? values[index] : match;
    });
  }

  function showToast(message, isError) {
    var toast = document.getElementById('toast');
    if (!toast) return;
    toast.textContent = message || '';
    toast.classList.toggle('error', !!isError);
    toast.classList.add('show');
    if (toastTimer) window.clearTimeout(toastTimer);
    toastTimer = window.setTimeout(function () {
      toast.classList.remove('show');
    }, 4200);
  }

  function playTick() {
    if (!state || !state.settings || !state.settings.sounds) return;
    try {
      var Ctx = window.AudioContext || window.webkitAudioContext;
      if (!Ctx) return;
      if (!audioContext) audioContext = new Ctx();
      if (audioContext.state === 'suspended') audioContext.resume();
      var osc = audioContext.createOscillator();
      var gain = audioContext.createGain();
      osc.type = 'sine';
      osc.frequency.value = 880;
      gain.gain.setValueAtTime(0.0001, audioContext.currentTime);
      gain.gain.exponentialRampToValueAtTime(0.05, audioContext.currentTime + 0.01);
      gain.gain.exponentialRampToValueAtTime(0.0001, audioContext.currentTime + 0.08);
      osc.connect(gain);
      gain.connect(audioContext.destination);
      osc.start();
      osc.stop(audioContext.currentTime + 0.09);
    } catch (error) {
      /* el sonido es opcional */
    }
  }

  async function call(method, params) {
    if (!window.__drCall) {
      throw new Error(t('msg.noBridge'));
    }
    return window.__drCall(method, params || {});
  }

  // ---------- estado ----------

  async function refresh() {
    try {
      state = await call('state.snapshot', {});
      render();
    } catch (error) {
      showToast(error && error.message ? error.message : String(error), true);
    }
  }

  // ---------- navegación ----------

  function show(view) {
    if (view === 'settings') {
      openSettings();
      return;
    }
    currentView = view;
    document.body.classList.remove('settings-open');
    document.querySelectorAll('.view').forEach(function (node) {
      node.classList.toggle('active', node.id === view);
    });
    document.querySelectorAll('.tab').forEach(function (tab) {
      tab.classList.toggle('active', tab.dataset.view === view);
    });
    var titleNode = document.getElementById('pageTitleText');
    if (titleNode) titleNode.textContent = t('title.' + view);
    playTick();
    window.scrollTo(0, 0);
  }

  function openSettings() {
    if (currentView !== 'settings') previousView = currentView;
    currentView = 'settings';
    document.body.classList.add('settings-open');
    document.querySelectorAll('.view').forEach(function (node) {
      node.classList.toggle('active', node.id === 'settings');
    });
    document.querySelectorAll('.tab').forEach(function (tab) {
      tab.classList.remove('active');
    });
    var titleNode = document.getElementById('pageTitleText');
    if (titleNode) titleNode.textContent = t('title.settings');
    playTick();
    window.scrollTo(0, 0);
    render();
  }

  function closeSettings() {
    document.body.classList.remove('settings-open');
    show(previousView && previousView !== 'settings' ? previousView : 'home');
  }

  // ---------- render: módulos ----------

  function stateClass(module) {
    if (!module.available) return 'bad';
    return module.enabled ? 'ok' : '';
  }

  function stateText(module) {
    if (!module.available) {
      var reason = module.reason ? ' · ' + module.reason : '';
      return t('module.unavailable') + reason;
    }
    return module.enabled ? t('module.active') : t('module.inactive');
  }

  function buttonHTML(module) {
    var disabled = busy || !module.available ? ' disabled' : '';
    var label;
    var cls;
    if (!module.available) {
      label = t('button.unavailable');
      cls = 'activate';
    } else if (module.enabled) {
      label = t('button.deactivate');
      cls = 'activate on';
    } else {
      label = t('button.activate');
      cls = 'activate';
    }
    var next = module.enabled ? 'false' : 'true';
    return '<button class="' + cls + '" type="button"' + disabled
      + ' data-action="toggle-module" data-module-id="' + esc(module.id)
      + '" data-on="' + next + '">' + esc(label) + '</button>';
  }

  function renderFunctions() {
    var list = document.getElementById('functionsList');
    if (!list) return;
    var modules = (state.sections && state.sections.functions) || [];
    list.innerHTML = modules.map(function (module) {
      return '<div class="function-row">'
        + '<div class="small-icon">' + ICON_FUNCTION + '</div>'
        + '<div class="module-copy"><b>' + esc(module.title) + '</b>'
        + '<span class="module-state ' + stateClass(module) + '">' + esc(stateText(module)) + '</span></div>'
        + buttonHTML(module)
        + '</div>';
    }).join('');
  }

  function renderHolograms() {
    var list = document.getElementById('hologramsList');
    if (!list) return;
    var modules = (state.sections && state.sections.holograms) || [];
    list.innerHTML = modules.map(function (module) {
      return '<div class="hologram-row">'
        + '<div class="hologram-symbol">' + esc(module.symbol || '◇') + '</div>'
        + '<div class="module-copy"><b>' + esc(module.title) + '</b>'
        + '<span class="module-state ' + stateClass(module) + '">' + esc(stateText(module)) + '</span></div>'
        + buttonHTML(module).replace('class="activate', 'class="activate hologram-toggle')
        + '</div>';
    }).join('');
  }

  function renderSkin() {
    var list = document.getElementById('skinList');
    if (!list) return;
    var modules = (state.sections && state.sections.skin) || [];
    list.innerHTML = modules.map(function (module) {
      return '<div class="function-row">'
        + '<div class="small-icon">' + ICON_FUNCTION + '</div>'
        + '<div class="module-copy"><b>' + esc(module.title) + '</b>'
        + '<span class="module-state ' + stateClass(module) + '">' + esc(stateText(module)) + '</span></div>'
        + buttonHTML(module)
        + '</div>';
    }).join('');
  }

  // ---------- render: patch manager ----------

  function patchById(id) {
    var items = (state && state.patches) || [];
    for (var i = 0; i < items.length; i++) {
      if (items[i].id === id) return items[i];
    }
    return null;
  }

  function patchChip(item) {
    if (item.state === 'locked') {
      return '<span class="chip locked">' + esc(t('patch.state.locked')) + '</span>';
    }
    if (!item.compatible) {
      return '<span class="chip incompatible">' + esc(t('patch.state.incompatible')) + '</span>';
    }
    var key = 'patch.state.' + item.state;
    var label = t(key);
    if (label === key) label = item.stateLabel || item.state;
    return '<span class="chip ' + esc(item.state) + '">' + esc(label) + '</span>';
  }

  function renderPatches() {
    var list = document.getElementById('patchList');
    if (!list) return;
    var items = (state && state.patches) || [];
    if (!selectedPatchId || !patchById(selectedPatchId)) {
      selectedPatchId = items.length ? items[0].id : null;
      verifyResult = null;
    }
    if (!items.length) {
      list.innerHTML = '<div class="patch-empty">' + esc(t('patches.empty')) + '</div>';
    } else {
      list.innerHTML = items.map(function (item) {
        var selected = item.id === selectedPatchId;
        return '<div class="patch-card' + (selected ? ' selected' : '') + '">'
          + '<div class="patch-main">'
          + '<div class="patch-name">' + esc(item.name) + '</div>'
          + '<div class="patch-meta">v' + esc(item.version)
          + (item.author ? ' · ' + esc(item.author) : '')
          + ' · ' + esc((item.targets || []).length) + ' ' + esc(t('patch.field.targets').toLowerCase())
          + '</div>'
          + patchChip(item)
          + '</div>'
          + '<button class="patch-select" type="button" data-action="select-patch" data-patch-id="' + esc(item.id) + '">'
          + esc(selected ? t('patch.selected') : t('patch.select'))
          + '</button>'
          + '</div>';
      }).join('');
    }
    renderPatchDetail();
  }

  function renderPatchDetail() {
    var container = document.getElementById('patchDetail');
    if (!container) return;
    var item = patchById(selectedPatchId);
    if (!item) {
      container.hidden = true;
      container.innerHTML = '';
      return;
    }
    container.hidden = false;

    var targets = item.targets || [];
    var targetsHTML = targets.length
      ? '<ul class="patch-targets">' + targets.map(function (target) {
          return '<li>' + esc(target.moduleName) + ' · ' + esc(target.relativePath) + '</li>';
        }).join('') + '</ul>'
      : '<p class="patch-meta">' + esc(t('patch.noTargets')) + '</p>';

    var compatHTML = item.compatible
      ? '<p class="patch-ok">' + esc(t('patch.compat.ok')) + '</p>'
      : '<p class="patch-warning">' + esc(item.incompatibleReason || t('patch.compat.bad')) + '</p>';

    var actions = '';
    if (item.state === 'locked') {
      actions = '<button class="activate" type="button" data-action="unlock-patch" data-patch-id="' + esc(item.id) + '"'
        + (busy ? ' disabled' : '') + '>' + esc(t('patch.action.unlock')) + '</button>';
    } else {
      var applyDisabled = busy || !item.compatible || item.state !== 'inactive';
      var restoreDisabled = busy || (item.state !== 'applied' && item.state !== 'prepared');
      actions = '<button class="activate" type="button" data-action="apply-patch" data-patch-id="' + esc(item.id) + '"'
        + (applyDisabled ? ' disabled' : '') + '>' + esc(t('patch.action.apply')) + '</button>'
        + '<button class="activate ghost" type="button" data-action="restore-patch" data-patch-id="' + esc(item.id) + '"'
        + (restoreDisabled ? ' disabled' : '') + '>' + esc(t('patch.action.restore')) + '</button>'
        + '<button class="activate ghost" type="button" data-action="verify-patch" data-patch-id="' + esc(item.id) + '"'
        + (busy ? ' disabled' : '') + '>' + esc(t('patch.action.verify')) + '</button>';
    }

    var verifyHTML = '';
    if (verifyResult && verifyResult.id === item.id) {
      var rows = (verifyResult.targets || []).map(function (target) {
        return '<div class="verify-row ' + (target.ok ? 'ok' : 'bad') + '">'
          + '<span class="verify-icon">' + (target.ok ? '✓' : '✗') + '</span>'
          + '<span><b>' + esc(target.moduleName) + ' · ' + esc(target.relativePath) + '</b><br>'
          + esc(target.detail) + '</span>'
          + '</div>';
      }).join('');
      verifyHTML = '<div class="verify-result">'
        + '<p class="patch-meta"><b>' + esc(t('patch.verify.title')) + ':</b> ' + esc(verifyResult.summary) + '</p>'
        + rows
        + '</div>';
    }

    container.innerHTML = '<h3>' + esc(item.name) + '</h3>'
      + '<dl class="patch-grid">'
      + '<dt>' + esc(t('patch.field.version')) + '</dt><dd>' + esc(item.version) + '</dd>'
      + (item.author ? '<dt>' + esc(t('patch.field.author')) + '</dt><dd>' + esc(item.author) + '</dd>' : '')
      + '<dt>' + esc(t('patch.field.state')) + '</dt><dd>' + esc(patchStateText(item)) + '</dd>'
      + '<dt>' + esc(t('patch.field.schema')) + '</dt><dd>.3106 · ' + esc(item.schemaVersion) + '</dd>'
      + '<dt>' + esc(t('patch.field.backups')) + '</dt><dd>' + esc(item.backupFiles) + '</dd>'
      + '<dt>' + esc(t('patch.field.updated')) + '</dt><dd>' + esc(item.updatedAt) + '</dd>'
      + (item.transactionStatus ? '<dt>' + esc(t('patch.tx.state')) + '</dt><dd>' + esc(item.transactionStatus) + '</dd>' : '')
      + '</dl>'
      + '<p class="patch-meta"><b>' + esc(t('patch.field.targets')) + ':</b></p>'
      + targetsHTML
      + compatHTML
      + '<div class="patch-actions">' + actions + '</div>'
      + verifyHTML;
  }

  function patchStateText(item) {
    if (item.state === 'locked') return t('patch.state.locked');
    var key = 'patch.state.' + item.state;
    var label = t(key);
    return label === key ? (item.stateLabel || item.state) : label;
  }

  // ---------- render: ajustes ----------

  function renderSettings() {
    document.documentElement.lang = state.settings.language;

    var langCard = document.getElementById('languageCard');
    if (langCard) {
      var languages = state.settings.languages || ['es', 'en'];
      langCard.innerHTML = languages.map(function (code) {
        var selected = code === state.settings.language;
        return '<button class="language-option' + (selected ? ' selected' : '') + '" type="button"'
          + ' data-action="set-language" data-language="' + esc(code) + '">'
          + '<em style="font-style:normal">' + esc(t('lang.' + code)) + '</em>'
          + '<span>✓</span></button>';
      }).join('');
    }

    var sounds = document.getElementById('soundsToggle');
    if (sounds) sounds.checked = !!state.settings.sounds;

    var deviceCard = document.getElementById('deviceCard');
    if (deviceCard) {
      var d = state.device;
      var signingClass = d.signing.status === 'ok' ? 'compatible' : (d.signing.status === 'warning' ? 'warn' : '');
      deviceCard.innerHTML = ''
        + infoRow(t('device.model'), d.model, '')
        + infoRow(t('device.ios'), d.iosVersion, '')
        + infoRow(t('device.build'), d.iosBuild, '')
        + infoRow(t('device.arch'), d.arch + (d.simulator ? ' · ' + t('device.simulator') : ''), '')
        + infoRow(t('device.app'), format(t('settings.version'), [state.app.version, state.app.build]), '')
        + infoRow(t('device.engine'), '3016 + 3106', '')
        + infoRow(t('device.signing'), d.signing.message, signingClass);
    }

    var compatCard = document.getElementById('compatCard');
    if (compatCard) {
      var rows = state.compatibility || [];
      compatCard.innerHTML = rows.map(function (row) {
        var cls = row.status === 'declared' ? 'compatible' : (row.status === 'unavailable' ? 'bad' : 'warn');
        var statusKey = 'compat.status.' + row.status;
        var statusText = t(statusKey);
        if (statusText === statusKey) statusText = row.status;
        return '<div class="info-row" title="' + esc(row.detail) + '">'
          + '<span>' + esc(row.name) + '<br><small style="color:#8b929b">' + esc(row.range) + '</small></span>'
          + '<em class="' + cls + '">' + esc(statusText) + '</em>'
          + '</div>';
      }).join('');
    }

    var homeVersion = document.getElementById('homeVersion');
    if (homeVersion) homeVersion.textContent = 'v' + state.app.version + ' · 3016 + 3106';
    var settingsVersion = document.getElementById('settingsVersion');
    if (settingsVersion) {
      settingsVersion.textContent = format(t('settings.version'), [state.app.version, state.app.build]);
    }
  }

  function infoRow(name, value, valueClass) {
    return '<div class="info-row"><span>' + esc(name) + '</span>'
      + '<em' + (valueClass ? ' class="' + valueClass + '"' : '') + '>' + esc(value) + '</em></div>';
  }

  function renderDiagnostics() {
    var container = document.getElementById('diagResult');
    if (!container) return;
    if (!diagRows) {
      container.hidden = true;
      container.innerHTML = '';
      return;
    }
    container.hidden = false;
    container.innerHTML = diagRows.map(function (row) {
      return '<div class="diag-row ' + (row.ok ? 'ok' : 'bad') + '">'
        + '<span class="diag-dot">' + (row.ok ? '✓' : '✗') + '</span>'
        + '<span><span class="diag-name">' + esc(row.name) + '</span><br>'
        + '<span class="diag-value">' + esc(row.value) + '</span></span>'
        + '</div>';
    }).join('');
  }

  function render() {
    if (!state) return;
    applyStaticTranslations();
    renderFunctions();
    renderHolograms();
    renderSkin();
    renderPatches();
    renderSettings();
    renderDiagnostics();
    var titleNode = document.getElementById('pageTitleText');
    if (titleNode) titleNode.textContent = t('title.' + currentView);
  }

  function applyStaticTranslations() {
    document.querySelectorAll('[data-i18n]').forEach(function (node) {
      var key = node.getAttribute('data-i18n');
      var value = t(key);
      if (value !== key) node.textContent = value;
    });
  }

  // ---------- acciones ----------

  async function toggleModule(id, on) {
    if (busy) return;
    busy = true;
    playTick();
    render();
    try {
      var res = await call('module.toggle', { id: id, on: on });
      showToast(res && res.message ? res.message : t('msg.done'));
    } catch (error) {
      showToast(error && error.message ? error.message : String(error), true);
    }
    busy = false;
    await refresh();
  }

  function selectPatch(id) {
    selectedPatchId = id;
    verifyResult = null;
    playTick();
    renderPatches();
  }

  async function applyPatch(id) {
    if (busy) return;
    busy = true;
    playTick();
    renderPatchDetail();
    var ok = false;
    try {
      var res = await call('patch.apply', { id: id });
      showToast(res && res.message ? res.message : t('msg.done'));
      ok = true;
    } catch (error) {
      showToast(error && error.message ? error.message : String(error), true);
    }
    busy = false;
    await refresh();
    if (ok) await verifyPatch(id, true);
  }

  async function restorePatch(id, force) {
    if (busy) return;
    busy = true;
    playTick();
    renderPatchDetail();
    var ok = false;
    var retry = false;
    try {
      var res = await call('patch.restore', { id: id, force: !!force });
      showToast(res && res.message ? res.message : t('msg.done'));
      ok = true;
    } catch (error) {
      var message = error && error.message ? error.message : String(error);
      if (!force && /cambiaron|Restaurar de todos modos/i.test(message)) {
        retry = window.confirm(t('patch.confirmForce'));
      } else {
        showToast(message, true);
      }
    }
    busy = false;
    if (retry) {
      await restorePatch(id, true);
      return;
    }
    await refresh();
    if (ok) await verifyPatch(id, true);
  }

  async function verifyPatch(id, silent) {
    try {
      var result = await call('patch.verify', { id: id });
      result.id = id;
      verifyResult = result;
      if (!silent) showToast(result.summary, !result.ok);
    } catch (error) {
      if (!silent) showToast(error && error.message ? error.message : String(error), true);
    }
    renderPatches();
  }

  async function importPatch() {
    if (busy) return;
    busy = true;
    playTick();
    renderPatches();
    try {
      var res = await call('patch.import', {});
      showToast(res && res.message ? res.message : t('msg.done'));
    } catch (error) {
      showToast(error && error.message ? error.message : String(error), true);
    }
    busy = false;
    await refresh();
  }

  function openPasswordModal(id) {
    unlockTargetId = id;
    var modal = document.getElementById('passwordModal');
    var input = document.getElementById('passwordInput');
    if (!modal || !input) return;
    input.value = '';
    modal.hidden = false;
    window.setTimeout(function () { input.focus(); }, 60);
  }

  function closePasswordModal() {
    var modal = document.getElementById('passwordModal');
    if (modal) modal.hidden = true;
    unlockTargetId = null;
  }

  async function submitPassword() {
    var id = unlockTargetId;
    var input = document.getElementById('passwordInput');
    var password = input ? input.value : '';
    if (!id || !password) {
      showToast(t('modal.unlockText'), true);
      return;
    }
    closePasswordModal();
    busy = true;
    renderPatches();
    try {
      var res = await call('patch.unlock', { id: id, password: password });
      showToast(res && res.message ? res.message : t('msg.done'));
    } catch (error) {
      showToast(error && error.message ? error.message : String(error), true);
    }
    busy = false;
    await refresh();
  }

  async function setLanguage(code) {
    if (!state || code === state.settings.language) return;
    playTick();
    try {
      state = await call('settings.set', { language: code });
      render();
    } catch (error) {
      showToast(error && error.message ? error.message : String(error), true);
    }
  }

  async function setSounds(enabled) {
    playTick();
    try {
      state = await call('settings.set', { sounds: !!enabled });
      render();
    } catch (error) {
      showToast(error && error.message ? error.message : String(error), true);
    }
  }

  async function runDiagnostic() {
    playTick();
    try {
      var res = await call('diag.run', {});
      diagRows = res && res.rows ? res.rows : [];
      renderDiagnostics();
      showToast(t('diag.done'));
    } catch (error) {
      showToast(error && error.message ? error.message : String(error), true);
    }
  }

  // ---------- eventos (delegación) ----------

  document.addEventListener('click', function (event) {
    var target = event.target.closest ? event.target.closest('[data-action]') : null;
    if (!target || target.disabled) return;
    var action = target.getAttribute('data-action');
    switch (action) {
      case 'toggle-module':
        toggleModule(target.getAttribute('data-module-id'), target.getAttribute('data-on') === 'true');
        break;
      case 'select-patch':
        selectPatch(target.getAttribute('data-patch-id'));
        break;
      case 'apply-patch':
        applyPatch(target.getAttribute('data-patch-id'));
        break;
      case 'restore-patch':
        restorePatch(target.getAttribute('data-patch-id'), false);
        break;
      case 'verify-patch':
        verifyPatch(target.getAttribute('data-patch-id'), false);
        break;
      case 'unlock-patch':
        openPasswordModal(target.getAttribute('data-patch-id'));
        break;
      case 'set-language':
        setLanguage(target.getAttribute('data-language'));
        break;
      default:
        break;
    }
  });

  document.addEventListener('keydown', function (event) {
    if (event.key === 'Enter' && unlockTargetId) {
      submitPassword();
    }
    if (event.key === 'Escape' && unlockTargetId) {
      closePasswordModal();
    }
  });

  // Funciones usadas por los atributos onclick del HTML estático
  window.show = show;
  window.openSettings = openSettings;
  window.closeSettings = closeSettings;
  window.importPatch = importPatch;
  window.runDiagnostic = runDiagnostic;
  window.submitPassword = submitPassword;
  window.closePasswordModal = closePasswordModal;
  window.setSounds = setSounds;

  // API expuesta para depuración / pruebas de la interfaz
  window.DarkReset = {
    refresh: refresh,
    show: show,
    openSettings: openSettings,
    closeSettings: closeSettings,
    importPatch: importPatch,
    setLanguage: setLanguage,
    setSounds: setSounds,
    runDiagnostic: runDiagnostic,
    toggleModule: toggleModule,
    selectPatch: selectPatch,
    applyPatch: applyPatch,
    restorePatch: restorePatch,
    verifyPatch: verifyPatch,
    getState: function () { return state; }
  };

  // ---------- arranque ----------

  function init() {
    if (!window.__drCall) {
      showToast(t('msg.noBridge'), true);
      return;
    }
    refresh();
  }

  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', init);
  } else {
    init();
  }
})();
