/*
 * Example film: a made-up task app, to copy from. One story in four beats: a task is typed in,
 * lands in today's list, is ticked off, and the day's counter answers. Then the screen calms back
 * to its opening state, so the loop closes. Every property written here is written for every t.
 */
(() => {
   const { span, hold, typed, ease, set, text, flag, show, point, POINTER } = FILM;

   const WORDS = {
      en: { app: 'Today', placeholder: 'Add a task', task: 'Call the plumber at 9', list: ['Water the basil', 'Pay the electricity bill', 'Book the train to Lyon'], left: (n) => `${n} left today`, done: 'Done' },
      fr: { app: "Aujourd'hui", placeholder: 'Ajouter une t\u00e2che', task: 'Appeler le plombier \u00e0 9 h', list: ['Arroser le basilic', "Payer la facture d'\u00e9lectricit\u00e9", 'R\u00e9server le train pour Lyon'], left: (n) => `encore ${n} aujourd'hui`, done: 'Fait' },
   };

   // The moments, in seconds. Beats: type (1.0), add (4.4), tick (7.2), counter (8.4); calm back from 11.8.
   const T = { type: 1.0, enter: 4.4, tick: 7.2, count: 8.4, calm: 11.8, end: 14 };
   const ROW = 52;
   // The hand: [arrives at, x, y], in drawn pixels. It rests, then travels; it never jumps.
   const HAND = [[0, 700, 470], [0.85, 300, 132], [5.6, 300, 132], [6.95, 118, 230], [9.2, 118, 230], [10.6, 640, 470], [T.end, 700, 470]];
   const CLICKS = [0.9, 7.2];

   FILMS.example = {
      width: 800,
      height: 500,
      seconds: T.end,
      still: 9.6,
      langs: ['en', 'fr'],
      beats: [{ at: T.type, name: 'Type' }, { at: T.enter, name: 'Add' }, { at: T.tick, name: 'Tick' }, { at: T.count, name: 'Counter' }],
      // Narrow frames follow the action: the field, the new row, the tick, the counter.
      camera: [
         { at: 0, x: 330, y: 150, zoom: 1.8 },
         { at: 4.2, x: 330, y: 220, zoom: 1.8 },
         { at: 6.6, x: 260, y: 240, zoom: 2.0 },
         { at: 8.2, x: 470, y: 170, zoom: 1.7 },
         { at: 11.4, x: 330, y: 150, zoom: 1.8 },
      ],
      html: ({ lang }) => {
         const w = WORDS[lang];
         const rows = w.list.map((label, i) => `<li class="ex-row" data-ref="row${i + 1}"><span class="ex-box"></span><span>${label}</span></li>`).join('');
         return `
            <div class="ex-app">
               <header class="ex-head"><b>${w.app}</b><span class="ex-count" data-ref="count"></span></header>
               <div class="ex-field" data-ref="field"><span data-ref="typing"></span><i data-ref="caret"></i><em data-ref="placeholder">${w.placeholder}</em></div>
               <ul class="ex-list">
                  <li class="ex-row ex-new" data-ref="row0"><span class="ex-box" data-ref="box0"></span><span data-ref="label0">${w.task}</span><span class="ex-done" data-ref="done0">${w.done}</span></li>
                  ${rows}
               </ul>
            </div>
            ${POINTER}`;
      },
      play: (refs, stage, { lang }) => {
         const w = WORDS[lang];
         return (t) => {
            const calm = span(t, T.calm, T.calm + 1.2, ease.inOut);
            // Beat 1: the field takes focus on the click, and the task is typed.
            const focus = hold(t, 0.95, T.enter, 0.15, 0.2);
            set(refs.field, { '--focus': String(+focus.toFixed(3)) });
            const words = t < T.enter ? typed(w.task, t, T.type, 13) : '';
            text(refs.typing, words);
            show(refs.placeholder, words ? 0 : 1);
            show(refs.caret, focus * (Math.floor(t * 2.2) % 2 === 0 || words.length < w.task.length ? 1 : 0));
            // Beat 2: Enter drops the task into the list; the rows below make room.
            const added = span(t, T.enter, T.enter + 0.45) * (1 - calm);
            show(refs.row0, added, { y: (1 - added) * -18 });
            for (let i = 1; i <= 3; i += 1) set(refs[`row${i}`], { transform: `translateY(${(added * ROW).toFixed(2)}px)` });
            // Beat 3: the tick, then the row settles as done.
            const ticked = span(t, T.tick, T.tick + 0.3, ease.back) * (1 - calm);
            set(refs.box0, { '--tick': String(+ticked.toFixed(3)) });
            flag(refs.label0, 'is-done', ticked > 0.5);
            show(refs.done0, span(t, T.tick + 0.25, T.tick + 0.6) * (1 - calm), { x: 0 });
            // Beat 4: the counter answers: one more today, then one less.
            const left = t < T.enter + 0.2 || t >= T.calm + 1.2 ? 3 : t < T.count ? 4 : 3;
            text(refs.count, w.left(left));
            const bump = hold(t, T.count, T.count + 0.5, 0.12, 0.4) + hold(t, T.enter + 0.2, T.enter + 0.6, 0.12, 0.3);
            set(refs.count, { transform: `scale(${(1 + 0.12 * Math.min(1, bump)).toFixed(3)})` });
            point(refs.pointer, HAND, t, CLICKS);
         };
      },
   };
})();
