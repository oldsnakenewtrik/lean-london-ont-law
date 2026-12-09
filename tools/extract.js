// Regenerate the data/ files from the City of London's posted by-laws.
//
// The City's pages are read in a browser, on the same pages a reader sees.
// 1. Open https://london.ca/by-laws in a desktop browser.
// 2. Open the developer console, paste this file and press Enter.
// 3. Wait about a minute. Five files download:
//    bylaw-index.csv, amps-sections.csv, amps-provisions.csv,
//    repeal-references.csv and extraction.json.
// 4. Copy them into data/, then run the checks in the README and review the diff.
//
// The script reads only london.ca pages, one at a time. It changes nothing on the site.
// The posted pages are unofficial consolidations; see NOTICE.md.

(async () => {
  const sleep = ms => new Promise(r => setTimeout(r, ms));
  const sha256 = async s => [...new Uint8Array(await crypto.subtle.digest('SHA-256', new TextEncoder().encode(s)))]
    .map(b => b.toString(16).padStart(2, '0')).join('');
  const csvField = s => /[",\n]/.test(String(s)) ? '"' + String(s).replace(/"/g, '""') + '"' : String(s);
  const csvRow = a => a.map(csvField).join(',');

  // Some pages number paragraphs with list markup (<ol>) instead of typed text, so the
  // numbers a reader sees, such as S-1 section 2.13 (1) and (2), are not in the text itself.
  // They are written out here as (1), (a) or (i), so the label checks can read them.
  // The style the reader sees comes from the list's type attribute, except that the City's
  // style sheet shows a list inside another list as a, b, c and a third level as i, ii, iii.
  // Those two rules are checked against the live style sheet before anything is read.
  const LIST_RULES = { '.node__content ol ol': 'lower-latin', '.node__content ol ol ol': 'lower-roman' };
  const found = {};
  for (const ss of document.styleSheets) {
    let rules; try { rules = ss.cssRules; } catch (e) { continue; }
    const walk = rs => { for (const r of rs) { if (r.cssRules && !r.selectorText) walk(r.cssRules); else if (r.selectorText && /\bol\b/.test(r.selectorText) && r.style && r.style.listStyleType) found[r.selectorText] = r.style.listStyleType; } };
    walk(rules);
  }
  for (const [sel, v] of Object.entries(LIST_RULES)) if (found[sel] !== v) throw new Error(`list style rule changed: ${sel} is ${found[sel]}`);
  const roman = n => [[1000, 'm'], [900, 'cm'], [500, 'd'], [400, 'cd'], [100, 'c'], [90, 'xc'], [50, 'l'], [40, 'xl'], [10, 'x'], [9, 'ix'], [5, 'v'], [4, 'iv'], [1, 'i']]
    .reduce((s, [v, r]) => { while (n >= v) { s += r; n -= v; } return s; }, '');
  const letters = n => { let s = ''; while (n > 0) { n--; s = String.fromCharCode(97 + n % 26) + s; n = Math.floor(n / 26); } return s; };
  const marker = (ol, n) => {
    let depth = 0; for (let e = ol; e; e = e.parentElement && e.parentElement.closest('ol')) depth++;
    const style = depth >= 3 ? 'i' : depth === 2 ? 'a' : (ol.getAttribute('type') || '1');
    if (ol.hasAttribute('reversed')) throw new Error('reversed list');
    const s = { '1': String(n), a: letters(n), A: letters(n).toUpperCase(), i: roman(n), I: roman(n).toUpperCase() }[style];
    if (s === undefined) throw new Error('unknown list type ' + style);
    return '(' + s + ') ';
  };

  // Visible text of an element, one line per block.
  const textOf = el => {
    const c = el.cloneNode(true);
    c.querySelectorAll('ol').forEach(ol => {
      let n = parseInt(ol.getAttribute('start') || '1', 10);
      for (const li of ol.children) {
        if (li.tagName !== 'LI') continue;
        if (li.hasAttribute('value')) n = parseInt(li.getAttribute('value'), 10);
        const f = li.firstChild;
        if (f && f.nodeType === 3) f.textContent = f.textContent.replace(/^\s+/, '');
        li.prepend(marker(ol, n));
        n++;
      }
    });
    c.querySelectorAll('br').forEach(b => b.replaceWith('\n'));
    c.querySelectorAll('p,h1,h2,h3,h4,h5,h6,li,tr,div').forEach(b => b.append('\n'));
    c.querySelectorAll('td,th').forEach(b => b.append(' | '));
    return c.textContent.replace(/ /g, ' ').replace(/[ \t]+/g, ' ').replace(/\n\s*\n+/g, '\n').trim();
  };
  // The by-law text is normally in the body field. Some pages (PW-2) put it in another
  // field, so when the body field is empty the rest of the page content is used.
  const getPage = async href => {
    const html = await fetch(href).then(r => r.text());
    const doc = new DOMParser().parseFromString(html, 'text/html');
    const nc = doc.querySelector('.node__content');
    const consolEl = nc && nc.querySelector('.field--name-field-office-consolidation');
    let consol = consolEl ? textOf(consolEl) : '';
    let bodyEl = nc && nc.querySelector('.field--name-body');
    let body = bodyEl ? textOf(bodyEl) : '';
    let source = body ? 'body' : 'none';
    if (!body && nc) {
      bodyEl = nc.cloneNode(true);
      bodyEl.querySelectorAll('.field--name-field-office-consolidation').forEach(e => e.remove());
      body = textOf(bodyEl);
      source = body ? 'page' : 'none';
      if (!consol) consol = (body.match(/OFFICE CONSOLIDATION\s*\([^)]*\d{4}[^)]*\)/i) || [''])[0];
    }
    return { consol, bodyEl, body, source };
  };

  // By-law numbers as London prints them: PH-15, A.-6653-121, C.P.-1284-227, S.-3775(r)-182.
  const NUMRE = /\b(?:(?:[A-Z]\.){1,4}\s?-\s?\d+[A-Za-z]?(?:\([a-z0-9]+\))?(?:\s?-\s?\d+)?|[A-Z]{1,3}-\d+(?:\([a-z0-9]+\))?(?:-\d{1,5})?)(?!\w|\.\w)/g;
  const normNum = s => s.replace(/\s/g, '').replace(/\./g, '').toUpperCase();

  // 1. The A-Z index of by-laws (top-level entries only).
  const index = await fetch('/by-laws').then(r => r.text()).then(h => new DOMParser().parseFromString(h, 'text/html'));
  const links = [...(index.querySelector('main') || index.body).querySelectorAll('a[href]')]
    .map(a => ({ t: a.textContent.trim().replace(/\s+/g, ' '), h: a.getAttribute('href') }))
    .filter(x => x.h.startsWith('/by-laws/'))
    .filter(x => !/^(Preface|Chapter|Section|Schedule|Key Map|Appendix|Table|Part)/i.test(x.t));
  const pages = {};
  const indexRows = [['title', 'number', 'slug', 'consolidation', 'text_source', 'body_chars', 'body_sha256']];
  for (const x of links) {
    const p = await getPage(x.h);
    const slug = x.h.replace('/by-laws/', '');
    const m = x.t.match(/ - ([^-].*)$/);
    p.number = m ? m[1].trim() : '';
    pages[slug] = p;
    const consol = ((p.consol.match(/\(([^)]*\d{4}[^)]*)\)/) || [, ''])[1] || '').replace(/^as of\s*/i, '').trim();
    indexRows.push([x.t, p.number, slug, consol, p.source, p.body.length, await sha256(p.body)]);
    await sleep(150);
  }

  // 2. AMPS Schedules A-2 to A-30 and the by-laws they cite.
  const TARGETS = [
    ['A-2', ['ps114', 'traffic-parking-law-ps-114'], ['ph15', 'idling-control-law-ph-15'], ['s3', 'unauthorized-area-parking-law-s-3']],
    ['A-3', ['cp19', 'residential-rental-units-licensing-cp-19']], ['A-4', ['pw15', 'yard-lot-maintenance-law-pw-15']],
    ['A-5', ['l131', 'business-licensing-law-l-131-16']], ['A-6', ['cp24', 'property-standards-law-cp-24']],
    ['A-7', ['a35', 'vacant-buildings-law-35']], ['A-8', ['ph12', 'pit-bull-dog-licensing-law-ph-12']],
    ['A-9', ['ph3', 'animal-control-law-ph-3']], ['A-10', ['ph4', 'dog-licensing-control-law-ph-4']],
    ['A-11', ['ph7', 'dog-leash-areas-law-ph-7']], ['A-12', ['ps6', 'fence-law-ps-6']],
    ['A-13', ['ps5', 'swimming-pool-fence-swimming-pool-regulation-law-ps-5']],
    ['A-14', ['b1', 'naming-highways-numbering-buildings-lots-law-b-1']], ['A-15', ['ph18', 'public-nuisance-law-ph-18']],
    ['A-16', ['pw12', 'sound-law-pw-12']], ['A-17', ['pr2', 'parks-recreation-area-law-pr-2']],
    ['A-18', ['s5868', 'sign-law-s-5868-183']], ['A-19', ['l130', 'vehicle-hire-law-l-130-71']],
    ['A-20', ['pw2', 'abandoned-refrigerator-freezer-container-law-pw-2']],
    ['A-21', ['wm12', 'municipal-waste-resource-materials-collection-law-wm-12']], ['A-22', ['s1', 'streets-law-s-1']],
    ['A-23', ['ps112', 'street-residential-parking-law-ps-112']], ['A-24', ['tree', 'consolidated-tree-protection-law']],
    ['A-25', ['cp22', 'boulevard-tree-protection-law-cp-22']], ['A-26', ['pw14', 'graphic-image-delivery-law-pw-14']],
    ['A-27', ['s6453', 'electric-kick-scooter-law-s-6453-148']], ['A-28', ['pw11', 'fireworks-law-pw-11']],
    ['A-29', ['cp1591', 'site-alteration-law-cp-1591-279']], ['A-30', ['s6452', 'cargo-power-assisted-bicycle-law-s-6452-147']]];
  const PREFIX = { 'PH-15': 'ph15', 'S-3': 's3' };
  // Cells read by hand because they contain a typing slip. Keyed by schedule and printed cell.
  const CORRECTIONS = { 'A-6|3.5.6 9 (c)': '3.5.6 (c)' };
  const amps = pages['administrative-monetary-penalty-system-amps-law-54'];
  const tables = [...amps.bodyEl.querySelectorAll('table')].slice(1, 30);
  if (tables.length !== TARGETS.length) throw new Error('AMPS schedule count changed: ' + tables.length);

  // A heading is a line that starts with a section number such as 3, 3.1 or 4.8.6.
  const HEAD = /^(\d+(?:\.\d+)*)(?:\.(?=\s|\(|$)|(?=\s|\(|$))/;
  // Lines of the main body (before the first schedule heading) or of one numbered schedule.
  // In the Business Licensing By-law a schedule can be followed by "Regulations pertaining to
  // Schedule N", made by the Licence Manager and numbered from 1 again. Those end the schedule.
  const REG = /^Regulations? pertaining to Schedule/i;
  const region = (slug, sched) => {
    const lines = pages[slug].body.split('\n');
    if (!sched) {
      const k = lines.findIndex(l => /^SCHEDULE\b/i.test(l.trim()) || REG.test(l.trim()));
      return k < 0 ? lines : lines.slice(0, k);
    }
    const a = lines.findIndex(l => new RegExp('^SCHEDULE\\s*["“]?' + sched + '["”]?(\\s|–|-|$)', 'i').test(l.trim()));
    if (a < 0) return null;
    const rest = lines.slice(a + 1);
    const b = rest.findIndex(l => { const t = l.trim(), m = t.match(/^SCHEDULE\s*["“]?(\d+)/i); return (m && m[1] !== String(sched)) || REG.test(t); });
    return b < 0 ? rest : rest.slice(0, b);
  };
  // How many sections carry the number, and the paragraph labels printed before the next section.
  // A line such as "2(1) ..." continues section 2; it starts a section only when the previous
  // numbered line belongs to another section (as in "10.2(1)" with no bare "10.2" line).
  const sectionInfo = (slug, sched, base) => {
    const lines = region(slug, sched);
    if (!lines) return { headings: 0, labels: [] };
    const starts = [];
    let prev = null;
    lines.forEach((l, i) => {
      const t = l.trim(), m = t.match(HEAD);
      if (!m) return;
      const n = m[1].replace(/\.0$/, ''), paren = t[m[0].length] === '(';
      if (!paren || n !== prev) starts.push({ n, i });
      prev = n;
    });
    const hs = starts.filter(h => h.n === base);
    const labels = [];
    for (const h of hs) {
      const next = starts.find(x => x.i > h.i);
      for (const l of lines.slice(h.i, next ? next.i : lines.length)) {
        const t = l.trim();
        const first = t.match(/^\(?([a-z]{1,4}|\d{1,2})\)/); if (first) labels.push(first[1]);
        const afterHead = t.match(/^\d+(?:\.\d+)*\.?\s*\(([a-z0-9]{1,4})\)/i); if (afterHead) labels.push(afterHead[1].toLowerCase());
      }
    }
    return { headings: hs.length, labels: [...new Set(labels)] };
  };
  // Parse a "Designated Provision" cell. Every part must be consumed, or the run stops.
  const LABEL = '(?:\\(\\s*[a-z0-9]{1,4}\\s*\\)|[a-z0-9]{1,4}\\))';
  const PART = new RegExp('^(\\d+(?:\\.\\d+)*)\\.?\\s*((?:' + LABEL + '\\s*)*)(?:-\\s*' + LABEL + ')?$', 'i');
  const labelsIn = s => (s.match(/[a-z0-9]+/gi) || []).map(x => x.toLowerCase());
  const expand = (a, b) => {
    if (/^\d+$/.test(a) && /^\d+$/.test(b)) return Array.from({ length: +b - +a + 1 }, (_, i) => String(+a + i));
    if (/^[a-z]$/.test(a) && /^[a-z]$/.test(b)) return Array.from({ length: b.charCodeAt(0) - a.charCodeAt(0) + 1 }, (_, i) => String.fromCharCode(a.charCodeAt(0) + i));
    throw new Error('cannot expand range ' + a + '-' + b);
  };
  const parse = (sch, cell) => {
    let p = CORRECTIONS[sch + '|' + cell] || cell;
    const corrected = p !== cell;
    let sched = '', bl = null, part = null, m;
    if ((m = p.match(/^By-law\s+([A-Z.\-0-9]+),\s*/i))) { bl = normNum(m[1]); p = p.slice(m[0].length); }
    if ((m = p.match(/^Schedule\s*["“]?(\d+)["”]?\s*,\s*/i))) { sched = m[1]; p = p.slice(m[0].length); }
    else if ((m = p.match(/^(\d+)\s*,\s*(?=\d+\.\d)/))) { sched = m[1]; p = p.slice(m[0].length); } // "2, 8.2 (a)"
    if ((m = p.match(/^Part\s*(\d+)\s*,\s*/i))) { part = m[1]; p = p.slice(m[0].length); }
    p = p.replace(/^(Section|SS\.|s\.)\s*/i, '').replace(/(\d)\s*,\s*([a-z]{1,4}\))/gi, '$1 $2');
    const out = [];
    for (const raw of p.split(/,|&|\band\b/).map(s => s.trim()).filter(Boolean)) {
      const mm = raw.match(PART);
      if (!mm) throw new Error(`unparsed cell in ${sch}: "${cell}" (part "${raw}")`);
      let base = mm[1].replace(/\.0$/, '');
      if (part && !base.includes('.')) base = part + '.' + base; // "Part 7, 2(i)" is 7.2(i)
      const subs = labelsIn(mm[2]);
      const range = raw.match(new RegExp('-\\s*' + LABEL + '$', 'i'));
      if (range) {
        const last = labelsIn(range[0])[0];
        for (const x of expand(subs[subs.length - 1], last)) out.push({ base, subs: [...subs.slice(0, -1), x], sched, bl, corrected });
      } else out.push({ base, subs, sched, bl, corrected });
    }
    return out;
  };

  const sections = {};
  const provRows = [['amps_schedule', 'row', 'item', 'target', 'target_schedule', 'section', 'paragraphs', 'notation_normalized', 'cell_corrected']];
  tables.forEach((table, i) => {
    const [sch, ...targets] = TARGETS[i];
    [...table.querySelectorAll('tr')].slice(1).forEach((r, k) => {
      const c = [...r.children].map(x => x.textContent.trim().replace(/\s+/g, ' '));
      if (c.length < 4) throw new Error(`short row ${sch} row ${k + 1}`);
      const row = k + 1, item = c[0].replace(/\.$/, '');
      if (!c[2]) { provRows.push([sch, row, item, targets[0][0], '', '', '', 0, 0]); return; }
      for (const p of parse(sch, c[2])) {
        const [key, slug] = (p.bl && targets.find(t => t[0] === PREFIX[p.bl])) || targets[0];
        const sk = key + '|' + p.sched + '|';
        let base = p.base, subs = p.subs, normalized = 0;
        if (!pages[slug].body.length) {
          sections[sk + base] = { key, sched: p.sched, base, status: 'no_text', headings: 0, labels: [] };
        } else {
          const info = sections[sk + base] || (sections[sk + base] = { key, sched: p.sched, base, ...sectionInfo(slug, p.sched, base) });
          const parts = base.split('.');
          if (!info.headings && parts.length >= 3) {
            const pb = parts.slice(0, -1).join('.');
            const pi = sections[sk + pb] || (sections[sk + pb] = { key, sched: p.sched, base: pb, ...sectionInfo(slug, p.sched, pb) });
            if (pi.headings && pi.labels.includes(parts[parts.length - 1])) { base = pb; subs = [parts[parts.length - 1], ...subs]; normalized = 1; }
          }
        }
        provRows.push([sch, row, item, key, p.sched, base, subs.join('.'), normalized, p.corrected ? 1 : 0]);
      }
    });
  });
  const used = new Set(provRows.slice(1).filter(r => r[5] !== '').map(r => r[3] + '|' + r[4] + '|' + r[5]));
  const num = s => s.split('.').map(Number);
  const cmp = (a, b) => (a.key < b.key ? -1 : a.key > b.key ? 1 : 0) || (+a.sched || 0) - (+b.sched || 0) ||
    (() => { const x = num(a.base), y = num(b.base); for (let i = 0; i < Math.max(x.length, y.length); i++) { if (x[i] === undefined) return -1; if (y[i] === undefined) return 1; if (x[i] !== y[i]) return x[i] - y[i]; } return 0; })();
  const secRows = [['target', 'target_schedule', 'section', 'status', 'headings', 'printed_labels'],
    ...Object.entries(sections).filter(([k]) => used.has(k)).map(([, v]) => v).sort(cmp)
      .map(v => [v.key, v.sched, v.base, v.status || (v.headings ? 'printed' : 'absent'), v.headings, v.labels.join(' ')])];

  // 3. By-law numbers named in repeal clauses, and every other page that still names them.
  const repealedBy = {};
  for (const [slug, p] of Object.entries(pages)) {
    for (const s of p.body.split(/(?<=[.;:])\s+|\n/)) {
      if (!/repeal/i.test(s) || !/hereby|are repealed|is repealed|shall be repealed/i.test(s)) continue;
      for (const m of s.match(NUMRE) || []) {
        const n = normNum(m);
        if (n !== normNum(p.number)) (repealedBy[n] = repealedBy[n] || new Set()).add(normNum(p.number) || slug);
      }
    }
  }
  const refRows = [['citing_slug', 'line', 'cited_number', 'repealed_by', 'context']];
  for (const [slug, p] of Object.entries(pages)) {
    const own = normNum(p.number);
    p.body.split('\n').forEach((l, i) => {
      for (const m of l.matchAll(NUMRE)) {
        const n = normNum(m[0]);
        if (!repealedBy[n] || (own && (n === own || n.startsWith(own + '(') || n.startsWith(own + '-')))) continue;
        const by = [...repealedBy[n]].filter(x => x !== own);
        if (!by.length) continue;
        const ctx = l.slice(Math.max(0, m.index - 60), m.index + m[0].length + 30).trim();
        refRows.push([slug, i + 1, n, by.join(';'), ctx]);
      }
    });
  }

  const files = {
    'bylaw-index.csv': indexRows, 'amps-sections.csv': secRows, 'amps-provisions.csv': provRows, 'repeal-references.csv': refRows };
  const download = (name, text) => {
    const a = document.createElement('a');
    a.href = URL.createObjectURL(new Blob([text], { type: name.endsWith('.json') ? 'application/json' : 'text/csv' }));
    a.download = name; a.click();
  };
  for (const [name, rows] of Object.entries(files)) download(name, rows.map(csvRow).join('\n') + '\n');
  download('extraction.json', JSON.stringify({ retrieved: new Date().toISOString().slice(0, 10), source: location.origin + '/by-laws' }, null, 2) + '\n');
  console.log(`index ${indexRows.length - 1}, sections ${secRows.length - 1}, provisions ${provRows.length - 1}, repeal references ${refRows.length - 1}`);
})();
