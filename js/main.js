/* Odocku Site — Theme, Live Release Hydration, Scroll Reveals & Feature Mini-Demos */
import { initRingPlayground } from "./ring-playground.js";

/* ── 1. Theme Toggle (Dark default, persisted) ── */
function initTheme() {
  const root = document.documentElement;
  const saved = localStorage.getItem("odocku-theme");
  const initial = saved === "light" || saved === "dark" ? saved : "dark";
  root.setAttribute("data-theme", initial);

  const btn = document.getElementById("theme-toggle");
  if (btn) {
    btn.addEventListener("click", () => {
      const next = root.getAttribute("data-theme") === "dark" ? "light" : "dark";
      root.setAttribute("data-theme", next);
      localStorage.setItem("odocku-theme", next);
    });
  }
}

/* ── 2. Live Menu Bar Clock ── */
function initClock() {
  const el = document.getElementById("menubar-clock");
  if (!el) return;
  const fmt = new Intl.DateTimeFormat("en-US", {
    weekday: "short",
    month: "short",
    day: "numeric",
    hour: "numeric",
    minute: "2-digit",
    hour12: false,
  });
  const tick = () => { el.textContent = fmt.format(new Date()).replace(",", ""); };
  tick();
  setInterval(tick, 30000);
}

/* ── 3. Dynamic Latest Release DMG Hydration (with v0.5.1 fallback) ── */
async function hydrateLatestRelease() {
  const FALLBACK = {
    version: "0.6.0",
    size: "5.0 MB",
    url: "https://github.com/pers0n4ljesus/odocku/releases/download/v0.6.0/Odocku-0.6.0.dmg",
  };

  try {
    const res = await fetch("https://api.github.com/repos/pers0n4ljesus/odocku/releases/latest", {
      headers: { Accept: "application/vnd.github+json" },
    });
    if (!res.ok) return;
    const data = await res.json();
    const dmg = Array.isArray(data.assets)
      ? data.assets.find((a) => typeof a.name === "string" && a.name.endsWith(".dmg"))
      : null;
    if (!dmg || !dmg.browser_download_url) return;

    const version = String(data.tag_name || FALLBACK.version).replace(/^v/, "");
    // Decimal MB (matches macOS Finder display, e.g. 5.0 MB)
    const size = `${(dmg.size / 1_000_000).toFixed(1)} MB`;

    document.querySelectorAll("[data-download-dmg]").forEach((a) => {
      a.setAttribute("href", dmg.browser_download_url);
    });
    document.querySelectorAll("[data-release-version]").forEach((el) => {
      el.textContent = `v${version}`;
    });
    document.querySelectorAll("[data-release-size]").forEach((el) => {
      el.textContent = size;
    });
  } catch {
    // Keep static v0.5.1 fallback silently
  }
}

/* ── 4. Scroll-Reveal Observer ── */
function initReveals() {
  const nodes = document.querySelectorAll(".reveal");
  if (!("IntersectionObserver" in window)) {
    nodes.forEach((n) => n.classList.add("is-visible"));
    return;
  }
  const io = new IntersectionObserver(
    (entries) => {
      entries.forEach((e) => {
        if (e.isIntersecting) {
          e.target.classList.add("is-visible");
          io.unobserve(e.target);
        }
      });
    },
    { threshold: 0.14 }
  );
  nodes.forEach((n) => io.observe(n));
}

