/* Structured data & crisp inline SVG macOS icons for the interactive Odocku playground */

const squircle = (bg, inner, defs = "") => `
  <svg viewBox="0 0 64 64" fill="none" xmlns="http://www.w3.org/2000/svg" aria-hidden="true">
    <defs>${defs}</defs>
    <rect x="2" y="2" width="60" height="60" rx="14.5" fill="${bg}"/>
    <rect x="2.5" y="2.5" width="59" height="59" rx="14" stroke="rgba(255,255,255,0.22)" stroke-width="1"/>
    ${inner}
  </svg>
`;

export const APP_ICONS = {
  finder: squircle(
    "url(#ic-finder)",
    `<path d="M33 2C19 18 19 46 33 62H47.5C55.5 62 62 55.5 62 47.5V16.5C62 8.5 55.5 2 47.5 2H33Z" fill="#EFF6FF" fill-opacity="0.92"/>
     <path d="M22 21V27M42 21V27" stroke="#1E3A8A" stroke-width="3.2" stroke-linecap="round"/>
     <path d="M33 20C31 28 30 33 30 35H35" stroke="#1E3A8A" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"/>
     <path d="M18 40C23 47 41 47 46 40" stroke="#1E3A8A" stroke-width="3.2" stroke-linecap="round"/>`,
    `<linearGradient id="ic-finder" x1="0" y1="0" x2="64" y2="64"><stop stop-color="#38BDF8"/><stop offset="1" stop-color="#1D7AF3"/></linearGradient>`
  ),
  safari: squircle(
    "url(#ic-safari)",
    `<circle cx="32" cy="32" r="20" fill="#FFFFFF" fill-opacity="0.96"/>
     <circle cx="32" cy="32" r="18" stroke="#0A84FF" stroke-opacity="0.16" stroke-width="1.2" stroke-dasharray="1.5 3.2"/>
     <path d="M29.2 29.2L44 20L34.8 34.8L29.2 29.2Z" fill="#FF3B30"/>
     <path d="M29.2 29.2L20 44L34.8 34.8L29.2 29.2Z" fill="#D1D5DB"/>
     <circle cx="32" cy="32" r="2.2" fill="#FFFFFF"/>`,
    `<linearGradient id="ic-safari" x1="0" y1="0" x2="64" y2="64"><stop stop-color="#32ADE6"/><stop offset="1" stop-color="#0A84FF"/></linearGradient>`
  ),
  mail: squircle(
    "url(#ic-mail)",
    `<rect x="13" y="20" width="38" height="24" rx="4" fill="#FFFFFF"/>
     <path d="M14.5 22L32 35L49.5 22" stroke="#0A84FF" stroke-width="2.8" stroke-linecap="round" stroke-linejoin="round"/>`,
    `<linearGradient id="ic-mail" x1="0" y1="0" x2="0" y2="64"><stop stop-color="#38A8FF"/><stop offset="1" stop-color="#0066E6"/></linearGradient>`
  ),
  messages: squircle(
    "url(#ic-msg)",
    `<path d="M32 16C20.95 16 12 22.72 12 31C12 35.14 14.24 38.89 17.87 41.61L15.5 48.5L23.58 44.52C26.15 45.47 29.01 46 32 46C43.05 46 52 39.28 52 31C52 22.72 43.05 16 32 16Z" fill="#FFFFFF"/>`,
    `<linearGradient id="ic-msg" x1="0" y1="0" x2="0" y2="64"><stop stop-color="#5EEB73"/><stop offset="1" stop-color="#1FB844"/></linearGradient>`
  ),
  calendar: squircle(
    "url(#ic-cal)",
    `<rect x="2" y="2" width="60" height="17" rx="14" fill="url(#ic-cal-top)"/>
     <rect x="2" y="13" width="60" height="9" fill="#FF3B30"/>
     <text x="32" y="15.5" text-anchor="middle" fill="#FFFFFF" font-family="-apple-system,sans-serif" font-size="8.5" font-weight="700" letter-spacing="0.8">DEC</text>
     <text x="32" y="48" text-anchor="middle" fill="#1D1D1F" font-family="-apple-system,sans-serif" font-size="27" font-weight="700">21</text>`,
    `<linearGradient id="ic-cal" x1="0" y1="0" x2="0" y2="64"><stop stop-color="#FFFFFF"/><stop offset="1" stop-color="#EEF1F6"/></linearGradient>
     <linearGradient id="ic-cal-top" x1="0" y1="0" x2="0" y2="20"><stop stop-color="#FF6259"/><stop offset="1" stop-color="#FF3B30"/></linearGradient>`
  ),
  notes: squircle(
    "url(#ic-notes)",
    `<rect x="2" y="2" width="60" height="16" rx="14" fill="url(#ic-notes-top)"/>
     <rect x="2" y="12" width="60" height="7" fill="#F5B400"/>
     <path d="M12 28H52M12 37H52M12 46H40" stroke="#1D1D1F" stroke-opacity="0.22" stroke-width="2.4" stroke-linecap="round"/>`,
    `<linearGradient id="ic-notes" x1="0" y1="0" x2="0" y2="64"><stop stop-color="#FFFDF7"/><stop offset="1" stop-color="#F6F1E3"/></linearGradient>
     <linearGradient id="ic-notes-top" x1="0" y1="0" x2="0" y2="18"><stop stop-color="#FFD43B"/><stop offset="1" stop-color="#F5B400"/></linearGradient>`
  ),
  music: squircle(
    "url(#ic-music)",
    `<path d="M40 16V39.5C40 42.54 37.54 45 34.5 45C31.46 45 29 42.54 29 39.5C29 36.46 31.46 34 34.5 34C35.56 34 36.55 34.3 37.4 34.82V23.5L24.6 26.2V42.5C24.6 45.54 22.14 48 19.1 48C16.06 48 13.6 45.54 13.6 42.5C13.6 39.46 16.06 37 19.1 37C20.16 37 21.15 37.3 22 37.82V19.8L40 16Z" fill="#FFFFFF" transform="translate(5,0)"/>`,
    `<linearGradient id="ic-music" x1="0" y1="0" x2="64" y2="64"><stop stop-color="#FF5E7E"/><stop offset="1" stop-color="#FA233B"/></linearGradient>`
  ),
  xcode: squircle(
    "url(#ic-xcode)",
    `<rect x="14" y="16" width="36" height="32" rx="6" fill="rgba(255,255,255,0.20)" stroke="rgba(255,255,255,0.55)" stroke-width="1.5"/>
     <path d="M21 43L43 21" stroke="#FFFFFF" stroke-width="5" stroke-linecap="round"/>
     <path d="M35 16L48 29L43 34L30 21L35 16Z" fill="#FFFFFF"/>`,
    `<linearGradient id="ic-xcode" x1="0" y1="0" x2="64" y2="64"><stop stop-color="#3BA4FF"/><stop offset="1" stop-color="#1A5CE6"/></linearGradient>`
  ),
  terminal: squircle(
    "url(#ic-term)",
    `<path d="M18 24L27 32L18 40" stroke="#FFFFFF" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/>
     <path d="M32 41H45" stroke="#5AC8FA" stroke-width="4" stroke-linecap="round"/>`,
    `<linearGradient id="ic-term" x1="0" y1="0" x2="64" y2="64"><stop stop-color="#343844"/><stop offset="1" stop-color="#15171E"/></linearGradient>`
  ),
  settings: squircle(
    "url(#ic-set)",
    `<circle cx="32" cy="32" r="14" stroke="#FFFFFF" stroke-opacity="0.92" stroke-width="6.5" stroke-dasharray="6.5 4.5"/>
     <circle cx="32" cy="32" r="8.5" stroke="#FFFFFF" stroke-width="3"/>
     <circle cx="32" cy="32" r="3" fill="#FFFFFF"/>`,
    `<linearGradient id="ic-set" x1="0" y1="0" x2="64" y2="64"><stop stop-color="#98A0AC"/><stop offset="1" stop-color="#5B616E"/></linearGradient>`
  ),
  preview: squircle(
    "url(#ic-prev)",
    `<rect x="15" y="16" width="34" height="32" rx="6" fill="#FFFFFF" fill-opacity="0.94"/>
     <circle cx="28" cy="30" r="8" stroke="#0A84FF" stroke-width="3"/>
     <path d="M34 36L42 44" stroke="#0A84FF" stroke-width="3.2" stroke-linecap="round"/>`,
    `<linearGradient id="ic-prev" x1="0" y1="0" x2="64" y2="64"><stop stop-color="#38BDF8"/><stop offset="1" stop-color="#4F46E5"/></linearGradient>`
  ),
  activity: squircle(
    "url(#ic-act)",
    `<path d="M12 34H22L27 19L35 45L41 28L45 34H52" stroke="#30D158" stroke-width="3.6" stroke-linecap="round" stroke-linejoin="round"/>`,
    `<linearGradient id="ic-act" x1="0" y1="0" x2="64" y2="64"><stop stop-color="#272A36"/><stop offset="1" stop-color="#11131A"/></linearGradient>`
  ),
  bin: squircle(
    "url(#ic-bin)",
    `<path d="M21 22H43M27 22V18.5C27 17.67 27.67 17 28.5 17H35.5C36.33 17 37 17.67 37 18.5V22" stroke="#FFFFFF" stroke-width="2.8" stroke-linecap="round"/>
     <path d="M22.5 22L24.5 45C24.6 46.2 25.6 47 26.8 47H37.2C38.4 47 39.4 46.2 39.5 45L41.5 22" fill="rgba(255,255,255,0.22)" stroke="#FFFFFF" stroke-width="2.6" stroke-linejoin="round"/>
     <path d="M29 29V40M35 29V40" stroke="#FFFFFF" stroke-width="2.4" stroke-linecap="round"/>`,
    `<linearGradient id="ic-bin" x1="0" y1="0" x2="64" y2="64"><stop stop-color="#767D8C"/><stop offset="1" stop-color="#4B515E"/></linearGradient>`
  ),
  applications: squircle(
    "url(#ic-apps)",
    `<rect x="17" y="17" width="12" height="12" rx="3" fill="#FFFFFF"/>
     <rect x="35" y="17" width="12" height="12" rx="3" fill="#FFFFFF" fill-opacity="0.82"/>
     <rect x="17" y="35" width="12" height="12" rx="3" fill="#FFFFFF" fill-opacity="0.82"/>
     <rect x="35" y="35" width="12" height="12" rx="3" fill="#FFFFFF"/>`,
    `<linearGradient id="ic-apps" x1="0" y1="0" x2="64" y2="64"><stop stop-color="#60A5FA"/><stop offset="1" stop-color="#2563EB"/></linearGradient>`
  ),
  downloads: squircle(
    "url(#ic-dl)",
    `<circle cx="32" cy="32" r="18" fill="rgba(255,255,255,0.22)" stroke="#FFFFFF" stroke-width="2.2"/>
     <path d="M32 21V39M24 32L32 40L40 32" stroke="#FFFFFF" stroke-width="3.2" stroke-linecap="round" stroke-linejoin="round"/>`,
    `<linearGradient id="ic-dl" x1="0" y1="0" x2="64" y2="64"><stop stop-color="#5AC8FA"/><stop offset="1" stop-color="#0A84FF"/></linearGradient>`
  ),
  documents: squircle(
    "url(#ic-doc)",
    `<path d="M21 15H36L45 24V47C45 48.1 44.1 49 43 49H21C19.9 49 19 48.1 19 47V17C19 15.9 19.9 15 21 15Z" fill="#FFFFFF"/>
     <path d="M25 30H39M25 36H39M25 42H33" stroke="#64748B" stroke-width="2.4" stroke-linecap="round"/>`,
    `<linearGradient id="ic-doc" x1="0" y1="0" x2="64" y2="64"><stop stop-color="#94A3B8"/><stop offset="1" stop-color="#475569"/></linearGradient>`
  ),
  projects: squircle(
    "url(#ic-proj)",
    `<path d="M14 23C14 20.79 15.79 19 18 19H27L31 23H46C48.21 23 50 24.79 50 27V43C50 45.21 48.21 47 46 47H18C15.79 47 14 45.21 14 43V23Z" fill="rgba(255,255,255,0.92)"/>`,
    `<linearGradient id="ic-proj" x1="0" y1="0" x2="64" y2="64"><stop stop-color="#8B7DFF"/><stop offset="1" stop-color="#5E5CE6"/></linearGradient>`
  ),
};

