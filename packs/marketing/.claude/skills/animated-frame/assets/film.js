/*
 * The player every animated frame shares. A film draws a moment of its loop from that moment alone:
 * no timer, no CSS animation or transition, no clock, no random. So it can be paused, scrubbed both
 * ways, pictured at any moment, and exported frame by frame. The page (or the host) owns the time.
 *
 * A film is registered as FILMS.<id> = {
 *   width, height   the size it is drawn at, in pixels (16:10 unless the destination says otherwise)
 *   seconds         length of the loop: the picture at `seconds` is the one at 0
 *   still           the moment shown under reduced motion, and in share images
 *   langs           the languages it is written in, the first one the default (['en'])
 *   beats           [{ at, name }]: the story's steps, marked on the viewer's scrubber
 *   camera          [{ at, x, y, zoom }]: where a narrow frame looks (centre, in drawn pixels)
 *   html({ lang, id, theme })        the markup, with data-ref on every element that moves
 *   play(refs, stage, { lang, theme }) returns (t) => void, which draws the moment t, in seconds
 * }
 * The format, the rules, and the checks: the animated-frame skill's contract.md.
 * Loaded as a plain script, or imported for its side effect: either way it sets globalThis.FILM and FILMS.
 */
(() => {
   const root = typeof globalThis !== 'undefined' ? globalThis : window;
   root.FILMS = root.FILMS || {};

   // -- Numbers --
   const clamp = (v, low = 0, high = 1) => Math.min(high, Math.max(low, v));
   const lerp = (a, b, k) => a + (b - a) * k;
   const ease = {
      linear: (k) => k,
      out: (k) => 1 - (1 - k) ** 3,
      in: (k) => k ** 3,
      inOut: (k) => (k < 0.5 ? 4 * k ** 3 : 1 - (-2 * k + 2) ** 3 / 2),
      back: (k) => 1 + 2.4 * (k - 1) ** 3 + 1.4 * (k - 1) ** 2,
   };
   /** A fixed number between 0 and 1 for an index: the film's only randomness. */
   const hash = (i) => {
      const v = Math.sin(i * 127.1 + 311.7) * 43758.5453;
      return v - Math.floor(v);
   };
   /** How far t is between two moments, 0 to 1. */
   const span = (t, from, to, curve = ease.out) => curve(clamp((t - from) / (to - from)));
   /** 1 while something is there: it comes at `on` and starts to leave at `off`. */
   const hold = (t, on, off, come = 0.2, go = 0.14) => span(t, on, on + come) * (1 - span(t, off, off + go, ease.linear));
   /** The part of a text typed so far. */
   const typed = (text, t, at, perSecond = 14) => [...text].slice(0, Math.max(0, Math.floor((t - at) * perSecond))).join('');
   /** Where a hand on a mouse is. Keys are [arrives at, x, y]; it waits, then travels, longer for longer ways. */
   const travel = (keys, t) => {
      let [, x, y] = keys[0];
      for (let i = 1; i < keys.length; i += 1) {
         const [at, nx, ny] = keys[i];
         const time = Math.min(at - keys[i - 1][0], clamp(Math.hypot(nx - x, ny - y) / 700, 0.28, 0.85));
         if (t < at) {
            const k = span(t, at - time, at, ease.inOut);
            return [lerp(x, nx, k), lerp(y, ny, k)];
         }
         [x, y] = [nx, ny];
      }
      return [x, y];
   };
   /** The hand while it holds something: from one place to another in exactly the time given. */
   const drag = ([x, y], [nx, ny], from, to) => (t) => {
      const k = span(t, from, to, ease.inOut);
      return [lerp(x, nx, k), lerp(y, ny, k)];
   };
   /** How far a button is pressed at t, 0 to 1, for a list of clicks. */
   const press = (t, clicks) => Math.max(0, ...clicks.map((at) => (t > at - 0.08 && t < at + 0.16 ? 1 - Math.abs(t - at - 0.04) / 0.12 : 0)));

   // -- Writing to the picture: only what changed, so a still part costs nothing --
   const written = new WeakMap();
   const set = (el, styles) => {
      let last = written.get(el);
      if (!last) { last = {}; written.set(el, last); }
      for (const [key, value] of Object.entries(styles)) {
         if (last[key] === value) continue;
         last[key] = value;
         if (key.startsWith('--')) el.style.setProperty(key, value); else el.style[key] = value;
      }
   };
   const text = (el, value) => { if (el.textContent !== value) el.textContent = value; };
   const flag = (el, name, on) => { if (el.classList.contains(name) !== Boolean(on)) el.classList.toggle(name, Boolean(on)); };
   /** Fades and moves in one go; at 0 the element is out of the picture. */
   const show = (el, amount, { x = 0, y = 0, scale = 1 } = {}) => set(el, {
      visibility: amount <= 0.001 ? 'hidden' : 'visible',
      opacity: String(+amount.toFixed(3)),
      transform: `translate(${+x.toFixed(2)}px, ${+y.toFixed(2)}px) scale(${+scale.toFixed(4)})`,
   });
   const POINTER = '<svg class="film-pointer" data-ref="pointer" viewBox="0 0 20 28" width="20" height="28" aria-hidden="true"><path d="M2 2v19l4.6-4.3 3.1 7.3 3.3-1.4-3.1-7.1h6.3z" fill="#fff" stroke="#111" stroke-width="1.5" stroke-linejoin="round"/></svg>';
   /** Puts the pointer where the hand is, dipping on each click. */
   const point = (el, keys, t, clicks = []) => {
      const [x, y] = travel(keys, t);
      set(el, { transform: `translate(${x.toFixed(1)}px, ${y.toFixed(1)}px) scale(${(1 - press(t, clicks) * 0.14).toFixed(3)})` });
   };

   // -- The player --
   const NARROW = 480;
   const CAMERA_MOVE = 0.8;
   const look = (film, t) => {
      const keys = film.camera || [];
      let now = keys[0] || { x: film.width / 2, y: film.height / 2, zoom: 1 };
      keys.forEach((key, i) => {
         if (!i || t < key.at) return;
         const k = span(t, key.at, key.at + CAMERA_MOVE, ease.inOut);
         now = { x: lerp(now.x, key.x, k), y: lerp(now.y, key.y, k), zoom: lerp(now.zoom, key.zoom, k) };
      });
      return now;
   };

   /**
    * Draws a film in a host element, whose width it follows. Options: lang, theme ('light' or 'dark',
    * set as the class "dark" on the frame), close (false keeps the whole picture in a narrow frame).
    * Returns { film, seek(t), now(), destroy() }.
    */
   const mount = (id, host, { lang, theme = 'light', close = true } = {}) => {
      const film = root.FILMS[id];
      if (!film) throw new Error(`no film "${id}": load ${id}.js after film.js`);
      const language = lang && (!film.langs || film.langs.includes(lang)) ? lang : (film.langs || ['en'])[0];
      const frame = document.createElement('div');
      frame.className = 'film-frame' + (theme === 'dark' ? ' dark' : '');
      frame.style.aspectRatio = `${film.width} / ${film.height}`;
      frame.innerHTML = `<div class="film-stage film-${id}" style="width:${film.width}px;height:${film.height}px" aria-hidden="true">${film.html({ lang: language, id, theme })}</div>`;
      host.replaceChildren(frame);
      const stage = frame.firstElementChild;
      const refs = {};
      stage.querySelectorAll('[data-ref]').forEach((el) => { refs[el.dataset.ref] = el; });
      const draw = film.play(refs, stage, { lang: language, theme });
      let at = 0;
      let width = 0;
      let height = 0;
      const seek = (t) => {
         at = ((t % film.seconds) + film.seconds) % film.seconds;
         draw(at);
         const scale = width / film.width || 1;
         const drawnHeight = (height || film.height * scale) / scale;
         const view = close && width < NARROW ? look(film, at) : { x: film.width / 2, y: drawnHeight / 2, zoom: 1 };
         // The camera stops at the edges of the picture.
         const halfW = film.width / view.zoom / 2;
         const halfH = drawnHeight / view.zoom / 2;
         const x = clamp(view.x, halfW, film.width - halfW);
         const y = clamp(view.y, halfH, Math.max(halfH, film.height - halfH));
         const zoom = scale * view.zoom;
         set(stage, { transform: `translate(${((halfW - x) * zoom).toFixed(2)}px, ${((halfH - y) * zoom).toFixed(2)}px) scale(${zoom.toFixed(5)})` });
      };
      const fit = () => { width = frame.clientWidth; height = frame.clientHeight; seek(at); };
      const watch = typeof ResizeObserver !== 'undefined' ? new ResizeObserver(fit) : null;
      if (watch) watch.observe(frame);
      fit();
      return { film, lang: language, seek, now: () => at, destroy: () => { if (watch) watch.disconnect(); frame.remove(); } };
   };

   root.FILM = { clamp, lerp, ease, hash, span, hold, typed, travel, drag, press, set, text, flag, show, point, POINTER, NARROW, mount };
})();
