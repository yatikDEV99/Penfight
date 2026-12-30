# Pen Fight 3D

The school-desk game of flicking pens off a desk — now an installable app (PWA).

Play: **https://yatikdev99.github.io/Penfight/**

## Install as an app (Chrome / Edge)

The game ships with `manifest.json`, a service worker (`sw.js`) and app icons, so Chrome and Edge can install it as a real app with its own window and desktop/start-menu icon:

- **Windows / macOS / Linux (Chrome or Edge):** open the play link, click the **Install** icon in the address bar (or menu → *Cast, save and share* → *Install page as app…*), then **Install**. It works offline after the first load.
- **Android (Chrome):** open the play link, tap **⋮** → **Add to Home screen** → **Install**. Chrome creates a WebAPK that launches full screen and appears in the app drawer.
- **iPhone / iPad (Safari):** Share → **Add to Home Screen**.

## Files

| File | Purpose |
| --- | --- |
| `index.html` | The whole game (single file) + PWA meta tags and service-worker registration |
| `manifest.json` | App name, colors, icons, fullscreen display, start URL |
| `sw.js` | Offline cache (app shell cache-first, fonts/PeerJS stale-while-revalidate) |
| `icons/` | App icons: 192, 512, maskable 512, Apple touch icon, `favicon.ico` |
| `tools/make-icons.ps1` | Regenerates every icon from `icons/source-logo.png` |

## Play locally

Serve the folder over HTTP (service workers need `http://localhost` or HTTPS), for example:

```bash
npx serve .
```
