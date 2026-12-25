// Antigravity overlay. Called by agy.sh as: async (el) => (<this file>)(params, el)
// params.op: "show" | "move" | "status" | "fail" | "done" | "check"
// Draws in the top frame, in a Shadow DOM, with pointer-events:none (only the Stop button takes clicks).
// Uses only createElement/textContent and a constructed stylesheet, so strict CSP and Trusted Types sites work.
async (p, el) => {
  const W = (() => { try { return window.top.document ? window.top : null; } catch (e) { return null; } })();
  if (!W) return { ok: false, reason: "cross-origin frame, no animation" };
  const D = W.document;
  const KEY = "agy-state";
  let st = {};
  try { st = JSON.parse(W.sessionStorage.getItem(KEY) || "{}"); } catch (e) {}
  const save = () => { try { W.sessionStorage.setItem(KEY, JSON.stringify(st)); } catch (e) {} };
  const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

  if (p.op === "done") {
    W.__agy?.host.remove(); W.__agy = null;
    try { W.sessionStorage.removeItem(KEY); } catch (e) {}
    return { ok: true };
  }
  if (p.op === "show" && !st.task) st = { task: p.task || "", stopped: false };
  if (p.task) st.task = p.task;
  save();

  if (!W.__agy || !W.__agy.host.isConnected) {
    const host = D.createElement("agy-overlay");
    host.setAttribute("aria-hidden", "true");
    const root = host.attachShadow({ mode: "open" });
    const css = new W.CSSStyleSheet();
    css.replaceSync(`
      :host { all: initial; }
      .frame { position: fixed; inset: 0; border: 3px solid #4f8ef7; box-shadow: inset 0 0 18px rgba(79,142,247,.45);
        pointer-events: none; z-index: 2147483646; }
      .pill { position: fixed; top: 0; left: 50%; transform: translateX(-50%); z-index: 2147483647;
        display: flex; align-items: center; gap: 10px; padding: 7px 8px 7px 14px; border-radius: 0 0 12px 12px;
        background: #4f8ef7; color: #fff; font: 600 13px/1.2 -apple-system, system-ui, sans-serif;
        box-shadow: 0 4px 14px rgba(0,0,0,.25); pointer-events: auto; max-width: 90vw; }
      .pill.fail { background: #d93025; }
      .star { display: inline-block; animation: spin 2.4s linear infinite; }
      .fail .star, .stopped .star { animation: none; }
      .sub { font-weight: 400; opacity: .85; max-width: 40vw; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
      .sub:empty { display: none; }
      button { all: unset; cursor: pointer; padding: 4px 10px; border-radius: 8px; background: rgba(255,255,255,.2);
        font: 600 12px/1.2 -apple-system, system-ui, sans-serif; color: #fff; }
      button:hover { background: rgba(255,255,255,.35); }
      .cursor { position: fixed; left: 0; top: 0; width: 22px; height: 22px; z-index: 2147483647; pointer-events: none;
        transition: transform .45s cubic-bezier(.3,.7,.2,1); filter: drop-shadow(0 2px 3px rgba(0,0,0,.35)); }
      .ripple { position: fixed; width: 36px; height: 36px; margin: -18px 0 0 -18px; border-radius: 50%;
        border: 3px solid #4f8ef7; z-index: 2147483647; pointer-events: none; animation: rip .5s ease-out forwards; }
      @keyframes spin { to { transform: rotate(360deg); } }
      @keyframes rip { from { transform: scale(.3); opacity: 1; } to { transform: scale(1.6); opacity: 0; } }
      @media (prefers-reduced-motion: reduce) { .cursor { transition: none; } .star { animation: none; } }
    `);
    root.adoptedStyleSheets = [css];
    const mk = (tag, cls, text) => { const n = D.createElement(tag); if (cls) n.className = cls; if (text) n.textContent = text; return n; };
    const frame = mk("div", "frame");
    const pill = mk("div", "pill");
    const star = mk("span", "star", "\u2726");
    const title = mk("span", "", "Antigravity is working here");
    const sub = mk("span", "sub");
    const stop = mk("button", "", "Stop");
    pill.append(star, title, sub, stop);
    const svgNS = "http://www.w3.org/2000/svg";
    const cursor = D.createElementNS(svgNS, "svg");
    cursor.setAttribute("viewBox", "0 0 24 24");
    cursor.setAttribute("class", "cursor");
    const path = D.createElementNS(svgNS, "path");
    path.setAttribute("d", "M3 2l7 19 2.6-7.4L20 11z");
    path.setAttribute("fill", "#4f8ef7");
    path.setAttribute("stroke", "#fff");
    path.setAttribute("stroke-width", "1.6");
    path.setAttribute("stroke-linejoin", "round");
    cursor.append(path);
    cursor.style.transform = `translate(${W.innerWidth / 2}px, ${W.innerHeight / 2}px)`;
    root.append(frame, pill, cursor);
    D.documentElement.append(host);
    const A = { host, root, pill, title, sub, stop, cursor };
    stop.addEventListener("click", () => {
      let s = {}; try { s = JSON.parse(W.sessionStorage.getItem(KEY) || "{}"); } catch (e) {}
      s.stopped = true; try { W.sessionStorage.setItem(KEY, JSON.stringify(s)); } catch (e) {}
      A.stopped = true;
      pill.classList.add("stopped"); title.textContent = "Stopped. Antigravity will not continue"; stop.remove();
    });
    W.__agy = A;
  }
  const A = W.__agy;
  if (st.stopped) A.stopped = true;
  if (A.stopped) { A.pill.classList.add("stopped"); A.title.textContent = "Stopped. Antigravity will not continue"; A.stop.remove(); return { ok: false, stopped: true }; }

  if (p.op === "status" || p.op === "show") { st.status = p.text || st.task || ""; save(); }
  A.sub.textContent = st.status || "";
  if (p.op === "fail") {
    A.pill.classList.add("fail"); A.title.textContent = "Antigravity stopped: " + (p.text || "task failed");
    A.sub.textContent = ""; A.stop.textContent = "Close"; A.stop.onclick = () => { A.host.remove(); W.__agy = null; };
  }
  if (p.op === "move" && el) {
    const inView = (r, w) => r.top >= 0 && r.left >= 0 && r.bottom <= w.innerHeight && r.right <= w.innerWidth;
    let r = el.getBoundingClientRect();
    const ew = el.ownerDocument.defaultView;
    if (!inView(r, ew)) { el.scrollIntoView({ block: "center", inline: "center", behavior: "instant" }); r = el.getBoundingClientRect(); }
    let x = r.left + r.width / 2, y = r.top + r.height / 2, w = ew;
    while (w !== W) {
      const fe = w.frameElement;
      if (!fe) return { ok: true, moved: false };
      const fr = fe.getBoundingClientRect();
      x += fr.left + fe.clientLeft; y += fr.top + fe.clientTop; w = w.parent;
    }
    A.cursor.style.transform = `translate(${x - 3}px, ${y - 2}px)`;
    await sleep(460);
    const rip = D.createElement("div"); rip.className = "ripple";
    rip.style.left = x + "px"; rip.style.top = y + "px";
    A.root.append(rip); setTimeout(() => rip.remove(), 600);
    await sleep(120);
    return { ok: true, moved: true };
  }
  return { ok: true };
}