export const GLYPHS = {
  apps: `<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="4" y="4" width="6.5" height="6.5" rx="1.6"/><rect x="13.5" y="4" width="6.5" height="6.5" rx="1.6"/><rect x="4" y="13.5" width="6.5" height="6.5" rx="1.6"/><rect x="13.5" y="13.5" width="6.5" height="6.5" rx="1.6"/></svg>`,
  downloads: `<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="9"/><path d="M12 8v8m-3.5-3.5L12 16l3.5-3.5"/></svg>`,
  documents: `<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M6 3h8l4 4v14H6z"/><path d="M14 3v4h4M9 13h6M9 17h4"/></svg>`,
  projects: `<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M3 7a2 2 0 0 1 2-2h4l2 2h8a2 2 0 0 1 2 2v8a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z"/></svg>`,
};

/* Rich miniature HTML window previews for running apps */
export const RING_APPS = [
  {
    id: "finder",
    name: "Finder",
    section: "pinned",
    running: true,
    icon: APP_ICONS.finder,
    windows: [
      {
        id: "f-1",
        title: "Downloads — 24 items",
        minimized: false,
        markup: `<div class="mock-win light"><div class="mock-bar"><i></i><i></i><i></i></div><div class="mock-body"><div class="mock-bar-line accent" style="width:45%"></div><div style="display:grid;grid-template-columns:repeat(3,1fr);gap:6px;margin-top:4px"><div style="height:26px;border-radius:5px;background:#DBEAFE"></div><div style="height:26px;border-radius:5px;background:#EDE9FE"></div><div style="height:26px;border-radius:5px;background:#FCE7F3"></div><div style="height:26px;border-radius:5px;background:#DCFCE7"></div><div style="height:26px;border-radius:5px;background:#FEF3C7"></div><div style="height:26px;border-radius:5px;background:#E0F2FE"></div></div></div></div>`,
      },
      {
        id: "f-2",
        title: "Odocku — Project",
        minimized: false,
        markup: `<div class="mock-win dark"><div class="mock-bar"><i></i><i></i><i></i></div><div class="mock-body"><div class="mock-bar-line" style="width:65%"></div><div class="mock-bar-line" style="width:82%"></div><div class="mock-bar-line" style="width:58%"></div><div class="mock-bar-line accent" style="width:40%"></div></div></div>`,
      },
    ],
  },
  {
    id: "safari",
    name: "Safari",
    section: "pinned",
    running: true,
    icon: APP_ICONS.safari,
    windows: [
      {
        id: "s-1",
        title: "Odocku — Your Dock, in a ring",
        minimized: false,
        markup: `<div class="mock-win light"><div class="mock-bar"><i></i><i></i><i></i></div><div class="mock-body"><div class="mock-hero-block"></div><div class="mock-bar-line" style="width:74%"></div><div class="mock-bar-line" style="width:58%"></div></div></div>`,
      },
      {
        id: "s-2",
        title: "GitHub — pers0n4ljesus/odocku",
        minimized: false,
        markup: `<div class="mock-win dark"><div class="mock-bar"><i></i><i></i><i></i></div><div class="mock-body"><div class="mock-bar-line accent" style="width:56%"></div><div class="mock-bar-line" style="width:86%"></div><div class="mock-bar-line" style="width:70%"></div><div class="mock-bar-line green" style="width:36%"></div></div></div>`,
      },
      {
        id: "s-3",
        title: "Apple Developer — Liquid Glass",
        minimized: true,
        markup: `<div class="mock-win light"><div class="mock-bar"><i></i><i></i><i></i></div><div class="mock-body"><div class="mock-bar-line" style="width:60%"></div><div class="mock-bar-line" style="width:88%"></div><div class="mock-bar-line" style="width:48%"></div></div></div>`,
      },
    ],
  },
  {
    id: "mail",
    name: "Mail",
    section: "pinned",
    running: true,
    badge: 3,
    icon: APP_ICONS.mail,
    windows: [
      {
        id: "m-1",
        title: "Inbox — 3 unread",
        minimized: false,
        markup: `<div class="mock-win dark"><div class="mock-bar"><i></i><i></i><i></i></div><div class="mock-body"><div class="mock-bar-line accent" style="width:50%"></div><div class="mock-bar-line" style="width:92%"></div><div class="mock-bar-line" style="width:78%"></div><div class="mock-bar-line" style="width:66%"></div></div></div>`,
      },
    ],
  },
  {
    id: "messages",
    name: "Messages",
    section: "pinned",
    running: true,
    badge: 2,
    icon: APP_ICONS.messages,
    windows: [
      {
        id: "msg-1",
        title: "Design Team",
        minimized: false,
        markup: `<div class="mock-win dark"><div class="mock-bar"><i></i><i></i><i></i></div><div class="mock-body" style="justify-content:center;gap:6px"><div style="align-self:flex-start;width:62%;height:16px;border-radius:8px;background:rgba(255,255,255,0.16)"></div><div style="align-self:flex-end;width:58%;height:16px;border-radius:8px;background:#0A84FF"></div><div style="align-self:flex-start;width:44%;height:16px;border-radius:8px;background:rgba(255,255,255,0.16)"></div></div></div>`,
      },
    ],
  },
  {
    id: "calendar",
    name: "Calendar",
    section: "pinned",
    running: false,
    icon: APP_ICONS.calendar,
    windows: [],
  },
  {
    id: "notes",
    name: "Notes",
    section: "pinned",
    running: true,
    icon: APP_ICONS.notes,
    windows: [
      {
        id: "n-1",
        title: "Ring Motion Spec",
        minimized: false,
        markup: `<div class="mock-win light"><div class="mock-bar"><i></i><i></i><i></i></div><div class="mock-body"><div class="mock-bar-line" style="width:55%;background:#F5B400;opacity:0.85"></div><div class="mock-bar-line" style="width:90%"></div><div class="mock-bar-line" style="width:76%"></div><div class="mock-bar-line" style="width:62%"></div></div></div>`,
      },
      {
        id: "n-2",
        title: "v0.5.1 Checklist",
        minimized: true,
        markup: `<div class="mock-win light"><div class="mock-bar"><i></i><i></i><i></i></div><div class="mock-body"><div class="mock-bar-line green" style="width:46%"></div><div class="mock-bar-line" style="width:82%"></div><div class="mock-bar-line" style="width:68%"></div></div></div>`,
      },
    ],
  },
  {
    id: "music",
    name: "Music",
    section: "pinned",
    running: false,
    icon: APP_ICONS.music,
    windows: [],
  },
  {
    id: "xcode",
    name: "Xcode",
    section: "pinned",
    running: true,
    icon: APP_ICONS.xcode,
    windows: [
      {
        id: "x-1",
        title: "RingGeometry.swift",
        minimized: false,
        markup: `<div class="mock-win code"><div class="mock-bar"><i></i><i></i><i></i></div><div class="mock-body"><div class="mock-code-text">struct RingGeometry {
  let slotSize: CGFloat
  let hubDiameter: CGFloat
  let bandGap: CGFloat
  func radius(for count: Int)
}</div></div></div>`,
      },
      {
        id: "x-2",
        title: "Odocku — Build Succeeded",
        minimized: false,
        markup: `<div class="mock-win code"><div class="mock-bar"><i></i><i></i><i></i></div><div class="mock-body"><div class="mock-bar-line green" style="width:60%"></div><div class="mock-code-text">Swift 6 · arm64 · 0 warnings
Idle: 0% CPU · 19 MB
Open: ~34 ms first frame</div></div></div>`,
      },
    ],
  },
  {
    id: "terminal",
    name: "Terminal",
    section: "pinned",
    running: true,
    icon: APP_ICONS.terminal,
    windows: [
      {
        id: "t-1",
        title: "zsh — scripts/release.sh",
        minimized: false,
        markup: `<div class="mock-win term"><div class="mock-bar"><i></i><i></i><i></i></div><div class="mock-body"><div class="mock-code-text" style="color:#9AE6B4">$ scripts/test.sh
Test Suite passed (0.4s)
$ scripts/release.sh
RELEASE OK → 5.0 MB</div></div></div>`,
      },
    ],
  },
  {
    id: "settings",
    name: "System Settings",
    section: "pinned",
    running: false,
    icon: APP_ICONS.settings,
    windows: [],
  },
  /* Recent / running apps (between dividers) */
  {
    id: "preview",
    name: "Preview",
    section: "recent",
    running: true,
    icon: APP_ICONS.preview,
    windows: [
      {
        id: "p-1",
        title: "LiquidGlass-Spec.png",
        minimized: false,
        markup: `<div class="mock-win dark"><div class="mock-bar"><i></i><i></i><i></i></div><div class="mock-body" style="align-items:center;justify-content:center"><div style="width:42px;height:42px;border-radius:50%;border:6px solid #0A84FF;display:flex;align-items:center;justify-content:center"><div style="width:12px;height:12px;border-radius:50%;background:#7D5CFF"></div></div></div></div>`,
      },
    ],
  },
  {
    id: "activity",
    name: "Activity Monitor",
    section: "recent",
    running: true,
    icon: APP_ICONS.activity,
    windows: [
      {
        id: "a-1",
        title: "Memory — Odocku 19 MB",
        minimized: false,
        markup: `<div class="mock-win dark"><div class="mock-bar"><i></i><i></i><i></i></div><div class="mock-body" style="justify-content:center"><div style="display:flex;align-items:flex-end;gap:4px;height:42px"><i style="flex:1;height:18%;background:#30D158;border-radius:2px"></i><i style="flex:1;height:26%;background:#30D158;border-radius:2px"></i><i style="flex:1;height:14%;background:#30D158;border-radius:2px"></i><i style="flex:1;height:22%;background:#30D158;border-radius:2px"></i><i style="flex:1;height:16%;background:#30D158;border-radius:2px"></i><i style="flex:1;height:20%;background:#30D158;border-radius:2px"></i></div></div></div>`,
      },
    ],
  },
  /* Bin (last slot, before 12 o'clock) */
  {
    id: "bin",
    name: "Bin",
    subtitle: "4 items",
    section: "bin",
    running: false,
    icon: APP_ICONS.bin,
    windows: [],
  },
];

