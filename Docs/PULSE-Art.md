> Historical Level 1 brief. Campaign artwork, developer approval and current assets are documented in [Media.md](Media.md).

# PULSE • visual review and Gemini handoff

**Scope** — Model 01 only. Use the existing included Gemini allowance in the consumer interface. Stop on any paid, trial, credit purchase or overage prompt. No API keys, Flow, Veo, video, voice or cinematic assets for this build. The app never calls Gemini.

## Current manifest

| Bundled files | Origin and use | Approval and permissions |
|---|---|---|
| pulse-normal, pulse-blink, pulse-happy, pulse-oops PNG | Original procedural CRT, 540 × 396 each. Idle, blink, successful return or point, conceded point | Playtest fallback, developer review pending |
| court.png | Original procedural arena, opaque 1170 × 2100. Wall numerals rasterized in DejaVu Sans Mono | Playtest fallback. No font files distributed |
| human, pulse, orb, shadow, reflection PNG | Original procedural paddle, luminous ball, contact shadows and light pools | Playtest fallback, developer review pending |
| AppIcon.appiconset/Icon.png | Original procedural PULSE close-up, 1024 × 1024 RGB | Working icon, no trademark clearance implied |
| start, rail, return, reply, up, down, win, loss WAV | Original generated mono PCM 44.1 kHz, 16-bit cues for starts, rebounds and results | Playtest sound design |
| Gemini output | None supplied or integrated | Awaiting concept review and permission check |

Sources are in Art/render.mjs and Art/tones.mjs. Recreate fallback files from the repository root with Node, Inkscape and DejaVu Sans Mono installed using `node Art/render.mjs` and `node Art/tones.mjs`. These commands overwrite current art or sounds. Preserve any approved replacements first. No third-party art packs or commercial character references were used.

## 1 • Concept prompt for Gemini

Attach pulse-normal.png, court.png and the layout proof if available. Only send these visuals.

> Create a single original design review sheet for PULSE, a friendly, slightly fallible first-generation competition computer. Landscape, 3072 × 2048 or largest included size. Match the supplied silhouette and proportions. Give equal space to an orthographic front, right profile and front-right three-quarter view. Align base, face center and top edge. Repeat identical proportions, one short ball-tipped aerial on the viewer’s left, two ribbed ear vents, seven horizontal speaker slots above two stacked dials at viewer’s right, broad convex glass, a short accordion neck and a beveled foot. Show the casing depth in the profile. The off-white molded shell has tiny signs of wear. Keep the luminous pixel smile readable at 100 px. Use one soft overhead key and two cool rim lights. Restrict the palette to coal #090B0E, graphite #262B32, brushed gray #9098A2 and phosphor #F7FAFF. No saturated color, logos, lettering, watermark, recognizable character, commercial hardware silhouette or borrowed interface. Add small face studies for focused, blink, delighted and surprised. Keep the hard parts stationary across expressions. Supply a second, separate arena concept only if included. Keep both goal lines, all paddles and the ball easy to read.

Return the sheet to the developer. Record the chosen revision and explicit approval before producing replacements. No approval is implied by the fallback.

## 2 • Production prompts after approval

Attach the approved sheet each time. Generate only the approved items, individually.

> Character keyframes — Render a locked front view on transparent pixels, 540 × 396 sRGB PNG with no external shadow. Match the attached reference. Anchor the foot at (270,393) and the glass center at (246,189). Keep the entire antenna and base in frame. Deliver four registered frames named pulse-normal, pulse-blink, pulse-happy, pulse-oops. Change only face pixels. Normal has two vertical eyes and a shallow smile. Blink closes both eyes to horizontal lines. Happy uses upward arches. Oops has a small square mouth. No text, motion blur or baked animation trails.

> Arena — Render an opaque 1170 × 2100 portrait plate. Pixel coordinates from the top left. The four inside rail corners must land at (244,450), (926,450), (1110,1848), (60,1848). Keep the center clear with a restrained line grid and faint oscilloscope crest at (585,1001). Recessed graphite walls, symmetrical equipment banks, narrow silver rails and soft vertical practical lights. Maintain dark values behind the white ball. Reserve the upper 410 px for a separately animated computer and lower 225 px for dragging. Omit the computer, paddles, ball, UI, text, reflections of moving objects, particles and scores. Use the approved neutral palette. Any geometry mismatch must be corrected before use.

> Icon — Compose the approved front-facing CRT close up on a charcoal gradient. Readable smiling face at 60 px. Fill the entire square, keep distinguishing details in the central 78%, avoid lettering, alpha, rounded corners or drop shadow outside the square. Export a 1024 × 1024 opaque sRGB PNG.

## 3 • Exchange and review

Return files privately with model, creation date, prompt revision, terms or usage permissions and developer approval. Keep unapproved work outside the repository. Validate dimensions, color, transparent edges, consistency, collision alignment and publication rights before replacing names in App/Media or the icon set. Keep a reviewed copy of originals. Update this manifest with attribution and approval. Rebuild, review on an actual phone, and request the following critique using cropped gameplay screenshots with no personal information.

> Compare these iPhone captures to the approved PULSE sheet. Rank at most three visible problems by their effect on gameplay. Check readable ball contrast against the rails, finger clearance, score legibility, perspective, small-screen clipping and expression continuity. Identify a region and a specific adjustment per issue. Describe only what is visible. Do not generate more assets.
