# The animated frame contract

An animated frame is a short loop that redraws a product's real screen at work, in code: one small story about what the product is for, sharp at any size, a few kilobytes, in the page's language and theme, readable on a phone. Every builder of a film reads this file. The rules on what a film may show come from `.atlas/standards/marketing.md` (sections 1 and 2); this file says how a film is made.

---

## 1. The files

A film is two files in the frames folder, `<id>.js` and `<id>.css`, beside the shared `film.js`, `film.css`, `viewer.html`, and the project's `site.css`. `assets/example.js` and `example.css` in this skill are a complete film to copy from.

`<id>.js` registers `FILMS.<id>` with the fields the header of `film.js` lists: `width`, `height`, `seconds`, `still`, `langs`, `beats`, `camera`, `html()`, `play()`. Use the helpers from `FILM` (`span`, `hold`, `typed`, `travel`, `drag`, `press`, `point`, `show`, `set`, `text`, `flag`, `hash`) instead of writing your own.

`<id>.css` scopes every rule under `.film-<id>`, with dark rules under `.dark .film-<id>`. Text uses the project's fonts through `site.css` (`var(--film-sans)`, `var(--film-mono)`).

## 2. Time is the only input

- **Everything is a function of `t`.** No CSS animation or transition, no `@keyframes`, no timer, no `requestAnimationFrame`, no `Date`, no `performance.now`, no `Math.random` (use `FILM.hash(index)`). Canvas is allowed, redrawn from `t`.
- **Every property a film writes is written for every `t`.** A style set only inside an `if` stays behind when time moves backwards. Seeking to any moment, forwards, backwards, or by a jump, gives the same picture.
- **The loop closes:** the picture just before `seconds` equals the one at 0.
- **Animate `transform` and `opacity`** where you can. No `filter: blur` or `backdrop-filter` on anything that moves.

## 3. The story and its pace

- **One story, 14 to 20 seconds, 4 or 5 beats,** each named in `beats`. It shows what the product is for, not a tour of its menus.
- **Something moves within the first second.** A result is held 1.2 seconds or more before the next thing.
- **The pointer is a hand:** it waits, then travels (`FILM.point` with keys), and never jumps. It dips on each click. A drag moves in exactly the time given (`FILM.drag`).
- **Typing reads** at about 12 to 16 characters a second (`FILM.typed`).
- **`still`** is the moment that tells the story alone: it shows under reduced motion and in share images.

## 4. Any size, any language

- **Drawn size** 16:10 unless the destination says otherwise (800 x 500 or 1000 x 625). The player scales it to its frame.
- **Smallest text that matters: 12 px drawn.** Text nothing depends on reading (the title printed on an album cover, a legend, a status line in the real UI's own small size) carries `data-small` on its element, and the check leaves it out. Nothing important in the outer 4 percent of the picture.
- **The camera:** under 480 px wide the frame follows the action. Give 4 to 7 keys, zoom 1.7 to 2.4, so the words that matter read at 358 px wide.
- **Every language the page ships in,** in `langs`, the first the default. Words on screen keep their accents (write them as `\u00e9` escapes in the code, so the file stays ASCII). A longer translation must still fit: check each language at each width.
- **Both themes** when the page has them: the same story, each theme's colors from the product.

## 5. Faithful, and nothing invented

- **What is on screen exists:** in the reference captures, the product's source (its components, layouts, and motion values, measured rather than guessed), or its own copy. The report lists anything that had to be guessed.
- **The product's own drawings:** its icons, glyphs, and mark as SVG paths, CSS, or canvas. No network request, no new image file, no web font.
- **Invented content only:** names, documents, and numbers made up for the film, ordinary and in the product's languages. Never real people, brands, music, or books, and never an account or a personal detail (marketing standard section 2).
- **Simplify, never misstate.** A film may leave things out; it may not show a behavior the product does not have.
- **ASCII in code and comments.**

## 6. The checks

`python3 scripts/frames.py check <folder> <id>` runs them; a film is not shown to anyone before they pass.

| Check | Passes when |
| --- | --- |
| Sources | no forbidden API in the `.js`, no animation, transition, keyframes, blur on motion, or remote URL in the `.css` |
| Seeking | forwards, backwards, and jumps give the same picture, in every language, at 900 and 358 px wide |
| Loop | every part seen at the first or last moment is the same at both |
| Motion | something moves in the first second |
| Pointer | never faster than 2500 drawn px per second while it can be seen |
| Text | the smallest visible text without `data-small` is 12 px drawn or more |
| Animations | the browser runs no CSS animation in the film |
| Errors | no script error, no file that fails to load |
| Cost | a moment draws in under 4 ms on this machine, as a warning |

Then look: `sheet` (the whole loop on one page), `strip` (close moments, for jumps and clipping), `shoot` at the phone width (358) for each camera key, and the first and last moments side by side.

## 7. Shipping

- **The player and the film go to the product's site** as they are, or ported to its language (a TypeScript module, say) with the same API and the same rules. `assets/host.js` plays a film on a plain page; a framework port keeps its behavior.
- **The host's rules:** the film loads as its frame comes near the screen, plays only while on screen and while the page is visible, keeps its place when paused, and shows `still` under `prefers-reduced-motion`. A late frame moves the film no more than 0.1 s.
- **It is decorative:** `aria-hidden`, with the product described beside it in the page's own text.
- **Exports from the same source:** a README animation, an MP4, or a share image, drawn frame by frame with `frames.py export`, so no frame is ever dropped.
