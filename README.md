# Sarthak Gupta — Portfolio

[![Deploy to GitHub Pages](https://github.com/SarthakGupta2912/Sarthak_Portfolio_Website/actions/workflows/deploy.yml/badge.svg)](https://github.com/SarthakGupta2912/Sarthak_Portfolio_Website/actions/workflows/deploy.yml)

**Live:** https://sarthakgupta2912.github.io/Sarthak_Portfolio_Website/

An immersive, single-page portfolio built with Flutter Web and a persistent
Three.js scene. The site is organised as six stations along one camera path:

| # | Station | Scene |
|---|---------|-------|
| 00 | Signal | Particle wordmark, dust field, portrait |
| 01 | Profile | Lattice, timeline, real experience |
| 02 | Builds | Project monoliths with case-file overlays |
| 03 | Arsenal | Orbiting skill clusters |
| 04 | Endgame | A quiet conceptual chess board |
| 05 | Transmit | Contact channels and a glowing core |

The UI is plain Flutter widgets layered over a fixed WebGL backdrop, so the
content stays readable, selectable, and accessible while the camera moves.

## Tech

- Flutter 3.44.6 / Dart 3.12.2
- [`three_js`](https://pub.dev/packages/three_js) for the WebGL scene
- `flutter_angle` for the WebGL platform view
- `url_launcher` for outbound links
- Locally bundled Inter + Poppins + arrow-symbol fonts, plus a local CanvasKit
  build: no runtime font, script, or WebAssembly requests leave this origin
- GitHub Actions → GitHub Pages

## Performance

The scene is designed to stay smooth while the page scrolls over it:

- On web the WebGL canvas is driven by its own
  `requestAnimationFrame` loop instead of a Flutter `Ticker`, so the scene
  keeps animating at the display refresh rate while Flutter stays idle.
- Each station is a `RepaintBoundary`; station changes only rebuild the small
  chrome widgets that depend on the controller, not the whole scroll document.
- Stations outside the fog/camera corridor are hidden and skipped in the update
  loop, the 32 dark chess tiles are one instanced draw call, and the custom
  cursor is a 48 px cached layer moved with a compositor transform.
- The scene framebuffer is capped at one pixel per CSS pixel (never native DPI)
  and by a per-tier pixel budget (2.4 / 1.7 / 1.0 MP). Large windows scale the
  scene down instead of allocating a 4K drawing buffer, and the canvas is
  resized through `flutter_angle` so the framing is identical at every DPI.
- The scene pauses when the tab is hidden, in Offline Mode, or after a WebGL
  failure. The `~` overlay reports FPS, scale, cap, and scene state.

## Run locally

```bash
flutter pub get
flutter run -d chrome
```

## Build

```bash
flutter build web --release --base-href /Sarthak_Portfolio_Website/ --no-web-resources-cdn
```

`--no-web-resources-cdn` keeps CanvasKit inside `build/web/canvaskit`, so the
deployed site has no dependency on `www.gstatic.com`.

Serve the result with any static server, for example:

```bash
cd build/web
python -m http.server 8080
```

The base href is required because the site is published under the
`/Sarthak_Portfolio_Website/` path.

## Editing content

All copy, links, experience, projects, and skills live in
`lib/content/content.dart`. The UI reads typed models from
`PortfolioContent`; no strings are duplicated in widgets. Keep every metric and
link factual — the page intentionally shows only verifiable information.

## Experience controls

- **Scroll / arrows / PageUp / PageDown / Space / Home / End / 1–6** — move
  between stations.
- **`~` (backquote)** — toggle the FPS/dev overlay (development builds).
- **Offline Mode** — pauses the WebGL renderer, stops its ticker, and swaps in
  the 2D poster backdrop.
- **Quality** — `HIGH` / `MEDIUM` / `LOW` are selected from device hints,
  `?tier=low` (or `medium` / `high`) overrides it, and the renderer
  auto-downgrades after two seconds below ~45 fps. If `LOW` still cannot hold
  ~35 fps, the app automatically reloads into the static Lite edition.
- **Reduced motion** — respected; camera damping and particle motion are
  minimised.
- **No WebGL** — WebGL2 and the GL renderer are probed before Flutter boots.
  Browsers with WebGL disabled, software-only WebGL (SwiftShader) or no
  WebAssembly get the complete static Lite edition instead of a stuttering
  software-rendered app.
- **`?lite=1`** — open the static edition directly.
- **`?force=1`** — boot the interactive version when hardware WebGL exists,
  even if the page's slow-frame heuristics want to switch to Lite. It cannot
  create a GPU: without hardware WebGL the Lite edition is still shown.

## Browser support

- Current Chrome, Edge, Brave, Firefox and Safari run the full 3D site when
  WebGL is available. Brave is not forced into Lite; it boots the same
  interactive experience as Chrome.
- The 3D scene needs WebGL2. Browsers with only WebGL1 still run Flutter and get
  the 2D poster backdrop; browsers with no WebGL at all get the Lite edition.
- The app downgrades `HIGH` → `MEDIUM` → `LOW` based on completed scene-render
  intervals, then switches to Lite if the scene stays under ~35 fps. The page
  also measures animation cadence at idle and during scrolling and switches to
  Lite if it stays under ~24 fps.
- If Brave shows Lite while Chrome runs the 3D site, open `brave://gpu`. When
  WebGL says "Disabled" and "GPU process crash count" is above zero, Brave's
  graphics process is failing (a browser/driver problem, not the site). The
  Lite page keeps re-probing WebGL and reopens the 3D edition automatically
  when it returns (guarded against crash loops); restarting Brave, resetting
  `brave://flags`, clearing the shader cache or updating Brave and the
  graphics driver restores it when the GPU process stays down.
- A lost WebGL context (GPU reset or driver crash) gets a short grace period
  for Chromium to restore it; if it does not come back, the site switches to
  Lite instead of letting Flutter repaint in software forever.
- The app ships its own CanvasKit, fonts and symbols, and deliberately does not
  register Flutter's legacy service worker. That removes the two common causes
  of a blank page in Brave/Safari (blocked third-party assets and a stale cached
  build).
- `web/index.html` contains a complete static copy of the portfolio (hero,
  profile, experience, builds, skills, endgame, contact and every real link).
  It is used for Internet Explorer, browsers without WebAssembly, disabled or
  software-only WebGL, a failed engine boot, and anytime the page cannot
  hold a usable frame rate.

## Deployment

Deployment is fully automated by
[`.github/workflows/deploy.yml`](.github/workflows/deploy.yml):

1. Push to `master` (or run the workflow manually).
2. The workflow installs Flutter `3.44.6`, runs `flutter analyze` and
   `flutter test`, then builds with the GitHub Pages base href.
3. `index.html` is copied to `404.html`, `.nojekyll` is added, and the site is
   published through the official GitHub Pages actions.

The pull-request workflow
[`.github/workflows/ci.yml`](.github/workflows/ci.yml) runs analysis and tests
for every PR and every push to a non-`master` branch.

### Manual trigger

```bash
gh workflow run deploy.yml --repo SarthakGupta2912/Sarthak_Portfolio_Website
```

Or open **Actions → Deploy to GitHub Pages → Run workflow** in the GitHub UI.

### Enable GitHub Pages (one-time)

Repository **Settings → Pages → Build and deployment**:

- **Source:** `GitHub Actions`

No branch or folder needs to be selected. The workflow uses the `github-pages`
environment and the `pages` concurrency group.

### Local production build

```bash
flutter build web --release --base-href /Sarthak_Portfolio_Website/ --no-web-resources-cdn
cp build/web/index.html build/web/404.html
touch build/web/.nojekyll
```

### Resume snapshot for the Lite edition

The interactive edition generates the resume PDF on demand. The static Lite
edition (`web/index.html`) downloads `web/Sarthak_Gupta_Resume.pdf`, a snapshot
that must be refreshed after resume content changes:

```powershell
$env:WRITE_RESUME_SNAPSHOT='1'; flutter test test/resume_snapshot_test.dart; Remove-Item Env:WRITE_RESUME_SNAPSHOT
```

### Rollback

1. Open **Actions → Deploy to GitHub Pages**.
2. Pick the last known-good run and choose **Re-run all jobs** to redeploy that
   commit, **or** revert the offending commit and push to `master`:

   ```bash
   git revert <bad-commit>
   git push origin master
   ```

3. The previous deployment stays live until the new run finishes, and GitHub
   Pages keeps the site history under **Settings → Pages → Deployments**.

## Project links

- [Fridge Roulette](https://github.com/SarthakGupta2912/Fridge-Roulette) —
  on-device AI cooking challenges from a fridge photo.
- [LIMS](https://github.com/SarthakGupta2912/LIMS) —
  [Play Store](https://play.google.com/store/apps/details?id=com.Sarthak.lims)
  · offline-first billing and local ordering.
- [PathKosh](https://play.google.com/store/apps/details?id=com.Sarthak.pathkosh) —
  AI skill trees and roadmaps.

## Contact

- Email: sarthakgupta2912@gmail.com
- [LinkedIn](https://www.linkedin.com/in/sarthakgupta2912/)
- [GitHub](https://github.com/SarthakGupta2912)
