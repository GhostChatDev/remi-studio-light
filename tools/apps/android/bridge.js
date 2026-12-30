/* Runs in the page of Remi Studio before anything else, inside the Android app only (make.mjs puts it there). Main.java is the other side: RemiNative.
   To the page this is a browser with a Downloads folder. What the web view of Android lacks is put in place here: saving, full screen, turning, the clipboard, the share sheet, silence in the back. */
(function (root) {
  'use strict';
  var native = root.RemiNative, PIECE = 3 * 262144, held = new Map(), inFull = null;
  if (!native) return;

  // Everything is in the app already: no second copy, and no "Put Remi on this device".
  try { Object.defineProperty(Navigator.prototype, 'serviceWorker', { get: function () { return undefined; }, configurable: true }); } catch (e) { console.warn(e); }
  // A link for friends must lead to the website, not into this app.
  document.addEventListener('DOMContentLoaded', function () { if (root.Remi && root.Remi.link) root.Remi.link.home = function () { return root.Remi.sizes && root.Remi.sizes.web || ''; }; look(); });

  // --- saving: every link with "download" ----------------------------------------------------------------------------------------------------
  var make = URL.createObjectURL, drop = URL.revokeObjectURL, click = HTMLAnchorElement.prototype.click;
  URL.createObjectURL = function (thing) { var url = make.call(URL, thing); if (thing instanceof Blob) held.set(url, thing); return url; };
  URL.revokeObjectURL = function (url) { held.delete(url); drop.call(URL, url); };
  function base64(piece) {
    return new Promise(function (fine, bad) { var r = new FileReader(); r.onload = function () { fine(r.result.slice(r.result.indexOf(',') + 1)); }; r.onerror = function () { bad(r.error); }; r.readAsDataURL(piece); });
  }
  /** In pieces, the next one when the last one is written: a whole game has 20 MB, and a phone little room in its head. An empty answer is a good one. */
  function save(name, blob) {
    var id = Date.now().toString(36) + Math.random().toString(36).slice(2, 8);
    return (function next(at) {
      return base64(blob.slice(at, at + PIECE)).then(function (text) {
        var last = at + PIECE >= blob.size, why = native.piece(id, name, text, last);
        if (why) throw new Error(why);
        if (!last) return next(at + PIECE);
      });
    })(0).catch(function (e) { native.drop(id); console.warn(e); });
  }
  function taken(a) {
    if (!a || !a.hasAttribute('download') || !/^(blob|data):/.test(a.href)) return false;
    var name = a.getAttribute('download') || 'remi', blob = held.get(a.href);
    if (blob) save(name, blob); else fetch(a.href).then(function (r) { return r.blob(); }).then(function (b) { save(name, b); }).catch(function (e) { console.warn(e); });
    return true;
  }
  HTMLAnchorElement.prototype.click = function () { if (!taken(this)) click.call(this); };
  document.addEventListener('click', function (e) { var a = e.target && e.target.closest && e.target.closest('a[download]'); if (taken(a)) e.preventDefault(); }, true);

  // The players of the sound are asked for past the usual way of a page. Taken along by hand they come in every web engine.
  if (root.AudioWorklet) {
    var add = AudioWorklet.prototype.addModule;
    AudioWorklet.prototype.addModule = function (url, how) {
      var self = this;
      return fetch(url).then(function (r) { if (!r.ok) throw new Error(url + ' is missing'); return r.text(); }).then(function (code) {
        var own = make.call(URL, new Blob([code], { type: 'text/javascript' }));
        return add.call(self, own, how).finally(function () { drop.call(URL, own); });
      });
    };
  }

  // --- in the back: silence ------------------------------------------------------------------------------------------------------------------
  // The music is mixed on and on also when no picture is drawn any more, and a web view in the back does not promise to stop it.
  var sounds = [], away = !!document.hidden;
  ['AudioContext', 'webkitAudioContext'].forEach(function (name) {
    var Real = root[name]; if (!Real) return;
    root[name] = class extends Real {
      constructor(how) { super(how); sounds.push(this); if (away) super.suspend().catch(function () {}); }
      resume() { return away ? Promise.resolve() : super.resume(); }        // the engine may ask for sound at any time
    };
  });
  /** Main.java says it, and the page notices it too: whichever comes first. The game stands in its pause when the person is back. */
  root.remiAway = function (gone) {
    if (gone === away) return;
    away = gone;
    sounds = sounds.filter(function (s) { return s.state !== 'closed'; });
    sounds.forEach(function (s) { (gone ? s.suspend() : s.resume()).catch(function (e) { console.warn(e); }); });
    if (gone && root.Remi && root.Remi.app && document.body.classList.contains('playing') && root.Remi.app.game().mode === 'play') root.Remi.game.send({ do: 'pause' });
  };
  document.addEventListener('visibilitychange', function () { root.remiAway(!!document.hidden); });

  // --- full screen and turning ---------------------------------------------------------------------------------------------------------------
  function full(el) { if (inFull === el) return; inFull = el; native.full(!!el); if (!el) native.turn(''); document.dispatchEvent(new Event('fullscreenchange', { bubbles: true })); }
  Object.defineProperty(Document.prototype, 'fullscreenElement', { get: function () { return inFull; }, configurable: true });
  Object.defineProperty(Document.prototype, 'fullscreenEnabled', { get: function () { return true; }, configurable: true });
  Element.prototype.requestFullscreen = Element.prototype.webkitRequestFullscreen = function () { full(this); return Promise.resolve(); };
  Document.prototype.exitFullscreen = Document.prototype.webkitExitFullscreen = function () { full(null); return Promise.resolve(); };
  if (root.ScreenOrientation) {
    ScreenOrientation.prototype.lock = function (way) { native.turn(String(way)); return Promise.resolve(); };
    ScreenOrientation.prototype.unlock = function () { native.turn(''); };
  }
  /** The back button. True: something was closed here. False: the app goes to the back, and the game with it. */
  root.remiBack = function () {
    var body = document.body.classList;
    if (inFull) { full(null); return true; }
    if (body.contains('menuOpen') || body.contains('playing')) { (document.activeElement || document.body).dispatchEvent(new KeyboardEvent('keydown', { key: 'Escape', code: 'Escape', bubbles: true, cancelable: true })); return true; }
    return false;
  };

  // --- words out of the app ------------------------------------------------------------------------------------------------------------------
  function put(o, name, how) { try { Object.defineProperty(o, name, { value: how, configurable: true, writable: true }); } catch (e) { console.warn(e); } }
  if (navigator.clipboard) put(navigator.clipboard, 'writeText', function (words) { return native.copy(String(words)) ? Promise.resolve() : Promise.reject(new Error('The phone took no copy')); });
  put(navigator, 'share', function (card) {
    var words = [card.text, card.url].filter(Boolean).join('\n');
    return native.share(String(card.title || ''), words) ? Promise.resolve() : Promise.reject(new Error('That is too long to share'));
  });
  root.open = function (url) { native.open(new URL(url, location.href).href); return null; };

  // --- the bars of the phone take the colour of the page ---------------------------------------------------------------------------------------
  function look() {
    var meta = document.querySelector('meta[name=theme-color]'); if (!meta) return;
    var tell = function () { native.look(meta.content, document.documentElement.dataset.theme === 'dark'); };
    new MutationObserver(tell).observe(meta, { attributes: true }); tell();
  }
})(globalThis);
