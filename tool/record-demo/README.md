# Demo recorder

Automated LinkedIn demo video of the live portfolio
(<https://sarthakgupta2912.github.io/Sarthak_Portfolio_Website/>).

## Re-run

```powershell
cd tool\record-demo
npm install   # once
npm run record
```

Variants: `node record.mjs 16x9` (only the wide take), `node record.mjs 4x5`
(only the tall take), `node record.mjs test` (preflight + station screenshots
+ gdigrab test crop, no recording).

Output (created if missing): `C:\Users\HP\Downloads\Temp\`

- `Sarthak_Portfolio_Demo_16x9_1080p.mp4` — 1920x1080, 60fps
- `Sarthak_Portfolio_Demo_4x5_1080x1350.mp4` — 1080x1350, 60fps (second take
  at an 800x1000 viewport, lanczos-upscaled; true mobile layout)
- `Sarthak_Portfolio_Thumbnail.png` — hero still from the 16:9 take

Set `KEEP_RAW=1` to keep the intermediate `work\raw_*.mkv` captures
(they are deleted after a successful encode by default).
Set `DEMO_OUT=<path>` to write elsewhere.

## How it works

- **Capture**: headed Google Chrome (`channel: 'chrome'`, real GPU WebGL —
  not Brave, not bundled Chromium) driven by Playwright, screen-captured
  with ffmpeg `gdigrab -framerate 60 -draw_mouse 0` and cropped exactly to
  the page viewport. The OS cursor is hidden by gdigrab; the site's own
  custom cursor shows because Playwright moves the page mouse along eased
  paths. Playwright's `recordVideo` is not used (it drops WebGL frames).
- **Viewport sizing**: the window is sized with `--window-size` and pushed
  partly off the top of the screen so the browser toolbar sits off-screen
  and the viewport itself is fully on-screen (1904x1011 for 16:9,
  800x1000 for 4:5). `--force-device-scale-factor=1` makes CSS pixels map
  1:1 to captured pixels regardless of Windows display scaling.
- **Focus**: during capture `focus.ps1` minimizes every other titled
  window and foregrounds Chrome, then restores them afterwards. Expect
  your other windows to minimize briefly while recording.
- **Preflight**: loads `?force=1`, waits for the 3D canvas, and aborts if
  the "Lightweight edition" WebGL fallback is showing. Measures rAF fps.
  A full choreography warm-up pass runs before the recorded take so
  shaders compile and the quality tier settles.
- **Choreography** (~44s): Hero parallax drift → About/Experience →
  Projects (hover each build, open the Fridge Roulette case file, close
  with Escape) → Skills hovers → chess pause → Contact (OFFLINE MODE on
  ~1.5s, then off, ending on the CTA). Station changes use the site's
  keyboard navigation (digits 1–6, 900ms eased glides); the tall layout
  additionally wheels between stacked project cards. No external links
  are clicked and no downloads are triggered.
- **Encoding**: libx264 `-preset slow -crf 18`, yuv420p, High profile,
  faststart, silent AAC track. The 16:9 take is scaled to 1920 wide and
  padded to 1080 with the site background colour (`#050505`).

## Requirements

- Node 18+, Google Chrome installed, ffmpeg/ffprobe on PATH
  (`winget install --id Gyan.FFmpeg -e`).

## Notes / assumptions

- The click targets are viewport fractions calibrated from screenshots of
  the live site (the Flutter UI is canvas-only). If the layout changes,
  re-run `node record.mjs test` and recalibrate `CONFIGS` in `record.mjs`.
- Best results at Windows display scaling 100%; the script forces a
  device scale factor of 1 in Chrome, so it works at 150% too (verified).
- `work/` holds test crops, station screenshots and verification frames;
  it is git-ignored.