/* Inner-ring stacks with nested subfolders & Quick Look preview content */
export const INNER_FOLDERS = [
  {
    id: "applications",
    name: "Applications",
    subtitle: "38 apps",
    glyph: GLYPHS.apps,
    icon: APP_ICONS.applications,
    tinted: false,
    items: [
      { id: "a-sf", name: "Safari", kind: "file", ext: "APP", color: "#0A84FF", size: "System", previewType: "card", previewTitle: "Safari.app", previewBody: "Web browser · Running (3 windows)" },
      { id: "a-xc", name: "Xcode", kind: "file", ext: "APP", color: "#2563EB", size: "4.2 GB", previewType: "code", previewTitle: "Xcode.app", previewBody: "Version 26.0\nSwift 6 Toolchain\narm64 native" },
      { id: "a-tm", name: "Terminal", kind: "file", ext: "APP", color: "#1E293B", size: "System", previewType: "code", previewTitle: "Terminal.app", previewBody: "$ odocku --version\n0.5.1 (build 8)" },
      { id: "a-od", name: "Odocku", kind: "file", ext: "APP", color: "#7D5CFF", size: "11 MB", previewType: "ring", previewTitle: "Odocku.app", previewBody: "Your Dock, in a ring." },
      { id: "a-ut", name: "Utilities", kind: "folder", color: "#64748B", size: "6 items", children: [
        { id: "u-am", name: "Activity Mon.", kind: "file", ext: "APP", color: "#16A34A", size: "System", previewType: "code", previewTitle: "Activity Monitor", previewBody: "Odocku: 0% CPU\nFootprint: 19.0 MB" },
        { id: "u-dg", name: "DockGuard", kind: "file", ext: "AG", color: "#0EA5E9", size: "1 MB", previewType: "card", previewTitle: "DockGuard LaunchAgent", previewBody: "Restores native Dock on crash or quit." },
      ]},
    ],
  },
  {
    id: "downloads",
    name: "Downloads",
    subtitle: "24 items",
    glyph: GLYPHS.downloads,
    icon: APP_ICONS.downloads,
    tinted: false,
    items: [
      { id: "d-design", name: "Design", kind: "folder", color: "#5E5CE6", size: "3 items", children: [
        { id: "d-ring", name: "ring-v5.fig", kind: "file", ext: "FIG", color: "#EC4899", size: "816 KB", previewType: "ring", previewTitle: "ring-v5.fig", previewBody: "Liquid Glass annulus geometry" },
        { id: "d-icon", name: "icon.svg", kind: "file", ext: "SVG", color: "#0A84FF", size: "1.2 KB", previewType: "ring", previewTitle: "icon.svg", previewBody: "#5AC8FA → #0A84FF → #7D5CFF" },
        { id: "d-spec", name: "tokens.css", kind: "file", ext: "CSS", color: "#14B8A6", size: "4.8 KB", previewType: "code", previewTitle: "tokens.css", previewBody: "--brand-blue: #0A84FF;\n--brand-violet: #7D5CFF;\n--glass-blur: blur(26px);" },
      ]},
      { id: "d-dmg", name: "Odocku.dmg", kind: "file", ext: "DMG", color: "#0A84FF", size: "5.0 MB", previewType: "ring", previewTitle: "Odocku-0.6.0.dmg", previewBody: "macOS 14+ · Apple Silicon" },
      { id: "d-notes", name: "notes.md", kind: "file", ext: "MD", color: "#64748B", size: "2.4 KB", previewType: "code", previewTitle: "notes.md", previewBody: "# v0.5.1\n- Inline Quick Look zoom\n- Multi-open stacks\n- 1 Hz hub monitor" },
      { id: "d-shots", name: "shot.png", kind: "file", ext: "PNG", color: "#F59E0B", size: "362 KB", previewType: "card", previewTitle: "shot.png", previewBody: "2560 × 1440 · Liquid Glass" },
      { id: "d-swift", name: "Ring.swift", kind: "file", ext: "SW", color: "#F97316", size: "6.1 KB", previewType: "code", previewTitle: "Ring.swift", previewBody: "struct RingView: View {\n  @State var hovered: Slot?\n  var body: some View { … }\n}" },
    ],
  },
  {
    id: "documents",
    name: "Documents",
    subtitle: "12 items",
    glyph: GLYPHS.documents,
    icon: APP_ICONS.documents,
    tinted: false,
    items: [
      { id: "doc-rd", name: "ROADMAP.md", kind: "file", ext: "MD", color: "#0A84FF", size: "8.2 KB", previewType: "code", previewTitle: "ROADMAP.md", previewBody: "M0–M10: Shipped ✓\n✓ Liquid Glass Ring\n✓ Window Previews\n✓ DockGuard" },
      { id: "doc-ar", name: "ARCH.md", kind: "file", ext: "MD", color: "#6366F1", size: "5.4 KB", previewType: "code", previewTitle: "ARCHITECTURE.md", previewBody: "OdockuCore (pure)\nOdockuSystem (macOS)\nOdockuDesign (Glass)" },
      { id: "doc-ls", name: "LICENSE", kind: "file", ext: "TXT", color: "#64748B", size: "35 KB", previewType: "card", previewTitle: "GNU GPL v3.0", previewBody: "Free & open source software." },
      { id: "doc-cfg", name: "backup.json", kind: "file", ext: "JSN", color: "#10B981", size: "1.9 KB", previewType: "code", previewTitle: "backup.json", previewBody: "{\n  \"shortcut\": \"opt+space\",\n  \"innerRing\": true,\n  \"glass\": \"auto\"\n}" },
    ],
  },
  {
    id: "projects",
    name: "Projects",
    subtitle: "Custom folder",
    glyph: GLYPHS.projects,
    icon: APP_ICONS.projects,
    tinted: true,
    items: [
      { id: "pr-od", name: "odocku", kind: "folder", color: "#7D5CFF", size: "2 items", children: [
        { id: "pr-rm", name: "README.md", kind: "file", ext: "MD", color: "#0A84FF", size: "2.3 KB", previewType: "ring", previewTitle: "README.md", previewBody: "Your Dock, in a ring." },
        { id: "pr-pr", name: "project.yml", kind: "file", ext: "YML", color: "#F59E0B", size: "3.7 KB", previewType: "code", previewTitle: "project.yml", previewBody: "name: Odocku\ndeploymentTarget:\n  macOS: \"26.0\"" },
      ]},
      { id: "pr-sc", name: "release.sh", kind: "file", ext: "SH", color: "#16A34A", size: "5.0 KB", previewType: "code", previewTitle: "scripts/release.sh", previewBody: "#!/usr/bin/env bash\nhdiutil create -fs APFS\ngenerate_appcast --account odocku" },
      { id: "pr-ap", name: "appcast.xml", kind: "file", ext: "XML", color: "#0EA5E9", size: "4.1 KB", previewType: "code", previewTitle: "appcast.xml", previewBody: "<sparkle:version>8</sparkle:version>\n<title>Odocku 0.5.1</title>" },
    ],
  },
];

