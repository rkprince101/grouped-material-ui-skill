/* Theme, the wavy ring, the cookie tick, the bar and messages. No dependencies. */
(() => {
  const root = document.documentElement;
  const saved = (() => { try { return localStorage.getItem("theme"); } catch { return null; } })();
  const dark = matchMedia("(prefers-color-scheme: dark)");
  let choice = saved;
  const apply = () => {
    root.dataset.theme = choice || (dark.matches ? "dark" : "light");
    document.querySelectorAll("[data-set-theme]").forEach((b) =>
      b.setAttribute("aria-pressed", String(b.dataset.setTheme === root.dataset.theme)));
  };
  apply();
  dark.addEventListener("change", apply);

  /** The outline of a ring from 0 to `value`, its crest easing flat at both ends. */
  const arc = (r, from, to, crest = 0, waves = 0) => {
    const steps = Math.max(2, Math.round((to - from) * 60));
    let d = "";
    for (let i = 0; i <= steps; i++) {
      const a = from + (to - from) * (i / steps);
      const out = r + crest * Math.sin((a - from) * waves);
      d += `${i ? "L" : "M"}${(140 + Math.sin(a) * out).toFixed(2)} ${(140 - Math.cos(a) * out).toFixed(2)}`;
    }
    return d;
  };
  const drawRing = (svg) => {
    const v = Math.min(1, Math.max(0, Number(svg.dataset.value) || 0));
    const r = 124, stroke = 14, full = 2 * Math.PI, gap = (stroke * 1.55) / r;
    const crest = (stroke / 3) * Math.min(1, Math.min(v, 1 - v) / 0.1);
    const waves = Math.round((full * r) / (stroke * 4.2));
    const track = v === 0 ? arc(r, 0, full) : full * (1 - v) > 2 * gap ? arc(r, full * v + gap, full - gap) : "";
    svg.innerHTML = `<path class="track" d="${track}"/>${v ? `<path class="wave" d="${arc(r, 0, full * v, crest, waves)}"/>` : ""}`;
  };

  /** Material's scalloped circle: nine lobes, cut an eighth deep. */
  const cookie = (() => {
    let d = "";
    for (let i = 0; i <= 180; i++) {
      const a = (2 * Math.PI * i) / 180 - Math.PI / 2;
      const r = 20 * (1 - 0.12 * (1 - Math.cos(9 * (a + Math.PI / 9))) / 2);
      d += `${i ? "L" : "M"}${(20 + Math.cos(a) * r).toFixed(2)} ${(20 + Math.sin(a) * r).toFixed(2)}`;
    }
    return d + "Z";
  })();
  const drawTick = (svg) => {
    svg.setAttribute("viewBox", "0 0 40 40");
    svg.setAttribute("aria-hidden", "true");
    svg.innerHTML = `<circle class="shape" cx="20" cy="20" r="19"/><path class="cookie" d="${cookie}"/><path class="mark" d="M12.5 20.5l5 5 10-11"/>`;
  };

  let timer;
  /** ui.snack("Note deleted", { undo: () => … }). It always leaves by itself. */
  const snack = (message, { undo } = {}) => {
    document.querySelector(".snack")?.remove();
    clearTimeout(timer);
    const el = Object.assign(document.createElement("div"), { className: "snack" });
    el.setAttribute("role", "status");
    el.append(Object.assign(document.createElement("p"), { textContent: message }));
    if (undo) {
      const b = Object.assign(document.createElement("button"), { type: "button", textContent: "Undo" });
      b.onclick = () => { el.remove(); undo(); };
      el.append(b);
    }
    document.body.append(el);
    timer = setTimeout(() => el.remove(), (undo ? 5000 : 2500) + (message.length > 48 ? 1500 : 0));
  };

  const start = () => {
    apply();
    document.querySelectorAll("svg.ring").forEach(drawRing);
    document.querySelectorAll("svg.tick").forEach(drawTick);
    document.querySelectorAll("[data-set-theme]").forEach((b) => b.addEventListener("click", () => {
      choice = b.dataset.setTheme;
      try { localStorage.setItem("theme", choice); } catch { /* private window */ }
      apply();
    }));
    const bar = document.querySelector(".bar");
    if (!bar) return;
    let last = scrollY;
    addEventListener("scroll", () => {
      if (Math.abs(scrollY - last) < 18) return;
      bar.classList.toggle("away", scrollY > last && scrollY > 40);
      last = scrollY;
    }, { passive: true });
  };
  document.readyState === "loading" ? addEventListener("DOMContentLoaded", start) : start();
  window.ui = { snack, drawRing, drawTick };
})();