/* ── 5. Feature 1: Interactive Window Previews Demo ── */
function initPreviewFeatureDemo() {
  const row = document.getElementById("demo-preview-row");
  const dots = document.getElementById("demo-preview-dots");
  const caption = document.getElementById("demo-preview-caption");
  const buttons = document.querySelectorAll("[data-demo-app]");
  if (!row || !buttons.length) return;

  const presets = {
    safari: [
      { id: "sf1", title: "Odocku Spec", min: false, html: `<div class="mock-win light"><div class="mock-bar"><i></i><i></i><i></i></div><div class="mock-body"><div class="mock-hero-block"></div><div class="mock-bar-line" style="width:76%"></div><div class="mock-bar-line" style="width:52%"></div></div></div>` },
      { id: "sf2", title: "GitHub Repo", min: false, html: `<div class="mock-win dark"><div class="mock-bar"><i></i><i></i><i></i></div><div class="mock-body"><div class="mock-bar-line accent" style="width:58%"></div><div class="mock-bar-line" style="width:84%"></div><div class="mock-bar-line green" style="width:42%"></div></div></div>` },
      { id: "sf3", title: "Docs (Minimised)", min: true, html: `<div class="mock-win light"><div class="mock-bar"><i></i><i></i><i></i></div><div class="mock-body"><div class="mock-bar-line" style="width:68%"></div><div class="mock-bar-line" style="width:86%"></div><div class="mock-bar-line" style="width:44%"></div></div></div>` },
    ],
    xcode: [
      { id: "xc1", title: "RingGeometry.swift", min: false, html: `<div class="mock-win code"><div class="mock-bar"><i></i><i></i><i></i></div><div class="mock-body"><div class="mock-code-text">let hubD = 2.45 * slot
let bandGap = 6 * scale
// true cutout annulus</div></div></div>` },
      { id: "xc2", title: "Build Succeeded", min: false, html: `<div class="mock-win code"><div class="mock-bar"><i></i><i></i><i></i></div><div class="mock-body"><div class="mock-bar-line green" style="width:65%"></div><div class="mock-code-text">arm64 · Swift 6
0 warnings · 34 ms</div></div></div>` },
    ],
    terminal: [
      { id: "tm1", title: "release.sh", min: false, html: `<div class="mock-win term"><div class="mock-bar"><i></i><i></i><i></i></div><div class="mock-body"><div class="mock-code-text" style="color:#9AE6B4">$ scripts/test.sh
✓ All tests passed
$ scripts/release.sh</div></div></div>` },
      { id: "tm2", title: "Activity", min: true, html: `<div class="mock-win term"><div class="mock-bar"><i></i><i></i><i></i></div><div class="mock-body"><div class="mock-code-text" style="color:#5AC8FA">CPU: 0.0% idle
RSS: 19 MB</div></div></div>` },
    ],
  };

  let activeApp = "safari";
  let live = structuredClone(presets);

  function render() {
    const wins = live[activeApp];
    if (wins.length === 0) {
      row.innerHTML = `<button type="button" class="demo-win-restore" id="demo-restore-wins">Restore ${activeApp} windows</button>`;
      dots.innerHTML = "";
      caption.textContent = "0 windows remaining";
      document.getElementById("demo-restore-wins").addEventListener("click", () => {
        live[activeApp] = structuredClone(presets[activeApp]);
        render();
      });
      return;
    }

    row.innerHTML = wins
      .map(
        (w) => `
      <div class="demo-win-tile ${w.min ? "is-minimized" : ""}" title="${w.title}">
        <button type="button" class="demo-win-close" data-rm="${w.id}" aria-label="Close ${w.title}">×</button>
        ${w.html}
      </div>`
      )
      .join("");

    dots.innerHTML = wins.map((_, i) => `<span class="${i === 0 ? "active" : ""}"></span>`).join("");
    caption.textContent = `${wins.length} ${wins.length === 1 ? "window" : "windows"} · faded = minimised`;

    row.querySelectorAll("[data-rm]").forEach((btn) => {
      btn.addEventListener("click", (e) => {
        e.stopPropagation();
        live[activeApp] = live[activeApp].filter((w) => w.id !== btn.dataset.rm);
        render();
      });
    });
  }

  buttons.forEach((btn) => {
    btn.addEventListener("click", () => {
      activeApp = btn.dataset.demoApp;
      buttons.forEach((b) => b.classList.toggle("active", b === btn));
      render();
    });
  });

  render();
}

/* ── 6. Feature 2: Mini File Explorer & Quick Look Demo ── */
function initStackFeatureDemo() {
  const itemsEl = document.getElementById("demo-stack-items");
  const crumbBtn = document.getElementById("demo-stack-root");
  const crumbSub = document.getElementById("demo-stack-sub");
  const qlName = document.getElementById("demo-ql-name");
  const qlBody = document.getElementById("demo-ql-body");
  const modeBtns = document.querySelectorAll("[data-stack-mode]");
  if (!itemsEl) return;

  const rootItems = [
    { id: "design", name: "Design", folder: true, ext: "▸", color: "#5E5CE6" },
    { id: "dmg", name: "Odocku.dmg", ext: "DMG", color: "#0A84FF", preview: "Odocku 0.6.0\n5.0 MB · arm64\nmacOS 14+ (M1–M4)" },
    { id: "spec", name: "tokens.css", ext: "CSS", color: "#14B8A6", preview: "--accent: #0A84FF;\n--violet: #7D5CFF;\n--blur: 26px;" },
    { id: "md", name: "README.md", ext: "MD", color: "#64748B", preview: "# Odocku\nYour Dock,\nin a ring." },
  ];
  const subItems = [
    { id: "fig", name: "ring-v5.fig", ext: "FIG", color: "#EC4899", preview: "Liquid Glass\nAnnulus Spec\n1024 × 1024" },
    { id: "svg", name: "hub.svg", ext: "SVG", color: "#7D5CFF", preview: "<circle r=\"108\"\n  fill=\"url(#g)\"/>" },
    { id: "png", name: "preview.png", ext: "PNG", color: "#F59E0B", preview: "2560 × 1440\nLight + Dark" },
  ];

  let inSub = false;
  let mode = "grid";
  let selectedId = "spec";
  let zoom = 1;

  function render() {
    const list = inSub ? subItems : rootItems;
    itemsEl.className = `demo-stack-items mode-${mode}`;
    crumbSub.style.display = inSub ? "inline" : "none";
    crumbBtn.style.opacity = inSub ? "0.7" : "1";

    itemsEl.innerHTML = list
      .map(
        (it) => `
      <button type="button" class="demo-file-item ${selectedId === it.id ? "selected" : ""}" data-id="${it.id}">
        <span class="demo-file-glyph" style="background:${it.color}">${it.ext}</span>
        <span class="demo-file-name">${it.name}</span>
      </button>`
      )
      .join("");

    itemsEl.querySelectorAll("[data-id]").forEach((btn) => {
      const item = list.find((i) => i.id === btn.dataset.id);
      btn.addEventListener("click", () => {
        if (item.folder) {
          inSub = true;
          selectedId = "fig";
          updateQL(subItems[0]);
          render();
        } else {
          selectedId = item.id;
          updateQL(item);
          render();
        }
      });
    });
  }

  function updateQL(item) {
    if (!qlName || !qlBody || !item) return;
    qlName.textContent = item.name;
    qlBody.textContent = item.preview || "";
  }

  crumbBtn.addEventListener("click", () => {
    inSub = false;
    selectedId = "spec";
    updateQL(rootItems[2]);
    render();
  });

  modeBtns.forEach((btn) => {
    btn.addEventListener("click", () => {
      mode = btn.dataset.stackMode;
      modeBtns.forEach((b) => b.classList.toggle("active", b === btn));
      render();
    });
  });

  document.querySelectorAll("[data-demo-ql-zoom]").forEach((btn) => {
    btn.addEventListener("click", () => {
      zoom = Math.min(1.6, Math.max(0.75, zoom + Number(btn.dataset.demoQlZoom)));
      qlBody.style.transform = `scale(${zoom})`;
    });
  });

  updateQL(rootItems[2]);
  render();
}

