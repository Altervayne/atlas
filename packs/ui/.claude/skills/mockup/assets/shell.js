// Mockup shell: the chrome around the app frame. It reads window.MOCKUP from index.html and draws
// the scene and state switcher, the theme and frame-size switches, the controls, the numbered notes,
// the open decisions, and the feedback panel. Nothing here is part of the product, and nothing here
// makes a network request: it runs from file:// by double-click.
//
// The URL opens any view directly: ?scene=<id>&state=<id>&theme=light|dark&frame=<id>&c.<control>=<value>
// (scripts/render.sh uses scene, state and theme). Feedback and decisions are kept in this browser's
// localStorage, per mockup file, and leave it only through "Copy as Markdown" or "Download".
(function () {
  'use strict';

  const config = window.MOCKUP;
  const app = document.querySelector('.app');
  if (!config || !app) {
    document.body.insertAdjacentHTML('afterbegin',
      '<p style="padding:12px;background:#c63c3c;color:#fff">Mockup shell: window.MOCKUP or the .app frame is missing.</p>');
    return;
  }

  const scenes = config.scenes || [];
  const frames = config.frames && config.frames.length ? config.frames : [{ id: 'desktop', label: 'Desktop', width: 1280, height: 800 }];
  const controls = config.controls || [];
  const decisions = config.decisions || [];
  const themes = config.themes || ['light', 'dark'];
  const kinds = ['change', 'question', 'bug', 'like'];
  const storeKey = 'mockup:' + location.pathname;

  // -- Helpers --

  function el(tag, attrs, children) {
    const node = document.createElement(tag);
    for (const [key, value] of Object.entries(attrs || {})) {
      if (value === undefined || value === null || value === false) continue;
      if (key === 'text') node.textContent = value;
      else if (key === 'html') node.innerHTML = value;
      else if (key.startsWith('on')) node.addEventListener(key.slice(2), value);
      else node.setAttribute(key, value === true ? '' : value);
    }
    for (const child of [].concat(children || [])) if (child) node.append(child);
    return node;
  }

  function segmented(className, items, isPressed, onPick) {
    return el('span', { class: className }, items.map((item) =>
      el('button', { type: 'button', 'aria-pressed': String(isPressed(item)), title: item.title, text: item.label, onclick: () => onPick(item) })));
  }

  function loadStore() {
    try { return Object.assign({ feedback: [], decisions: {} }, JSON.parse(localStorage.getItem(storeKey) || '{}')); }
    catch (error) { return { feedback: [], decisions: {} }; }
  }

  function saveStore() {
    try { localStorage.setItem(storeKey, JSON.stringify(store)); }
    catch (error) { status('Could not save in this browser: copy the feedback out before closing.'); }
  }

  function controlDefault(control) {
    if (control.default !== undefined) return String(control.default);
    if (control.type === 'choice') return String(control.options[0].value !== undefined ? control.options[0].value : control.options[0]);
    if (control.type === 'toggle') return 'off';
    if (control.type === 'range') return String(control.min || 0);
    return '';
  }

  function optionsOf(control) {
    return (control.options || []).map((option) => typeof option === 'object' ? option : { value: option, label: option });
  }

  // -- The view: everything that decides what is on screen, mirrored in the URL --

  const params = new URLSearchParams(location.search);
  const view = { scene: scenes[0], state: null, theme: themes[0], frame: frames[0], fit: true, marks: true, highlight: true, tab: 'notes', values: {} };
  view.scene = scenes.find((scene) => scene.id === params.get('scene')) || view.scene;
  view.state = ((view.scene && view.scene.states.find((state) => state.id === params.get('state'))) || (view.scene && view.scene.states[0]) || {}).id;
  if (themes.includes(params.get('theme'))) view.theme = params.get('theme');
  view.frame = frames.find((frame) => frame.id === params.get('frame')) || view.frame;
  for (const control of controls) view.values[control.id] = params.has('c.' + control.id) ? params.get('c.' + control.id) : controlDefault(control);

  const store = loadStore();
  let pinning = null;

  function writeUrl() {
    const next = new URLSearchParams();
    if (view.scene) next.set('scene', view.scene.id);
    if (view.state) next.set('state', view.state);
    next.set('theme', view.theme);
    if (frames.length > 1) next.set('frame', view.frame.id);
    for (const control of controls) if (view.values[control.id] !== controlDefault(control)) next.set('c.' + control.id, view.values[control.id]);
    try { history.replaceState(null, '', '?' + next.toString()); } catch (error) { /* some file:// setups refuse it */ }
  }

  function controlsInScene(scene) {
    return controls.filter((control) => !control.scenes || (scene && control.scenes.includes(scene.id)));
  }

  function describeValues() {
    return controlsInScene(view.scene).map((control) => `${control.id}=${view.values[control.id]}`).join(', ');
  }

  // -- Build the chrome around the existing .app --

  document.body.classList.add('mk');
  const stageHead = el('div', { class: 'mk-scene-head' }, [el('h2'), el('p')]);
  const overlay = el('div', { class: 'mk-overlay' });
  const frameBox = el('div', { class: 'mk-frame-box' });
  const frame = el('div', { class: 'mk-frame' });
  app.replaceWith(el('div', { class: 'mk-layout' }));
  const layout = document.querySelector('.mk-layout');
  frame.append(app, overlay);
  frameBox.append(frame);
  const stage = el('div', { class: 'mk-stage' }, [stageHead, frameBox]);

  const bar = el('div', { class: 'mk-bar' });
  const tabs = el('div', { class: 'mk-tabs', role: 'tablist' });
  const panes = {
    notes: el('div', { class: 'mk-pane' }),
    controls: el('div', { class: 'mk-pane' }),
    decide: el('div', { class: 'mk-pane' }),
    feedback: el('div', { class: 'mk-pane' }),
  };
  const rail = el('aside', { class: 'mk-rail' }, [tabs, ...Object.values(panes)]);
  layout.append(stage, rail);
  document.body.prepend(bar);

  const help = el('div', { class: 'mk-help', hidden: true, onclick: (event) => { if (event.target === help) help.hidden = true; } }, el('div', {}, [
    el('h2', { text: 'Keys' }),
    el('table', { html: [
      ['[ ]', 'previous / next scene'], [', .', 'previous / next state'], ['t', 'switch theme'], ['m', 'note markers on / off'],
      ['p', 'present: hide the chrome'], ['f', 'write feedback'], ['?', 'this help'], ['Esc', 'close, stop pinning'],
    ].map(([keys, what]) => `<tr><td>${keys.split(' ').map((k) => `<kbd>${k}</kbd>`).join(' ')}</td><td>${what}</td></tr>`).join('') }),
  ]));
  document.body.append(help);

  // -- Draw --

  function drawBar() {
    const sceneItems = scenes.map((scene) => ({ id: scene.id, label: scene.label || scene.title.split(' - ')[0], title: scene.title }));
    const stateItems = view.scene ? view.scene.states.map((state) => ({ id: state.id, label: state.label || state.id })) : [];
    bar.replaceChildren(
      el('h1', { text: config.title || 'Mockup' }),
      el('span', { class: 'mk-group' }, [el('span', { class: 'mk-label', text: 'Scene' }),
        segmented('mk-seg', sceneItems, (item) => view.scene && item.id === view.scene.id, (item) => goTo(item.id))]),
      stateItems.length > 1 ? el('span', { class: 'mk-group' }, [el('span', { class: 'mk-label', text: 'State' }),
        segmented('mk-seg', stateItems, (item) => item.id === view.state, (item) => goTo(view.scene.id, item.id))]) : null,
      el('span', { class: 'mk-spacer' }),
      themes.length > 1 ? segmented('mk-seg', themes.map((theme) => ({ id: theme, label: theme[0].toUpperCase() + theme.slice(1) })),
        (item) => item.id === view.theme, (item) => { view.theme = item.id; update(); }) : null,
      frames.length > 1 ? segmented('mk-seg', frames.map((f) => ({ id: f.id, label: f.label || f.id, title: `${f.width} x ${f.height}` })),
        (item) => item.id === view.frame.id, (item) => { view.frame = frames.find((f) => f.id === item.id); update(); }) : null,
      el('button', { class: 'mk-icon', type: 'button', 'aria-pressed': String(!view.fit), title: 'Fit the frame to the window, or show it at 100%',
        text: view.fit ? 'Fit' : '100%', onclick: () => { view.fit = !view.fit; update(); } }),
      el('button', { class: 'mk-icon', type: 'button', 'aria-pressed': String(!view.highlight), title: 'Show or hide the dashed outline on new UI',
        text: view.highlight ? 'New: shown' : 'New: hidden', onclick: () => { view.highlight = !view.highlight; update(); } }),
      el('button', { class: 'mk-icon', type: 'button', title: 'Keys (?)', text: '?', onclick: () => { help.hidden = false; } }),
    );
  }

  function drawTabs() {
    const open = store.feedback.length;
    const undecided = decisions.filter((d) => !(store.decisions[d.id] && store.decisions[d.id].choice)).length;
    const items = [
      ['notes', 'Notes', null],
      controls.length ? ['controls', 'Controls', null] : null,
      decisions.length ? ['decide', 'Decide', undecided || null] : null,
      ['feedback', 'Feedback', open || null],
    ].filter(Boolean);
    if (!items.some(([id]) => id === view.tab)) view.tab = 'notes';
    tabs.replaceChildren(...items.map(([id, label, count]) => el('button', {
      type: 'button', role: 'tab', 'aria-selected': String(view.tab === id),
      onclick: () => { view.tab = id; drawTabs(); },
    }, [label, count ? el('span', { class: 'mk-count', text: String(count) }) : null])));
    for (const [id, pane] of Object.entries(panes)) pane.hidden = id !== view.tab;
  }

  function drawNotes() {
    const scene = view.scene;
    const notes = (scene && scene.notes) || [];
    const marked = new Set([...visibleNoteTargets()].map((node) => node.dataset.note));
    panes.notes.replaceChildren(
      el('h3', { text: 'What this scene settles' }),
      el('p', { text: (scene && scene.question) || '' }),
      el('h3', { text: 'Notes' }),
      notes.length ? el('ol', { class: 'mk-notes' }, notes.map((note, index) => {
        const number = String(index + 1);
        return el('li', {
          class: marked.has(number) ? null : 'loose',
          onmouseenter: () => flash(number), onclick: () => flash(number),
        }, [el('span', { class: 'mk-num', text: number }), el('span', { html: note })]);
      })) : el('p', { class: 'mk-empty', text: 'No notes for this scene.' }),
      el('div', { class: 'mk-legend', html: '<span class="new">new</span><span>everything else exists today</span><span class="simulated">italic: simulated</span>' }),
    );
  }

  function drawControls() {
    const list = controlsInScene(view.scene);
    panes.controls.replaceChildren(
      ...(list.length ? list.map(drawControl) : [el('p', { class: 'mk-empty', text: 'No control applies to this scene.' })]),
      list.length ? el('div', { class: 'mk-row' }, el('button', { class: 'mk-btn', type: 'button', text: 'Reset controls', onclick: () => {
        for (const control of controls) view.values[control.id] = controlDefault(control);
        update();
      } })) : null,
    );
  }

  function drawControl(control) {
    const value = view.values[control.id];
    const set = (next) => { view.values[control.id] = String(next); update(); };
    let input;
    if (control.type === 'choice') {
      input = segmented('mk-choice', optionsOf(control).map((o) => ({ id: String(o.value), label: o.label })), (item) => item.id === value, (item) => set(item.id));
    } else if (control.type === 'toggle') {
      input = segmented('mk-choice', [{ id: 'on', label: 'On' }, { id: 'off', label: 'Off' }], (item) => item.id === value, (item) => set(item.id));
    } else if (control.type === 'range') {
      input = el('input', { type: 'range', min: control.min, max: control.max, step: control.step || 1, value, oninput: (event) => set(event.target.value) });
    } else if (control.type === 'color') {
      input = el('input', { type: 'color', value, oninput: (event) => set(event.target.value) });
    } else {
      input = el('input', { type: 'text', value, oninput: (event) => { view.values[control.id] = event.target.value; applyControls(); writeUrl(); } });
    }
    const shown = control.type === 'range' ? `${value}${control.unit || ''}` : null;
    return el('div', { class: 'mk-control' }, [
      el('span', { class: 'mk-control-label' }, [control.label || control.id, shown ? el('span', { class: 'mk-value', text: shown }) : null]),
      input,
      control.hint ? el('div', { class: 'mk-hint', text: control.hint }) : null,
    ]);
  }

  function drawDecisions() {
    panes.decide.replaceChildren(...decisions.map((decision) => {
      const record = store.decisions[decision.id] || {};
      return el('div', { class: 'mk-decision' + (record.choice ? ' done' : '') }, [
        el('p', { text: decision.question }),
        decision.scene ? el('button', { class: 'mk-link', type: 'button', text: 'Show the scene', onclick: () => goTo(decision.scene, decision.state) }) : null,
        el('div', {}, segmented('mk-choice', optionsOf(decision).map((o) => ({ id: String(o.value), label: o.label })),
          (item) => item.id === record.choice, (item) => {
            store.decisions[decision.id] = Object.assign({}, record, { choice: item.id === record.choice ? '' : item.id });
            saveStore(); drawDecisions(); drawTabs();
          })),
        el('textarea', { rows: 2, placeholder: 'Why, or what would change it (optional)', oninput: (event) => {
          store.decisions[decision.id] = Object.assign({}, store.decisions[decision.id] || {}, { note: event.target.value });
          saveStore();
        } }, record.note ? document.createTextNode(record.note) : null),
      ]);
    }));
  }

  const draft = { kind: 'change', text: '', pin: null };

  function drawFeedback() {
    const kindPicker = segmented('mk-choice', kinds.map((kind) => ({ id: kind, label: kind[0].toUpperCase() + kind.slice(1) })),
      (item) => item.id === draft.kind, (item) => { draft.kind = item.id; drawFeedback(); });
    const box = el('textarea', { id: 'mk-feedback-text', rows: 3, placeholder: 'What should change, and why', oninput: (event) => { draft.text = event.target.value; addButton.disabled = !draft.text.trim(); } });
    box.value = draft.text;
    const addButton = el('button', { class: 'mk-btn primary', type: 'button', text: 'Add', disabled: !draft.text.trim(), onclick: addFeedback });
    const pinButton = el('button', { class: 'mk-btn', type: 'button', 'aria-pressed': String(Boolean(pinning)),
      text: draft.pin ? 'Pinned: ' + draft.pin.target : 'Pin to a spot', onclick: () => { pinning = pinning ? null : 'draft'; update(); } });
    const here = store.feedback.filter((item) => item.scene === (view.scene && view.scene.id) && item.state === view.state);
    const elsewhere = store.feedback.filter((item) => !here.includes(item));
    panes.feedback.replaceChildren(
      el('h3', { text: `On ${view.scene ? view.scene.id : 'this page'} / ${view.state || '-'} / ${view.theme}` }),
      el('div', { class: 'mk-control' }, kindPicker),
      box,
      el('div', { class: 'mk-row', style: 'margin-top:6px' }, [addButton, pinButton,
        draft.pin ? el('button', { class: 'mk-link', type: 'button', text: 'Unpin', onclick: () => { draft.pin = null; drawFeedback(); } }) : null]),
      el('div', { class: 'mk-status', id: 'mk-status' }),
      el('h3', { text: `All feedback (${store.feedback.length})` }),
      store.feedback.length ? el('ul', { class: 'mk-items' }, [...here, ...elsewhere].map(drawItem)) : el('p', { class: 'mk-empty', text: 'Nothing yet. It stays in this browser until you copy it out.' }),
      el('h3', { text: 'Send it' }),
      el('div', { class: 'mk-row' }, [
        el('button', { class: 'mk-btn primary', type: 'button', text: 'Copy as Markdown', onclick: copyMarkdown }),
        el('button', { class: 'mk-btn', type: 'button', text: 'Download .md', onclick: downloadMarkdown }),
        store.feedback.length ? el('button', { class: 'mk-link', type: 'button', text: 'Clear all', onclick: () => {
          if (confirm('Delete all feedback and decisions for this mockup in this browser?')) { store.feedback = []; store.decisions = {}; saveStore(); update(); }
        } }) : null,
      ]),
    );
  }

  function drawItem(item) {
    const isHere = view.scene && item.scene === view.scene.id && item.state === view.state;
    return el('li', { class: 'mk-item' + (isHere ? ' here' : '') }, [
      el('div', { class: 'mk-meta' }, [el('span', { class: 'mk-kind ' + item.kind, text: item.kind }),
        el('span', { text: `F${item.number} - ${item.scene} / ${item.state} / ${item.theme}${item.pin ? ' - pinned' : ''}` })]),
      el('p', { class: 'mk-text', text: item.text }),
      el('div', { class: 'mk-actions' }, [
        isHere ? null : el('button', { class: 'mk-link', type: 'button', text: 'Show', onclick: () => openItem(item) }),
        el('button', { class: 'mk-link', type: 'button', text: 'Delete', onclick: () => {
          store.feedback = store.feedback.filter((other) => other !== item); saveStore(); update();
        } }),
      ]),
    ]);
  }

  // -- Feedback actions --

  function addFeedback() {
    const text = draft.text.trim();
    if (!text) return;
    const number = store.feedback.reduce((max, item) => Math.max(max, item.number || 0), 0) + 1;
    store.feedback.push({
      number, kind: draft.kind, text, scene: view.scene ? view.scene.id : '', state: view.state || '', theme: view.theme,
      frame: view.frame.id, values: describeValues(), pin: draft.pin, at: new Date().toISOString().slice(0, 16).replace('T', ' '),
    });
    draft.text = ''; draft.pin = null; draft.kind = 'change';
    saveStore(); update();
    status(`Added F${number}.`);
  }

  function openItem(item) {
    view.scene = scenes.find((scene) => scene.id === item.scene) || view.scene;
    view.state = item.state;
    if (themes.includes(item.theme)) view.theme = item.theme;
    view.frame = frames.find((f) => f.id === item.frame) || view.frame;
    update();
  }

  function markdown() {
    const lines = [`# Feedback - ${config.title || 'mockup'}`, '', `File: ${decodeURIComponent(location.pathname.split('/').slice(-2).join('/'))}. Exported ${new Date().toISOString().slice(0, 16).replace('T', ' ')}.`, ''];
    if (decisions.length) {
      lines.push('## Decisions', '');
      for (const decision of decisions) {
        const record = store.decisions[decision.id] || {};
        const label = optionsOf(decision).find((o) => String(o.value) === record.choice);
        lines.push(`- **${decision.id}** - ${decision.question} -> ${label ? label.label : '(open)'}${record.note ? ` - "${record.note.trim()}"` : ''}`);
      }
      lines.push('');
    }
    lines.push('## Comments', '');
    if (!store.feedback.length) lines.push('None.');
    for (const item of store.feedback) {
      const where = `${item.scene} / ${item.state} / ${item.theme}${frames.length > 1 ? ' / ' + item.frame : ''}`;
      const pin = item.pin ? ` Pinned at ${item.pin.x}% x ${item.pin.y}% of the frame, on ${item.pin.target}.` : '';
      const values = item.values ? ` Controls: ${item.values}.` : '';
      lines.push(`${item.number}. [${item.kind}] ${where}: ${item.text.replace(/\n+/g, ' ')}${pin}${values}`);
    }
    return lines.join('\n') + '\n';
  }

  function copyMarkdown() {
    const text = markdown();
    const done = () => status('Copied. Paste it to the agent.');
    const fallback = () => {
      const area = el('textarea', { style: 'position:fixed;left:-9999px' });
      area.value = text; document.body.append(area); area.select();
      try { document.execCommand('copy') ? done() : status('Copy was refused: use Download.'); } finally { area.remove(); }
    };
    if (navigator.clipboard && navigator.clipboard.writeText) navigator.clipboard.writeText(text).then(done, fallback);
    else fallback();
  }

  function downloadMarkdown() {
    const name = (location.pathname.split('/').slice(-2, -1)[0] || 'mockup') + '-feedback.md';
    const link = el('a', { href: URL.createObjectURL(new Blob([markdown()], { type: 'text/markdown' })), download: name });
    document.body.append(link); link.click(); link.remove();
    status(`Saved ${name} to your downloads.`);
  }

  function status(text) {
    const node = document.getElementById('mk-status');
    if (node) node.textContent = text;
  }

  // -- The frame: theme, size, scale, controls, markers --

  function applyControls() {
    for (const control of controls) {
      const value = view.values[control.id];
      if (control.css) app.style.setProperty(control.css, value + (control.unit || ''));
      else if (control.type === 'text' && control.bind) document.querySelectorAll(`[data-bind="${control.bind}"]`).forEach((node) => { node.textContent = value; });
      else app.setAttribute('data-' + control.id, value);
    }
  }

  function applyFrame() {
    app.dataset.theme = view.theme;
    app.style.width = view.frame.width + 'px';
    app.style.height = view.frame.height + 'px';
    app.style.maxWidth = 'none';
    const room = frameBox.clientWidth || view.frame.width;
    const scale = view.fit ? Math.min(1, room / view.frame.width) : 1;
    frame.style.transform = scale === 1 ? '' : `scale(${scale})`;
    frame.style.width = view.frame.width + 'px';
    frameBox.style.height = Math.ceil(app.offsetHeight * scale) + 'px';
    frameBox.style.overflowX = view.fit ? 'visible' : 'auto';
    frame.dataset.scale = String(scale);
  }

  function visibleNoteTargets() {
    return [...app.querySelectorAll('[data-note]')].filter((node) => node.offsetParent !== null || node.getClientRects().length);
  }

  function place(node) {
    const scale = Number(frame.dataset.scale) || 1;
    const box = frame.getBoundingClientRect();
    const rect = node.getBoundingClientRect();
    return { x: (rect.left - box.left) / scale, y: (rect.top - box.top) / scale };
  }

  function drawMarkers() {
    overlay.replaceChildren();
    if (!view.marks) return;
    for (const node of visibleNoteTargets()) {
      const at = place(node);
      overlay.append(el('span', { class: 'mk-badge', text: node.dataset.note, style: `left:${at.x}px;top:${at.y}px`,
        onclick: () => { view.tab = 'notes'; drawTabs(); flash(node.dataset.note); } }));
    }
    for (const item of store.feedback) {
      if (!item.pin || !view.scene || item.scene !== view.scene.id || item.state !== view.state) continue;
      overlay.append(el('span', { class: 'mk-badge pin', text: 'F' + item.number, title: item.text,
        style: `left:${item.pin.x}%;top:${item.pin.y}%`, onclick: () => { view.tab = 'feedback'; drawTabs(); } }));
    }
    if (draft.pin) overlay.append(el('span', { class: 'mk-badge pin', text: 'F', style: `left:${draft.pin.x}%;top:${draft.pin.y}%` }));
  }

  function flash(number) {
    for (const node of visibleNoteTargets()) {
      if (node.dataset.note !== number) continue;
      node.classList.add('mk-flash');
      setTimeout(() => node.classList.remove('mk-flash'), 900);
    }
  }

  function describeTarget(node) {
    const named = node.closest('[data-note], [aria-label], button, a, input, label, h1, h2, h3, li, th, td');
    const pick = named && app.contains(named) ? named : node;
    if (pick.dataset && pick.dataset.note) return `note ${pick.dataset.note}`;
    const label = pick.getAttribute('aria-label') || (pick.textContent || '').trim().replace(/\s+/g, ' ').slice(0, 40);
    return `${pick.tagName.toLowerCase()}${label ? ` "${label}"` : ''}`;
  }

  frame.addEventListener('click', (event) => {
    if (!pinning) return;
    event.preventDefault(); event.stopPropagation();
    const box = frame.getBoundingClientRect();
    const x = Math.round(((event.clientX - box.left) / box.width) * 1000) / 10;
    const y = Math.round(((event.clientY - box.top) / box.height) * 1000) / 10;
    // The app ignores clicks while pinning, so the element under the pointer is found by position.
    app.style.pointerEvents = 'auto';
    const under = document.elementsFromPoint(event.clientX, event.clientY).find((node) => app.contains(node)) || app;
    app.style.pointerEvents = '';
    draft.pin = { x, y, target: describeTarget(under) };
    pinning = null;
    view.tab = 'feedback';
    update();
    const box2 = document.getElementById('mk-feedback-text');
    if (box2) box2.focus();
  }, true);

  // -- Navigation and keys --

  function goTo(sceneId, stateId) {
    const scene = scenes.find((s) => s.id === sceneId);
    if (!scene) return;
    view.scene = scene;
    view.state = (scene.states.find((s) => s.id === stateId) || scene.states[0]).id;
    update();
  }

  function step(list, current, delta) {
    const index = list.indexOf(current);
    return list[(index + delta + list.length) % list.length];
  }

  document.addEventListener('keydown', (event) => {
    if (event.key === 'Escape') { help.hidden = true; if (pinning) { pinning = null; update(); } return; }
    const typing = event.target.closest && event.target.closest('input, textarea, select, [contenteditable]');
    if (typing || event.ctrlKey || event.metaKey || event.altKey) return;
    const sceneIds = scenes.map((s) => s.id);
    const stateIds = view.scene ? view.scene.states.map((s) => s.id) : [];
    const keys = {
      '[': () => goTo(step(sceneIds, view.scene.id, -1)),
      ']': () => goTo(step(sceneIds, view.scene.id, 1)),
      ',': () => goTo(view.scene.id, step(stateIds, view.state, -1)),
      '.': () => goTo(view.scene.id, step(stateIds, view.state, 1)),
      't': () => { view.theme = step(themes, view.theme, 1); update(); },
      'm': () => { view.marks = !view.marks; update(); },
      'p': () => document.body.classList.toggle('mk-present'),
      'f': () => { view.tab = 'feedback'; drawTabs(); const box = document.getElementById('mk-feedback-text'); if (box) box.focus(); },
      '?': () => { help.hidden = !help.hidden; },
    };
    if (keys[event.key] && (scenes.length || !'[],.'.includes(event.key))) { event.preventDefault(); keys[event.key](); }
  });

  // -- Update everything from the view --

  function update() {
    document.querySelectorAll('[data-scene]').forEach((node) => node.classList.toggle('on', Boolean(view.scene) && node.dataset.scene === view.scene.id));
    if (view.scene) {
      document.querySelectorAll(`[data-scene="${view.scene.id}"] [data-state]`).forEach((node) => node.classList.toggle('on', node.dataset.state === view.state));
    }
    document.body.classList.toggle('mk-plain', !view.highlight);
    document.body.classList.toggle('mk-pinning', Boolean(pinning));
    stageHead.firstChild.textContent = view.scene ? view.scene.title : '';
    stageHead.lastChild.textContent = view.scene ? view.scene.question || '' : '';
    applyControls();
    applyFrame();
    drawBar(); drawTabs(); drawNotes(); drawControls(); drawDecisions(); drawFeedback();
    drawMarkers();
    writeUrl();
  }

  window.addEventListener('resize', () => { applyFrame(); drawMarkers(); });
  update();
  // Fonts and images can move the marked elements after the first draw.
  window.addEventListener('load', () => { applyFrame(); drawMarkers(); });
})();
