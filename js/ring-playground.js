/* Interactive Odocku Ring Playground Engine */
import { RING_APPS, INNER_FOLDERS, renderQuickLookContent } from "./ring-data.js";

export function initRingPlayground() {
  const stage = document.getElementById("desktop-stage");
  const anchor = document.getElementById("ring-anchor");
  const band = document.getElementById("ring-band");
  const rimsSvg = document.getElementById("ring-rims");
  const slotsLayer = document.getElementById("ring-slots-layer");
  const innerLayer = document.getElementById("ring-inner-layer");
  const hub = document.getElementById("ring-hub");
  const hubStats = document.getElementById("hub-stats-values");
  const hubLabel = document.getElementById("hub-label");
  const previewPanel = document.getElementById("preview-panel");
  const stackPanel = document.getElementById("stack-panel");
  const qlPanel = document.getElementById("ql-panel");
  const toast = document.getElementById("stage-toast");

  const toggleInnerBtn = document.getElementById("toggle-inner-ring");
  const toggleGlassBtn = document.getElementById("toggle-glass-mode");
  const invokeCenterBtn = document.getElementById("btn-invoke-center");

  if (!stage || !anchor) return;

  // Clone mutable window lists so closing a window with × updates live counts
  const apps = RING_APPS.map((a) => ({
    ...a,
    windows: a.windows.map((w) => ({ ...w })),
  }));

  const state = {
    open: true,
    innerRing: true,
    solidMode: false,
    centerX: 0,
    centerY: 0,
    hoveredOuterIndex: null,
    activePreviewAppId: null,
    activeStackFolderId: null,
    stackPath: [], // breadcrumb subfolder trail
    stackView: "grid", // "fan" | "grid" | "list"
    hoveredStackItem: null,
    quickLookItem: null,
    quickLookZoom: 1,
    geometry: null,
    outerItems: [],
  };

  let previewHideTimer = null;
  let toastTimer = null;
  let statsInterval = null;

  function showToast(msg) {
    toast.textContent = msg;
    toast.classList.add("show");
    clearTimeout(toastTimer);
    toastTimer = setTimeout(() => toast.classList.remove("show"), 1800);
  }

  /* ── Content-fitted geometry (mirrors OdockuCore/RingGeometry.swift) ── */
  function computeGeometry() {
    const slotSize = 48;
    const itemGap = 7;
    const pitch = slotSize + itemGap;
    const hubD = 118;
    const innerChipSize = 30;
    const bandGap = 8;
    const platterMargin = 11;

    const outerItems = buildOuterItems();
    const minTrack = state.innerRing
      ? hubD / 2 + bandGap + innerChipSize + bandGap + slotSize / 2 + 8
      : hubD / 2 + bandGap + slotSize / 2 + platterMargin;

    const units = outerItems.reduce((sum, it) => sum + (it.kind === "spacer" ? 0.45 : 1), 0);
    const trackR = Math.max(minTrack, (units * pitch) / (2 * Math.PI));
    const platterR = trackR + slotSize / 2 + platterMargin;
    const bandInnerR = trackR - slotSize / 2 - platterMargin;
    const innerR = (hubD / 2 + bandInnerR) / 2;

    const rect = stage.getBoundingClientRect();
    const fitMax = Math.min(rect.width - 28, rect.height - 84);
    const fitScale = Math.min(1, Math.max(0.58, fitMax / (platterR * 2)));

    state.outerItems = outerItems;
    state.geometry = { slotSize, hubD, innerChipSize, trackR, platterR, bandInnerR, innerR, fitScale };

    anchor.style.setProperty("--slot-size", `${slotSize}px`);
    anchor.style.setProperty("--hub-d", `${hubD}px`);
    anchor.style.setProperty("--inner-chip-size", `${innerChipSize}px`);
    anchor.style.setProperty("--platter-r", `${platterR}px`);
    anchor.style.setProperty("--band-inner-r", `${bandInnerR}px`);
    anchor.style.setProperty("--ring-fit-scale", `${fitScale.toFixed(3)}`);
  }

  function buildOuterItems() {
    const pinned = apps.filter((a) => a.section === "pinned").map((a) => ({ kind: "app", data: a }));
    const recent = apps.filter((a) => a.section === "recent").map((a) => ({ kind: "app", data: a }));
    const bin = apps.filter((a) => a.section === "bin").map((a) => ({ kind: "app", data: a }));

    const list = [...pinned, { kind: "spacer", id: "div-1" }, ...recent];
    if (!state.innerRing) {
      list.push({ kind: "spacer", id: "div-folders" });
      for (const f of INNER_FOLDERS) list.push({ kind: "folder", data: f });
    }
    list.push({ kind: "spacer", id: "div-bin", hairline: true });
    list.push(...bin);
    return list;
  }

  function computeAngles() {
    const items = state.outerItems;
    const total = items.reduce((s, it) => s + (it.kind === "spacer" ? 0.42 : 1), 0);
    let cursor = -Math.PI / 2; // 12 o'clock
    return items.map((it) => {
      const weight = it.kind === "spacer" ? 0.42 : 1;
      const span = (weight / total) * Math.PI * 2;
      const angle = cursor + span / 2;
      cursor += span;
      return angle;
    });
  }

  /* ── Render ring SVG rims, dividers, outer slots & inner chips ── */
  function renderRing() {
    computeGeometry();
    const { trackR, platterR, bandInnerR, innerR } = state.geometry;
    const angles = computeAngles();

    // Rim circles + radial dividers
    const size = platterR * 2 + 2;
    const c = size / 2;
    let svg = `<circle cx="${c}" cy="${c}" r="${platterR}"/>
               <circle class="rim-inner" cx="${c}" cy="${c}" r="${bandInnerR}"/>`;
    state.outerItems.forEach((it, idx) => {
      if (it.kind !== "spacer") return;
      const a = angles[idx];
      const r1 = bandInnerR + 8;
      const r2 = platterR - 8;
      svg += `<line class="ring-divider" x1="${c + Math.cos(a) * r1}" y1="${c + Math.sin(a) * r1}" x2="${c + Math.cos(a) * r2}" y2="${c + Math.sin(a) * r2}"/>`;
    });
    rimsSvg.setAttribute("viewBox", `0 0 ${size} ${size}`);
    rimsSvg.innerHTML = svg;

    // Outer slots
    slotsLayer.innerHTML = "";
    state.outerItems.forEach((it, idx) => {
      if (it.kind === "spacer") return;
      const data = it.data;
      const btn = document.createElement("button");
      btn.type = "button";
      btn.className = "ring-slot ring-interactive";
      if (data.section === "recent") btn.classList.add("is-recent");
      btn.dataset.idx = String(idx);
      btn.dataset.id = data.id;
      btn.setAttribute("aria-label", data.name);

      const x = Math.cos(angles[idx]) * trackR;
      const y = Math.sin(angles[idx]) * trackR;
      btn.style.setProperty("--sx", `${x.toFixed(1)}px`);
      btn.style.setProperty("--sy", `${y.toFixed(1)}px`);
      btn.style.setProperty("--slot-scale", "1");

      let extra = "";
      if (it.kind === "app" && data.running) {
        extra += `<span class="ring-running-dot"></span>`;
      }
      if (it.kind === "app" && data.badge) {
        extra += `<span class="ring-badge">${data.badge}</span>`;
      }
      btn.innerHTML = `<span class="ring-slot-icon">${data.icon}</span>${extra}`;

      btn.addEventListener("pointerenter", () => onOuterEnter(idx, it));
      btn.addEventListener("pointerleave", () => onOuterLeave(idx));
      btn.addEventListener("click", (e) => {
        e.stopPropagation();
        if (it.kind === "folder") {
          toggleStack(data.id);
        } else if (data.id === "bin") {
          showToast("Bin — 4 items (drag files here to trash)");
        } else if (data.windows && data.windows.length > 0 && state.activePreviewAppId !== data.id) {
          openPreview(data.id);
        } else {
          showToast(`Opened ${data.name}`);
        }
      });

      slotsLayer.appendChild(btn);
    });

    // Inner-ring chips
    innerLayer.innerHTML = "";
    if (state.innerRing) {
      const startAngle = -Math.PI / 2 - Math.PI / 4; // symmetrical 45°,135°,225°,315°
      INNER_FOLDERS.forEach((folder, i) => {
        const a = startAngle + (i / INNER_FOLDERS.length) * Math.PI * 2;
        const x = Math.cos(a) * innerR;
        const y = Math.sin(a) * innerR;

        const chip = document.createElement("button");
        chip.type = "button";
        chip.className = "inner-chip ring-interactive" + (folder.tinted ? " tinted" : "");
        if (state.activeStackFolderId === folder.id) chip.classList.add("active");
        chip.dataset.folderId = folder.id;
        chip.setAttribute("aria-label", folder.name);
        chip.style.setProperty("--ix", `${x.toFixed(1)}px`);
        chip.style.setProperty("--iy", `${y.toFixed(1)}px`);
        chip.innerHTML = folder.glyph;

        chip.addEventListener("pointerenter", () => {
          clearTimeout(previewHideTimer);
          setHubLabel(folder.name, folder.subtitle);
        });
        chip.addEventListener("pointerleave", () => {
          if (!state.activePreviewAppId && state.hoveredOuterIndex === null) clearHubLabel();
        });
        chip.addEventListener("click", (e) => {
          e.stopPropagation();
          toggleStack(folder.id);
        });

        innerLayer.appendChild(chip);
      });
    }

    positionAnchor();
  }

  /* ── Dock-style radial pop + neighbor arc push (reach = 2) ── */
  function applyMagnification(hoverIdx) {
    const { trackR } = state.geometry;
    const angles = computeAngles();
    const reach = 2;
    const maxPushRad = 0.085;

    slotsLayer.querySelectorAll(".ring-slot").forEach((el) => {
      const idx = Number(el.dataset.idx);
      const baseAngle = angles[idx];
      let angleOffset = 0;
      let radialLift = 0;
      let scale = 1;

      if (hoverIdx !== null) {
        const dist = idx - hoverIdx;
        const wrappedDist = Math.abs(dist) > state.outerItems.length / 2
          ? (dist > 0 ? dist - state.outerItems.length : dist + state.outerItems.length)
          : dist;
        const abs = Math.abs(wrappedDist);
        if (abs === 0) {
          scale = 1.52;
          radialLift = 11;
          el.classList.add("is-hovered");
        } else {
          el.classList.remove("is-hovered");
          if (abs <= reach) {
            const strength = 1 - abs / (reach + 1);
            angleOffset = Math.sign(wrappedDist) * maxPushRad * strength;
            scale = 1 + 0.14 * strength;
            radialLift = 3 * strength;
          }
        }
      } else {
        el.classList.remove("is-hovered");
      }

      const finalAngle = baseAngle + angleOffset;
      const r = trackR + radialLift;
      el.style.setProperty("--sx", `${(Math.cos(finalAngle) * r).toFixed(1)}px`);
      el.style.setProperty("--sy", `${(Math.sin(finalAngle) * r).toFixed(1)}px`);
      el.style.setProperty("--slot-scale", scale.toFixed(3));
    });
  }

  function onOuterEnter(idx, item) {
    clearTimeout(previewHideTimer);
    state.hoveredOuterIndex = idx;
    applyMagnification(idx);

    const data = item.data;
    if (item.kind === "folder") {
      setHubLabel(data.name, data.subtitle);
    } else if (data.id === "bin") {
      setHubLabel(data.name, data.subtitle);
      schedulePreviewHide(180);
    } else {
      const sub = data.windows.length > 0
        ? `${data.windows.length} ${data.windows.length === 1 ? "window" : "windows"}`
        : data.running ? "Running" : "Launch app";
      setHubLabel(data.name, sub);

      if (data.windows.length > 0 && !state.activeStackFolderId) {
        openPreview(data.id);
      } else if (!state.activeStackFolderId) {
        schedulePreviewHide(160);
      }
    }
  }

  function onOuterLeave(idx) {
    if (state.hoveredOuterIndex === idx) {
      state.hoveredOuterIndex = null;
      applyMagnification(null);
      clearHubLabel();
    }
    schedulePreviewHide(280);
  }

  function setHubLabel(title, sub) {
    hubLabel.innerHTML = `<strong>${title}</strong><span>${sub}</span>`;
    hub.classList.add("show-label");
  }

  function clearHubLabel() {
    hub.classList.remove("show-label");
  }

  /* ── Bare Floating Window Previews ── */
  function openPreview(appId) {
    const app = apps.find((a) => a.id === appId);
    if (!app || app.windows.length === 0) return;

    clearTimeout(previewHideTimer);
    closeStack();
    state.activePreviewAppId = appId;

    const cards = app.windows
      .map(
        (w) => `
      <div class="preview-tile ${w.minimized ? "is-minimized" : ""}" data-win-id="${w.id}" title="${w.title}${w.minimized ? " (Minimised)" : ""}">
        <button type="button" class="preview-tile-close" data-close-win="${w.id}" aria-label="Close ${w.title}">×</button>
        ${w.markup}
      </div>`
      )
      .join("");

    const dots = app.windows.length > 1
      ? `<div class="preview-dots">${app.windows.map((_, i) => `<span class="${i === 0 ? "active" : ""}"></span>`).join("")}</div>`
      : "";

    previewPanel.innerHTML = `<div class="preview-cards">${cards}</div>${dots}`;

    previewPanel.querySelectorAll("[data-close-win]").forEach((btn) => {
      btn.addEventListener("click", (e) => {
        e.stopPropagation();
        const winId = btn.dataset.closeWin;
        app.windows = app.windows.filter((w) => w.id !== winId);
        showToast(`Closed window in ${app.name}`);
        if (app.windows.length === 0) {
          hidePreview();
          clearHubLabel();
        } else {
          setHubLabel(app.name, `${app.windows.length} ${app.windows.length === 1 ? "window" : "windows"}`);
          openPreview(app.id);
        }
      });
    });

    previewPanel.querySelectorAll(".preview-tile").forEach((tile) => {
      tile.addEventListener("click", (e) => {
        if (e.target.closest("[data-close-win]")) return;
        e.stopPropagation();
        showToast(`Focused "${tile.title}"`);
      });
    });

    // Choose the side with more room and constrain width so previews never overlap the ring
    const sRect = stage.getBoundingClientRect();
    const ringScaledR = state.geometry.platterR * state.geometry.fitScale;
    const gap = 30; // clears popped icon outward lift
    const spaceRight = Math.max(0, sRect.width - (state.centerX + ringScaledR) - gap - 14);
    const spaceLeft = Math.max(0, state.centerX - ringScaledR - gap - 14);
    const useRight = spaceRight >= spaceLeft;
    const availW = useRight ? spaceRight : spaceLeft;

    const estW = Math.min(app.windows.length * 152 - 10, Math.max(142, availW));
    const estH = estW < app.windows.length * 142 ? 228 : 132;
    previewPanel.style.setProperty("--preview-max-w", `${Math.floor(Math.max(142, availW))}px`);

    if (availW >= 150) {
      const left = useRight
        ? state.centerX + ringScaledR + gap
        : Math.max(14, state.centerX - ringScaledR - gap - estW);
      const top = Math.min(Math.max(40, state.centerY - estH / 2), Math.max(40, sRect.height - estH - 54));
      previewPanel.style.left = `${left.toFixed(0)}px`;
      previewPanel.style.top = `${top.toFixed(0)}px`;
    } else {
      // Narrow mobile fallback: center neatly below menu bar above the ring
      previewPanel.style.left = `${Math.max(12, (sRect.width - Math.min(300, sRect.width - 24)) / 2).toFixed(0)}px`;
      previewPanel.style.top = "38px";
      previewPanel.style.setProperty("--preview-max-w", `${Math.min(300, sRect.width - 24)}px`);
    }
    previewPanel.classList.add("open");
  }

  function schedulePreviewHide(delay = 280) {
    clearTimeout(previewHideTimer);
    previewHideTimer = setTimeout(() => {
      if (state.hoveredOuterIndex === null) hidePreview();
    }, delay);
  }

  function hidePreview() {
    state.activePreviewAppId = null;
    previewPanel.classList.remove("open");
  }

  previewPanel.addEventListener("pointerenter", () => clearTimeout(previewHideTimer));
  previewPanel.addEventListener("pointerleave", () => schedulePreviewHide(220));

  /* ── Interactive Folder Stacks + Quick Look ── */
  function toggleStack(folderId) {
    if (state.activeStackFolderId === folderId) {
      closeStack();
      return;
    }
    hidePreview();
    state.activeStackFolderId = folderId;
    state.stackPath = [];
    state.quickLookItem = null;
    state.quickLookZoom = 1;
    renderStack();
    highlightInnerChip();
  }

  function closeStack() {
    state.activeStackFolderId = null;
    state.stackPath = [];
    state.hoveredStackItem = null;
    stackPanel.classList.remove("open");
    closeQuickLook();
    highlightInnerChip();
  }

  function highlightInnerChip() {
    innerLayer.querySelectorAll(".inner-chip").forEach((el) => {
      el.classList.toggle("active", el.dataset.folderId === state.activeStackFolderId);
    });
  }

  function getActiveFolderItems() {
    const root = INNER_FOLDERS.find((f) => f.id === state.activeStackFolderId);
    if (!root) return { root: null, items: [], crumbs: [] };
    let items = root.items;
    const crumbs = [{ name: root.name, level: 0 }];
    state.stackPath.forEach((folderName, idx) => {
      const sub = items.find((i) => i.kind === "folder" && i.name === folderName);
      if (sub) {
        items = sub.children;
        crumbs.push({ name: sub.name, level: idx + 1 });
      }
    });
    return { root, items, crumbs };
  }

  function renderStack() {
    const { root, items, crumbs } = getActiveFolderItems();
    if (!root) return;

    const viewSwitch = `
      <div class="stack-views">
        ${["fan", "grid", "list"]
          .map((m) => `<button type="button" data-view="${m}" class="${state.stackView === m ? "active" : ""}">${m[0].toUpperCase() + m.slice(1)}</button>`)
          .join("")}
      </div>`;

    const crumbHtml = crumbs
      .map((c, idx) => {
        const isLast = idx === crumbs.length - 1;
        return `${idx > 0 ? '<span style="opacity:0.4">›</span>' : ""}<button type="button" data-crumb="${c.level}" class="${isLast ? "active" : ""}">${c.name}</button>`;
      })
      .join("");

    if (state.stackView === "fan") {
      const side = placeBesideRing(stackPanel, 240, 260, true);
      stackPanel.innerHTML = `
        <div class="stack-fan">
          ${items
            .slice(0, 6)
            .map((it, i) => {
              const bow = (side === "right" ? 1 : -1) * Math.round(i * i * 1.4);
              return `
                <button type="button" class="fan-item ${side === "left" ? "align-left" : ""}" style="transform:translateX(${bow}px)" data-entry="${it.id}">
                  <span class="stack-entry-icon" style="background:${it.color}">${it.kind === "folder" ? "▸" : it.ext}</span>
                  <span class="fan-pill">${it.name}</span>
                </button>`;
            })
            .join("")}
          <div class="fan-toolbar">
            <div class="stack-crumbs">${crumbHtml}</div>
            ${viewSwitch}
            <button type="button" class="stack-close" data-close-stack aria-label="Close stack">×</button>
          </div>
        </div>`;
    } else {
      const listCls = state.stackView === "list" ? "stack-items-list" : "stack-items-grid";
      stackPanel.innerHTML = `
        <div class="stack-card">
          <div class="stack-header">
            <div class="stack-crumbs">${crumbHtml}</div>
            ${viewSwitch}
            <button type="button" class="stack-close" data-close-stack aria-label="Close stack">×</button>
          </div>
          <div class="${listCls}">
            ${items
              .map((it) => {
                const isSel = state.quickLookItem && state.quickLookItem.id === it.id;
                if (state.stackView === "list") {
                  return `
                    <button type="button" class="stack-entry ${isSel ? "active" : ""}" data-entry="${it.id}">
                      <span class="stack-entry-main">
                        <span class="stack-entry-icon" style="background:${it.color}">${it.kind === "folder" ? "▸" : it.ext}</span>
                        <span class="stack-entry-label">${it.name}</span>
                      </span>
                      <span class="stack-entry-meta">${it.size}</span>
                    </button>`;
                }
                return `
                  <button type="button" class="stack-entry ${isSel ? "active" : ""}" data-entry="${it.id}">
                    <span class="stack-entry-icon" style="background:${it.color}">${it.kind === "folder" ? "▸" : it.ext}</span>
                    <span class="stack-entry-label">${it.name}</span>
                  </button>`;
              })
              .join("")}
          </div>
        </div>`;
      placeBesideRing(stackPanel, 266, 230);
    }

    stackPanel.classList.add("open");

    stackPanel.querySelectorAll("[data-view]").forEach((btn) => {
      btn.addEventListener("click", (e) => {
        e.stopPropagation();
        state.stackView = btn.dataset.view;
        renderStack();
      });
    });

    stackPanel.querySelectorAll("[data-crumb]").forEach((btn) => {
      btn.addEventListener("click", (e) => {
        e.stopPropagation();
        const level = Number(btn.dataset.crumb);
        state.stackPath = state.stackPath.slice(0, level);
        closeQuickLook();
        renderStack();
      });
    });

    const closeBtn = stackPanel.querySelector("[data-close-stack]");
    if (closeBtn) closeBtn.addEventListener("click", (e) => { e.stopPropagation(); closeStack(); });

    stackPanel.querySelectorAll("[data-entry]").forEach((btn) => {
      const entry = items.find((i) => i.id === btn.dataset.entry);
      btn.addEventListener("pointerenter", () => { state.hoveredStackItem = entry; });
      btn.addEventListener("click", (e) => {
        e.stopPropagation();
        if (entry.kind === "folder") {
          state.stackPath.push(entry.name);
          closeQuickLook();
          renderStack();
        } else {
          openQuickLook(entry);
        }
      });
    });
  }

  function openQuickLook(item) {
    state.quickLookItem = item;
    state.quickLookZoom = 1;
    renderQuickLook();
    renderStack();
  }

  function closeQuickLook() {
    state.quickLookItem = null;
    qlPanel.classList.remove("open");
  }

  function renderQuickLook() {
    const item = state.quickLookItem;
    if (!item) return;

    qlPanel.innerHTML = `
      <div class="ql-bar">
        <span>${item.name}</span>
        <div class="ql-controls">
          <button type="button" data-ql-zoom="-0.25" aria-label="Zoom out">−</button>
          <button type="button" data-ql-reset aria-label="Reset zoom">1:1</button>
          <button type="button" data-ql-zoom="0.25" aria-label="Zoom in">+</button>
          <button type="button" data-ql-close aria-label="Close Quick Look">×</button>
        </div>
      </div>
      <div class="ql-canvas">
        <div class="ql-inner" style="transform:scale(${state.quickLookZoom})">
          ${renderQuickLookContent(item)}
        </div>
      </div>`;

    const sRect = stage.getBoundingClientRect();
    const ringScaledR = state.geometry.platterR * state.geometry.fitScale;
    const ringLeft = state.centerX - ringScaledR;
    const ringRight = state.centerX + ringScaledR;
    const stLeft = parseFloat(stackPanel.style.left) || sRect.width / 2;
    const stTop = parseFloat(stackPanel.style.top) || sRect.height / 2;
    const stackOnLeft = stLeft + 133 < state.centerX;
    const qlW = 224;
    const qlH = 206;
    const gap = 28;

    let qlLeft;
    let qlTop = Math.min(Math.max(40, stTop), Math.max(40, sRect.height - qlH - 52));

    if (stackOnLeft) {
      // Place on the opposite (right) side of the ring so it never overlaps the ring or stack
      if (ringRight + gap + qlW <= sRect.width - 14) {
        qlLeft = ringRight + gap;
        qlTop = Math.min(Math.max(40, state.centerY - qlH / 2), Math.max(40, sRect.height - qlH - 52));
      } else if (stLeft - qlW - 12 >= 14) {
        qlLeft = stLeft - qlW - 12;
      } else {
        qlLeft = Math.max(14, stLeft);
        qlTop = Math.max(40, stTop - qlH - 10);
      }
    } else {
      // Stack is on the right side of the ring: put Quick Look on the opposite (left) side of the ring
      if (ringLeft - gap - qlW >= 14) {
        qlLeft = ringLeft - gap - qlW;
        qlTop = Math.min(Math.max(40, state.centerY - qlH / 2), Math.max(40, sRect.height - qlH - 52));
      } else if (stLeft + 278 + qlW <= sRect.width - 14) {
        qlLeft = stLeft + 278;
      } else {
        qlLeft = Math.min(sRect.width - qlW - 14, stLeft);
        qlTop = Math.max(40, stTop - qlH - 10);
      }
    }

    qlPanel.style.left = `${qlLeft.toFixed(0)}px`;
    qlPanel.style.top = `${qlTop.toFixed(0)}px`;
    qlPanel.classList.add("open");

    qlPanel.querySelectorAll("[data-ql-zoom]").forEach((btn) => {
      btn.addEventListener("click", (e) => {
        e.stopPropagation();
        state.quickLookZoom = Math.min(2, Math.max(0.5, state.quickLookZoom + Number(btn.dataset.qlZoom)));
        qlPanel.querySelector(".ql-inner").style.transform = `scale(${state.quickLookZoom})`;
      });
    });
    qlPanel.querySelector("[data-ql-reset]").addEventListener("click", (e) => {
      e.stopPropagation();
      state.quickLookZoom = 1;
      qlPanel.querySelector(".ql-inner").style.transform = "scale(1)";
    });
    qlPanel.querySelector("[data-ql-close]").addEventListener("click", (e) => {
      e.stopPropagation();
      closeQuickLook();
      renderStack();
    });
  }

  /* Smart placement beside ring (auto-flips to side with room) */
  function placeBesideRing(el, estWidth, estHeight, returnSide = false) {
    const sRect = stage.getBoundingClientRect();
    const ringScaledR = state.geometry.platterR * state.geometry.fitScale;
    const gap = 28;
    const spaceRight = sRect.width - (state.centerX + ringScaledR);
    const spaceLeft = state.centerX - ringScaledR;
    const side = spaceRight >= estWidth + 24 || spaceRight >= spaceLeft ? "right" : "left";

    let left = side === "right"
      ? state.centerX + ringScaledR + gap
      : state.centerX - ringScaledR - gap - estWidth;

    left = Math.min(Math.max(14, left), Math.max(14, sRect.width - estWidth - 14));
    const top = Math.min(Math.max(40, state.centerY - estHeight / 2), Math.max(40, sRect.height - estHeight - 54));

    el.style.left = `${left.toFixed(0)}px`;
    el.style.top = `${top.toFixed(0)}px`;
    return returnSide ? side : undefined;
  }

  function positionAnchor() {
    const rect = stage.getBoundingClientRect();
    const r = state.geometry.platterR * state.geometry.fitScale;
    const minX = Math.min(rect.width / 2, r + 18);
    const maxX = Math.max(rect.width / 2, rect.width - r - 18);
    const minY = Math.min(rect.height / 2, r + 42);
    const maxY = Math.max(rect.height / 2, rect.height - r - 56);

    if (!state.centerX && !state.centerY) {
      state.centerX = rect.width / 2;
      state.centerY = rect.height / 2 - 4;
    } else {
      state.centerX = Math.min(Math.max(minX, state.centerX), maxX);
      state.centerY = Math.min(Math.max(minY, state.centerY), maxY);
    }

    anchor.style.left = `${state.centerX.toFixed(0)}px`;
    anchor.style.top = `${state.centerY.toFixed(0)}px`;
  }

  function openRingAt(x, y) {
    state.centerX = x;
    state.centerY = y;
    positionAnchor();
    state.open = true;
    stage.classList.add("ring-open");
    // Force quick re-swirl when invoking at a new spot
    anchor.classList.remove("open");
    void anchor.offsetWidth;
    anchor.classList.add("open");
    startStats();
  }

  function closeRing() {
    state.open = false;
    state.hoveredOuterIndex = null;
    applyMagnification(null);
    clearHubLabel();
    hidePreview();
    closeStack();
    anchor.classList.remove("open");
    stage.classList.remove("ring-open");
    stopStats();
  }

  /* ── 1 Hz Live Hub Telemetry (runs ONLY while ring is open!) ── */
  let cpu = 14, gpu = 8, ram = 54, down = 2.4, up = 0.6;
  function updateHubStats() {
    cpu = clamp(cpu + (Math.random() - 0.5) * 6, 4, 42);
    gpu = clamp(gpu + (Math.random() - 0.5) * 5, 2, 34);
    ram = clamp(ram + (Math.random() - 0.5) * 1.4, 46, 68);
    down = clamp(down + (Math.random() - 0.45) * 1.8, 0.1, 14.8);
    up = clamp(up + (Math.random() - 0.5) * 0.6, 0.05, 4.2);

    hubStats.innerHTML = `
      <div class="hub-metrics-row">
        <div class="hub-metric"><strong>${Math.round(cpu)}%</strong><small>CPU</small></div>
        <div class="hub-metric"><strong>${Math.round(gpu)}%</strong><small>GPU</small></div>
        <div class="hub-metric"><strong>${Math.round(ram)}%</strong><small>RAM</small></div>
      </div>
      <div class="hub-divider"></div>
      <div class="hub-net">
        <span class="down">↓ ${down.toFixed(1)} MB/s</span>
        <span class="up">↑ ${up.toFixed(2)} MB/s</span>
      </div>`;
  }
  const clamp = (n, min, max) => Math.min(max, Math.max(min, n));

  function startStats() {
    stopStats();
    updateHubStats();
    statsInterval = setInterval(updateHubStats, 1000);
  }
  function stopStats() {
    clearInterval(statsInterval);
    statsInterval = null;
  }

  /* ── Event Wiring ── */
  stage.addEventListener("click", (e) => {
    if (
      e.target.closest(".ring-slot") ||
      e.target.closest(".inner-chip") ||
      e.target.closest(".ring-hub") ||
      e.target.closest(".preview-panel") ||
      e.target.closest(".stack-panel") ||
      e.target.closest(".ql-panel")
    ) {
      return;
    }
    const rect = stage.getBoundingClientRect();
    const x = e.clientX - rect.left;
    const y = e.clientY - rect.top;
    hidePreview();
    closeStack();
    openRingAt(x, y);
  });

  // Clicking center hub shows subtle feedback or closes active panels
  hub.addEventListener("click", (e) => {
    e.stopPropagation();
    hidePreview();
    closeStack();
    showToast("Live vitals · 1 Hz while ring is open");
  });

  // Keyboard shortcuts: Escape closes, Option+Space toggles, Space opens Quick Look on hovered stack file
  window.addEventListener("keydown", (e) => {
    if (e.target.tagName === "INPUT" || e.target.tagName === "TEXTAREA") return;
    if (e.key === "Escape") {
      if (state.quickLookItem) {
        closeQuickLook();
        renderStack();
      } else if (state.activeStackFolderId) {
        closeStack();
      } else if (state.activePreviewAppId) {
        hidePreview();
      } else if (state.open) {
        closeRing();
      }
    } else if (e.altKey && e.code === "Space") {
      e.preventDefault();
      if (state.open) {
        closeRing();
      } else {
        const rect = stage.getBoundingClientRect();
        openRingAt(rect.width / 2, rect.height / 2 - 4);
      }
    } else if (e.code === "Space" && state.activeStackFolderId && state.hoveredStackItem && state.hoveredStackItem.kind === "file") {
      e.preventDefault();
      openQuickLook(state.hoveredStackItem);
    }
  });

  // Toolbar controls below stage
  if (toggleInnerBtn) {
    toggleInnerBtn.addEventListener("click", () => {
      state.innerRing = !state.innerRing;
      toggleInnerBtn.classList.toggle("active", state.innerRing);
      closeStack();
      hidePreview();
      renderRing();
      showToast(state.innerRing ? "Inner ring on" : "Inner ring off — folders moved to outer track");
    });
  }

  if (toggleGlassBtn) {
    toggleGlassBtn.addEventListener("click", () => {
      state.solidMode = !state.solidMode;
      stage.classList.toggle("ring-solid", state.solidMode);
      toggleGlassBtn.classList.toggle("active", !state.solidMode);
      toggleGlassBtn.querySelector("span").textContent = state.solidMode ? "Solid Fallback" : "Liquid Glass";
    });
  }

  if (invokeCenterBtn) {
    invokeCenterBtn.addEventListener("click", () => {
      const rect = stage.getBoundingClientRect();
      hidePreview();
      closeStack();
      openRingAt(rect.width / 2, rect.height / 2 - 4);
    });
  }

  // Recompute fit scale on resize
  let resizeRaf = null;
  window.addEventListener("resize", () => {
    cancelAnimationFrame(resizeRaf);
    resizeRaf = requestAnimationFrame(() => {
      if (state.open) {
        computeGeometry();
        positionAnchor();
      }
    });
  });

  // Prevent unused warning on band ref
  void band;

  // Boot ring open at center
  renderRing();
  stage.classList.add("ring-open");
  requestAnimationFrame(() => {
    anchor.classList.add("open");
    startStats();
  });
}