/* ── 7. Feature 3: Live Hub Monitor Toggle (Open 1 Hz vs Closed 0% CPU) ── */
function initHubFeatureDemo() {
  const disc = document.getElementById("demo-hub-disc");
  const cpuEl = document.getElementById("demo-cpu");
  const gpuEl = document.getElementById("demo-gpu");
  const ramEl = document.getElementById("demo-ram");
  const downEl = document.getElementById("demo-down");
  const upEl = document.getElementById("demo-up");
  const capEl = document.getElementById("demo-hub-caption");
  const btns = document.querySelectorAll("[data-hub-state]");
  if (!disc) return;

  let active = true;
  let timer = null;
  let cpu = 16, gpu = 9, ram = 52;

  function sample() {
    cpu = Math.min(48, Math.max(5, cpu + (Math.random() - 0.5) * 8));
    gpu = Math.min(36, Math.max(2, gpu + (Math.random() - 0.5) * 6));
    ram = Math.min(68, Math.max(46, ram + (Math.random() - 0.5) * 1.6));
    cpuEl.textContent = `${Math.round(cpu)}%`;
    gpuEl.textContent = `${Math.round(gpu)}%`;
    ramEl.textContent = `${Math.round(ram)}%`;
    downEl.textContent = `↓ ${(0.8 + Math.random() * 6.4).toFixed(1)} MB/s`;
    upEl.textContent = `↑ ${(0.1 + Math.random() * 1.8).toFixed(2)} MB/s`;
  }

  function sync() {
    clearInterval(timer);
    disc.classList.toggle("is-sleeping", !active);
    if (active) {
      sample();
      timer = setInterval(sample, 1000);
      capEl.textContent = "Sampling at 1 Hz · 35 MB RAM";
    } else {
      capEl.textContent = "Timers stopped · 0% CPU · 19 MB RAM";
    }
  }

  btns.forEach((btn) => {
    btn.addEventListener("click", () => {
      active = btn.dataset.hubState === "open";
      btns.forEach((b) => b.classList.toggle("active", b === btn));
      sync();
    });
  });

  sync();
}

/* ── 8. Feature 4: DockGuard Crash Recovery Simulator ── */
function initDockGuardDemo() {
  const btn = document.getElementById("simulate-kill-btn");
  const dot = document.getElementById("guard-dot");
  const statusText = document.getElementById("guard-status-text");
  const log = document.getElementById("guard-log");
  const dock = document.getElementById("demo-fake-dock");
  if (!btn) return;

  btn.addEventListener("click", () => {
    btn.disabled = true;
    dock.classList.remove("visible");

    dot.className = "guard-dot killed";
    statusText.textContent = "Odocku killed";
    log.textContent = "SIGKILL received — Odocku exited unexpectedly…";

    setTimeout(() => {
      dot.className = "guard-dot recovering";
      statusText.textContent = "DockGuard restoring…";
      log.textContent = "DockGuard LaunchAgent (~1 MB) restoring com.apple.dock…";
    }, 650);

    setTimeout(() => {
      dock.classList.add("visible");
      dot.className = "guard-dot";
      statusText.textContent = "Native Dock restored";
      log.textContent = "✓ Native macOS Dock back in place. Saved prefs intact.";
      btn.textContent = "Replay simulation";
      btn.disabled = false;
    }, 1550);
  });
}

/* ── Boot ── */
initTheme();
initClock();
initRingPlayground();
initPreviewFeatureDemo();
initStackFeatureDemo();
initHubFeatureDemo();
initDockGuardDemo();
initReveals();
hydrateLatestRelease();