export function renderQuickLookContent(item) {
  if (item.previewType === "ring") {
    return `
      <div style="display:flex;flex-direction:column;align-items:center;gap:10px;text-align:center;color:#F8FAFC">
        <div style="width:58px;height:58px;border-radius:50%;border:9px solid transparent;background:linear-gradient(#0E111A,#0E111A) padding-box,linear-gradient(135deg,#5AC8FA,#0A84FF,#7D5CFF) border-box;display:flex;align-items:center;justify-content:center;box-shadow:0 0 24px rgba(10,132,255,0.4)">
          <div style="width:14px;height:14px;border-radius:50%;background:linear-gradient(135deg,#5AC8FA,#7D5CFF)"></div>
        </div>
        <div style="font-size:11px;font-weight:600">${item.previewTitle}</div>
        <div style="font-size:9.5px;opacity:0.68">${item.previewBody}</div>
      </div>`;
  }
  if (item.previewType === "card") {
    return `
      <div style="display:flex;flex-direction:column;align-items:center;gap:7px;text-align:center;color:#F8FAFC">
        <div style="width:44px;height:44px;border-radius:11px;background:${item.color};display:flex;align-items:center;justify-content:center;font-weight:700;font-size:13px;box-shadow:0 6px 18px rgba(0,0,0,0.35)">${item.ext || "FILE"}</div>
        <div style="font-size:11.5px;font-weight:650">${item.previewTitle}</div>
        <div style="font-size:9.5px;opacity:0.7;line-height:1.4">${item.previewBody}</div>
      </div>`;
  }
  return `
    <div style="width:100%;font-family:var(--font-mono);font-size:9px;line-height:1.55;color:#E2E8F0;white-space:pre-wrap;word-break:break-word">
      <div style="font-family:var(--font-sans);font-size:10px;font-weight:650;color:#5AC8FA;margin-bottom:6px">${item.previewTitle}</div>${item.previewBody}
    </div>`;
}
