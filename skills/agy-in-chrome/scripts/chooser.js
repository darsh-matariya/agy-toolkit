// Profile chooser. Runs in a tab of the candidate profile, called by agy.sh as: () => (<this file>)(params)
// Opens a new tab in the same profile with Connect / Ignore. The answer is set on that tab as window.__agyChoice.
// Uses only createElement/textContent and a constructed stylesheet, so strict CSP and Trusted Types sites work.
(p) => {
  const w = window.open("about:blank", "_blank");
  if (!w) return { ok: false, reason: "popup blocked" };
  const d = w.document;
  d.title = "Antigravity: choose a profile";
  const css = new w.CSSStyleSheet();
  css.replaceSync(`
    body { margin: 0; min-height: 100vh; display: grid; place-items: center; background: #0f1115; color: #e8eaed;
      font: 15px/1.5 -apple-system, system-ui, sans-serif; border: 3px solid #4f8ef7; box-sizing: border-box; }
    .card { max-width: 460px; padding: 28px; border-radius: 16px; background: #1b1e24; box-shadow: 0 10px 40px rgba(0,0,0,.4); }
    h1 { font-size: 20px; margin: 0 0 12px; } .star { color: #4f8ef7; }
    .k { color: #9aa0a6; font-size: 13px; margin-top: 12px; } .v { font-weight: 600; }
    .row { display: flex; gap: 10px; margin-top: 22px; }
    button { font: 600 14px/1 -apple-system, system-ui, sans-serif; padding: 11px 20px; border-radius: 10px; border: 0; cursor: pointer; }
    .go { background: #4f8ef7; color: #fff; } .no { background: #2d3139; color: #e8eaed; }
  `);
  d.adoptedStyleSheets = [css];
  const mk = (tag, cls, text) => { const n = d.createElement(tag); if (cls) n.className = cls; if (text) n.textContent = text; return n; };
  const card = mk("div", "card");
  const h = mk("h1"); h.append(mk("span", "star", "\u2726 "), "Antigravity wants to work in this profile");
  const rows = [["Task", p.task], ["Profile", p.profile], ["Why you see this", p.reason]];
  card.append(h);
  for (const [k, v] of rows) card.append(mk("div", "k", k), mk("div", "v", v || ""));
  const row = mk("div", "row");
  const go = mk("button", "go", "Connect");
  const no = mk("button", "no", "Ignore");
  row.append(go, no);
  card.append(row);
  d.body.append(card);
  go.addEventListener("click", () => { w.__agyChoice = "connect"; row.replaceChildren(mk("div", "v", "Connected. Antigravity will work in this tab.")); });
  no.addEventListener("click", () => { w.__agyChoice = "ignore"; row.replaceChildren(mk("div", "v", "Ignored. This tab will close.")); });
  w.opener = null;
  return { ok: true };
}
