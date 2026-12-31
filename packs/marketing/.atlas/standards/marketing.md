# Marketing Standards

How the product is shown to people who have not used it yet: screenshots, animations, and the text of a store page or a launch post. Read by the Manager and any agent running the `marketing` skill, by the `ui` and `audience` roles reviewing media, and by anyone changing the README's opening, the website's product images, or a store listing. The project's own facts (where the media lives, how the demo state is set up, which destinations it ships to) live in `.atlas/overview/marketing.md` (section 8). When `.atlas/standards/brand.md` exists, its colors, type, and voice bind everything here.

---

## 1. What an image is for

- **Each image proves one thing.** A feature working, a result the user gets, the moment the product is at its best. Write that one thing before shooting it; it becomes the caption. An image that proves nothing is cut, however good it looks.
- **The sequence tells the story.** The first image is the one most people see alone (the README's top, the first store slot): it shows what the product is for. The next ones each add a reason to try it. Three good images beat eight average ones.
- **Show the product, not an idea of it.** Every capture comes from the real product running. A capture is never retouched to show something the product does not do; a mockup or a concept image is labelled as one.

## 2. The demo state

- **Believable content, in the product's voice.** Real-looking names, numbers, and text that a user of this product would have, never lorem ipsum, "Test 1", or "foo". A list has enough items to look used, not so many it looks crowded.
- **Nobody's real data.** No real customer, colleague, email address, or account; no secret, token, or internal URL anywhere in the frame (the address bar, a terminal prompt, a file path). Names are invented, and checked not to belong to a public figure.
- **The same on every run.** The demo state is seeded by a script or a fixture the project keeps, and the shot list freezes the clock. Anything random (an avatar, a sample) is seeded too.
- **A clean frame.** No debug overlay, no unrelated notification, no half-loaded image, no browser extension, no warning the product shows only in development.
- **Third parties.** Another company's logo or product appears only where the product really integrates with it, as that company's brand rules allow.

## 3. Still images

- **Sharp:** captured at a device pixel ratio of 2, framed at the destination's size.
- **Captions:** seven words or fewer, saying what the user gets ("Every task, one list"), in the brand's voice. A claim is something the product can back: no "fastest" or "best" without a measurement written in `marketing.md` beside it.
- **Light and dark:** the hero exists in both when the product has both, and the destination picks by its own theme where it can (`<picture>` with `prefers-color-scheme` on GitHub and the site).
- **Sizes**, as the destinations asked for them at the time of writing. Check the store's own page at submission, since they change:

| Destination | Size | Notes |
| --- | --- | --- |
| README hero | 1600 x 1000, or the product's own ratio | Committed in the repository, shown at the README's width. |
| GitHub social preview | 1280 x 640 | Set in the repository's settings; nothing important within 40 px of the edges. |
| Open Graph / social card | 1200 x 630 | The site's `og:image`. |
| Google Play screenshots | 16:9 or 9:16, each side 320 to 3840 | Plus the feature graphic, 1024 x 500. |
| Apple App Store, iPhone | 1320 x 2868 (6.9-inch) | Other device sizes as the store asks. |
| Microsoft Store | 1366 x 768 or larger, up to 3840 x 2160 | |

## 4. Animations

- **One action, four to twelve seconds.** It starts and ends on the same calm state, so the loop does not jump, and holds the result long enough to read.
- **Paced for a person:** typing at a readable speed, the pointer moving with purpose, a pause on what matters. Nothing happens faster than a viewer can follow, and nothing waits on a spinner: the demo state makes loading instant.
- **Formats by destination:** a README plays an image file from the repository, not a video, so it gets a GIF, an animated WebP, or an APNG. A website gets MP4 (and WebM where it helps) with a poster image, `muted loop playsinline`, and the poster alone under `prefers-reduced-motion`.
- **Budget:** a README animation under 5 MB, aiming for 2. Shorter, narrower, and fewer colors before a lower quality.
- **An animated frame is drawn, not recorded.** A loop that redraws the product's screen in code, made with the `animated-frame` skill to its `contract.md`: faithful to the product (nothing on screen the product does not have), readable at phone width, decorative on the page. Its exports follow the formats and budget above.
- **A film is not an animation.** A launch, feature, or explainer film is edited and scored, made with the `cinetic-studio` skill from a brief the `marketing` skill writes (its step 9). It follows this standard's demo state, files, and text alternatives (captions for speech), and its music and sound carry the licenses and credits the owner confirmed.

## 5. Text alternatives

Every image and animation has alt text that says what it shows and what it proves ("The task list with a new task added by pressing Enter"), never "screenshot" or the file name. A caption burned into an image is repeated in the alt text.

## 6. Files

- **The shot list is the source.** Every image and animation the product ships is described in the shot list (`shots.json`, format in the `marketing` skill's `shots.md`), and made by its scripts. A change to the product is followed by a rebuild, never by editing an image by hand.
- **Where:** the media folder named in `marketing.md` (`docs/media/` unless the project has a place), committed with the code. The raw captures folder beside it is git-ignored.
- **Names:** `<shot>-<destination>.png` for framed images, `<shot>.<format>` for animations, lowercase with hyphens. A README links images by relative path.
- **The stage** (the page that frames a capture) is the project's own file beside the shot list, designed once with the brand and reused.

## 7. Store pages and launch text

- **The same story as the images.** The short description says what the product does for whom; the feature list matches the screenshots in order.
- **The brand's voice,** its words and the words it avoids (`brand.md`). Plain claims a user can check. No superlatives without a measurement, no comparison with a named competitor.
- **Lengths**, as the stores set them at the time of writing (check at submission): Apple App Store name 30 characters, subtitle 30, promotional text 170, description 4,000, keywords 100; Google Play title 30, short description 80, full description 4,000. Other stores: read their current limits before writing.
- **Where it lives:** in the repository, in the form the release uses (a `fastlane/metadata/` tree, a store's own format, or `docs/store/` as Markdown), one file per field and language, so a change shows in review.

## 8. The project's facts: `.atlas/overview/marketing.md`

Written with the owner the first time the `marketing` skill runs, one short section each:

- **Destinations:** where the product is shown (README, site, stores, social), each with the shots it uses.
- **Media folder and shot list:** their paths.
- **Bringing up the demo state:** the command that starts the product for a capture, the seed or fixture, and how to reset it.
- **The capture route:** a browser page, the front end of a desktop app served alone, a game's capture mode, or window capture, with what it needs.
- **Claims and their measurements,** for any number in a caption or a store text.
- **When to rebuild:** which kinds of change make which shots stale.

## 9. Checklist

- [ ] Each image proves one thing, written as its caption.
- [ ] Every capture comes from the running product, unretouched.
- [ ] The demo state holds no real person's data, no secret, no internal URL, and reads like real use.
- [ ] Captions and store text are in the brand's voice and claim nothing unmeasured.
- [ ] Animations are 4 to 12 seconds, loop cleanly, and fit their budget; the site respects reduced motion.
- [ ] Every image has alt text.
- [ ] Every file is described in the shot list and rebuilds from it.
