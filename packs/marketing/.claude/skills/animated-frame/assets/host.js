/*
 * Plays an animated frame on a real page, for a site without a framework. Load film.js, then this file.
 *
 *   FILMHOST.attach(element, 'myapp', { lang: 'en', theme: 'light', load: () => import('./films/myapp.js') })
 *
 * The film is fetched (through `load`, when given) as its frame comes near the screen. It plays only
 * while the frame is on screen and the page is visible, stops where it is otherwise and goes on from
 * there, and shows its `still` moment under prefers-reduced-motion. The frame is decorative: describe
 * the product beside it, in the page's own text. A framework port keeps these same rules (contract.md).
 */
(() => {
   const root = typeof globalThis !== 'undefined' ? globalThis : window;
   // A frame that comes late, after a stall, moves the film no further than this.
   const LONGEST_STEP = 0.1;

   const attach = (element, id, { lang, theme = 'light', load, margin = '200px' } = {}) => {
      const reduced = root.matchMedia ? root.matchMedia('(prefers-reduced-motion: reduce)') : { matches: false };
      let player = null;
      let time = 0;
      let onScreen = false;
      let request = 0;
      let last = 0;
      let gone = false;

      const stop = () => { if (request) cancelAnimationFrame(request); request = 0; };
      const step = (now) => {
         time += Math.min(LONGEST_STEP, Math.max(0, now - last) / 1000);
         last = now;
         player.seek(time);
         request = requestAnimationFrame(step);
      };
      const update = () => {
         if (!player) return;
         if (reduced.matches) { stop(); player.seek(player.film.still || 0); return; }
         if (onScreen && !document.hidden) {
            if (!request) { last = performance.now(); player.seek(time); request = requestAnimationFrame(step); }
         } else stop();
      };
      const start = () => {
         Promise.resolve(load ? load() : null).then(() => {
            if (gone) return;
            player = root.FILM.mount(id, element, { lang, theme });
            update();
         });
      };

      const near = new IntersectionObserver((entries) => {
         if (entries.some((e) => e.isIntersecting)) { near.disconnect(); start(); }
      }, { rootMargin: margin });
      const seen = new IntersectionObserver((entries) => { onScreen = entries[entries.length - 1].isIntersecting; update(); });
      near.observe(element);
      seen.observe(element);
      document.addEventListener('visibilitychange', update);
      if (reduced.addEventListener) reduced.addEventListener('change', update);

      return {
         destroy: () => {
            gone = true; stop(); near.disconnect(); seen.disconnect();
            document.removeEventListener('visibilitychange', update);
            if (reduced.removeEventListener) reduced.removeEventListener('change', update);
            if (player) player.destroy();
         },
      };
   };

   root.FILMHOST = { attach };
})();
